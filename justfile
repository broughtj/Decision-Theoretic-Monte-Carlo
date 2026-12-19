# Targets for the project's planning document, plan.qmd, and for any other Quarto
# note written beside it. The formats and the bibliography are set once, in
# _quarto.yml, and the rendered files are written beside the source.
#
#   just render             plan.qmd to HTML and PDF
#   just open               render the HTML and open it
#   just todo               what is still unwritten
#   just doc=reading pdf    another note, reading.qmd, to PDF
#
# `just` does not check timestamps: every recipe renders again.

doc := "plan"        # the document, without .qmd

# List the targets (also what a bare `just` does)
help:
    @just --list --unsorted

# Render to HTML and PDF
render: html pdf

# Render to HTML
html:
    quarto render {{doc}}.qmd --to html

# Render to PDF (xelatex)
pdf:
    quarto render {{doc}}.qmd --to pdf

# Render to HTML and open the result
open: html
    open {{doc}}.html

# Live preview in the browser, rebuilt on every save (Ctrl-C to stop)
preview:
    quarto preview {{doc}}.qmd --to html

# List what is still unwritten: the paragraphs that begin with a bold TODO
todo:
    @grep -n '^\*\*TODO' {{doc}}.qmd || echo "No TODO markers left."

# List the status lines of sections that are still a proposal and not yet confirmed
unconfirmed:
    @grep -n '^\*Status:.*unconfirmed' {{doc}}.qmd || echo "Nothing unconfirmed."

# Check that every @citekey resolves in biblio.bib (cross-references such as @sec-x are skipped)
citecheck:
    #!/usr/bin/env bash
    set -euo pipefail
    tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
    { grep -ohE '(^|[^[:alnum:]._-])@[A-Za-z][A-Za-z0-9_:-]+' {{doc}}.qmd || true; } \
      | sed 's/^.*@//' | grep -vE '^(tbl|fig|sec|eq|lst|thm|lem|def)-' | sort -u > "$tmp/cited"
    grep -oE '^@[A-Za-z]+\{[^,]+' biblio.bib | sed 's/^@[A-Za-z]*{//' | sort -u > "$tmp/keys"
    missing="$(comm -23 "$tmp/cited" "$tmp/keys")"
    if [ -n "$missing" ]; then echo "Cited but missing from biblio.bib:"; echo "$missing"; exit 1; fi
    echo "All $(wc -l < "$tmp/cited" | tr -d ' ') cited keys resolve in biblio.bib."

# Word count of the text
wc:
    @quarto pandoc {{doc}}.qmd -f markdown -t plain | wc -w

# Remove the rendered files and Quarto's cache
clean:
    rm -rf {{doc}}.html {{doc}}.pdf {{doc}}.tex {{doc}}_files/ .quarto/
