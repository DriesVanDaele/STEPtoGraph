"""Parametric part templates for the families benchmark (CadQuery).

A template is a design idea (a flange, an L bracket, a stepped shaft); its
variants differ in dimensions and, for some parameters, in topology (number
of holes, optional hub, fillets). A family = one template; generate.py
samples variants and holds whole families out for testing, so a method is
scored on design ideas it has not been trained on.

Templates deliberately share features (holes, bolt circles, fillets, bores
appear in many of them), so that families are not told apart by the mere
presence of a feature but by arrangement and proportion.

Each template: sample(rng) -> params (plain JSON values), build(params) ->
cq.Shape. Optional finishing operations (fillet, chamfer) are attempted and
recorded as applied or not, so params always describe the built part.
"""

import math

import cadquery as cq

V = cq.Vector


# --------------------------------------------------------------------------
#   Sampling helpers (values rounded so that params stay readable)
# --------------------------------------------------------------------------

def U(rng, a, b, nd=2):
    return round(float(rng.uniform(a, b)), nd)


def I(rng, a, b):
    return int(rng.integers(a, b + 1))


def B(rng, p=0.5):
    return bool(rng.random() < p)


def finish(wp, select, op, size):
    """Try a fillet/chamfer on the selected edges; (workplane, applied)."""
    try:
        out = getattr(wp.edges(select), op)(size)
        if out.val().isValid():
            return out, True
    except Exception:
        pass
    return wp, False


def solid(wp):
    return wp.val() if isinstance(wp, cq.Workplane) else wp


def cyl(r, h, at=(0, 0, 0), d=(0, 0, 1)):
    return cq.Solid.makeCylinder(r, h, V(*at), V(*d))


def box(x, y, z, at=(0, 0, 0)):
    return cq.Solid.makeBox(x, y, z, V(*at))


def circle_pts(r, n, phase=0.0):
    return [(r * math.cos(phase + 2 * math.pi * i / n), r * math.sin(phase + 2 * math.pi * i / n))
            for i in range(n)]


# --------------------------------------------------------------------------
#   Templates
# --------------------------------------------------------------------------

def flange_sample(rng):
    R = U(rng, 20, 50)
    bore = U(rng, 0.2, 0.35) * R
    p = {"R": R, "t": U(rng, 4, 10), "bore": round(bore, 2), "n": I(rng, 3, 8),
         "hole_r": round(U(rng, 0.05, 0.1) * R, 2), "hub": B(rng),
         "hub_h": U(rng, 5, 15), "chamfer": B(rng)}
    p["bc"] = round(U(rng, 0.55, 0.8) * R, 2)
    p["hub_r"] = round(min(bore + U(rng, 3, 8), p["bc"] - 2 * p["hole_r"] - 1), 2)
    return p


def flange_build(p):
    s = cq.Workplane().circle(p["R"]).extrude(p["t"])
    if p["hub"]:
        s = s.faces(">Z").workplane().circle(p["hub_r"]).extrude(p["hub_h"])
    s = s.faces(">Z").workplane().hole(2 * p["bore"])
    s = s.faces("<Z").workplane().pushPoints(circle_pts(p["bc"], p["n"])).hole(2 * p["hole_r"])
    if p["chamfer"]:
        s, p["chamfer"] = finish(s, cq.selectors.RadiusNthSelector(0, directionMax=True), "chamfer", 1.0)
    return solid(s)


def washer_sample(rng):
    R = U(rng, 6, 30)
    return {"R": R, "r": round(U(rng, 0.3, 0.7) * R, 2), "t": U(rng, 1, 4), "chamfer": B(rng, 0.3)}


def washer_build(p):
    s = cq.Workplane().circle(p["R"]).circle(p["r"]).extrude(p["t"])
    if p["chamfer"]:
        s, p["chamfer"] = finish(s, cq.selectors.RadiusNthSelector(0, directionMax=True), "chamfer", p["t"] / 4)
    return solid(s)


def l_bracket_sample(rng):
    return {"a": U(rng, 20, 60), "b": U(rng, 20, 60), "w": U(rng, 15, 40), "t": U(rng, 2, 6),
            "holes_a": I(rng, 1, 3), "holes_b": I(rng, 0, 2), "hole_r": U(rng, 1.5, 3.5),
            "fillet": B(rng), "gusset": B(rng, 0.4)}


def l_bracket_build(p):
    a, b, w, t, r = p["a"], p["b"], p["w"], p["t"], p["hole_r"]
    s = cq.Workplane("XZ").polyline([(0, 0), (a, 0), (a, t), (t, t), (t, b), (0, b)]).close().extrude(-w)
    if p["gusset"]:
        g = min(a, b) * 0.5
        s = s.union(cq.Workplane("XZ", origin=(0, w / 2 + t / 2, 0))
                    .polyline([(t, t), (g, t), (t, g)]).close().extrude(t))
    cuts = []
    for i in range(p["holes_a"]):
        x = t + (a - t) * (i + 1) / (p["holes_a"] + 1)
        cuts.append(cyl(r, t + 2, (x, w / 2 if not p["gusset"] else w / 4, -1)))
    for i in range(p["holes_b"]):
        z = t + (b - t) * (i + 1) / (p["holes_b"] + 1)
        cuts.append(cyl(r, t + 2, (-1, w / 2 if not p["gusset"] else w / 4, z), (1, 0, 0)))
    if cuts:
        s = s.cut(cq.Workplane().add(cuts).combine() if len(cuts) > 1 else cq.Workplane().add(cuts[0]))
    if p["fillet"]:
        s, p["fillet"] = finish(s, cq.selectors.NearestToPointSelector((t, w / 2, t)), "fillet", t * 0.8)
    return solid(s.clean())


def u_channel_sample(rng):
    return {"w": U(rng, 20, 50), "h": U(rng, 10, 40), "L": U(rng, 40, 120), "t": U(rng, 2, 5),
            "holes": I(rng, 2, 6), "hole_r": U(rng, 1.5, 4)}


def u_channel_build(p):
    w, h, L, t = p["w"], p["h"], p["L"], p["t"]
    s = cq.Workplane("YZ").polyline([(0, 0), (w, 0), (w, h), (w - t, h), (w - t, t), (t, t), (t, h), (0, h)]) \
        .close().extrude(L)
    pts = [(L * (i + 1) / (p["holes"] + 1), w / 2) for i in range(p["holes"])]
    s = s.faces("<Z").workplane(centerOption="ProjectedOrigin").pushPoints([(x, -y) for x, y in pts]) \
        .hole(2 * min(p["hole_r"], (w - 2 * t) / 3))
    return solid(s)


def hole_plate_sample(rng):
    return {"X": U(rng, 40, 120), "Y": U(rng, 30, 80), "t": U(rng, 3, 10), "m": I(rng, 2, 4),
            "n": I(rng, 1, 3), "hole_r": U(rng, 1.5, 4), "corner_fillet": B(rng)}


def hole_plate_build(p):
    X, Y = p["X"], p["Y"]
    s = cq.Workplane().box(X, Y, p["t"])
    if p["corner_fillet"]:
        s, p["corner_fillet"] = finish(s, "|Z", "fillet", min(X, Y) * 0.1)
    s = s.faces(">Z").workplane().rarray(X * 0.7 / max(p["m"] - 1, 1), Y * 0.6 / max(p["n"] - 1, 1),
                                         p["m"], p["n"]).hole(2 * p["hole_r"])
    return solid(s)


def pocket_plate_sample(rng):
    return {"X": U(rng, 50, 120), "Y": U(rng, 40, 90), "t": U(rng, 6, 15), "px": U(rng, 0.4, 0.65),
            "py": U(rng, 0.4, 0.65), "depth": U(rng, 0.3, 0.7), "hole_r": U(rng, 2, 4),
            "pocket_fillet": B(rng)}


def pocket_plate_build(p):
    X, Y, t = p["X"], p["Y"], p["t"]
    s = cq.Workplane().box(X, Y, t)
    s = s.faces(">Z").workplane().rect(X * p["px"], Y * p["py"]).cutBlind(-t * p["depth"])
    if p["pocket_fillet"]:
        s, p["pocket_fillet"] = finish(s, cq.selectors.BoxSelector(
            (-X * p["px"] / 2 - 0.1, -Y * p["py"] / 2 - 0.1, -t), (X * p["px"] / 2 + 0.1, Y * p["py"] / 2 + 0.1, t))
            , "fillet", min(X * p["px"], Y * p["py"]) * 0.08)
    off = 0.5 * (1 + max(p["px"], p["py"])) / 2
    s = s.faces("<Z").workplane().rect(X * (1 - (1 - p["px"]) / 2), Y * (1 - (1 - p["py"]) / 2),
                                       forConstruction=True).vertices().hole(2 * p["hole_r"])
    return solid(s)


def shaft_sample(rng):
    n = I(rng, 2, 4)
    return {"steps": n, "radii": [U(rng, 4, 15) for _ in range(n)],
            "lengths": [U(rng, 8, 40) for _ in range(n)], "keyway": B(rng), "chamfer": B(rng)}


def shaft_build(p):
    s = cq.Workplane()
    z = 0
    for r, L in zip(p["radii"], p["lengths"]):
        s = s.union(cq.Workplane().add(cyl(r, L, (0, 0, z))))
        z += L
    s = s.clean()
    if p["keyway"]:
        k = max(range(p["steps"]), key=lambda i: p["lengths"][i])
        r, L = p["radii"][k], p["lengths"][k]
        z0 = sum(p["lengths"][:k])
        s = s.cut(cq.Workplane().add(box(r * 0.5, r * 2, L * 0.6, (r * 0.6, -r, z0 + L * 0.2))))
    if p["chamfer"]:
        s, p["chamfer"] = finish(s, cq.selectors.SumSelector(cq.selectors.DirectionMinMaxSelector(V(0, 0, 1), True),
                                                             cq.selectors.DirectionMinMaxSelector(V(0, 0, 1), False)),
                                 "chamfer", min(p["radii"]) * 0.15)
    return solid(s)


def pulley_sample(rng):
    R = U(rng, 20, 50)
    return {"R": R, "w": U(rng, 8, 20), "groove": round(U(rng, 0.12, 0.25) * R, 2),
            "bore": round(U(rng, 0.1, 0.2) * R, 2), "spokes": int(rng.choice([0, 4, 5, 6])),
            "spoke_r": round(U(rng, 0.08, 0.14) * R, 2)}


def pulley_build(p):
    R, w, g = p["R"], p["w"], p["groove"]
    prof = [(p["bore"], 0), (R, 0), (R, w * 0.2), (R - g, w * 0.5), (R, w * 0.8), (R, w), (p["bore"], w)]
    s = cq.Workplane("XZ").polyline(prof).close().revolve(360, (0, 0, 0), (0, 1, 0))
    if p["spokes"]:
        rr = (p["bore"] + R - g) / 2
        s = s.cut(cq.Workplane().add([cyl(p["spoke_r"], w + 2, (x, y, -1)) for x, y in
                                       circle_pts(rr, p["spokes"])]).combine())
    return solid(s)


def gear_sample(rng):
    return {"teeth": I(rng, 10, 30), "module": U(rng, 1, 3), "t": U(rng, 4, 12),
            "bore_frac": U(rng, 0.15, 0.3), "hub": B(rng, 0.4), "lighten": int(rng.choice([0, 0, 4, 6]))}


def gear_build(p):
    n, m = p["teeth"], p["module"]
    r = m * n / 2
    ra, rr = r + m, r - 1.25 * m
    pts = []
    for i in range(n):
        a, da = 2 * math.pi * i / n, 2 * math.pi / n
        for f, rad in ((0.0, rr), (0.15, ra), (0.45, ra), (0.6, rr)):
            pts.append((rad * math.cos(a + f * da), rad * math.sin(a + f * da)))
    s = cq.Workplane().polyline(pts).close().extrude(p["t"])
    bore = p["bore_frac"] * rr
    if p["hub"]:
        s = s.union(cq.Workplane().add(cyl(bore * 1.8, p["t"] + 6, (0, 0, 0))))
    cuts = [cyl(bore, p["t"] + 10, (0, 0, -1))]
    if p["lighten"]:
        rl = (bore * (1.8 if p["hub"] else 1) + rr) / 2
        hr = min((rr - bore * 1.8) / 4, rl * math.sin(math.pi / p["lighten"]) * 0.6)
        if hr > 0.5:
            cuts += [cyl(hr, p["t"] + 2, (x, y, -1)) for x, y in circle_pts(rl, p["lighten"])]
        else:
            p["lighten"] = 0
    return solid(s.cut(cq.Workplane().add(cuts).combine()).clean())


def hex_nut_sample(rng):
    s = U(rng, 6, 30)
    return {"s": s, "h": round(U(rng, 0.5, 0.9) * s, 2), "bore": round(U(rng, 0.25, 0.32) * s, 2),
            "chamfer": B(rng)}


def hex_nut_build(p):
    s = cq.Workplane().polygon(6, p["s"] / math.cos(math.pi / 6)).extrude(p["h"])
    s = s.faces(">Z").workplane().hole(2 * p["bore"])
    if p["chamfer"]:
        s, p["chamfer"] = finish(s, cq.selectors.RadiusNthSelector(0), "chamfer", p["bore"] * 0.2)
    return solid(s)


def bolt_sample(rng):
    r = U(rng, 2, 8)
    return {"r": r, "L": round(U(rng, 3, 10) * r, 2), "head_s": round(U(rng, 3, 3.6) * r, 2),
            "head_h": round(U(rng, 1.2, 1.6) * r, 2), "tip_chamfer": B(rng)}


def bolt_build(p):
    head = cq.Workplane().polygon(6, p["head_s"] / math.cos(math.pi / 6)).extrude(p["head_h"])
    s = head.faces(">Z").workplane().circle(p["r"]).extrude(p["L"])
    if p["tip_chamfer"]:
        s, p["tip_chamfer"] = finish(s, cq.selectors.DirectionMinMaxSelector(V(0, 0, 1), True), "chamfer", p["r"] * 0.3)
    return solid(s)


def housing_sample(rng):
    return {"X": U(rng, 40, 100), "Y": U(rng, 30, 80), "Z": U(rng, 20, 60), "wall": U(rng, 1.5, 4),
            "bosses": B(rng), "boss_r": U(rng, 3, 5)}


def housing_build(p):
    X, Y, Z, wt = p["X"], p["Y"], p["Z"], p["wall"]
    s = cq.Workplane().box(X, Y, Z).faces(">Z").shell(-wt)
    if p["bosses"]:
        br = p["boss_r"]
        pts = [(sx * (X / 2 - wt - br), sy * (Y / 2 - wt - br)) for sx in (-1, 1) for sy in (-1, 1)]
        posts = [cyl(br, Z - wt - 2, (x, y, -Z / 2 + wt)) for x, y in pts]
        s = s.union(cq.Workplane().add(posts).combine())
        s = s.cut(cq.Workplane().add([cyl(br * 0.45, Z, (x, y, -Z / 2 + wt + 1)) for x, y in pts]).combine())
    return solid(s.clean())


def lid_sample(rng):
    return {"X": U(rng, 40, 100), "Y": U(rng, 30, 80), "t": U(rng, 2, 5), "lip_h": U(rng, 2, 6),
            "lip_w": U(rng, 1.5, 3), "holes_per_side": I(rng, 2, 4), "hole_r": U(rng, 1.2, 2.5)}


def lid_build(p):
    X, Y, t, lw = p["X"], p["Y"], p["t"], p["lip_w"]
    s = cq.Workplane().box(X, Y, t)
    s = s.faces("<Z").workplane().rect(X - 4 * lw, Y - 4 * lw).rect(X - 6 * lw, Y - 6 * lw).extrude(p["lip_h"])
    k = p["holes_per_side"]
    pts = [(-X / 2 + lw * 1.2 + (X - 2.4 * lw) * i / (k - 1), sy * (Y / 2 - lw * 1.2)) for i in range(k) for sy in (-1, 1)]
    return solid(s.faces(">Z").workplane().pushPoints(pts).hole(2 * min(p["hole_r"], lw * 0.9)))


def profile_sample(rng):
    a = U(rng, 20, 45)
    return {"a": a, "L": U(rng, 30, 150), "slot_w": round(U(rng, 0.2, 0.3) * a, 2),
            "slot_d": round(U(rng, 0.15, 0.25) * a, 2), "bore": round(U(rng, 0.1, 0.18) * a, 2),
            "sides": int(rng.choice([2, 4]))}


def profile_build(p):
    a, w, d = p["a"], p["slot_w"], p["slot_d"]
    s = cq.Workplane().rect(a, a).extrude(p["L"])
    slots = []
    for k in range(p["sides"]):
        ang = k * (360 / p["sides"]) if p["sides"] == 4 else k * 180
        b = cq.Workplane().add(box(d * 2, w, p["L"] + 2, (a / 2 - d, -w / 2, -1))).rotate((0, 0, 0), (0, 0, 1), ang)
        slots.append(b.val())
    s = s.cut(cq.Workplane().add(slots).combine())
    s = s.cut(cq.Workplane().add(cyl(p["bore"], p["L"] + 2, (0, 0, -1))))
    return solid(s.clean())


def tube_sample(rng):
    R = U(rng, 8, 30)
    return {"R": R, "wall": round(U(rng, 0.08, 0.2) * R, 2), "L": U(rng, 30, 150), "flange": B(rng),
            "flange_holes": I(rng, 4, 6)}


def tube_build(p):
    R, L = p["R"], p["L"]
    s = cq.Workplane().circle(R).circle(R - p["wall"]).extrude(L)
    if p["flange"]:
        F = R * 1.8
        fl = cq.Workplane().circle(F).circle(R - p["wall"]).extrude(R * 0.25)
        fl = fl.cut(cq.Workplane().add([cyl(R * 0.12, R, (x, y, -1)) for x, y in
                                         circle_pts((F + R) / 2, p["flange_holes"])]).combine())
        s = s.union(fl)
    return solid(s.clean())


def knob_sample(rng):
    R = U(rng, 8, 25)
    return {"R": R, "h": round(U(rng, 0.6, 1.4) * R, 2), "flutes": I(rng, 6, 18),
            "flute_r": round(U(rng, 0.06, 0.12) * R, 2), "bore": round(U(rng, 0.15, 0.25) * R, 2),
            "top_fillet": B(rng)}


def knob_build(p):
    R, h = p["R"], p["h"]
    s = cq.Workplane().circle(R).extrude(h)
    if p["top_fillet"]:
        s, p["top_fillet"] = finish(s, cq.selectors.DirectionMinMaxSelector(V(0, 0, 1), True), "fillet", R * 0.1)
    s = s.cut(cq.Workplane().add([cyl(p["flute_r"], h + 2, (x, y, -1)) for x, y in
                                   circle_pts(R, p["flutes"])]).combine())
    s = s.cut(cq.Workplane().add(cyl(p["bore"], h * 0.7, (0, 0, -1))))
    return solid(s.clean())


def hinge_sample(rng):
    return {"X": U(rng, 30, 80), "Y": U(rng, 20, 50), "t": U(rng, 1.5, 4), "knuckle_r": U(rng, 2.5, 5),
            "holes": I(rng, 2, 4), "hole_r": U(rng, 1.2, 2.5)}


def hinge_build(p):
    X, Y, t, kr = p["X"], p["Y"], p["t"], p["knuckle_r"]
    s = cq.Workplane().add(box(X, Y, t)).union(cq.Workplane().add(cyl(kr, X, (0, 0, kr), (1, 0, 0))))
    s = s.cut(cq.Workplane().add(cyl(kr * 0.45, X + 2, (-1, 0, kr), (1, 0, 0))))
    k = p["holes"]
    s = s.cut(cq.Workplane().add([cyl(p["hole_r"], t + 2, (X * (i + 1) / (k + 1), Y * 0.6, -1))
                                   for i in range(k)]).combine())
    return solid(s.clean())


def pillow_block_sample(rng):
    return {"L": U(rng, 50, 120), "W": U(rng, 20, 40), "H": U(rng, 8, 15), "R": U(rng, 10, 25),
            "bore_frac": U(rng, 0.4, 0.6), "hole_r": U(rng, 2, 4.5)}


def pillow_block_build(p):
    L, W, H, R = p["L"], p["W"], p["H"], min(p["R"], p["L"] / 3)
    s = cq.Workplane().add(box(L, W, H, (-L / 2, -W / 2, 0)))
    s = s.union(cq.Workplane().add(cyl(R, W, (0, -W / 2, H + R * 0.6), (0, 1, 0))))
    s = s.union(cq.Workplane().add(box(2 * R, W, R * 0.6, (-R, -W / 2, H))))
    s = s.cut(cq.Workplane().add(cyl(R * p["bore_frac"], W + 2, (0, -W / 2 - 1, H + R * 0.6), (0, 1, 0))))
    xs = (L / 2 + R) / 2
    s = s.cut(cq.Workplane().add([cyl(p["hole_r"], H + 2, (sx * xs, 0, -1)) for sx in (-1, 1)]).combine())
    return solid(s.clean())


def collar_sample(rng):
    R = U(rng, 10, 30)
    return {"R": R, "r": round(U(rng, 0.45, 0.65) * R, 2), "t": round(U(rng, 0.4, 0.8) * R, 2),
            "slit": round(U(rng, 0.05, 0.1) * R, 2), "screw_r": round(U(rng, 0.08, 0.12) * R, 2)}


def collar_build(p):
    R, r, t = p["R"], p["r"], p["t"]
    s = cq.Workplane().circle(R).circle(r).extrude(t)
    s = s.cut(cq.Workplane().add(box(R, p["slit"], t + 2, (0, -p["slit"] / 2, -1))))
    s = s.cut(cq.Workplane().add(cyl(p["screw_r"], 2 * R, ((R + r) / 2, -R, t / 2), (0, 1, 0))))
    return solid(s.clean())


def ribbed_plate_sample(rng):
    return {"X": U(rng, 60, 150), "Y": U(rng, 40, 100), "t": U(rng, 2, 5), "ribs": I(rng, 2, 6),
            "rib_h": U(rng, 4, 15), "rib_t": U(rng, 1.5, 4)}


def ribbed_plate_build(p):
    X, Y, t = p["X"], p["Y"], p["t"]
    s = cq.Workplane().add(box(X, Y, t))
    k = p["ribs"]
    ribs = [box(X, p["rib_t"], p["rib_h"], (0, Y * (i + 1) / (k + 1) - p["rib_t"] / 2, t)) for i in range(k)]
    return solid(s.union(cq.Workplane().add(ribs).combine()).clean())


def cam_sample(rng):
    R = U(rng, 15, 40)
    return {"R": R, "t": U(rng, 4, 12), "ecc": round(U(rng, 0.15, 0.4) * R, 2),
            "bore": round(U(rng, 0.12, 0.22) * R, 2), "lobe": B(rng, 0.5)}


def cam_build(p):
    R = p["R"]
    s = cq.Workplane().circle(R).extrude(p["t"])
    if p["lobe"]:
        s = s.union(cq.Workplane().add(cyl(R * 0.5, p["t"], (R * 0.7, 0, 0))))
    s = s.cut(cq.Workplane().add(cyl(p["bore"], p["t"] + 2, (-p["ecc"], 0, -1))))
    return solid(s.clean())


def z_bracket_sample(rng):
    return {"a": U(rng, 15, 40), "h": U(rng, 15, 50), "b": U(rng, 15, 40), "w": U(rng, 15, 40),
            "t": U(rng, 2, 5), "hole_r": U(rng, 1.5, 3.5)}


def z_bracket_build(p):
    a, h, b, w, t = p["a"], p["h"], p["b"], p["w"], p["t"]
    s = cq.Workplane("XZ").polyline([(0, 0), (a, 0), (a, h), (a + b, h), (a + b, h + t), (a - t, h + t),
                                     (a - t, t), (0, t)]).close().extrude(-w)
    s = s.cut(cq.Workplane().add([cyl(p["hole_r"], t + 2, (a / 2 - t / 2, w / 2, -1)),
                                  cyl(p["hole_r"], t + 2, (a + b / 2, w / 2, h - 1))]).combine())
    return solid(s.clean())


TEMPLATES = {
    "flange": (flange_sample, flange_build),
    "washer": (washer_sample, washer_build),
    "l_bracket": (l_bracket_sample, l_bracket_build),
    "u_channel": (u_channel_sample, u_channel_build),
    "hole_plate": (hole_plate_sample, hole_plate_build),
    "pocket_plate": (pocket_plate_sample, pocket_plate_build),
    "shaft": (shaft_sample, shaft_build),
    "pulley": (pulley_sample, pulley_build),
    "gear": (gear_sample, gear_build),
    "hex_nut": (hex_nut_sample, hex_nut_build),
    "bolt": (bolt_sample, bolt_build),
    "housing": (housing_sample, housing_build),
    "lid": (lid_sample, lid_build),
    "profile": (profile_sample, profile_build),
    "tube": (tube_sample, tube_build),
    "knob": (knob_sample, knob_build),
    "hinge": (hinge_sample, hinge_build),
    "pillow_block": (pillow_block_sample, pillow_block_build),
    "collar": (collar_sample, collar_build),
    "ribbed_plate": (ribbed_plate_sample, ribbed_plate_build),
    "cam": (cam_sample, cam_build),
    "z_bracket": (z_bracket_sample, z_bracket_build),
}
