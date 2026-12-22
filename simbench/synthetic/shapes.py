"""Parametric model groups for the synthetic similarity benchmark (CadQuery).

Every model is built from a few named parameters. `design` parameters are
what a designer would edit; `export` parameters only change how the same
design is written (pose, units, surface representation, face splitting).
generate.py turns the parameters into ground truth: the design edit distance
between two models is the number of design parameters that differ.

Each group is a list of Model(name, design, export) plus an optional sweep
(an anchor and an ordered list of models, e.g. spike height growing), and a
note saying what the group is meant to expose.
"""

import math
import random
from dataclasses import dataclass, field

import cadquery as cq
from OCP.BRepBuilderAPI import BRepBuilderAPI_NurbsConvert

V = cq.Vector


@dataclass
class Model:
    name: str
    design: dict
    export: dict = field(default_factory=dict)


@dataclass
class Group:
    name: str
    build: object                    # design dict -> cq.Shape
    models: list
    note: str
    sweep: tuple = None              # (anchor name, [names in order], swept parameter)


# --------------------------------------------------------------------------
#   Building blocks
# --------------------------------------------------------------------------

def box(x, y, z, at=(0, 0, 0)):
    """Axis-aligned box with its minimum corner at `at`."""
    return cq.Solid.makeBox(x, y, z, V(*at))


def cyl(r, h, at, d=(0, 0, 1)):
    return cq.Solid.makeCylinder(r, h, V(*at), V(*d))


def fuse(a, *others):
    return a.fuse(*others).clean()


def cut(a, *others):
    return a.cut(*others).clean()


def sphere_dirs(n, seed):
    """n well spread unit vectors (Fibonacci sphere), randomly rotated."""
    rng = random.Random(seed)
    ax = V(rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, 1)).normalized()
    ang = rng.uniform(0, 360)
    loc = cq.Location(V(0, 0, 0), ax, ang)
    out = []
    for i in range(n):
        z = 1 - 2 * (i + 0.5) / n
        r = math.sqrt(1 - z * z)
        t = math.pi * (3 - math.sqrt(5)) * i
        p = cq.Vertex.makeVertex(r * math.cos(t), r * math.sin(t), z).moved(loc)
        out.append(V(p.X, p.Y, p.Z))
    return out


# --------------------------------------------------------------------------
#   Groups
# --------------------------------------------------------------------------

def spiky_sphere(p):
    R = p["radius"]
    s = cq.Solid.makeSphere(R, angleDegrees1=-90, angleDegrees2=90)
    if p["spikes"] == 0:
        return s
    dirs = sphere_dirs(p["spikes"], p["seed"])
    # The sphere's seam (the meridian where its parametrisation closes) goes in
    # the widest gap in longitude between spikes: a spike base crossing it gives
    # a sphere face whose STEP export reads back inverted (spikes100: volume 4
    # instead of 4193 mm3).
    az = sorted(math.atan2(d.y, d.x) for d in dirs)
    gaps = [((az[(i + 1) % len(az)] - az[i]) % (2 * math.pi) or 2 * math.pi, az[i]) for i in range(len(az))]
    gap, start = max(gaps)
    s = s.rotate(V(0, 0, 0), V(0, 0, 1), math.degrees(start + gap / 2))
    cones = [cq.Solid.makeCone(p["spike_base"], 0, p["height"] + 0.5, d * (R - 0.5), d) for d in dirs]
    return fuse(s, *cones)


def plate_hole(p):
    s = box(40, 30, 5)
    if p["hole_r"] > 0:
        s = cut(s, cyl(p["hole_r"], 7, (p["hole_x"], p["hole_y"], -1)))
    return s


def ring(p):
    s = cut(cyl(10, 3, (0, 0, 0)), cyl(7, 5, (0, 0, -1)))
    if p["gap"] > 0:
        s = cut(s, box(5, p["gap"], 5, (6, -p["gap"] / 2, -1)))
    return s


def edge_finish(p):
    s = cq.Workplane().box(20, 20, 20)
    if p["finish"] == "fillet":
        s = s.edges().fillet(p["size"])
    elif p["finish"] == "chamfer":
        s = s.edges().chamfer(p["size"])
    return s.val()


def box_family(p):
    return box(p["x"], p["y"], p["z"])


def bumps(p):
    s = box(40, 40, 5)
    balls = [cq.Solid.makeSphere(p["r"], V(x, y, 5), angleDegrees1=-90, angleDegrees2=90)
             for x in (10, 20, 30) for y in (10, 20, 30)]
    return fuse(s, *balls) if p["kind"] == "bump" else cut(s, *balls)


def bracket(p):
    """L bracket: horizontal flange (length L, thickness t) and a vertical
    leg of height 30, width 20; two holes in the flange, placed
    asymmetrically so that the mirror image is a different part; optional
    cylindrical boss on the flange."""
    L, t, W = p["flange"], p["thickness"], 20
    s = fuse(box(L, W, t), box(t, W, 30))
    if p.get("boss"):
        s = fuse(s, cyl(4, 6, (L - 8, W / 2, t)))
    holes = [cyl(p["hole_r"], t + 2, (x, y, -1)) for x, y in ((L - 8, W / 2), (L / 2 + 3, 5))]
    if p.get("boss"):
        holes[0] = cyl(p["hole_r"], t + 8, (L - 8, W / 2, -1))
    s = cut(s, *holes)
    return s.mirror("XZ", (0, W / 2, 0)) if p.get("mirrored") else s   # about the mid-plane y = W/2


def hole_pattern(p):
    s = box(60, 40, 5)
    n = p["holes"]
    if p["layout"] == "grid":
        pts = [(15 + 30 * (i % 2), 10 + 20 * (i // 2)) for i in range(4)] + [(30, 20)][:n - 4]
    elif p["layout"] == "line":
        pts = [(10 + 8 * i, 20) for i in range(n)]
    else:   # circle
        pts = [(30 + 12 * math.cos(2 * math.pi * i / n), 20 + 12 * math.sin(2 * math.pi * i / n))
               for i in range(n)]
    return cut(s, *[cyl(2, 7, (x, y, -1)) for x, y in pts])


def gear(p):
    n, m = p["teeth"], p["module"]
    r = m * n / 2
    ra, rr = r + m, r - 1.25 * m
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        da = 2 * math.pi / n
        for f, rad in ((0.0, rr), (0.15, ra), (0.45, ra), (0.6, rr)):
            pts.append((rad * math.cos(a + f * da), rad * math.sin(a + f * da)))
    s = cq.Workplane().polyline(pts).close().extrude(5).val()
    return cut(s, cyl(3, 7, (0, 0, -1)))


def hidden(p):
    s = box(30, 30, 30)
    k = p["feature"]
    if k == "void":
        return cut(s, cq.Solid.makeSphere(8, V(15, 15, 15), angleDegrees1=-90, angleDegrees2=90))
    if k == "through":
        return cut(s, cyl(3, 32, (15, 15, -1)))
    if k == "blind_top":
        return cut(s, cyl(3, 11, (15, 15, 20)))
    if k == "blind_bottom":
        return cut(s, cyl(3, 11, (15, 15, -1)))
    return s


def two_blocks(p):
    a = box(20, 10, 10)
    b = box(10, 10, 10, (0, 0, 10 + p["gap"]))
    if p["join"] == "fused":
        return fuse(a, b)
    return cq.Compound.makeCompound([a, b])


GROUPS = [
    Group("spiky_sphere", spiky_sphere, [
        Model("smooth", dict(radius=10, spikes=0, spike_base=0, height=0, seed=0)),
        *[Model(f"spikes20_h{h}", dict(radius=10, spikes=20, spike_base=0.3, height=h, seed=0))
          for h in (0.1, 0.3, 1, 3)],
        Model("spikes20_h3_moved", dict(radius=10, spikes=20, spike_base=0.3, height=3, seed=1)),
        Model("spikes21_h3", dict(radius=10, spikes=21, spike_base=0.3, height=3, seed=0)),
    ], "thin spikes: few surface samples land on them, but each adds faces",
        ("smooth", ["spikes20_h0.1", "spikes20_h0.3", "spikes20_h1", "spikes20_h3"], "height")),
    Group("spike_count", spiky_sphere, [
        Model(f"spikes{n}", dict(radius=10, spikes=n, spike_base=0.3, height=1, seed=0))
        for n in (50, 100, 101)
    ], "100 vs 101 spikes: every method should call these near; calibrates 'near'"),
    Group("plate_hole", plate_hole, [
        Model("plain", dict(hole_r=0, hole_x=0, hole_y=0)),
        *[Model(f"hole_r{r}", dict(hole_r=r, hole_x=20, hole_y=15)) for r in (0.1, 0.5, 3)],
        Model("hole_r3_corner", dict(hole_r=3, hole_x=6, hole_y=6)),
    ], "a tiny hole: geometrically nothing, topologically (and functionally) a feature",
        ("plain", ["hole_r0.1", "hole_r0.5", "hole_r3"], "hole_r")),
    Group("ring", ring, [
        Model("closed", dict(gap=0)),
        *[Model(f"gap{g}", dict(gap=g)) for g in (0.1, 2)],
    ], "a cut ring: tiny geometric gap, change of genus",
        ("closed", ["gap0.1", "gap2"], "gap")),
    Group("edge_finish", edge_finish, [
        Model("sharp", dict(finish="none", size=0)),
        *[Model(f"{f}{s}", dict(finish=f, size=s)) for f in ("fillet", "chamfer") for s in (0.5, 2)],
    ], "cosmetic edge treatment multiplies the faces; fillet vs chamfer differ in surface type",
        ("sharp", ["fillet0.5", "fillet2"], "size")),
    Group("box_family", box_family, [
        Model("cube", dict(x=10, y=10, z=10)),
        Model("bar", dict(x=5, y=5, z=40)),
        Model("slab", dict(x=20, y=20, z=2.5)),
        Model("cube_bigger", dict(x=11, y=11, z=11)),
    ], "same volume and identical topology, very different shapes"),
    Group("bumps", bumps, [
        Model("bumps_r2", dict(kind="bump", r=2)),
        Model("dimples_r2", dict(kind="dimple", r=2)),
        Model("bumps_r1", dict(kind="bump", r=1)),
    ], "bumps and dimples: same face types and counts, opposite orientation"),
    Group("bracket", bracket, [
        Model("base", dict(flange=30, thickness=3, hole_r=2)),
        Model("flange40", dict(flange=40, thickness=3, hole_r=2)),
        Model("thick5", dict(flange=30, thickness=5, hole_r=2)),
        Model("mirrored", dict(flange=30, thickness=3, hole_r=2, mirrored=True)),
    ], "one parameter edit away; mirror image is a different but closely related part"),
    Group("representation", bracket, [
        Model("base", dict(flange=30, thickness=3, hole_r=2, boss=True)),
        Model("moved", dict(flange=30, thickness=3, hole_r=2, boss=True),
              dict(rotate=((1, 1, 0), 37), translate=(50, -20, 10))),
        Model("inch_to_mm", dict(flange=30, thickness=3, hole_r=2, boss=True), dict(scale=25.4)),
        Model("nurbs", dict(flange=30, thickness=3, hole_r=2, boss=True), dict(nurbs=True)),
        Model("split_faces", dict(flange=30, thickness=3, hole_r=2, boss=True), dict(split_x=22)),
        Model("thick5", dict(flange=30, thickness=5, hole_r=2, boss=True)),
    ], "the same design written differently should match; one real edit for contrast"),
    Group("hole_pattern", hole_pattern, [
        Model("grid4", dict(holes=4, layout="grid")),
        Model("grid5", dict(holes=5, layout="grid")),
        Model("line6", dict(holes=6, layout="line")),
        Model("circle6", dict(holes=6, layout="circle")),
    ], "counts and arrangements of identical features"),
    Group("gear", gear, [
        Model("teeth20", dict(teeth=20, module=2)),
        Model("teeth21", dict(teeth=21, module=2)),
        Model("teeth40", dict(teeth=40, module=1)),
    ], "periodic detail; 40 fine teeth on the same diameter"),
    Group("hidden", hidden, [
        Model("solid", dict(feature="none")),
        Model("void", dict(feature="void")),
        Model("through", dict(feature="through")),
        Model("blind_top", dict(feature="blind_top")),
        Model("blind_bottom", dict(feature="blind_bottom")),
    ], "features not visible from every side, or not at all"),
    Group("two_blocks", two_blocks, [
        Model("fused", dict(join="fused", gap=0)),
        Model("touching", dict(join="compound", gap=0)),
        Model("gap0.1", dict(join="compound", gap=0.1)),
        Model("gap5", dict(join="compound", gap=5)),
    ], "one solid vs two touching or nearly touching solids"),
]


# --------------------------------------------------------------------------
#   Export transforms (same design, different file)
# --------------------------------------------------------------------------

def nurbs(shape):
    return cq.Shape.cast(BRepBuilderAPI_NurbsConvert(shape.wrapped, True).Shape())


def split_at_x(shape, x):
    """The same solid with every face crossing the plane X = x split in two
    (fuse of the two halves without merging coplanar faces)."""
    bb = shape.BoundingBox()
    pad = 1
    lo = box(x - bb.xmin + pad, bb.ylen + 2 * pad, bb.zlen + 2 * pad,
             (bb.xmin - pad, bb.ymin - pad, bb.zmin - pad))
    hi = box(bb.xmax - x + pad, bb.ylen + 2 * pad, bb.zlen + 2 * pad,
             (x, bb.ymin - pad, bb.zmin - pad))
    return shape.intersect(lo).fuse(shape.intersect(hi))


def apply_export(shape, ex):
    if "split_x" in ex:
        shape = split_at_x(shape, ex["split_x"])
    if ex.get("nurbs"):
        shape = nurbs(shape)
    if "scale" in ex:
        shape = shape.scale(ex["scale"])
    if "rotate" in ex:
        axis, angle = ex["rotate"]
        shape = shape.rotate(V(0, 0, 0), V(*axis), angle)
    if "translate" in ex:
        shape = shape.translate(V(*ex["translate"]))
    return shape
