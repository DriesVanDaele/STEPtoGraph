"""Stage 1 of the canonical representation: read and measure (cadquery env).

    python -m canon.read FILE.step -o OUT.json        writes OUT.json and OUT.mesh.npz

The only stage that needs a CAD kernel (OpenCascade). It reads the STEP file
and measures everything the later stages need, so that no kernel object
leaves it: the later stages (canon.normalise, canon.merge, canon.reference,
canon.write) work on the plain document this stage writes.

  - reading (S1): OpenCascade's STEP reader, lengths in mm; when the shape has
    solids, only the solids (what lies outside them is recorded)
  - provenance: every face and edge records the STEP entity it came from (prov,
    through the reader's transfer map); faces that the reader split from one
    STEP face are traced back where unambiguous (reader_splits)
  - analytic recognition (S2.2): B-spline faces and edges that equal a plane,
    cylinder, line, circle ... within EPS are measured as that type
    (recognised_from records the type in the file)
  - measurement (S4, L1): per face its surface type and parameters, area,
    centroid, side; per edge its curve type and parameters, length,
    convexity, dihedral angle, the faces it bounds and its end points; per
    solid its shells and their faces
  - mass properties (S3): volume, centre of mass, scale L (radius of gyration);
    canon.normalise applies them
  - level-0 check: defects per face and edge, recorded, not repaired
  - a triangulation for viewers (OUT.mesh.npz), labelled with the raw face
    of each triangle, and a polyline per raw edge

Positions are in the file's frame (mm). Faces and edges are numbered in
OpenCascade's order (raw faces and edges); canon.merge maps them to canonical
ones.

The document: {"stages": ["read"], "read": {what was read and checked},
"raw": {"faces", "edges", "bodies"}}, and in memory "raw_mesh" (arrays,
saved next to the document by canon.stage.save).
"""

import math
import sys

import numpy as np

from canon import stepfile
from canon.geom import EPS, add, cross, dot, mul, norm, sub, unit

from OCP.BRep import BRep_Builder, BRep_Tool
from OCP.BRepAdaptor import BRepAdaptor_Curve, BRepAdaptor_Surface
from OCP.BRepCheck import BRepCheck_Analyzer, BRepCheck_Status
from OCP.BRepClass3d import BRepClass3d
from OCP.BRepGProp import BRepGProp
from OCP.BRepLProp import BRepLProp_SLProps
from OCP.BRepMesh import BRepMesh_IncrementalMesh
from OCP.BRepTools import BRepTools
from OCP.BRepTopAdaptor import BRepTopAdaptor_FClass2d
from OCP.GCPnts import GCPnts_TangentialDeflection
from OCP.GProp import GProp_GProps
from OCP.GeomAbs import (GeomAbs_BezierCurve, GeomAbs_BSplineCurve,
                         GeomAbs_BezierSurface, GeomAbs_BSplineSurface, GeomAbs_Circle,
                         GeomAbs_Cone, GeomAbs_Cylinder, GeomAbs_Ellipse, GeomAbs_Line,
                         GeomAbs_Plane, GeomAbs_Sphere, GeomAbs_Torus)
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
from OCP.TopoDS import TopoDS, TopoDS_Compound
from OCP.TopTools import TopTools_IndexedDataMapOfShapeListOfShape, TopTools_IndexedMapOfShape
from OCP.gp import gp_Pnt, gp_Pnt2d, gp_Vec

SURF_NAMES = {GeomAbs_Plane: "plane", GeomAbs_Cylinder: "cylinder", GeomAbs_Cone: "cone",
              GeomAbs_Sphere: "sphere", GeomAbs_Torus: "torus",
              GeomAbs_BSplineSurface: "bspline", GeomAbs_BezierSurface: "bspline"}
CURVE_NAMES = {GeomAbs_Line: "line", GeomAbs_Circle: "circle", GeomAbs_Ellipse: "ellipse"}


def vec(p):
    return (p.X(), p.Y(), p.Z())


# --------------------------------------------------------------------------
#   Reading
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


def _explore(shape, kind):
    exp, seen = TopExp_Explorer(shape, kind), TopTools_IndexedMapOfShape()
    while exp.More():
        if not seen.Contains(exp.Current()):
            seen.Add(exp.Current())
            yield exp.Current()
        exp.Next()


def _faces_of(shape):
    exp = TopExp_Explorer(shape, TopAbs_FACE)
    while exp.More():
        yield exp.Current()
        exp.Next()


def indexed(shape, kind):
    m = TopTools_IndexedMapOfShape()
    TopExp.MapShapes_s(shape, kind, m)
    return m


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
    returns the log entries (raw_faces: the pieces)."""
    used = {i for r in recs for i in r["prov"]}
    unused = [i for i, t in parsed["types"].items() if t == "ADVANCED_FACE" and i not in used]
    groups = {}
    for k, r in enumerate(recs):
        if not r["prov"]:
            groups.setdefault(id(r["_surf"]), []).append(k)
    out = []
    for ks in groups.values():
        stype = recs[ks[0]].get("recognised_from") or recs[ks[0]]["surface"]
        cands = [i for i in unused if step_surface_type(parsed, i) == stype]
        entry = {"pieces": len(ks), "surface": stype, "raw_faces": ks}
        if len(cands) == 1:
            entry["prov"] = [cands[0]]
            unused.remove(cands[0])
            for k in ks:
                recs[k]["prov"] = [cands[0]]
                recs[k]["split"] = True
        else:
            entry["prov"] = []
            entry["candidates"] = len(cands)
        out.append(entry)
    return out


# --------------------------------------------------------------------------
#   Measuring faces and edges
# --------------------------------------------------------------------------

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


def face_record(face, centre, label=None):
    """A face's measurements, positions in the file's frame. The side test uses
    positions relative to `centre` (the centre of mass), as the result does not
    depend on the frame but its rounding should not either. Kernel objects in
    keys starting with "_" (dropped before the record leaves this stage)."""
    stype, ad, surf, recognised_from = surface_of(face)
    gp = GProp_GProps()
    BRepGProp.SurfaceProperties_s(face, gp)
    sid = label(face) if label else None
    rec = {"prov": [sid] if sid else [], "surface": stype, "area": gp.Mass(),
           "centroid": vec(gp.CentreOfMass()), "_face": face, "_surf": surf}
    if recognised_from:
        rec["recognised_from"] = recognised_from
    q, n = face_sample(face)
    if q is not None:
        q = sub(q, centre)
    if stype == "plane":
        pl = ad.Plane()
        d = vec(pl.Axis().Direction())
        if n is not None and dot(d, n) < 0:
            d = mul(d, -1)
        rec["normal"] = d                                    # outward
        rec["plane_point"] = vec(pl.Location())              # canon.normalise: offset along the normal
    elif stype in ("cylinder", "cone", "torus", "sphere"):
        g = {"cylinder": ad.Cylinder, "cone": ad.Cone, "torus": ad.Torus,
             "sphere": ad.Sphere}[stype]()
        loc_abs = vec(g.Location())
        loc = sub(loc_abs, centre)
        if stype == "sphere":
            rec["centre"] = loc_abs
            rec["radius"] = g.Radius()
            radial = sub(q, loc) if q else (0, 0, 0)
        else:
            d = vec(g.Axis().Direction())
            rec["axis_dir"] = d
            rec["axis_point"] = loc_abs
            if stype == "cylinder":
                rec["radius"] = g.Radius()
            elif stype == "cone":
                rec["radius"] = g.RefRadius()
                rec["semi_angle"] = abs(g.SemiAngle())
                rec["apex"] = vec(g.Apex())
            else:
                rec["major_radius"], rec["minor_radius"] = g.MajorRadius(), g.MinorRadius()
                rec["centre"] = loc_abs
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


def edge_record(edge, fids, recs, delta):
    """Curve type, length, convexity and dihedral angle of an edge, positions in
    the file's frame; fids are the indices (into recs) of the faces it bounds;
    delta the step for the inside test (1e-3 L)."""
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
        rec["centre"] = vec(ci.Location())
        rec["radius"] = ci.Radius()
    else:                                                # B-spline stand-ins
        r = recognise_curve(c, t0, t1)
        if r:
            rec["recognised_from"] = "bspline" if c.GetType() in (GeomAbs_BSplineCurve, GeomAbs_BezierCurve) else "other"
            rec["curve"], rec["direction"] = r[0], r[1]
            if r[0] == "circle":
                rec["centre"], rec["radius"] = r[2], r[3]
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
#   The stage
# --------------------------------------------------------------------------

def read(path):
    """The document of stage 1 for one STEP file (see the module docstring)."""
    shape, how, reader = read_step(path)
    parsed = stepfile.parse(path)
    label = step_labeller(reader, list(parsed["entities"]))
    shape, outside = solids_only(shape, label)

    # mass properties: volume, centre of mass, radius of gyration L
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

    # faces
    fmap = indexed(shape, TopAbs_FACE)
    recs = [face_record(TopoDS.Face_s(fmap.FindKey(i)), centre, label) for i in range(1, fmap.Size() + 1)]
    splits = reader_splits(recs, parsed)

    # edges: the faces each bounds; degenerated edges and seams are dropped here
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
    erecs, occ_edges, dropped = [], [], {"degenerated": [], "seam": []}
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
        er = edge_record(edge, [face_index[k] for k in fs], recs, delta)
        sid = label(edge)
        er["prov"] = [sid] if sid else []
        er["faces"] = [face_index[k] for k in fs]
        points, exp = [], TopExp_Explorer(edge, TopAbs_VERTEX)
        while exp.More():                               # end points (canon.merge makes vertices)
            points.append(vec(BRep_Tool.Pnt_s(TopoDS.Vertex_s(exp.Current()))))
            exp.Next()
        er["vertex_points"] = points
        erecs.append(er)
        occ_edges.append(edge)

    # solids and their shells, as raw faces
    bodies = []
    exp = TopExp_Explorer(shape, TopAbs_SOLID)
    while exp.More():
        solid = TopoDS.Solid_s(exp.Current())
        outer = BRepClass3d.OuterShell_s(solid)
        shells = []
        sexp = TopExp_Explorer(solid, TopAbs_SHELL)
        while sexp.More():
            sh = sexp.Current()
            shells.append({"outer": sh.IsSame(outer), "raw_faces": [face_index[Key(f)] for f in _faces_of(sh)]})
            sexp.Next()
        bodies.append({"kind": "solid", "shells": shells})
        exp.Next()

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
                    d["raw_face"] = i - 1
                    d["prov"] = list(recs[i - 1]["prov"])          # includes faces split by the reader
                defects.append(d)

    mesh = tessellate(shape, fmap, occ_edges, L)                    # last: meshing adds to the shape

    summary = stepfile.summary(parsed)
    declared = {k: summary[k] for k in ("schema", "description", "originating_system", "entities",
                                        "length_unit", "uncertainty", "products", "styled_items",
                                        "colours", "layers", "pmi")}
    declared["top_types"] = dict(list(summary["types"].items())[:12])
    return {
        "stages": ["read"],
        "read": {"source": str(path), "reader": how, "declared": declared,
                 "step_faces": sum(1 for t in parsed["types"].values() if t == "ADVANCED_FACE"),
                 "outside_solids": outside,
                 "mass": {"kind": kind, "volume": vp.Mass(), "centre": centre, "scale_L": L},
                 "valid": analyzer.IsValid(), "defects": defects, "reader_splits": splits,
                 "dropped": dropped},
        "raw": {"faces": [{k: v for k, v in r.items() if not k.startswith("_")} for r in recs],
                "edges": erecs, "bodies": bodies},
        "raw_mesh": mesh,
    }


def tessellate(shape, fmap, occ_edges, L):
    """Triangles labelled with their raw face; a polyline (as segments) per raw edge."""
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
            fids.append(i - 1)
    pts, offsets = [], [0]
    for ed in occ_edges:
        c = BRepAdaptor_Curve(ed)
        d = GCPnts_TangentialDeflection(c, ang, lin)
        line = [vec(d.Value(j)) for j in range(1, d.NbPoints() + 1)]
        pts += [p for a, b in zip(line, line[1:]) for p in (a, b)]   # segments
        offsets.append(len(pts))
    return {"vertices": np.array(verts, np.float32).reshape(-1, 3),
            "faces": np.array(tris, np.uint32).reshape(-1, 3),
            "raw_face_ids": np.array(fids, np.uint32),
            "edge_points": np.array(pts, np.float32).reshape(-1, 3),
            "raw_edge_offsets": np.array(offsets, np.uint32)}


if __name__ == "__main__":
    from canon.stage import cli
    cli(read, sys.argv[1:], reads_step=True)
