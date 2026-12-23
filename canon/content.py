"""What a STEP file says beyond its B-rep, tied to the canonical faces (cadquery env).

    python -m canon.content FILE.step --canon STEM [-o OUT.content.json]
    python -m canon.content --tree STEP_ROOT --canon-tree CANON_ROOT [--jobs 2] [--force]

For showing, not (yet) for similarity: every item is kept as the file states it,
with the canonical faces and edges it refers to, so the viewer can highlight them.
Reads the file twice: as plain text (canon/stepfile.py) for the header and an
entity census, and with OpenCascade's XDE reader (STEPCAFControl, colour, layer,
name, property, GD&T and view modes) for the items that need interpretation.
Shapes map to canonical faces and edges through STEP entity ids: XDE's shape ->
its STEP entity (the reader's transfer map) -> the canonical element whose
provenance (attrs.prov in STEM.json) lists that id.

Output (JSON):
  header      FILE_NAME / FILE_DESCRIPTION / FILE_SCHEMA fields
  census      per entity class (entity_classes.csv: product, presentation, pmi,
              views, properties, units, assembly, admin, ...) the number of
              entities and the types present; "unclassified" for unknown types
  products    PRODUCT entities (id, name, description) and the XDE shape tree
              (names, assembly / part / component)
  units       length unit and modelling uncertainty as declared
  validation  validation properties the file states: volumes and areas read
              from the text with each measure's own unit, in mm3 / mm2 (with the
              value and unit as written), next to the volume of the canonical
              representation (computed); centroids as XDE gives them
              (validation_centroids; XDE converts units inconsistently, so they
              are shown, not compared)
  colours     per colour: rgb, how many faces (count) and bodies carry it, and
              which canonical faces (faces); faces_mapped is false when the
              canonical representation predates provenance (no faces tied)
  layers      per layer: name and its member faces (plus other members)
  pmi         dimensions, geometric tolerances and datums (semantic PMI: type,
              values, tolerances, modifiers, datum references, the faces and
              edges they apply to) with their presentation (polylines in model
              coordinates, text position) when the file has one; plus graphical
              PMI that has no semantic counterpart (polyline annotation curves)
  views       saved views: name, projection, camera, which PMI they show
  notes       user notes
  errors      what could not be read
"""

import argparse
import csv
import json
import re
from collections import Counter, defaultdict
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

try:                                    # the overview (any env) needs no CAD kernel
    from OCP.BRepAdaptor import BRepAdaptor_Curve
    from OCP.GCPnts import GCPnts_TangentialDeflection
    from OCP.IFSelect import IFSelect_RetDone
    from OCP.Quantity import Quantity_Color
    from OCP.STEPCAFControl import STEPCAFControl_Reader
    from OCP.TCollection import TCollection_ExtendedString
    from OCP.TDF import TDF_AttributeIterator, TDF_LabelSequence
    from OCP.TDocStd import TDocStd_Document
    from OCP.TopAbs import TopAbs_EDGE, TopAbs_FACE, TopAbs_SOLID
    from OCP.TopExp import TopExp_Explorer
    from OCP.XCAFDoc import (XCAFDoc_ColorGen, XCAFDoc_ColorSurf, XCAFDoc_DimTolTool, XCAFDoc_DocumentTool,
                             XCAFDoc_LayerTool)
except ImportError:
    pass

from canon import stepfile

REPO = Path(__file__).resolve().parent.parent
MM_PER = {"millimetre": 1.0, "centimetre": 10.0, "metre": 1000.0, "micrometre": 1e-3, "inch": 25.4, "foot": 304.8}
CLASSES = REPO / "entity_classes.csv"


# --------------------------------------------------------------------------
#   Plain text: header and census
# --------------------------------------------------------------------------

def entity_classes():
    out = {}
    with open(CLASSES) as fh:
        for r in csv.DictReader(fh):
            out[r["entity"]] = [c for c in r["classes"].split("|") if c] or ["unclassified"]
    return out


def census(parsed):
    cls = entity_classes()
    by = defaultdict(Counter)
    for t in parsed["types"].values():
        parts = t.split("+")
        known = next((p for p in parts if p in cls), None)
        for c in (cls[known] if known else ["unclassified"]):
            by[c][t] += 1
    return {c: {"entities": sum(n.values()), "types": dict(n.most_common())} for c, n in sorted(by.items())}


def header(parsed):
    h = parsed["header"]
    fn = h.get("FILE_NAME", [])
    names = ["name", "time_stamp", "author", "organization", "preprocessor_version", "originating_system",
             "authorization"]
    # author and organization are lists in Part 21; stepfile flattens strings in order
    out = {"description": h.get("FILE_DESCRIPTION", []), "schema": h.get("FILE_SCHEMA", [])}
    if fn:
        out["file_name"] = {"name": fn[0], "time_stamp": fn[1] if len(fn) > 1 else None,
                            "preprocessor_version": fn[-3] if len(fn) >= 5 else None,
                            "originating_system": fn[-2] if len(fn) >= 4 else None,
                            "authorization": fn[-1] if len(fn) >= 3 else None,
                            "author_and_organization": fn[2:-3] if len(fn) > 5 else []}
    out["fields"] = names
    return out


def products(parsed):
    out = []
    for i, t in parsed["types"].items():
        if t == "PRODUCT":
            s = [x[1:-1].replace("''", "'") for x in stepfile.STRING.findall(parsed["entities"][i])]
            out.append({"entity": i, "id": s[0] if s else None, "name": s[1] if len(s) > 1 else None,
                        "description": s[2] if len(s) > 2 else None})
    return out


MEASURE = re.compile(r"(?:LENGTH|PLANE_ANGLE|POSITIVE_LENGTH|POSITIVE_PLANE_ANGLE|RATIO)_MEASURE\s*\(\s*([-+0-9.Ee]+)")


def strings(text):
    return [x[1:-1].replace("''", "'") for x in stepfile.STRING.findall(text)]


def annotation_graphics(parsed):
    """{occurrence name: [polyline, ...]} of the annotation occurrences, as written:
    POLYLINEs (through curve sets and styled items) and TESSELLATED_CURVE_SETs
    (index lists into a COORDINATES_LIST), in model coordinates: a
    REPOSITIONED_TESSELLATED_ITEM's AXIS2_PLACEMENT_3D is applied, other
    placements are not. Several occurrences with one name are concatenated."""
    ents, types = parsed["entities"], parsed["types"]

    def point(i):
        m = re.search(r"\(\s*([-+0-9.Ee]+)\s*,\s*([-+0-9.Ee]+)\s*(?:,\s*([-+0-9.Ee]+))?\s*\)\s*\)\s*$", ents[i])
        return [float(m.group(1)), float(m.group(2)), float(m.group(3) or 0)] if m else None

    def coords(i):
        body = ents[i].split(",", 2)[2] if ents[i].count(",") >= 2 else ""
        return [[float(v) for v in t.split(",")] + [0.0] * (3 - len(t.split(",")))
                for t in re.findall(r"\(\s*([-+0-9.Ee]+\s*,\s*[-+0-9.Ee]+(?:\s*,\s*[-+0-9.Ee]+)?)\s*\)", body)]

    def direction(i):
        m = re.search(r"\(\s*([-+0-9.Ee]+)\s*,\s*([-+0-9.Ee]+)\s*,\s*([-+0-9.Ee]+)\s*\)", ents.get(i, ""))
        return [float(m.group(k)) for k in (1, 2, 3)] if m else None

    def placement(i):
        """Function local point -> model point of an AXIS2_PLACEMENT_3D."""
        rs = stepfile.refs(ents.get(i, ""))
        o = point(rs[0]) if rs else None
        z = direction(rs[1]) if len(rs) > 1 else None
        x = direction(rs[2]) if len(rs) > 2 else None
        if o is None:
            return None
        z = z or [0.0, 0.0, 1.0]
        x = x or ([1.0, 0.0, 0.0] if abs(z[0]) < 0.9 else [0.0, 1.0, 0.0])
        nz = sum(v * v for v in z) ** 0.5
        z = [v / nz for v in z]
        d = sum(a * b for a, b in zip(x, z))
        x = [a - d * b for a, b in zip(x, z)]
        nx = sum(v * v for v in x) ** 0.5
        x = [v / nx for v in x]
        y = [z[1] * x[2] - z[2] * x[1], z[2] * x[0] - z[0] * x[2], z[0] * x[1] - z[1] * x[0]]
        return lambda p: [o[k] + p[0] * x[k] + p[1] * y[k] + p[2] * z[k] for k in range(3)]

    def lines(i, depth=0):
        t = types.get(i, "")
        if "REPOSITIONED_TESSELLATED_ITEM" in t:
            m = re.search(r"REPOSITIONED_TESSELLATED_ITEM\s*\(\s*#(\d+)", ents[i])
            f = placement(int(m.group(1))) if m else None
            inner = [ln for j in stepfile.refs(ents[i]) if not (m and j == int(m.group(1)))
                     for ln in lines(j, depth + 1)]
            return [[f(p) for p in ln] for ln in inner] if f else inner
        if t == "POLYLINE":
            pts = [point(j) for j in stepfile.refs(ents[i]) if types.get(j) == "CARTESIAN_POINT"]
            return [[p for p in pts if p]]
        if t == "TESSELLATED_CURVE_SET":
            rs = stepfile.refs(ents[i])
            pts = coords(rs[0]) if rs and types.get(rs[0]) == "COORDINATES_LIST" else []
            idx = re.findall(r"\(([\d,\s]+)\)", ents[i].split(",", 2)[2] if ents[i].count(",") >= 2 else "")
            return [[pts[int(k) - 1] for k in grp.split(",") if k.strip() and 0 < int(k) <= len(pts)] for grp in idx]
        if depth > 4:
            return []
        if any(k in t for k in ("GEOMETRIC_CURVE_SET", "GEOMETRIC_SET", "OCCURRENCE", "STYLED_ITEM")):
            return [ln for j in stepfile.refs(ents[i]) for ln in lines(j, depth + 1)]
        return []

    out = defaultdict(list)
    for i, t in types.items():
        if "ANNOTATION" in t and "OCCURRENCE" in t:
            nm = (strings(ents[i]) or [""])[0]
            ls = [[[round(v, 4) for v in p] for p in ln] for j in stepfile.refs(ents[i]) for ln in lines(j) if len(ln) > 1]
            if ls:
                out[nm] += ls
    return dict(out)


def stated_measures(parsed, file_unit):
    """Volume and area measures the file states (validation properties), each
    converted to mm through its own unit: DERIVED_UNIT((DERIVED_UNIT_ELEMENT(length
    unit, 3.))) for a volume (or VOLUME_UNIT, AREA_UNIT). Distinct nonzero values."""
    ents, types = parsed["entities"], parsed["types"]
    out, seen = [], set()
    for i, txt in ents.items():
        m = re.search(r"MEASURE_REPRESENTATION_ITEM\s*\(\s*'((?:[^']|'')*)'\s*,\s*(VOLUME|AREA)_MEASURE\s*\(\s*"
                      r"([-+0-9.Ee]+)\s*\)\s*,\s*#(\d+)", txt)
        if not m:
            continue
        kind, val, unit = m.group(2).lower(), float(m.group(3)), None
        if val == 0:                                 # placeholders, not properties
            continue
        power = 3 if kind == "volume" else 2
        u = int(m.group(4))
        elements = [el for el in stepfile.refs(ents.get(u, "")) if types.get(el) == "DERIVED_UNIT_ELEMENT"]
        if elements:                                 # DERIVED_UNIT, VOLUME_UNIT, AREA_UNIT
            for el in elements:
                rs = stepfile.refs(ents.get(el, ""))
                e = re.search(r",\s*([-+0-9.Ee]+)\s*\)\s*$", ents.get(el, ""))
                if rs and e and abs(float(e.group(1)) - power) < 1e-9:
                    unit = stepfile.unit_name(ents.get(rs[0], ""))
        else:                                        # an SI volume / area unit
            name = stepfile.unit_name(ents.get(u, "")) or ""
            unit = {"cubic_metre": "metre", "square_metre": "metre"}.get(name.replace("milli", ""), None)
            if unit and name.startswith("milli"):
                unit = "millimetre"
        unit = unit or file_unit or "millimetre"
        f = MM_PER.get(unit)
        key = (kind, round(val, 9), unit)
        if key in seen:
            continue
        seen.add(key)
        out.append({"kind": kind, "name": m.group(1), "value": val * f ** power if f else None,
                    "as_written": val, "unit": unit})
    return out


def stated_values(parsed):
    """Values as the text states them: {tolerance name: magnitude} and, per dimension
    entity in file order, (name, {measure name: value})."""
    ents, types = parsed["entities"], parsed["types"]
    tol = {}
    for i, t in types.items():
        if "GEOMETRIC_TOLERANCE" in t:
            m = re.search(r"GEOMETRIC_TOLERANCE\s*\(\s*'((?:[^']|'')*)'\s*,\s*(?:'(?:[^']|'')*'|\$)\s*,\s*#(\d+)", ents[i])
            if m:
                v = MEASURE.search(ents.get(int(m.group(2)), ""))
                if v:
                    tol[m.group(1).replace("''", "'")] = float(v.group(1))
    reps = {}
    for i, t in types.items():
        if t == "DIMENSIONAL_CHARACTERISTIC_REPRESENTATION":
            rs = stepfile.refs(ents[i])
            if len(rs) == 2:
                reps[rs[0]] = rs[1]
    dims = []
    for i, t in types.items():
        if t.split("+")[0] in ("DIMENSIONAL_SIZE", "DIMENSIONAL_LOCATION", "ANGULAR_SIZE", "ANGULAR_LOCATION",
                               "DIRECTED_DIMENSIONAL_LOCATION", "DIMENSIONAL_SIZE_WITH_PATH",
                               "DIMENSIONAL_LOCATION_WITH_PATH"):
            vals = {}
            if i in reps:
                for j in stepfile.refs(ents.get(reps[i], "")):
                    v = MEASURE.search(ents.get(j, ""))
                    if v:
                        nm = re.search(r"REPRESENTATION_ITEM\s*\(\s*'((?:[^']|'')*)'", ents[j])
                        vals[nm.group(1) if nm else f"#{j}"] = float(v.group(1))
            dims.append(((strings(ents[i]) or [""])[0], vals))
    return tol, dims


# --------------------------------------------------------------------------
#   XDE
# --------------------------------------------------------------------------

def seq(fn, *args):
    s = TDF_LabelSequence()
    fn(*args, s)
    return [s.Value(i) for i in range(1, s.Length() + 1)]


def attribute(label, type_name):
    it = TDF_AttributeIterator(label)
    while it.More():
        a = it.Value()
        if a.DynamicType().Name() == type_name:
            return a
        it.Next()
    return None


def name_of(label):
    n = attribute(label, "TDataStd_Name")
    return n.Get().ToExtString() if n is not None else None


def enum(x):
    s = str(x)
    return s.split(".")[-1].split("_", 1)[-1] if "." in s else s


def hstr(h):
    try:
        return None if h is None else h.ToCString()
    except Exception:                                  # null handle
        return None


def explode(shape, kind):
    exp = TopExp_Explorer(shape, kind)
    while exp.More():
        yield exp.Current()
        exp.Next()


def sample_edges(shape, defl):
    out = []
    for ed in explode(shape, TopAbs_EDGE):
        try:
            c = BRepAdaptor_Curve(ed)
            d = GCPnts_TangentialDeflection(c, 0.2, defl)
            out.append([[round(v, 4) for v in (d.Value(j).X(), d.Value(j).Y(), d.Value(j).Z())]
                        for j in range(1, d.NbPoints() + 1)])
        except Exception:
            continue
    return out


def pnt(p):
    return [round(p.X(), 4), round(p.Y(), 4), round(p.Z(), 4)]


def content(step_path, canon_stem):
    parsed = stepfile.parse(step_path)
    cj = json.loads(Path(f"{canon_stem}.json").read_text())
    face_of, edge_of = {}, {}
    # canonical files from before provenance tracking (no pipeline log) carry
    # other numbers in prov: then nothing is tied to faces rather than wrongly
    mapped = "pipeline" in cj["meta"]
    for n in cj["nodes"] if mapped else []:
        for sid in n.get("attrs", {}).get("prov", []) or []:
            (face_of if n["type"] == "face" else edge_of if n["type"] == "edge" else {})[sid] = n["id"]
    L = cj["meta"].get("scale_L") or 100.0
    summ = stepfile.summary(parsed)
    out = {"file": str(step_path), "header": header(parsed), "census": census(parsed),
           "products": {"entities": products(parsed), "tree": []},
           "units": {"length": summ["length_unit"], "uncertainty": summ["uncertainty"]},
           "validation": stated_measures(parsed, summ["length_unit"]), "validation_centroids": [],
           "colours": [], "layers": [],
           "pmi": {"dimensions": [], "tolerances": [], "datums": [], "graphical": []},
           "views": [], "notes": [], "errors": [],
           "faces_mapped": mapped}

    doc = TDocStd_Document(TCollection_ExtendedString("doc"))
    r = STEPCAFControl_Reader()
    for m in ("SetColorMode", "SetLayerMode", "SetNameMode", "SetPropsMode", "SetGDTMode", "SetViewMode"):
        getattr(r, m)(True)
    if r.ReadFile(str(step_path)) != IFSelect_RetDone or not r.Transfer(doc):
        out["errors"].append("XDE could not read the file")
        out["pmi"]["graphical"] = [{"name": nm, "polylines": ls} for nm, ls in annotation_graphics(parsed).items()]
        return out
    from canon.extract import step_labeller
    label = step_labeller(r.Reader(), list(parsed["entities"]))
    main = doc.Main()
    st = XCAFDoc_DocumentTool.ShapeTool_s(main)
    ct = XCAFDoc_DocumentTool.ColorTool_s(main)
    lt = XCAFDoc_DocumentTool.LayerTool_s(main)
    dt = XCAFDoc_DocumentTool.DimTolTool_s(main)
    vt = XCAFDoc_DocumentTool.ViewTool_s(main)

    def refs(shape):
        """{faces: [...], edges: [...], other: n} canonical ids of a shape's faces and edges."""
        faces, edges = [], []
        for f in explode(shape, TopAbs_FACE):
            fid = face_of.get(label(f))
            if fid and fid not in faces:
                faces.append(fid)
        if not faces:                                   # an edge (or edges) only
            for e in explode(shape, TopAbs_EDGE):
                eid = edge_of.get(label(e))
                if eid and eid not in edges:
                    edges.append(eid)
        return {"faces": faces, "edges": edges}

    def shape_refs(lab_list):
        res = {"faces": [], "edges": []}
        for lab in lab_list:
            s = st.GetShape_s(lab)
            if s.IsNull():
                continue
            x = refs(s)
            res["faces"] += [f for f in x["faces"] if f not in res["faces"]]
            res["edges"] += [e for e in x["edges"] if e not in res["edges"]]
        return res

    # product tree
    def tree(lab, depth=0):
        kind = "assembly" if st.IsAssembly_s(lab) else "component" if st.IsComponent_s(lab) else "part"
        node = {"name": name_of(lab), "kind": kind, "children": []}
        if depth < 6:
            for c in seq(st.GetComponents_s, lab) if kind == "assembly" else []:
                node["children"].append(tree(c, depth + 1))
            for s in seq(st.GetSubShapes_s, lab) if kind == "part" else []:
                nm = name_of(s)
                if nm:
                    node["children"].append({"name": nm, "kind": "subshape", **refs(st.GetShape_s(s))})
        return node
    out["products"]["tree"] = [tree(lab) for lab in seq(st.GetFreeShapes)]

    # validation properties (XCAFDoc_Volume / Area / Centroid on shape labels)
    for lab in seq(st.GetShapes):
        v = {}
        for t, k in (("XCAFDoc_Volume", "volume"), ("XCAFDoc_Area", "area"), ("XCAFDoc_Centroid", "centroid")):
            a = attribute(lab, t)
            if a is not None:
                v[k] = pnt(a.Get()) if k == "centroid" else a.Get()
        if "centroid" in v:
            out["validation_centroids"].append({"shape": name_of(lab), "centroid": v["centroid"]})
    out["computed"] = {"volume": cj["meta"].get("volume")}

    # colours: per face, surface colour, else generic colour of the face or of its solid
    cols = defaultdict(lambda: {"faces": [], "count": 0, "bodies": 0})
    c = Quantity_Color()
    shapes = [st.GetShape_s(lab) for lab in seq(st.GetFreeShapes)]
    for shape in shapes:
        for solid in explode(shape, TopAbs_SOLID):
            if ct.GetColor(solid, XCAFDoc_ColorGen, c) or ct.GetColor(solid, XCAFDoc_ColorSurf, c):
                cols[rgb(c)]["bodies"] += 1
        for f in explode(shape, TopAbs_FACE):
            if ct.GetColor(f, XCAFDoc_ColorSurf, c) or ct.GetColor(f, XCAFDoc_ColorGen, c):
                cols[rgb(c)]["count"] += 1                   # faces read with it, mapped or not
                fid = face_of.get(label(f))
                if fid and fid not in cols[rgb(c)]["faces"]:
                    cols[rgb(c)]["faces"].append(fid)
    out["colours"] = [{"rgb": k, **v} for k, v in cols.items()]

    # layers
    for lay in seq(lt.GetLayerLabels):
        nm = TCollection_ExtendedString()
        lt.GetLayer(lay, nm)
        members = seq(XCAFDoc_LayerTool.GetShapesOfLayer_s, lay)
        out["layers"].append({"name": nm.ToExtString(), "members": len(members), **shape_refs(members)})

    # semantic PMI
    def presentation(o):
        p = {}
        try:
            pres = o.GetPresentation()
            if not pres.IsNull():
                p["polylines"] = sample_edges(pres, 2e-3 * L)
            p["name"] = hstr(o.GetPresentationName())
        except Exception as e:
            out["errors"].append(f"presentation: {e}")
        try:
            if o.HasTextPoint():
                p["text_point"] = pnt(o.GetPointTextAttach())
        except Exception:
            pass
        try:
            if o.HasPlane():
                ax = o.GetPlane()
                p["plane"] = {"origin": pnt(ax.Location()), "normal": pnt(ax.Direction())}
        except Exception:
            pass
        return p

    def targets(lab):
        first, second = TDF_LabelSequence(), TDF_LabelSequence()
        XCAFDoc_DimTolTool.GetRefShapeLabel_s(lab, first, second)
        a = shape_refs([first.Value(i) for i in range(1, first.Length() + 1)])
        b = shape_refs([second.Value(i) for i in range(1, second.Length() + 1)])
        return {**a, **({"to": b} if b["faces"] or b["edges"] else {})}

    datum_names = {}
    for lab in seq(dt.GetDatumLabels):
        a = attribute(lab, "XCAFDoc_Datum")
        if a is None:
            continue
        try:
            o = a.GetObject()
            nm = hstr(o.GetName())
            datum_names[lab.Tag()] = nm
            out["pmi"]["datums"].append({"name": nm, "label": name_of(lab),
                                         "modifiers": [enum(m) for m in o.GetModifiers()] if hasattr(o, "GetModifiers") else [],
                                         **targets(lab), "presentation": presentation(o)})
        except Exception as e:
            out["errors"].append(f"datum: {e}")

    for lab in seq(dt.GetDimensionLabels):
        a = attribute(lab, "XCAFDoc_Dimension")
        if a is None:
            continue
        try:
            o = a.GetObject()
            d = {"label": name_of(lab), "type": enum(o.GetType()), "value": o.GetValue(),
                 "qualifier": enum(o.GetQualifier()), "decimals": None}
            if o.IsDimWithRange():
                d["range"] = [o.GetLowerBound(), o.GetUpperBound()]
            if o.IsDimWithPlusMinusTolerance():
                d["tolerance"] = [o.GetLowerTolValue(), o.GetUpperTolValue()]
            if o.IsDimWithClassOfTolerance():
                d["class_of_tolerance"] = True
            try:
                d["modifiers"] = [enum(m) for m in o.GetModifiers()]
            except Exception:
                pass
            d.update(targets(lab))
            d["presentation"] = presentation(o)
            out["pmi"]["dimensions"].append(d)
        except Exception as e:
            out["errors"].append(f"dimension: {e}")

    for lab in seq(dt.GetGeomToleranceLabels):
        a = attribute(lab, "XCAFDoc_GeomTolerance")
        if a is None:
            continue
        try:
            o = a.GetObject()
            g = {"label": name_of(lab), "type": enum(o.GetType()), "value": o.GetValue(),
                 "material": enum(o.GetMaterialRequirementModifier()), "zone": enum(o.GetZoneModifier()),
                 "modifiers": [enum(m) for m in o.GetModifiers()]}
            try:
                if o.GetMaxValueModifier() > 0:
                    g["max_value"] = o.GetMaxValueModifier()
            except Exception:
                pass
            dl = TDF_LabelSequence()
            XCAFDoc_DimTolTool.GetDatumWithObjectOfTolerLabels_s(lab, dl)
            g["datums"] = [datum_names.get(dl.Value(i).Tag()) or name_of(dl.Value(i)) for i in range(1, dl.Length() + 1)]
            g.update(targets(lab))
            g["presentation"] = presentation(o)
            out["pmi"]["tolerances"].append(g)
        except Exception as e:
            out["errors"].append(f"tolerance: {e}")

    # values and graphics as the text states them (XDE misses some values, and reads
    # tessellated presentations only partly): tolerances by name, dimensions in file
    # order where the names agree, graphics by the presentation's name
    tol, dims = stated_values(parsed)
    for g in out["pmi"]["tolerances"]:
        if g["label"] in tol and not g["value"]:
            g["value"], g["value_source"] = tol[g["label"]], "text"
    queue = defaultdict(list)                        # per name, in file order (XDE keeps it)
    for nm, vals in dims:
        queue[nm].append(vals)
    for d in out["pmi"]["dimensions"]:
        if d["type"].endswith("DimensionPresentation"):
            continue
        vals = queue[d["label"]].pop(0) if queue[d["label"]] else None
        if vals:
            d["stated"] = vals
    graphics, used = annotation_graphics(parsed), set()
    for k in ("dimensions", "tolerances", "datums"):
        for x in out["pmi"][k]:
            p = x.get("presentation", {})
            if not p.get("polylines") and p.get("name") in graphics:
                p["polylines"], p["source"] = graphics[p["name"]], "text"
                used.add(p["name"])
            elif p.get("polylines"):
                used.add(p.get("name"))
    out["pmi"]["graphical"] = [{"name": nm, "polylines": ls} for nm, ls in graphics.items() if nm not in used]

    # saved views
    for lab in seq(vt.GetViewLabels):
        a = attribute(lab, "XCAFDoc_View")
        if a is None:
            continue
        try:
            o = a.GetObject()
            v = {"name": hstr(o.Name()), "projection": enum(o.Type()),
                 "eye": pnt(o.ProjectionPoint()), "direction": pnt(o.ViewDirection()), "up": pnt(o.UpDirection()),
                 "zoom": o.ZoomFactor(), "window": [o.WindowHorizontalSize(), o.WindowVerticalSize()]}
            gl = TDF_LabelSequence()
            if vt.GetRefGDTLabel(lab, gl):
                v["pmi"] = [name_of(gl.Value(i)) for i in range(1, gl.Length() + 1)]
            out["views"].append(v)
        except Exception as e:
            out["errors"].append(f"view: {e}")

    # notes
    try:
        nt = XCAFDoc_DocumentTool.NotesTool_s(main)
        for lab in seq(nt.GetNotes):
            out["notes"].append({"label": name_of(lab)})
    except Exception as e:
        out["errors"].append(f"notes: {e}")
    return out


def rgb(c):
    r, g, b = c.Red(), c.Green(), c.Blue()
    return "#%02x%02x%02x" % tuple(round(255 * x) for x in (r, g, b))


# --------------------------------------------------------------------------
#   Overview of a collection
# --------------------------------------------------------------------------

ITEMS = {
    "named product": lambda c: any(e["name"] and "Open CASCADE" not in e["name"] for e in c["products"]["entities"]),
    "assembly": lambda c: any(t["kind"] == "assembly" for t in c["products"]["tree"]),
    "colours": lambda c: bool(c["colours"]),
    "layers": lambda c: bool(c["layers"]),
    "validation properties": lambda c: bool(c["validation"]),
    "semantic PMI": lambda c: any(c["pmi"][k] for k in ("dimensions", "tolerances", "datums")),
    "PMI graphics": lambda c: bool(c["pmi"]["graphical"]) or any(
        x.get("presentation", {}).get("polylines") for k in ("dimensions", "tolerances", "datums") for x in c["pmi"][k]),
    "saved views": lambda c: bool(c["views"]),
}


def overview(contents):
    """What a collection's files carry: per item and per entity class the number
    of files that have it (classes also the mean entity count where present),
    and the schemas and originating systems."""
    ok = [c for c in contents if "census" in c]
    items = {k: sum(bool(f(c)) for c in ok) for k, f in ITEMS.items()}
    files, ents = Counter(), Counter()
    for c in ok:
        for k, v in c["census"].items():
            files[k] += 1
            ents[k] += v["entities"]
    pmi = Counter()
    for c in ok:
        for k in ("dimensions", "tolerances", "datums"):
            pmi[k] += len(c["pmi"][k])
    schema = Counter((c["header"]["schema"] or ["?"])[0].split(" {")[0].strip() for c in ok)
    system = Counter(((c["header"].get("file_name") or {}).get("originating_system") or "").strip() or "not stated"
                     for c in ok)
    return {"files": len(contents), "read": len(ok), "items": items,
            "classes": {k: {"files": files[k], "mean_entities": round(ents[k] / files[k])} for k in sorted(files)},
            "pmi_totals": dict(pmi), "schemas": dict(schema.most_common()), "systems": dict(system.most_common(5))}


# --------------------------------------------------------------------------

def one(step, stem, dst):
    try:
        res = content(step, stem)
    except Exception as e:                                   # noqa: BLE001 -- recorded
        res = {"file": str(step), "errors": [f"{type(e).__name__}: {e}"]}
    Path(dst).write_text(json.dumps(res, separators=(",", ":")))
    return str(step), len(res.get("errors", []))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("step", nargs="?")
    ap.add_argument("--canon", help="canonical stem of the file (STEM.json)")
    ap.add_argument("-o", "--out")
    ap.add_argument("--tree", help="all STEP files under this folder")
    ap.add_argument("--canon-tree", help="their canonical representations (same tree)")
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--force", action="store_true", help="redo files that have output already")
    args = ap.parse_args()
    if args.tree:
        root, croot = Path(args.tree), Path(args.canon_tree)
        jobs = []
        for f in sorted(p for p in root.rglob("*") if p.suffix.lower() in (".stp", ".step")):
            stem = croot / f.relative_to(root).with_suffix("")
            if Path(f"{stem}.json").exists():
                jobs.append((f, stem, f"{stem}.content.json"))
        if not args.force:
            jobs = [j for j in jobs if not Path(j[2]).exists()]

        def run(job):                                # own process: OCC may crash on a file
            step, stem, dst = job
            p = subprocess.run([sys.executable, "-m", "canon.content", str(step), "--canon", str(stem),
                                "-o", dst], capture_output=True, text=True, cwd=REPO, timeout=600)
            if p.returncode:
                Path(dst).write_text(json.dumps({"file": str(step),
                                                 "errors": [f"reader crashed (exit {p.returncode})"]}))
            return step, p.returncode
        with ThreadPoolExecutor(args.jobs) as pool:
            for step, rc in pool.map(run, jobs):
                print(f"{'ok' if not rc else f'crashed ({rc})'}  {step}", flush=True)
    else:
        print(json.dumps(content(args.step, args.canon), indent=1)[:4000] if not args.out else
              one(args.step, args.canon, args.out))


if __name__ == "__main__":
    main()
