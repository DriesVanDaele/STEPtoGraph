"""Minimal STEP (ISO 10303-21) text rewriting, used to generate test variants.

Works on the raw text: the DATA section is split into instance statements,
skipping over strings, binaries and comments, so a '#' or ';' inside a string
is never mistaken for a reference or a terminator.
"""

import random
import re
from dataclasses import dataclass, field

TOKEN = re.compile(r"'(?:[^']|'')*'|\"[0-9A-Fa-f]*\"|/\*.*?\*/|#\d+|;", re.S)
INSTANCE = re.compile(r"\s*#(\d+)\s*=\s*(.*)", re.S)
TYPE_NAME = re.compile(r"\(?\s*(!?[A-Za-z_][A-Za-z0-9_]*)")
DATA_START = re.compile(r"^\s*DATA\b[^;]*;", re.M)
COMMENT = re.compile(r"/\*.*?\*/", re.S)
POINT = re.compile(r"(CARTESIAN_POINT\s*\(\s*'(?:[^']|'')*'\s*,\s*\()([^()]*)(\))")


@dataclass
class Instance:
    id: int
    body: str                          # text after "#id =", without ';'
    type: str = ""
    refs: list = field(default_factory=list)


@dataclass
class StepText:
    header: str                        # everything up to and including "DATA;"
    instances: list
    trailer: str                       # "ENDSEC;" ... "END-ISO-10303-21;"

    def render(self):
        body = "".join(f"#{i.id}={i.body.strip()};\n" for i in self.instances)
        return self.header.rstrip() + "\n" + body + self.trailer.lstrip()


def parse(text):
    m = DATA_START.search(text)
    if not m:
        raise ValueError("no DATA section")
    header, pos, instances = text[:m.end()], m.end(), []
    start = pos
    for tok in TOKEN.finditer(text, pos):
        if tok.group() != ";":
            continue
        raw = text[start:tok.start()]
        start = tok.end()
        stmt = COMMENT.sub(" ", raw)
        im = INSTANCE.match(stmt)
        if not im:                      # first statement that is no instance: ENDSEC
            return StepText(header, instances, text[tok.start() - len(raw):])
        body = im.group(2)
        tm = TYPE_NAME.match(body)
        refs = [int(t.group()[1:]) for t in TOKEN.finditer(body) if t.group()[0] == "#"]
        instances.append(Instance(int(im.group(1)), body, tm.group(1).upper() if tm else "", refs))
    raise ValueError("unterminated DATA section")


def _rewrite_refs(body, mapping):
    return TOKEN.sub(lambda t: f"#{mapping[int(t.group()[1:])]}"
                     if t.group()[0] == "#" else t.group(), body)


def renumber_shuffle(step, rng):
    """Same model, different serialisation: random new ids and random order."""
    ids = [i.id for i in step.instances]
    dangling = sorted({r for i in step.instances for r in i.refs} - set(ids))
    new = rng.sample(range(1, 2 * (len(ids) + len(dangling)) + 1), len(ids) + len(dangling))
    mapping = dict(zip(ids + dangling, new))     # undefined targets stay undefined
    out = [Instance(mapping[i.id], _rewrite_refs(i.body, mapping), i.type,
                    [mapping[r] for r in i.refs]) for i in step.instances]
    rng.shuffle(out)
    return StepText(step.header, out, step.trailer)


def _step_real(v):
    s = repr(float(v)).upper()
    if "." not in s:
        s = s.replace("E", ".E") if "E" in s else s + "."
    return s


def translate(step, offset):
    """Rigid translation: add offset to every 3D CARTESIAN_POINT.

    2D points live in surface parameter space and are left alone. Only safe
    for single-part files (placements of assembly components would move too).
    """
    def shift(m):
        coords = m.group(2).split(",")
        if len(coords) != 3:
            return m.group()
        moved = [_step_real(float(c) + d) for c, d in zip(coords, offset)]
        return m.group(1) + ",".join(moved) + m.group(3)

    out = [Instance(i.id, POINT.sub(shift, i.body) if i.type == "CARTESIAN_POINT" else i.body,
                    i.type, i.refs) for i in step.instances]
    return StepText(step.header, out, step.trailer)


#   Visual presentation (colours, styles, layers): exporters differ in whether
#   and how they write it, but it does not change the shape.
PRESENTATION = {
    "STYLED_ITEM", "OVER_RIDING_STYLED_ITEM", "PRESENTATION_STYLE_ASSIGNMENT",
    "SURFACE_STYLE_USAGE", "SURFACE_SIDE_STYLE", "SURFACE_STYLE_FILL_AREA",
    "FILL_AREA_STYLE", "FILL_AREA_STYLE_COLOUR", "COLOUR_RGB",
    "DRAUGHTING_PRE_DEFINED_COLOUR", "SURFACE_STYLE_TRANSPARENT",
    "SURFACE_STYLE_RENDERING", "SURFACE_STYLE_RENDERING_WITH_PROPERTIES",
    "CURVE_STYLE", "DRAUGHTING_PRE_DEFINED_CURVE_FONT", "PRESENTATION_LAYER_ASSIGNMENT",
    "INVISIBILITY", "MECHANICAL_DESIGN_GEOMETRIC_PRESENTATION_REPRESENTATION",
    "DRAUGHTING_MODEL", "MECHANICAL_DESIGN_AND_DRAUGHTING_RELATIONSHIP",
}


def strip_presentation(step):
    """Remove presentation entities and anything that references them.

    Returns None if nothing would be removed, or if the cascade would reach a
    non-presentation entity (then the shape might change).
    """
    referrers = {}
    for i in step.instances:
        for r in i.refs:
            referrers.setdefault(r, []).append(i.id)
    types = {i.id: i.type for i in step.instances}
    doomed = {i.id for i in step.instances if i.type in PRESENTATION}
    todo = list(doomed)
    while todo:
        for r in referrers.get(todo.pop(), []):
            if r not in doomed:
                if types[r] not in PRESENTATION:
                    return None
                doomed.add(r)
                todo.append(r)
    if not doomed:
        return None
    return StepText(step.header, [i for i in step.instances if i.id not in doomed], step.trailer)
