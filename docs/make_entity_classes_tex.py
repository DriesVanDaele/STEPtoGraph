"""Generate docs/entity_classes.tex from entity_classes.csv and corpus counts.

    swipl --stack-limit=8g docs/corpus_class_counts.pl -- docs/corpus_class_counts.csv FILE...
    python3 docs/make_entity_classes_tex.py
    latexmk -pdf -cd docs/entity_classes.tex
"""

import csv
from collections import defaultdict
from datetime import date
from pathlib import Path

DOCS = Path(__file__).resolve().parent
REPO = DOCS.parent

#   class -> (title, what it holds, main source in ISO 10303, relevance note)
CLASSES = {
    "topology": ("Topology / solid model",
                 "B-rep structure: vertices, edges, loops, faces, shells, solids; wireframe and surface models",
                 "Part 42 topology and geometric model",
                 "the shape's structure; core for any shape similarity"),
    "surface_geometry": ("Surface geometry",
                         "carrier surfaces of faces: planes, cylinders, cones, tori, B-splines, sweeps",
                         "Part 42 geometry",
                         "surface types carry feature-like meaning (a cylinder is a hole or shaft); parameters such as radii are design dimensions"),
    "curve_geometry": ("Curve geometry",
                       "carrier curves of edges: lines, circles, ellipses, B-splines, surface curves",
                       "Part 42 geometry",
                       "as for surfaces"),
    "positioning": ("Positioning",
                    "points, directions, vectors, axis placements, transformation operators",
                    "Part 42 geometry",
                    "almost pure numbers (coordinates); candidates to fold into their parent as features"),
    "tessellation": ("Tessellated geometry",
                     "triangulated faces, shells and coordinate lists (AP242)",
                     "Part 42 tessellated geometry",
                     "a mesh copy of the shape or of annotations"),
    "representation": ("Representation containers",
                       "representations, their contexts and relationships, mapped items",
                       "Part 43 representation; AICs",
                       "glue between product and shape; also where units and precision attach"),
    "product": ("Product structure and identity",
                "products, versions, definitions, categories, application contexts",
                "Part 41 product definition",
                "identity and naming; mostly not shape, names may be company specific"),
    "assembly": ("Assembly structure",
                 "component usages and their placements",
                 "Part 44 product structure",
                 "how parts combine; relevant for assembly-level similarity"),
    "units": ("Units and precision",
              "SI and converted units, measures with units, uncertainty",
              "Part 41 measure",
              "needed to interpret numbers (mm vs inch), not structure"),
    "presentation": ("Visual presentation",
                     "colours, surface and curve styles, layers, invisibility",
                     "Part 46 visual presentation",
                     "appearance only; exporter and company dependent"),
    "views": ("Views and draughting",
              "camera models, view volumes, saved views, draughting models",
              "Part 46; AP242",
              "viewing set-up, rarely shape relevant"),
    "admin": ("Administrative metadata",
              "people, organisations, approvals, dates, security, documents, their assignments",
              "Part 41 management resources; AP203/AP214 assignments",
              "company and workflow specific; main place for confidential metadata"),
    "pmi": ("Design intent / PMI",
            "dimensions, tolerances, datums, shape aspects, annotations",
            "Part 47 shape tolerance; AP242",
            "explicit design intent; possibly highly relevant for designers"),
    "properties": ("Properties and material",
                   "property definitions, material designations, measured values (e.g. mass, volume)",
                   "Part 41 product property; Part 45 material",
                   "functional information beyond geometry"),
}
GEOMETRIC = {"positioning", "curve_geometry", "surface_geometry"}


def tex(s):
    return (str(s).replace("\\", r"\textbackslash{}").replace("_", r"\_")
            .replace("&", r"\&").replace("%", r"\%").replace("#", r"\#"))


def main():
    rows = list(csv.DictReader(open(REPO / "entity_classes.csv")))
    counts = defaultdict(dict)
    for r in csv.DictReader(open(DOCS / "corpus_class_counts.csv")):
        counts[r["kind"]][r["name"]] = int(r["count"])
    n_files = counts["files"]["all"]
    by_class = defaultdict(list)
    for r in rows:
        for c in filter(None, r["classes"].split("|")):
            by_class[c].append(r["entity"])

    def examples(c):
        seen = sorted((t for t in by_class[c] if counts["type"].get(t)),
                      key=lambda t: -counts["type"][t])
        names = seen[:4] or by_class[c][:3]
        return ", ".join(r"\texttt{" + tex(t).replace(r"\_", r"\_\allowbreak{}") + "}" for t in names) + ("" if seen else r" \emph{(not in corpus)}")

    n = counts["instances"]["all"]

    def pct(k):
        if k == 0:
            return "0"
        v = 100 * k / n
        return r"$<$0.1\,\%" if v < 0.05 else f"{v:.1f}\\,\\%"

    out = []
    w = out.append
    w(r"""\documentclass[10pt,a4paper]{article}
\usepackage[margin=2cm,landscape]{geometry}
\usepackage[T1]{fontenc}
\usepackage{lmodern}
\usepackage{booktabs,longtable,tabularx,array}
\usepackage[hidelinks]{hyperref}
\setlength{\parindent}{0pt}\setlength{\parskip}{4pt}
\renewcommand{\arraystretch}{1.15}
\title{Classes of STEP (ISO 10303-21) entity types\\\large for filtering CAD entity graphs}
\date{""" + date.today().isoformat() + r"""}
\begin{document}
\maketitle

\section*{Purpose}
Graphs built from STEP files mix the shape of a part with styling, viewing set-up,
product and company metadata. To study similarity measures between CAD models, every
entity type is assigned one or more \emph{classes}, so that parts of the graph can be
left out or weighted, by domain knowledge or by training. The assignment follows the
structure of ISO~10303 itself: each entity type is defined in an integrated resource
(Part~41 product description and support, Part~42 geometry and topology, Part~43
representation, Part~44 product structure, Part~45 material, Part~46 visual
presentation, Part~47 shape tolerance) or in an application protocol (AP203, AP214,
AP242). The machine-readable table is \texttt{entity\_classes.csv}; this document is
generated from it.

\section*{Classes by entity type}
Shares are over the """ + f"{n:,}" + r""" entity instances of the """ + str(n_files) + r""" files in
\texttt{test\_corpus} (ABC and Fusion~360 exports). \emph{By type}: instances whose type has
the class. \emph{By context}: instances used in that context (see below); geometric
primitives take the context of what uses them, so the topology context includes the
points and curves of the solid. Classes overlap, so shares need not sum to 100\,\%.

\begin{longtable}{>{\raggedright}p{3.2cm} >{\raggedright}p{5.6cm} >{\raggedright}p{3.6cm} >{\raggedright}p{6.6cm} r r}
\toprule
Class & Holds & Main STEP source & Most frequent in corpus & By type & By context\\
\midrule\endhead
""")
    for c, (title, holds, source, _) in CLASSES.items():
        ctx = "--" if c in GEOMETRIC else pct(counts["context"].get(c, 0))
        w(rf"\textbf{{{tex(title)}}}\newline\texttt{{{tex(c)}}} & {tex(holds)} & {tex(source)} & "
          rf"{examples(c)} & {pct(counts['class'].get(c, 0))} & {ctx}\\[2pt]")
    unc = counts["class"].get("unclassified", 0)
    w(r"\bottomrule\end{longtable}")
    w(r"Instances of unknown types: " + (f"{unc}" if unc else "none") + r" in the corpus. "
      r"Administrative metadata, PMI, assemblies, properties and tessellation do not occur in this "
      r"corpus (clean ABC/Fusion~360 exports); industrial exports usually contain them, so their "
      r"entries come from the standard rather than from observed data.")

    w(r"""
\section*{Relevance (indicative)}
\begin{tabularx}{\linewidth}{>{\raggedright}p{4cm} X}
\toprule Class & Why it may matter or not \\ \midrule""")
    for c, (title, _, _, note) in CLASSES.items():
        w(rf"{tex(title)} & {tex(note)}\\")
    w(r"""\bottomrule\end{tabularx}

\section*{Overlap and context}
\begin{itemize}
\item \textbf{Overlap by type.} Some types belong to several classes, e.g.\
\texttt{SHAPE\_DEFINITION\_REPRESENTATION} (product, representation),
\texttt{NEXT\_ASSEMBLY\_USAGE\_OCCURRENCE} (product, assembly),
\texttt{SHAPE\_ASPECT} (PMI, product), \texttt{ANNOTATION\_OCCURRENCE} (PMI, presentation).
Complex instances get the union of the classes of their components.
\item \textbf{Context by use.} Geometric primitives (classes positioning, curve geometry,
surface geometry) have no role of their own: a \texttt{CARTESIAN\_POINT} can be a vertex of the
solid, the position of a camera or the anchor of an annotation. Each instance therefore also
gets a \emph{context}: non-geometric instances are their own context; geometric ones inherit the
union of the contexts of the instances that reference them, transitively.
\item \textbf{Assignments do not pass context on.} Entities such as \texttt{STYLED\_ITEM},
\texttt{PRESENTATION\_LAYER\_ASSIGNMENT} or \texttt{APPLIED\_*\_ASSIGNMENT} point at the thing they
annotate rather than use it (column \texttt{propagates = no}).
\item \textbf{Filtering.} Dropping a set of classes removes an instance if one of its classes is in
the set, or if its whole context is. Dropping presentation thus removes styling and geometry used
only for styling, but keeps geometry shared with the shape. Keeping a set of classes drops all
others. Command line: \texttt{swipl step2graph\_cli.pl -{}-drop=presentation,views FILE.step OUT.json};
\texttt{-{}-summary} prints the counts per type, class and context of a file.
\end{itemize}

\section*{Attribute kinds (orthogonal to classes)}
\begin{tabularx}{\linewidth}{>{\raggedright}p{4cm} >{\raggedright}p{5cm} X}
\toprule Attribute kind & Carries & Relevance \\ \midrule
References & structure (the graph) & topology-level similarity \\
Enumerations, booleans & orientation, sense, flags & topology relevant, cheap \\
Numbers & dimensions, positions, radii & parameter-level similarity (``which variant'') \\
Strings & names, descriptions & mostly company metadata, sometimes meaningful names \\
\bottomrule\end{tabularx}

\section*{Caveats}
The assignment was made by hand following the integrated-resource structure of ISO~10303 and
should be validated against the EXPRESS long-form schemas of the application protocols used.
The \emph{source} column names the part that defines the entity as far as known; AIC denotes an
application interpreted construct. Relevance depends on the application; the classes are meant
as switches whose effect is measured (for instance with \texttt{simbench}), not as a fixed filter.

\newpage
\section*{Appendix: all entity types}
Entity types with their classes, source and whether they pass context on.
Count: instances in the corpus (components of complex instances counted separately).

\begin{longtable}{>{\raggedright}p{8.2cm} >{\raggedright}p{4.6cm} >{\raggedright}p{6.8cm} c r}
\toprule Entity type & Classes & Source & Passes context & Count\\ \midrule\endhead""")
    for r in sorted(rows, key=lambda r: (r["classes"].split("|")[0] or "~", r["entity"])):
        cnt = counts["type"].get(r["entity"], 0)
        w(rf"\texttt{{{tex(r['entity'])}}} & {tex(r['classes'].replace('|', ', ')) or r'\emph{neutral}'} & "
          rf"{tex(r['source'])} & {r['propagates']} & {cnt if cnt else ''}\\")
    w(r"\bottomrule\end{longtable}")
    w(r"\end{document}")
    (DOCS / "entity_classes.tex").write_text("\n".join(out) + "\n")
    print(f"wrote {DOCS / 'entity_classes.tex'}")


if __name__ == "__main__":
    main()
