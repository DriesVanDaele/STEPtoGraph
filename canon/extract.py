"""Canonical representation, first slice (run in the cadquery env).

    python -m canon.extract FILE.step [-o OUT_STEM]          one file
    python -m canon.extract --tree MODELS_DIR --out OUT_DIR  every .step/.stp below
                            [--jobs N] [--skip-existing]

Writes OUT_STEM.pl (Prolog facts, spec 6.2), OUT_STEM.json (the same graph,
with attributes, for Python consumers) and OUT_STEM.mesh.npz (a triangulation
whose triangles carry their canonical face index, and a polyline per canonical
edge, for viewers: inspection, not similarity). Implements the part of docs/canonical_representation.md
that the relational experiment needs:

  S1  STEP reader (OpenCascade; lengths in mm); when there are solids, only the
      solids (faces and edges outside them, e.g. reference planes, are left out
      and recorded in meta.outside_solids)
  S2  analytic recognition of B-spline faces; merging of adjacent faces on the
      same surface and of edges between the same faces on the same curve
      (graph-level merge with history); seam edges dropped
  S3  scale L = radius of gyration; positions relative to the centroid
  S4  L1: bodies, shells, faces (surface type, parameters, side, area,
      centroid), edges (curve type, length, convexity, dihedral angle),
      vertices
  S5  L2: shared Direction, Axis, Plane and Centre nodes, clustered within
      eps (angles within eps / L)

Provenance and pipeline log (spec 4.1, 4.2 item 5): every face and edge
records the STEP ids it came from (attribute prov, through the reader's
transfer map), and meta["pipeline"] records what each stage did, element by
element where it changed something: the file as declared (canon.stepfile),
reading and the level-0 defect check, analytic recognition, merging and
dropped seams, normalisation, reference nodes. The viewer's pipeline view
shows it.

Not yet: healing policy (OpenCascade's default reader repair runs, unlogged),
tolerance from the file, coedges and loops, G2 continuity and SmoothRegion, symmetry, L3, residual L0,
canonical frame rotation and full canonisation (ids follow a deterministic
sort, not a canonical form).
"""

import argparse
import json
from concurrent.futures import ProcessPoolExecutor
import math
import sys
from pathlib import Path

import numpy as np

from canon import stepfile

from OCP.BRep import BRep_Tool
from OCP.BRepAdaptor import BRepAdaptor_Curve, BRepAdaptor_Surface
from OCP.BRepCheck import BRepCheck_Analyzer, BRepCheck_Status
from OCP.BRepClass3d import BRepClass3d
from OCP.BRepGProp import BRepGProp
from OCP.BRepLProp import BRepLProp_SLProps
from OCP.BRepMesh import BRepMesh_IncrementalMesh
from OCP.BRepTools import BRepTools
from OCP.BRepTopAdaptor import BRepTopAdaptor_FClass2d
from OCP.GProp import GProp_GProps
from OCP.GeomAbs import (GeomAbs_BezierCurve, GeomAbs_BSplineCurve,
                         GeomAbs_BezierSurface, GeomAbs_BSplineSurface, GeomAbs_Circle,
                         GeomAbs_Cone, GeomAbs_Cylinder, GeomAbs_Ellipse, GeomAbs_Line,
                         GeomAbs_Plane, GeomAbs_Sphere, GeomAbs_Torus)
from OCP.GCPnts import GCPnts_TangentialDeflection
from OCP.GeomAdaptor import GeomAdaptor_Surface
from OCP.GeomAPI import GeomAPI_ProjectPointOnSurf
from OCP.GeomConvert import GeomConvert_SurfToAnaSurf
from OCP.GeomLProp import GeomLProp_SLProps
from OCP.IFSelect import IFSelect_RetDone
from OCP.STEPControl import STEPControl_Reader
from OCP.TopAbs import (TopAbs_EDGE, TopAbs_FACE, TopAbs_IN, TopAbs_REVERSED, TopAbs_SHELL,
                        TopAbs_SOLID, TopAbs_VERTEX)
from OCP.TopExp import TopExp, TopExp_Explorer
from OCP.TopLoc import TopLoc_Location
from OCP.BRep import BRep_Builder
from OCP.TopoDS import TopoDS, TopoDS_Compound
from OCP.TopTools import TopTools_IndexedDataMapOfShapeListOfShape, TopTools_IndexedMapOfShape
from OCP.gp import gp_Pnt, gp_Pnt2d, gp_Vec

EPS = 1e-4          # positional tolerance, mm (spec 5.3; the file's precision comes later)
SURF_NAMES = {GeomAbs_Plane: "plane", GeomAbs_Cylinder: "cylinder", GeomAbs_Cone: "cone",
              GeomAbs_Sphere: "sphere", GeomAbs_Torus: "torus",
              GeomAbs_BSplineSurface: "bspline", GeomAbs_BezierSurface: "bspline"}
CURVE_NAMES = {GeomAbs_Line: "line", GeomAbs_Circle: "circle", GeomAbs_Ellipse: "ellipse"}


# --------------------------------------------------------------------------
#   Small vector helpers (tuples)
# --------------------------------------------------------------------------

def vec(p):
    return (p.X(), p.Y(), p.Z())


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def mul(a, s):
    return tuple(x * s for x in a)


def dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def norm(a):
    return math.sqrt(dot(a, a))


def unit(a):
    n = norm(a)
    return mul(a, 1 / n) if n > 0 else a


def canonical_sign(d):
    """Direction up to sign: first clearly non-zero component positive."""
    for x in d:
        if abs(x) > 1e-9:
            return d if x > 0 else mul(d, -1)
    return d


def line_distance(p, q, d):
    """Distance between the parallel lines through p and q with direction d."""
    return norm(cross(sub(q, p), d))


# --------------------------------------------------------------------------
#   Reading and analysing faces and edges
# --------------------------------------------------------------------------

# shape representations to transfer directly when the file has no product
# structure (OpenCascade finds its transfer roots through PRODUCT_DEFINITION)
FALLBACK_TYPES = (
    ("StepShape_AdvancedBrepShapeRepresentation", "StepShape_ManifoldSurfaceShapeRepresentation",
     "StepShape_FacetedBrepShapeRepresentation", "StepShape_ShapeRepresentation"),
    ("StepShape_ManifoldSolidBrep", "StepShape_BrepWithVoids", "StepShape_FacetedBrep",
     "StepShape_ShellBasedSurfaceModel"),
)


def read_step(path):
    """(shape, how, reader): how is "roots", or "representations" when the file
    has no product structure and its shape representations were transferred
    directly (recorded in meta, spec 5.1: every repair is visible)."""
    r = STEPControl_Reader()
    if r.ReadFile(str(path)) != IFSelect_RetDone:
        raise ValueError(f"cannot read {path}")
    if r.NbRootsForTransfer() > 0:
        r.TransferRoots()
        return r.OneShape(), "roots", r
    model = r.WS().Model()
    names = {i: model.Value(i).DynamicType().Name() for i in range(1, model.NbEntities() + 1)}
    for types in FALLBACK_TYPES:
        chosen = [i for i, n in names.items() if n in types]
        for i in chosen:
            r.TransferOne(i)                    # by entity number (TransferEntity fails here)
        if r.NbShapes() > 0:
            return r.OneShape(), "representations", r
    raise ValueError(f"no shape in {path}")


def step_labeller(reader, entity_ids):
    """Function shape -> its STEP entity id (int) or None, through the reader's
    transfer map; entity_ids are the file's ids in file order (the model's
    numbering follows the file)."""
    sm, tr = reader.StepModel(), reader.WS().TransferReader()
    n = sm.NbEntities()
    if n != len(entity_ids):
        return lambda s: None
    values = [sm.Value(i) for i in range(1, n + 1)]     # kept alive: pybind then hands back
    index = {id(v): i for i, v in enumerate(values, 1)}  # the same wrapper for the same entity

    def label(shape):
        for mode in (1, 0, -1):
            try:
                e = tr.EntityFromShapeResult(shape, mode)
            except Exception:                             # OCCT raises for some degenerate edges
                e = None
            if e is None:
                continue
            i = index.get(id(e))
            if i and values[i - 1] == e:
                return entity_ids[i - 1]
        return None
    return label


STEP_SURFACES = {"PLANE": "plane", "CYLINDRICAL_SURFACE": "cylinder", "CONICAL_SURFACE": "cone",
                 "SPHERICAL_SURFACE": "sphere", "TOROIDAL_SURFACE": "torus"}


def step_surface_type(parsed, face_id):
    """Surface type of a STEP face entity, in our names ("bspline" for any
    B-spline or Bezier surface, None if unknown)."""
    r = stepfile.refs(parsed["entities"].get(face_id, ""))
    t = parsed["types"].get(r[-1], "") if r else ""
    if "B_SPLINE_SURFACE" in t or "BEZIER_SURFACE" in t:
        return "bspline"
    return STEP_SURFACES.get(t)


def reader_splits(recs, parsed):
    """Faces the reader produced without a STEP binding: OpenCascade's built-in
    repair split a STEP face into several (spec 4.2: every change recorded).
    The pieces share one surface; the STEP face is found when exactly one
    unused STEP face has that surface type. Sets prov on the pieces and
    returns the log entries."""
    used = {i for r in recs for i in r["prov"]}
    unused = [i for i, t in parsed["types"].items() if t == "ADVANCED_FACE" and i not in used]
    groups = {}
    for k, r in enumerate(recs):
        if not r["prov"]:
            groups.setdefault(id(r["_surf"]), []).append(k)
    out = []
    for ks in groups.values():
        stype = recs[ks[0]].get("_recognised_from") or recs[ks[0]]["surface"]
        cands = [i for i in unused if step_surface_type(parsed, i) == stype]
        entry = {"pieces": len(ks), "surface": stype, "_recs": ks}
        if len(cands) == 1:
            entry["prov"] = [cands[0]]
            unused.remove(cands[0])
            for k in ks:
                recs[k]["prov"] = [cands[0]]
                recs[k]["_split"] = True
        else:
            entry["prov"] = []
            entry["candidates"] = len(cands)
        out.append(entry)
    return out


def indexed(shape, kind):
    m = TopTools_IndexedMapOfShape()
    TopExp.MapShapes_s(shape, kind, m)
    return m


def surface_of(face):
    """(type name, adaptor for the parameters, original Geom surface, type name in
    the file if it was recognised as another type, else None).

    B-splines are recognised as analytic where exact; normals and inside
    tests must use the original surface, to which the face's orientation
    refers."""
    ad = BRepAdaptor_Surface(face)
    t = ad.GetType()
    if t in (GeomAbs_BSplineSurface, GeomAbs_BezierSurface):
        try:
            ana = GeomConvert_SurfToAnaSurf(BRep_Tool.Surface_s(face)).ConvertToAnalytical(EPS)
        except Exception:
            ana = None
        if ana is not None:
            g = GeomAdaptor_Surface(ana)
            if g.GetType() in SURF_NAMES and g.GetType() not in (GeomAbs_BSplineSurface,
                                                                  GeomAbs_BezierSurface):
                return SURF_NAMES[g.GetType()], g, BRep_Tool.Surface_s(face), SURF_NAMES[t]
    return SURF_NAMES.get(t, "other"), ad, BRep_Tool.Surface_s(face), None


def outward_normal(face, surf, p):
    """Unit outward normal of `face` (on Geom surface `surf`) at the point nearest p."""
    proj = GeomAPI_ProjectPointOnSurf(gp_Pnt(*p), surf)
    if not proj.IsDone() or proj.NbPoints() == 0:
        return None, None
    u, v = proj.LowerDistanceParameters()
    pr = GeomLProp_SLProps(surf, u, v, 1, 1e-9)
    if not pr.IsNormalDefined():
        return None, (u, v)
    n = vec(pr.Normal())
    if face.Orientation() == TopAbs_REVERSED:
        n = mul(n, -1)
    return n, (u, v)


def face_sample(face):
    """A point of the face's surface (middle of its parameter range) and the
    outward normal there."""
    ad = BRepAdaptor_Surface(face)
    u0, u1, v0, v1 = BRepTools.UVBounds_s(face)
    u, v = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
    pr = BRepLProp_SLProps(ad, u, v, 1, 1e-9)
    if not pr.IsNormalDefined():
        return None, None
    n = vec(pr.Normal())
    if face.Orientation() == TopAbs_REVERSED:
        n = mul(n, -1)
    return vec(pr.Value()), n


def face_record(face, idx, centre, label=None):
    stype, ad, surf, recognised_from = surface_of(face)
    gp = GProp_GProps()
    BRepGProp.SurfaceProperties_s(face, gp)
    c = vec(gp.CentreOfMass())
    sid = label(face) if label else None
    rec = {"prov": [sid] if sid else [], "surface": stype, "area": gp.Mass(), "centroid": sub(c, centre),
           "_face": face, "_surf": surf, "_idx": idx}
    if recognised_from:
        rec["_recognised_from"] = recognised_from
    q, n = face_sample(face)
    if q is not None:
        q = sub(q, centre)
    if stype == "plane":
        pl = ad.Plane()
        d = vec(pl.Axis().Direction())
        if n is not None and dot(d, n) < 0:
            d = mul(d, -1)
        rec["normal"] = d                                    # outward
        rec["offset"] = dot(sub(vec(pl.Location()), centre), d)
    elif stype in ("cylinder", "cone", "torus", "sphere"):
        g = {"cylinder": ad.Cylinder, "cone": ad.Cone, "torus": ad.Torus,
             "sphere": ad.Sphere}[stype]()
        loc = sub(vec(g.Location()), centre)
        if stype == "sphere":
            rec["centre"] = loc
            rec["radius"] = g.Radius()
            radial = sub(q, loc) if q else (0, 0, 0)
        else:
            d = vec(g.Axis().Direction())
            rec["axis_dir"] = d
            rec["axis_point"] = loc
            if stype == "cylinder":
                rec["radius"] = g.Radius()
            elif stype == "cone":
                rec["radius"] = g.RefRadius()
                rec["semi_angle"] = abs(g.SemiAngle())
                rec["apex"] = sub(vec(g.Apex()), centre)
            else:
                rec["major_radius"], rec["minor_radius"] = g.MajorRadius(), g.MinorRadius()
                rec["centre"] = loc
            rel = sub(q, loc) if q else (0, 0, 0)
            radial = sub(rel, mul(d, dot(rel, d)))           # from the axis to the sample point
            if stype == "torus":                             # from the tube's centre circle
                radial = sub(rel, mul(unit(radial), g.MajorRadius()) if norm(radial) > 0 else rel)
                radial = sub(radial, mul(d, dot(radial, d)))
        # side: convex if the outward normal points away from the axis or
        # centre; the same everywhere on the surface, so one sample suffices
        if n is not None and norm(radial) > 1e-12:
            rec["side"] = "convex" if dot(n, radial) > 0 else "concave"
    return rec


def recognise_curve(c, t0, t1):
    """Line or circle through sampled points of a curve, within EPS; None if
    neither. Returns (kind, direction, centre, radius)."""
    pts = []
    for k in range(9):
        p = gp_Pnt()
        c.D0(t0 + (t1 - t0) * k / 8, p)
        pts.append(vec(p))
    a, b = pts[0], pts[-1]
    if norm(sub(b, a)) > EPS:
        d = unit(sub(b, a))
        if all(norm(cross(sub(q, a), d)) < EPS for q in pts):
            return "line", d, None, None
    # circle through three well separated points (closed curves: 0, 1/3, 2/3)
    p1, p2, p3 = (pts[0], pts[3], pts[6]) if norm(sub(b, a)) < EPS else (pts[0], pts[4], pts[8])
    u, v = sub(p2, p1), sub(p3, p1)
    n = cross(u, v)
    if norm(n) < 1e-12:
        return None
    w = mul(add(mul(cross(n, u), dot(v, v)), mul(cross(v, n), dot(u, u))), 1 / (2 * dot(n, n)))
    ctr, r = add(p1, w), norm(w)
    nu = unit(n)
    if all(abs(norm(sub(q, ctr)) - r) < EPS and abs(dot(sub(q, ctr), nu)) < EPS for q in pts):
        return "circle", nu, ctr, r
    return None


def edge_record(edge, fids, recs, centre, delta):
    """Curve type, length, convexity and dihedral angle of an edge; fids are
    the indices (into recs) of the faces it bounds."""
    c = BRepAdaptor_Curve(edge)
    t0, t1 = c.FirstParameter(), c.LastParameter()
    gp = GProp_GProps()
    BRepGProp.LinearProperties_s(edge, gp)
    rec = {"curve": CURVE_NAMES.get(c.GetType(), "other"), "length": gp.Mass()}
    if c.GetType() == GeomAbs_Line:
        rec["direction"] = vec(c.Line().Direction())
    elif c.GetType() == GeomAbs_Circle:
        ci = c.Circle()
        rec["direction"] = vec(ci.Axis().Direction())
        rec["centre"] = sub(vec(ci.Location()), centre)
        rec["radius"] = ci.Radius()
    else:                                                # B-spline stand-ins
        r = recognise_curve(c, t0, t1)
        if r:
            rec["_recognised_from"] = "bspline" if c.GetType() in (GeomAbs_BSplineCurve, GeomAbs_BezierCurve) else "other"
            rec["curve"], rec["direction"] = r[0], r[1]
            if r[0] == "circle":
                rec["centre"], rec["radius"] = sub(r[2], centre), r[3]
    if len(fids) != 2:
        rec["convexity"] = "free" if len(fids) == 1 else "non_manifold"
        return rec
    p, tan = gp_Pnt(), gp_Vec()
    c.D1(0.5 * (t0 + t1), p, tan)
    P, T = vec(p), unit(vec(tan))
    f1, f2 = recs[fids[0]], recs[fids[1]]
    n1, _ = outward_normal(f1["_face"], f1["_surf"], P)
    n2, _ = outward_normal(f2["_face"], f2["_surf"], P)
    if n1 is None or n2 is None:
        rec["convexity"] = "unknown"
        return rec
    rec["dihedral"] = math.acos(max(-1.0, min(1.0, dot(n1, n2))))
    # direction into face 1, perpendicular to the edge: the sign is found by
    # testing which side of the edge lies inside face 1
    d1 = unit(cross(n1, T))
    if not inside(f1, add(P, mul(d1, delta))):
        d1 = mul(d1, -1)
    s = dot(n2, d1)
    tol = math.sin(EPS / max(delta * 1e3, 1e-9))
    rec["convexity"] = "convex" if s < -tol else "concave" if s > tol else "smooth"
    return rec


def inside(frec, p):
    if "_fclass" not in frec:
        frec["_fclass"] = BRepTopAdaptor_FClass2d(frec["_face"], 1e-7)
    proj = GeomAPI_ProjectPointOnSurf(gp_Pnt(*p), frec["_surf"])
    if proj.NbPoints() == 0:
        return False
    u, v = proj.LowerDistanceParameters()
    return frec["_fclass"].Perform(gp_Pnt2d(u, v)) == TopAbs_IN


# --------------------------------------------------------------------------
#   Merging (S2) and clustering (S5)
# --------------------------------------------------------------------------

class UnionFind:
    def __init__(self, n):
        self.p = list(range(n))

    def find(self, i):
        while self.p[i] != i:
            self.p[i] = self.p[self.p[i]]
            i = self.p[i]
        return i

    def union(self, a, b):
        a, b = self.find(a), self.find(b)
        if a != b:
            self.p[max(a, b)] = min(a, b)


def same_surface(a, b, atol):
    if a["surface"] != b["surface"] or a["surface"] in ("bspline", "other"):
        return False
    if a.get("side") != b.get("side"):
        return False
    if a["surface"] == "plane":
        return dot(a["normal"], b["normal"]) > 1 - atol and abs(a["offset"] - b["offset"]) < EPS
    for k in ("radius", "semi_angle", "major_radius", "minor_radius"):
        if (k in a) != (k in b) or (k in a and abs(a[k] - b[k]) > EPS):
            return False
    if "axis_dir" in a:
        if abs(dot(a["axis_dir"], b["axis_dir"])) < 1 - atol:
            return False
        if line_distance(a["axis_point"], b["axis_point"], a["axis_dir"]) > EPS:
            return False
    if "centre" in a and norm(sub(a["centre"], b["centre"])) > EPS:
        return False
    return True


def merged_faces(recs, groups):
    out = []
    for members in groups:
        first = recs[members[0]]
        m = {k: v for k, v in first.items() if not k.startswith("_")}
        area = sum(recs[i]["area"] for i in members)
        m["area"] = area
        m["centroid"] = mul(tuple(sum(recs[i]["centroid"][k] * recs[i]["area"] for i in members)
                                  for k in range(3)), 1 / area) if area > 0 else first["centroid"]
        m["prov"] = sorted(p for i in members for p in recs[i]["prov"])
        m["_members"] = members
        out.append(m)
    return out


def cluster(items, same):
    """Greedy clustering in the given (deterministic) order; returns cluster index per item."""
    reps, out = [], []
    for it in items:
        for k, r in enumerate(reps):
            if same(r, it):
                out.append(k)
                break
        else:
            reps.append(it)
            out.append(len(reps) - 1)
    return out, reps


# --------------------------------------------------------------------------
#   Main extraction
# --------------------------------------------------------------------------

def solids_only(shape, label):
    """(shape, outside): when the shape has solids, only its solids, and what lay
    outside them (faces, edges not on a face, as STEP ids and counts: supplemental
    or construction geometry such as reference planes, which would otherwise enter
    the graph, the volume, the centre and L). Without solids (sheet models) the
    shape as read and outside None."""
    solids = list(_explore(shape, TopAbs_SOLID))
    if not solids:
        return shape, None
    inside = TopTools_IndexedMapOfShape()
    for so in solids:
        TopExp.MapShapes_s(so, TopAbs_FACE, inside)
        TopExp.MapShapes_s(so, TopAbs_EDGE, inside)
    faces = [f for f in _explore(shape, TopAbs_FACE) if not inside.Contains(f)]
    edges = [e for e in _explore(shape, TopAbs_EDGE) if not inside.Contains(e)]
    if not faces and not edges:
        return shape, None
    comp, b = TopoDS_Compound(), BRep_Builder()
    b.MakeCompound(comp)
    for so in solids:
        b.Add(comp, so)
    ids = lambda xs: sorted({i for i in (label(x) for x in xs) if i})
    return comp, {"faces": len(faces), "edges": len(edges), "face_prov": ids(faces), "edge_prov": ids(edges)}


def _explore(shape, kind):
    exp, seen = TopExp_Explorer(shape, kind), TopTools_IndexedMapOfShape()
    while exp.More():
        if not seen.Contains(exp.Current()):
            seen.Add(exp.Current())
            yield exp.Current()
        exp.Next()


def extract(path):
    shape, how, reader = read_step(path)
    parsed = stepfile.parse(path)
    label = step_labeller(reader, list(parsed["entities"]))
    shape, outside = solids_only(shape, label)
    vp = GProp_GProps()
    BRepGProp.VolumeProperties_s(shape, vp)
    if vp.Mass() > 1e-9:
        kind, mass = "solid", vp.Mass()
        moments = vp.PrincipalProperties().Moments()
        centre = vec(vp.CentreOfMass())
    else:
        sp = GProp_GProps()
        BRepGProp.SurfaceProperties_s(shape, sp)
        kind, mass = "sheet", sp.Mass()
        moments = sp.PrincipalProperties().Moments()
        centre = vec(sp.CentreOfMass())
    L = math.sqrt(sum(moments) / (2 * mass)) if mass > 0 else 1.0
    atol = EPS / L                                      # angular tolerance (spec 5.3)

    fmap = indexed(shape, TopAbs_FACE)
    recs = [face_record(TopoDS.Face_s(fmap.FindKey(i)), i, centre, label) for i in range(1, fmap.Size() + 1)]
    splits = reader_splits(recs, parsed)
    e2f = TopTools_IndexedDataMapOfShapeListOfShape()
    TopExp.MapShapesAndAncestors_s(shape, TopAbs_EDGE, TopAbs_FACE, e2f)

    class Key:                                          # hashable TopoDS wrapper (IsSame)
        def __init__(self, s):
            self.s = s

        def __hash__(self):
            return self.s.__hash__()

        def __eq__(self, o):
            return self.s.IsSame(o.s)

    face_index = {Key(fmap.FindKey(i + 1)): i for i in range(fmap.Size())}
    delta = 1e-3 * L
    erecs, dropped = [], {"degenerated": [], "seam": [], "interior": []}
    for i in range(1, e2f.Size() + 1):
        edge = TopoDS.Edge_s(e2f.FindKey(i))
        if BRep_Tool.Degenerated_s(edge):
            dropped["degenerated"].append(label(edge))
            continue
        fs, seen = [], set()
        for f in e2f.FindFromIndex(i):
            k = Key(f)
            if k not in seen:
                seen.add(k)
                fs.append(k)
        if len(fs) == 1 and BRep_Tool.IsClosed_s(edge, TopoDS.Face_s(fs[0].s)):
            dropped["seam"].append(label(edge))         # seam: a parametrisation detail
            continue
        er = edge_record(edge, [face_index[k] for k in fs], recs, centre, delta)
        sid = label(edge)
        er["prov"] = [sid] if sid else []
        er["_faces"] = [face_index[k] for k in fs]
        er["_edge"] = edge
        erecs.append(er)

    # S2: merge adjacent faces on the same surface across smooth edges
    uf = UnionFind(len(recs))
    for er in erecs:
        if len(er["_faces"]) == 2 and er["convexity"] == "smooth":
            a, b = er["_faces"]
            if same_surface(recs[a], recs[b], atol):
                uf.union(a, b)
    roots = sorted({uf.find(i) for i in range(len(recs))})
    groups = [[i for i in range(len(recs)) if uf.find(i) == r] for r in roots]
    gid = {i: k for k, g in enumerate(groups) for i in g}
    faces = merged_faces(recs, groups)

    # edges between merged faces; drop interior ones; merge edges between the
    # same pair of faces on the same curve
    def curve_key(er):
        k = [er["curve"]]
        if "direction" in er:
            k.append(tuple(round(x / 1e-6) for x in canonical_sign(er["direction"])))
        if "centre" in er:
            k.append(tuple(round(x / 1e-3) for x in er["centre"]))
            k.append(round(er["radius"] / 1e-3))
        return tuple(k)

    by_pair = {}
    for er in erecs:
        fs = tuple(sorted({gid[i] for i in er["_faces"]}))
        if len(er["_faces"]) == 2 and len(fs) == 1:
            dropped["interior"].extend(er["prov"])     # interior after merging
            continue
        by_pair.setdefault((fs, curve_key(er), er["convexity"]), []).append(er)
    edges = []
    for (fs, _, conv), ers in sorted(by_pair.items(), key=lambda kv: (kv[0][0], str(kv[0][1:]))):
        e = {k: v for k, v in ers[0].items() if not k.startswith("_") and k != "faces"}
        e["length"] = sum(x["length"] for x in ers)
        if "dihedral" in e:
            e["dihedral"] = sum(x.get("dihedral", 0) for x in ers) / len(ers)
        e["faces"] = list(fs)
        e["_edges"] = [x["_edge"] for x in ers]
        e["prov"] = sorted(p for x in ers for p in x["prov"])
        e["_merged"] = len(ers)
        e["_recognised_from"] = next((x["_recognised_from"] for x in ers if "_recognised_from" in x), None)
        edges.append(e)

    # vertices: endpoints of the surviving edges
    vkey, vertices = {}, []
    for k, e in enumerate(edges):
        for ed in e["_edges"]:
            exp = TopExp_Explorer(ed, TopAbs_VERTEX)
            while exp.More():
                v = TopoDS.Vertex_s(exp.Current())
                p = tuple(round(x / EPS) for x in sub(vec(BRep_Tool.Pnt_s(v)), centre))
                if p not in vkey:
                    vkey[p] = len(vertices)
                    vertices.append({"point": mul(p, EPS), "edges": set(), "pieces": set()})
                vertices[vkey[p]]["edges"].add(k)
                vertices[vkey[p]]["pieces"].add((k, id(ed)))
                exp.Next()
    # a vertex inside a merged edge (between two of its pieces, on no other
    # edge) only marks where the original split was, e.g. a seam crossing a
    # circle: dropped; a closed chain keeps one, like an unsplit circle
    interior = [len(v["edges"]) == 1 and len(v["pieces"]) >= 2 for v in vertices]
    keep = [not x for x in interior]
    for k in range(len(edges)):
        own = [i for i, v in enumerate(vertices) if v["edges"] == {k}]
        if own and not any(keep[i] for i in own) and \
                not any(keep[i] for i, v in enumerate(vertices) if k in v["edges"]):
            keep[min(own, key=lambda i: vertices[i]["point"])] = True
    dropped["split_vertices"] = [None] * sum(1 for x in keep if not x)
    vertices = [v for v, x in zip(vertices, keep) if x]
    for k, e in enumerate(edges):
        e["vertices"] = sorted(i for i, v in enumerate(vertices) if k in v["edges"])

    # bodies and shells
    bodies = []
    exp = TopExp_Explorer(shape, TopAbs_SOLID)
    while exp.More():
        solid = TopoDS.Solid_s(exp.Current())
        outer = BRepClass3d.OuterShell_s(solid)
        shells = []
        sexp = TopExp_Explorer(solid, TopAbs_SHELL)
        while sexp.More():
            sh = sexp.Current()
            fids = sorted({gid[face_index[Key(f)]] for f in _faces_of(sh)})
            shells.append({"outer": sh.IsSame(outer), "faces": fids})
            sexp.Next()
        bodies.append({"kind": "solid", "shells": shells})
        exp.Next()
    if not bodies:
        bodies.append({"kind": kind, "shells": [{"outer": True, "faces": list(range(len(faces)))}]})

    # S5: shared reference nodes
    dir_items = []                                       # (owner, direction)
    for k, f in enumerate(faces):
        if "normal" in f:
            dir_items.append((("f", k), canonical_sign(f["normal"])))
        if "axis_dir" in f:
            dir_items.append((("f", k), canonical_sign(f["axis_dir"])))
    for k, e in enumerate(edges):
        if e["curve"] == "circle":
            dir_items.append((("e", k), canonical_sign(e["direction"])))
    dir_items.sort(key=lambda it: tuple(round(x, 6) for x in it[1]))
    dcl, dreps = cluster([d for _, d in dir_items], lambda a, b: abs(dot(a, b)) > 1 - atol)
    dir_of = {}
    for (owner, d), c in zip(dir_items, dcl):
        dir_of.setdefault(owner, []).append(c)

    axis_items = []                                      # (owner, dir cluster, point)
    for k, f in enumerate(faces):
        if "axis_dir" in f:
            axis_items.append((("f", k), dir_of[("f", k)][-1], f["axis_point"]))
    for k, e in enumerate(edges):
        if e["curve"] == "circle":
            axis_items.append((("e", k), dir_of[("e", k)][-1], e["centre"]))
    axis_items.sort(key=lambda it: (it[1], tuple(round(x, 6) for x in it[2])))
    acl, areps = cluster([(d, p) for _, d, p in axis_items],
                         lambda a, b: a[0] == b[0] and line_distance(a[1], b[1], dreps[a[0]]) < EPS)

    plane_items = []                                     # (owner, dir cluster, signed offset)
    for k, f in enumerate(faces):
        if f["surface"] == "plane":
            dc = dir_of[("f", k)][0]
            off = f["offset"] * (1 if dot(f["normal"], dreps[dc]) > 0 else -1)
            plane_items.append((("f", k), dc, off))
    plane_items.sort(key=lambda it: (it[1], round(it[2], 6)))
    pcl, preps = cluster([(d, o) for _, d, o in plane_items],
                         lambda a, b: a[0] == b[0] and abs(a[1] - b[1]) < EPS)

    centre_items = []
    for k, f in enumerate(faces):
        if "centre" in f:
            centre_items.append((("f", k), f["centre"]))
    for k, e in enumerate(edges):
        if e["curve"] == "circle":
            centre_items.append((("e", k), e["centre"]))
    centre_items.sort(key=lambda it: tuple(round(x, 6) for x in it[1]))
    ccl, creps = cluster([p for _, p in centre_items], lambda a, b: norm(sub(a, b)) < EPS)

    # level-0 check (spec 4.2): defects per face and edge, kept as data
    analyzer = BRepCheck_Analyzer(shape)
    defects = []
    if not analyzer.IsValid():
        emap = indexed(shape, TopAbs_EDGE)
        for kind_name, mp in (("face", fmap), ("edge", emap)):
            for i in range(1, mp.Size() + 1):
                sh = mp.FindKey(i)
                if analyzer.IsValid(sh):
                    continue
                res = analyzer.Result(sh)
                st = [BRepCheck_Status(x).name.replace("BRepCheck_", "") for x in res.Status()] if res is not None else []
                d = {"shape": kind_name, "prov": [label(sh)] if label(sh) else [], "status": st}
                if kind_name == "face":
                    d["node"] = f"f{gid[i - 1] + 1}"
                    d["prov"] = list(recs[i - 1]["prov"])          # includes faces split by the reader
                defects.append(d)

    for sp in splits:                                   # canonical faces the pieces ended up in
        sp["nodes"] = sorted({f"f{gid[k] + 1}" for k in sp.pop("_recs")}, key=lambda x: int(x[1:]))
    pipeline = pipeline_log(path, parsed, how, analyzer.IsValid(), defects, splits, recs, erecs, faces, edges,
                            dropped, centre, L, kind, {"directions": len(dreps), "axes": len(areps),
                                                       "planes": len(preps), "centres": len(creps)},
                            len(vertices), len(bodies))
    if outside:                                         # reading: what was left out
        pipeline[1]["outside_solids"] = {**outside, "note": "faces and edges outside the solids (supplemental "
                                         "or construction geometry) are left out"}
    return {
        "meta": {"source": str(path), "scale_L": L, "epsilon_mm": EPS, "kind": kind, "reader": how,
                 "valid": analyzer.IsValid(),                       # healing level 0
                 "outside_solids": outside,
                 "volume": vp.Mass(), "faces_before_merge": len(recs), "edges_before_merge": len(erecs),
                 # canonical face of each face in OpenCascade's order (TopExp::MapShapes,
                 # as BRepNet / Fusion 360 Gallery .seg labels), to carry per-face labels over
                 "occ_faces": [f"f{gid[i] + 1}" if i in gid else None for i in range(len(recs))],
                 "pipeline": pipeline},
        "faces": faces, "edges": edges, "vertices": vertices, "bodies": bodies,
        "directions": dreps, "axes": [(d, p) for d, p in areps], "planes": preps, "centres": creps,
        "dir_links": [(o, c) for (o, _), c in zip(dir_items, dcl)],
        "axis_links": [(o, c) for (o, _, _), c in zip(axis_items, acl)],
        "plane_links": [(o, c) for (o, _, _), c in zip(plane_items, pcl)],
        "centre_links": [(o, c) for (o, _), c in zip(centre_items, ccl)],
        "mesh": tessellate(shape, fmap, gid, edges, L),
    }


def pipeline_log(path, parsed, how, valid, defects, splits, recs, erecs, faces, edges, dropped,
                 centre, L, kind, refs, n_vertices, n_bodies):
    """What each stage did, for inspection: one record per stage; changes name
    the canonical elements (f3, e12) and the STEP ids involved."""
    clean = lambda ids: [i for i in ids if i]
    summary = stepfile.summary(parsed)
    file_step = {"step": "file", "title": "STEP file as declared", **{k: summary[k] for k in (
        "schema", "description", "originating_system", "entities", "length_unit", "uncertainty",
        "products", "styled_items", "colours", "layers", "pmi")},
        "top_types": dict(list(summary["types"].items())[:12])}
    read = {"step": "read", "title": "Reading (OpenCascade)", "reader": how,
            "faces": len(recs), "edges": len(erecs) + sum(len(dropped[k]) for k in ("degenerated", "seam")),
            "step_faces": sum(1 for t in parsed["types"].values() if t == "ADVANCED_FACE"),
            "valid": valid, "defects": defects, "reader_splits": splits,
            "healing": "Level 0 only: defects are recorded, not repaired. OpenCascade's built-in reader "
                       "repair runs with its defaults; its effects are reconstructed where visible "
                       "(faces split from one STEP face) but not logged by the reader itself. Healing "
                       "levels 1-3 (spec 4.2) are not yet implemented."}
    units = {"step": "units", "title": "Units", "file_unit": summary["length_unit"], "to": "mm, radians",
             "note": "OpenCascade converts lengths to mm while reading"}
    rec_faces = [{"node": f"f{k + 1}", "from": recs[i]["_recognised_from"], "to": f["surface"],
                  "prov": recs[i]["prov"]}
                 for k, f in enumerate(faces) for i in f["_members"] if "_recognised_from" in recs[i]]
    rec_edges = [{"node": f"e{k + 1}", "from": e["_recognised_from"], "to": e["curve"], "prov": e["prov"]}
                 for k, e in enumerate(edges) if e.get("_recognised_from")]
    recognise = {"step": "recognise", "title": "Analytic recognition (S2.2)", "eps_mm": EPS,
                 "faces": rec_faces, "edges": rec_edges}
    merge = {"step": "merge", "title": "Merging and cleanup (S2.3)",
             "faces": [{"node": f"f{k + 1}", "from": f["prov"], "count": len(f["_members"]), "surface": f["surface"]}
                       for k, f in enumerate(faces) if len(f["_members"]) > 1],
             "edges": [{"node": f"e{k + 1}", "from": e["prov"], "count": e["_merged"], "curve": e["curve"]}
                       for k, e in enumerate(edges) if e["_merged"] > 1],
             "dropped": {k: clean(v) for k, v in dropped.items()},
             "dropped_counts": {k: len(v) for k, v in dropped.items()},
             "faces_before": len(recs), "faces_after": len(faces),
             "edges_before": len(erecs), "edges_after": len(edges)}
    normalise = {"step": "normalise", "title": "Pose and scale (S3)", "centroid_mm": list(centre),
                 "scale_L_mm": L, "kind": kind,
                 "note": "positions relative to the centroid; pattern sizes relative to L; "
                         "orientation not yet canonical"}
    reference = {"step": "reference", "title": "Canonical graph (S4, S5)", "bodies": n_bodies,
                 "faces": len(faces), "edges": len(edges), "vertices": n_vertices, **refs,
                 "note": "faces and edges (L1) share direction, axis, plane and centre nodes (L2) "
                         "within eps; ids follow a deterministic sort"}
    return [file_step, read, units, recognise, merge, normalise, reference]


# --------------------------------------------------------------------------
#   Triangulation for inspection (viewer); not used for similarity
# --------------------------------------------------------------------------

def tessellate(shape, fmap, gid, edges, L):
    """Triangles labelled with canonical face indices; polylines per canonical edge."""
    lin, ang = 2e-3 * L, 0.2
    BRepMesh_IncrementalMesh(shape, lin, False, ang, True)
    verts, tris, fids = [], [], []
    for i in range(1, fmap.Size() + 1):
        face = TopoDS.Face_s(fmap.FindKey(i))
        loc = TopLoc_Location()
        t = BRep_Tool.Triangulation_s(face, loc)
        if t is None:
            continue
        tr = loc.Transformation()
        base = len(verts)
        for j in range(1, t.NbNodes() + 1):
            verts.append(vec(t.Node(j).Transformed(tr)))
        rev = face.Orientation() == TopAbs_REVERSED
        for j in range(1, t.NbTriangles() + 1):
            a, b, c = t.Triangle(j).Get()
            tris.append((base + a - 1, base + c - 1, base + b - 1) if rev
                        else (base + a - 1, base + b - 1, base + c - 1))
            fids.append(gid[i - 1])
    pts, offsets = [], [0]
    for e in edges:
        for ed in e["_edges"]:
            c = BRepAdaptor_Curve(ed)
            d = GCPnts_TangentialDeflection(c, ang, lin)
            line = [vec(d.Value(j)) for j in range(1, d.NbPoints() + 1)]
            pts += [p for a, b in zip(line, line[1:]) for p in (a, b)]   # segments
        offsets.append(len(pts))
    return {"vertices": np.array(verts, np.float32).reshape(-1, 3),
            "faces": np.array(tris, np.uint32).reshape(-1, 3),
            "face_ids": np.array(fids, np.uint32),
            "edge_points": np.array(pts, np.float32).reshape(-1, 3),
            "edge_offsets": np.array(offsets, np.uint32)}


def _faces_of(shape):
    exp = TopExp_Explorer(shape, TopAbs_FACE)
    while exp.More():
        yield exp.Current()
        exp.Next()


# --------------------------------------------------------------------------
#   Output: Prolog facts and JSON graph
# --------------------------------------------------------------------------

def num(x):
    if not math.isfinite(x) or abs(x) < 1e-9:           # float noise (and -0) -> 0
        return "0"
    return f"{x:.9g}"


def term(v):
    if isinstance(v, (tuple, list)) and len(v) == 3 and all(isinstance(x, float) for x in v):
        return "v(" + ",".join(num(x) for x in v) + ")"
    if isinstance(v, float):
        return num(v)
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, int):
        return str(v)
    return str(v)


def write_outputs(rep, stem):
    lines, nodes, links = [], [], []
    ids = {}

    def node(nid, ntype, label):
        ids[nid] = len(nodes)
        nodes.append({"id": nid, "type": ntype, "label": label, "attrs": {}})
        lines.append(f"node({nid}, {ntype}).")

    def attr(nid, k, v):
        lines.append(f"attr({nid}, {k}, {term(v)}).")
        nodes[ids[nid]]["attrs"][k] = (list(v) if isinstance(v, tuple) else v)

    def link(kind, a, b):
        lines.append(f"edge({kind}, {a}, {b}).")
        links.append([a, b, kind])

    m = rep["meta"]
    lines.append(f"meta(scale_L, {num(m['scale_L'])}).")
    lines.append(f"meta(epsilon_mm, {num(m['epsilon_mm'])}).")
    lines.append(f"meta(kind, {m['kind']}).")
    lines.append(f"meta(valid, {'true' if m['valid'] else 'false'}).")
    lines.append(f"meta(reader, {m.get('reader', 'roots')}).")
    lines.append(f"meta(faces_before_merge, {m['faces_before_merge']}).")
    lines.append(f"meta(edges_before_merge, {m['edges_before_merge']}).")
    for b, body in enumerate(rep["bodies"], 1):
        node(f"b{b}", "body", f"body:{body['kind']}")
        attr(f"b{b}", "kind", body["kind"])
        for s, sh in enumerate(body["shells"], 1):
            sid = f"s{b}_{s}"
            node(sid, "shell", "shell:" + ("outer" if sh["outer"] else "inner"))
            attr(sid, "outer", sh["outer"])
            link("contains", f"b{b}", sid)
            for f in sh["faces"]:
                link("contains", sid, f"f{f + 1}")
    for k, f in enumerate(rep["faces"], 1):
        fid = f"f{k}"
        node(fid, "face", f"face:{f['surface']}:{f.get('side', '-')}")
        for key in ("surface", "side", "area", "centroid", "radius", "semi_angle",
                    "major_radius", "minor_radius", "normal", "offset"):
            if key in f:
                attr(fid, key, f[key])
        lines.append(f"prov({fid}, {list(f['prov'])}).")        # STEP entity ids
        nodes[ids[fid]]["attrs"]["prov"] = list(f["prov"])
    for k, e in enumerate(rep["edges"], 1):
        eid = f"e{k}"
        node(eid, "edge", f"edge:{e['curve']}:{e['convexity']}")
        for key in ("curve", "length", "convexity", "dihedral", "radius"):
            if key in e:
                attr(eid, key, e[key])
        if e.get("prov"):
            lines.append(f"prov({eid}, {list(e['prov'])}).")
            nodes[ids[eid]]["attrs"]["prov"] = list(e["prov"])
        for f in e["faces"]:
            link("bounds", eid, f"f{f + 1}")
        for v in e["vertices"]:
            link("uses", eid, f"v{v + 1}")
    for k, v in enumerate(rep["vertices"], 1):
        node(f"v{k}", "vertex", "vertex")
        attr(f"v{k}", "point", tuple(float(x) for x in v["point"]))
    for k, d in enumerate(rep["directions"], 1):
        node(f"d{k}", "direction", "direction")
        attr(f"d{k}", "vector", d)
    for k, (dc, p) in enumerate(rep["axes"], 1):
        node(f"a{k}", "axis", "axis")
        attr(f"a{k}", "point", p)
        link("on", f"a{k}", f"d{dc + 1}")
    for k, (dc, off) in enumerate(rep["planes"], 1):
        node(f"p{k}", "plane", "plane")
        attr(f"p{k}", "offset", off)
        link("on", f"p{k}", f"d{dc + 1}")
    for k, p in enumerate(rep["centres"], 1):
        node(f"c{k}", "centre", "centre")
        attr(f"c{k}", "point", p)

    def owner(o):
        return f"{'f' if o[0] == 'f' else 'e'}{o[1] + 1}"

    for links_key, prefix in (("axis_links", "a"), ("plane_links", "p"), ("centre_links", "c")):
        for o, c in rep[links_key]:
            link("on", owner(o), f"{prefix}{c + 1}")
    # faces link to their plane or axis, not to the direction directly; edges
    # (circles) link to their axis and centre
    Path(stem).parent.mkdir(parents=True, exist_ok=True)
    Path(f"{stem}.pl").write_text("\n".join(lines) + "\n")
    Path(f"{stem}.json").write_text(json.dumps({
        "meta": m, "nodes": nodes,
        "edges": [[ids[a], ids[b], kind] for a, b, kind in links]}))
    if "mesh" in rep:
        np.savez_compressed(f"{stem}.mesh.npz", **rep["mesh"])


def _extract_one(job):
    """Worker: extract one file; (path, error or None, seconds)."""
    import time
    p, stem = job
    t0 = time.time()
    try:
        write_outputs(extract(p), stem)
        return p, None, time.time() - t0
    except Exception as e:                             # report and continue
        return p, f"{type(e).__name__}: {e}", time.time() - t0


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("file", nargs="?")
    ap.add_argument("-o", "--out-stem")
    ap.add_argument("--tree")
    ap.add_argument("--out")
    ap.add_argument("--jobs", type=int, default=None, help="worker processes (default: all cores)")
    ap.add_argument("--skip-existing", action="store_true")
    args = ap.parse_args()
    if args.tree:
        root, out = Path(args.tree), Path(args.out)
        files = sorted(p for p in root.rglob("*") if p.suffix.lower() in (".step", ".stp"))
        jobs = [(p, out / p.relative_to(root).with_suffix("")) for p in files]
        if args.skip_existing:
            jobs = [(p, s) for p, s in jobs if not Path(f"{s}.json").exists()]
        fails = 0
        with ProcessPoolExecutor(args.jobs) as pool:
            for k, (p, err, secs) in enumerate(pool.map(_extract_one, jobs), 1):
                if err:
                    fails += 1
                    print(f"FAILED {p}: {err}", file=sys.stderr, flush=True)
                elif secs > 30:
                    print(f"slow: {p} {secs:.0f} s", flush=True)
                if k % 50 == 0:
                    print(f"{k}/{len(jobs)} files, {fails} failures", flush=True)
        print(f"done, {len(jobs)} files, {fails} failures")
    else:
        rep = extract(args.file)
        write_outputs(rep, args.out_stem or Path(args.file).with_suffix(""))
        m = rep["meta"]
        print(f"{len(rep['faces'])} faces ({m['faces_before_merge']} before merging), "
              f"{len(rep['edges'])} edges, L = {m['scale_L']:.3f}")


if __name__ == "__main__":
    main()
