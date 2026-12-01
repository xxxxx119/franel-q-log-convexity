# Readable paper

The PDF is the typeset reference version (7 pages). The HTML is a standalone MathML rendering that does not load external scripts or fonts. The LaTeX source contains the full mathematical proof.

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
