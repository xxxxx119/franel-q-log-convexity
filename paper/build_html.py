#!/usr/bin/env python3
"""Build the standalone HTML companion from the LaTeX manuscript.

Requires pandoc and Python lxml.  No network resources are used by the HTML.
Run: python paper/build_html.py
Optionally pass --aux PATH to check equation numbering against a LaTeX build.
"""

from __future__ import annotations

import argparse
import re
import subprocess
from pathlib import Path

from lxml import etree, html


CSS = r"""
:root { color-scheme: light; }
html { background: #f5f5f2; color: #17232b; scroll-behavior: smooth; }
body { box-sizing: border-box; max-width: 1060px; margin: 32px auto;
  padding: 58px 64px 64px; background: #fff; line-height: 1.6;
  font-family: Georgia, "Times New Roman", serif; font-size: 17px;
  box-shadow: 0 2px 18px #17232b0d; overflow-wrap: break-word; }
header { text-align: center; margin-bottom: 2.8em; }
h1 { font-size: 2.05rem; font-weight: normal; line-height: 1.2;
  margin: 0 0 .35em; letter-spacing: -.025em; }
.subtitle { font-size: 1.22rem; margin: .3em 0 1.4em; }
.author, .date { margin: .4em 0; }
.date { color: #4a5962; font-size: .95rem; }
.abstract { text-align: left; margin: 2.4em 0 0; padding: 1.1em 1.4em;
  background: #f5f7f8; border-left: 3px solid #597784; font-size: .96em; }
.abstract-title { font-weight: bold; margin-bottom: .5em; }
.abstract p { margin: 0; }
h2 { font-size: 1.45rem; margin: 2.1em 0 .8em; line-height: 1.3;
  border-bottom: 1px solid #dbe1e4; padding-bottom: .35em; }
h3 { font-size: 1.13rem; margin: 1.6em 0 .7em; }
p { margin: .8em 0; }
a { color: #225c78; text-decoration-thickness: .06em;
  text-underline-offset: .15em; }
a:hover { color: #0a3143; }
code, pre { font-family: "DejaVu Sans Mono", Consolas, monospace; }
code { font-size: .85em; overflow-wrap: anywhere; }
pre { padding: .9em 1.2em; background: #f3f5f6; border: 1px solid #e2e7e9;
  font-size: .87em; overflow-x: auto; }
pre code { font-size: inherit; }
.theorem { margin: 1.4em 0; padding: .6em 1.25em;
  border: 1px solid #a3b7c0; background: #f8fbfc; }
.theorem em { font-style: normal; }
.math-display { display: grid; grid-template-columns: minmax(0, 1fr) auto;
  align-items: center; gap: .8em; overflow-x: auto; margin: 1em 0;
  padding: .2em 0; break-inside: avoid; }
.math-display math { min-width: max-content; margin: 0 auto; }
.math-display.aligned, .math-display.unnumbered { display: block; }
.equation-number { white-space: nowrap; font-variant-numeric: tabular-nums;
  align-self: center; font-size: .9em; padding-left: .4em; }
mtd.equation-number { padding-left: 2em; }
math { font-family: "Latin Modern Math", "STIX Two Math", "Cambria Math", math; }
math[display="inline"] { font-size: 1em; }
[id] { scroll-margin-top: 1.25em; }
table { border-collapse: collapse; margin: 1.5em auto; font-size: .92em;
  max-width: 100%; line-height: 1.45; }
th, td { padding: .3em .65em; vertical-align: top; }
thead { border-top: 1.5px solid #42545e; border-bottom: 1px solid #9cabb3; }
tbody { border-bottom: 1.5px solid #42545e; }
tbody tr:nth-child(even) { background: #f8f9fa; }
.table-wrap { display: block; max-width: 100%; overflow-x: auto; }
.thebibliography p { padding-left: 1.8em; text-indent: -1.8em; font-size: .95em; }
@media (max-width: 760px) {
  html { background: #fff; }
  body { margin: 0; padding: 30px 20px 45px; box-shadow: none; font-size: 16px; }
  h1 { font-size: 1.8rem; }
  .subtitle { font-size: 1.1rem; }
  .abstract { padding: 1em; }
  .theorem { padding: .5em .8em; }
  .math-display { font-size: .94em; }
  table { font-size: .86em; }
}
@media print {
  html { background: #fff; }
  body { max-width: none; margin: 0; padding: 0; box-shadow: none; font-size: 10pt; }
  h2, h3 { break-after: avoid; }
  p { orphans: 3; widows: 3; }
  a { color: inherit; text-decoration: none; }
  .abstract, .theorem { background: #fff; }
}
"""


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--aux", type=Path)
    args = parser.parse_args()
    here = Path(__file__).resolve().parent
    source = here / "franel_q_log_convexity.tex"
    target = source.with_suffix(".html")
    tex = source.read_text()
    raw = subprocess.check_output([
        "pandoc", "--from=latex", "--to=html5", "--standalone", "--mathml",
        "--metadata=lang:en", str(source),
    ], text=True)
    doc = html.document_fromstring(raw)
    head = doc.find("head")
    for old_style in head.findall("style"):
        head.remove(old_style)
    style = etree.SubElement(head, "style")
    style.text = CSS
    head.find("title").text = "Coefficient positivity for cubic Franel polynomials | xxxxx119"
    header = doc.xpath('//header[@id="title-block-header"]')[0]
    title = header.find("h1")
    br = title.find("br")
    subtitle = etree.Element("p", {"class": "subtitle"})
    subtitle.text = (br.tail or "").strip()
    br.tail = None
    title.remove(br)
    title.text = " ".join((title.text or "").split())
    title.addnext(subtitle)

    # The display order is shared by the source and pandoc's MathML output.
    display_pattern = r"\\begin\{(equation|align)\}(.*?)\\end\{\1\}|\\\[(.*?)\\\]"
    source_displays = list(re.finditer(display_pattern, tex, re.S))
    math_displays = doc.xpath('//math[@display="block"]')
    if len(source_displays) != len(math_displays):
        raise ValueError("Source and HTML display counts differ")
    labels: dict[str, str] = {"thm:main": "1"}
    equation_number = 0
    for source_display, math in zip(source_displays, math_displays):
        kind = source_display.group(1)
        body = source_display.group(2) if kind else source_display.group(3)
        wrapper = etree.Element("span", {"class": "math-display"})
        parent = math.getparent()
        index = parent.index(math)
        wrapper.tail, math.tail = math.tail, None
        parent.remove(math)
        parent.insert(index, wrapper)
        wrapper.append(math)
        if kind == "align":
            wrapper.set("class", "math-display aligned")
            rows = [row for row in re.split(r"\\\\(?:\[[^]]*\])?", body) if row.strip()]
            math_rows = math.xpath("./semantics/mtable/mtr")
            if len(rows) != len(math_rows):
                raise ValueError("Source and MathML alignment row counts differ")
            for row, math_row in zip(rows, math_rows):
                if re.search(r"\\(?:notag|nonumber)\b", row):
                    continue
                equation_number += 1
                for label in re.findall(r"\\label\{([^}]+)\}", row):
                    labels[label] = str(equation_number)
                    math_row.set("id", label)
                td = etree.SubElement(math_row, "mtd", {
                    "class": "equation-number", "columnalign": "right",
                })
                etree.SubElement(td, "mtext").text = f"({equation_number})"
        elif kind == "equation":
            equation_number += 1
            for label in re.findall(r"\\label\{([^}]+)\}", body):
                labels[label] = str(equation_number)
                wrapper.set("id", label)
            etree.SubElement(wrapper, "span", {"class": "equation-number"}).text = f"({equation_number})"
        else:
            wrapper.set("class", "math-display unnumbered")

    section_no = 0
    subsection_no = 0
    for heading in doc.xpath("//h1|//h2"):
        if heading is title:
            continue
        if heading.tag == "h1":
            heading.tag = "h2"
            if "unnumbered" not in heading.get("class", "").split():
                section_no += 1
                subsection_no = 0
                heading.text = f"{section_no}  " + (heading.text or "")
                if heading.get("id"):
                    labels[heading.get("id")] = str(section_no)
        else:
            heading.tag = "h3"
            subsection_no += 1
            heading.text = f"{section_no}.{subsection_no}  " + (heading.text or "")
    for link in doc.xpath('//*[@data-reference]'):
        label = link.get("data-reference")
        if label not in labels:
            raise ValueError(f"Unresolved cross-reference: {label}")
        link.text = (f"({labels[label]})" if link.get("data-reference-type") == "eqref"
                     else labels[label])

    bibkeys = re.findall(r"\\bibitem\{([^}]+)\}", tex)
    bibliography = doc.xpath('//div[@class="thebibliography"]')[0]
    entries = bibliography.findall("p")
    if len(entries) != len(bibkeys):
        raise ValueError("Bibliography entry count differs")
    # Pandoc exposes the width argument of thebibliography as a leading span.
    width_marker = entries[0].find("span")
    if width_marker is not None and "".join(width_marker.itertext()).strip() == "9":
        entries[0].text = (entries[0].text or "") + (width_marker.tail or "")
        entries[0].remove(width_marker)
    bibnumbers = {}
    for i, (key, entry) in enumerate(zip(bibkeys, entries), 1):
        bibnumbers[key] = i
        entry.set("id", f"ref-{key}")
        entry.text = f"[{i}] " + (entry.text or "").lstrip()
    references_heading = etree.Element("h2", id="references")
    references_heading.text = "References"
    bibliography.addprevious(references_heading)
    for citation in doc.xpath('//span[@data-cites]'):
        keys = citation.get("data-cites").split()
        for i, key in enumerate(keys):
            if i:
                citation[-1].tail = ", "
            etree.SubElement(citation, "a", href=f"#ref-{key}").text = f"[{bibnumbers[key]}]"

    for table in doc.xpath("//table"):
        wrapper = etree.Element("div", {"class": "table-wrap"})
        table.addprevious(wrapper)
        wrapper.append(table)

    if args.aux:
        auxlabels = dict(re.findall(r"\\newlabel\{([^}]+)\}\{\{([^}]+)\}", args.aux.read_text()))
        for key, number in auxlabels.items():
            if key.startswith("eq:") and labels.get(key) != number:
                raise ValueError(f"Equation number differs from PDF: {key}")
    ids = doc.xpath("//*[@id]/@id")
    if len(set(ids)) != len(ids):
        raise ValueError("Duplicate HTML anchor")
    for href in doc.xpath('//a[starts-with(@href,"#")]/@href'):
        if href[1:] not in ids:
            raise ValueError(f"Unresolved HTML target: {href}")
    target.write_text("<!DOCTYPE html>\n" + html.tostring(doc, encoding="unicode", method="html"))
    print(f"Wrote {target}: {len(math_displays)} displays; {equation_number} equation numbers; all references resolved.")


if __name__ == "__main__":
    main()
