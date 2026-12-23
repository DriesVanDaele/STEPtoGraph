"""Plain-text view of a STEP file (Part 21), without a CAD kernel (any env).

    python -m canon.stepfile FILE.step         print the summary as JSON

parse(path)    header fields and the DATA section's entities {id: text}, in
               file order, with each entity's type ("A+B" for complex ones)
summary(p)     what the file declares before any interpretation: schema,
               originating system, entity counts by type, length unit,
               modelling uncertainty, product names, presentation (styles,
               colours, layers) and PMI entity counts
refs(text)     the #ids an entity refers to
"""

import json
import re
import sys
from collections import Counter
from pathlib import Path

ENTITY = re.compile(r"#(\d+)\s*=\s*(.*?);\s*(?=#\d+\s*=|ENDSEC\s*;)", re.S)
REF = re.compile(r"#(\d+)")
STRING = re.compile(r"'(?:[^']|'')*'")
PMI_TYPES = ("DIMENSIONAL_SIZE", "DIMENSIONAL_LOCATION", "GEOMETRIC_TOLERANCE", "DATUM",
             "DATUM_FEATURE", "DRAUGHTING_CALLOUT", "ANNOTATION_OCCURRENCE", "TOLERANCE_ZONE",
             "SURFACE_PROFILE_TOLERANCE", "POSITION_TOLERANCE", "FLATNESS_TOLERANCE")


def _type_of(text):
    t = text.strip()
    if t.startswith("("):                         # complex entity: ( A(...) B(...) )
        names, depth, word = [], 0, ""
        for ch in t[1:]:
            if ch == "(":
                if depth == 0 and word.strip():
                    names.append(word.strip())
                depth += 1
                word = ""
            elif ch == ")":
                depth -= 1
                if depth < 0:
                    break
            elif depth == 0:
                word += ch
        return "+".join(names)
    return t.split("(", 1)[0].strip()


def parse(path):
    text = Path(path).read_text(errors="replace")
    head, _, rest = text.partition("DATA;")
    entities, types = {}, {}
    for m in ENTITY.finditer(rest):
        i = int(m.group(1))
        body = " ".join(m.group(2).split())
        entities[i] = body
        types[i] = _type_of(body)
    header = {}
    for key in ("FILE_DESCRIPTION", "FILE_NAME", "FILE_SCHEMA"):
        m = re.search(key + r"\s*\((.*?)\)\s*;", head, re.S)
        if m:
            header[key] = [s[1:-1].replace("''", "'") for s in STRING.findall(m.group(1))]
    return {"header": header, "entities": entities, "types": types}


def refs(text):
    return [int(x) for x in REF.findall(STRING.sub("''", text))]


def unit_name(txt):
    """Name of a named unit entity's text: 'inch', 'millimetre', ... (None if not one)."""
    m = re.search(r"CONVERSION_BASED_UNIT\s*\(\s*'([^']*)'", txt)
    if m:
        return m.group(1).lower()
    m = re.search(r"SI_UNIT\s*\(\s*([.\w$]+)\s*,\s*\.(\w+)\.", txt)
    if m:
        prefix = m.group(1).strip(".").lower()
        return ("" if prefix in ("$", "") else prefix) + m.group(2).lower()
    return None


def _length_unit(p):
    ents, types = p["entities"], p["types"]
    for i, t in types.items():
        if "LENGTH_UNIT" not in t:
            continue
        txt = ents[i]
        m = re.search(r"CONVERSION_BASED_UNIT\s*\(\s*'([^']*)'", txt)
        if m:
            return m.group(1).lower()
        m = re.search(r"SI_UNIT\s*\(\s*([.\w$]+)\s*,\s*\.(\w+)\.", txt)
        if m:
            prefix = m.group(1).strip(".").lower()
            return ("" if prefix in ("$", "") else prefix) + m.group(2).lower()
    return None


def summary(p):
    ents, types = p["entities"], p["types"]
    count = Counter(t for t in types.values())
    unc = []
    for i, t in types.items():
        if t == "UNCERTAINTY_MEASURE_WITH_UNIT":
            m = re.search(r"LENGTH_MEASURE\s*\(\s*([-+0-9.Ee]+)", ents[i])
            if m:
                unc.append(float(m.group(1)))
    products = [STRING.findall(ents[i])[0][1:-1] for i, t in types.items()
                if t == "PRODUCT" and STRING.findall(ents[i])]
    colours = [STRING.findall(ents[i])[0][1:-1] if STRING.findall(ents[i]) else "rgb"
               for i, t in types.items() if t in ("COLOUR_RGB", "DRAUGHTING_PRE_DEFINED_COLOUR")]
    h = p["header"]
    fn = h.get("FILE_NAME", [])
    return {
        "schema": (h.get("FILE_SCHEMA") or [None])[0],
        "description": (h.get("FILE_DESCRIPTION") or [None])[0],
        "file_name": fn[0] if fn else None,
        "originating_system": fn[-2] if len(fn) >= 2 else None,
        "entities": len(ents),
        "types": dict(count.most_common()),
        "length_unit": _length_unit(p),
        "uncertainty": min(unc) if unc else None,
        "products": products,
        "styled_items": sum(n for t, n in count.items() if "STYLED_ITEM" in t),
        "colours": colours,
        "layers": count.get("PRESENTATION_LAYER_ASSIGNMENT", 0),
        "pmi": {t: n for t, n in count.items() if any(k in t for k in PMI_TYPES)},
    }


if __name__ == "__main__":
    print(json.dumps(summary(parse(sys.argv[1])), indent=1))
