# Readable paper

[日本語論文（全文）](franel_q_log_convexity_ja.md) · [日本語README](../README_JP.md) · [日本語の再現手順](../REPRODUCE_JP.md) · [English README](../README.md)

The PDF is the typeset reference version (7 pages). The HTML is a standalone MathML rendering that does not load external scripts or fonts. The LaTeX source contains the full mathematical proof.

The complete Japanese translation is available as [GitHub-readable Markdown](franel_q_log_convexity_ja.md). It was added to GitHub on 1 December 2026 after the `public-v1` release and translates the released English paper. The [archival DOI](https://doi.org/10.5281/zenodo.24703522) identifies the original release containing the English paper.

## Regenerate the PDF

With a complete TeX Live installation providing the packages used in the source, run from this directory:

```sh
pdflatex -interaction=nonstopmode -halt-on-error franel_q_log_convexity.tex
pdflatex -interaction=nonstopmode -halt-on-error franel_q_log_convexity.tex
```

## Regenerate the HTML

Install Pandoc and Python's `lxml` package. After generating the PDF and its auxiliary file, run from this directory:

```sh
python build_html.py --aux franel_q_log_convexity.aux
```

The auxiliary-file option checks all generated equation numbers against the LaTeX build. The script also checks internal references. It can be run without the option when the auxiliary file is unavailable.

## Publication check

Every page of the released PDF was rendered and visually inspected. The final LaTeX build had no warnings, overfull boxes, or underfull boxes. The HTML's 36 numbered mathematical displays, internal links, and bibliography were checked structurally against the PDF source. A browser rendering check of the HTML was not available in the preparation environment; the inspected PDF remains the reference rendering.
