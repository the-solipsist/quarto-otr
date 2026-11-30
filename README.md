# Open Technology Research (OTR) Symposium — Quarto Extension & Typst Template

A Quarto extension providing proceedings paper and slide templates for the **Open Technology Research (OTR) Symposium** (hosted by OpenForum Europe):

- **`otr-typst`** — Typst PDF template mirroring the official OTR Symposium Conference Proceedings Word template (A4 layout, Raleway typography, OTR logo, first-page and running headers/footers, normalized Quarto `author`/`affiliations` schema with ORCID icons and corresponding-author markers).
- **`otr-docx`** — Word (`.docx`) proceedings format using a styled reference document (`otr-proceedings-reference.docx`) and Lua filter (`otr-proceedings.lua`) for Orvium/proceedings submission.
- **`otr-revealjs`** — Reveal.js presentation theme (`otr.scss` + `otr-assets.scss`) matching the official OTR Symposium slide deck layouts.

## Installation

Install the extension into an existing Quarto project:

```bash
quarto add the-solipsist/quarto-otr
```

Or scaffold a new project from the template:

```bash
quarto use template the-solipsist/quarto-otr
```

## Usage

### Proceedings Paper (`otr-typst` and `otr-docx`)

See [`template.qmd`](template.qmd) for a complete example using Quarto's normalized `author` and `affiliations` metadata schema.

Render to both PDF (Typst) and DOCX:

```bash
quarto render template.qmd --to otr-typst,otr-docx
```

Or render a single target:

```bash
quarto render template.qmd --to otr-typst
quarto render template.qmd --to otr-docx
```

### Presentation Slides (`otr-revealjs`)

See [`template-slides.qmd`](template-slides.qmd) for all available slide layout classes (`.toc`, `.section-green`, `.section-pink`, `.section-purple`, `.orbs`, `.heading-orb`, `.orbs-alt`, `.feature-left`, `.feature-right`, `.overview`, `.panel-left`, `.panel-right`).

```bash
quarto render template-slides.qmd --to otr-revealjs
```

### Standalone Typst Usage

`_extensions/otr/typst-template.typ` exports the `#otr-proceedings(...)` function and can also be imported directly in standalone Typst projects without Quarto.

## Requirements

- [Quarto](https://quarto.org/) `>= 1.4.0`
- **Raleway** font installed on your system (for Typst PDF rendering; embedded automatically in `otr-proceedings-reference.docx`).

## Rebuilding Assets

The extension ships with pre-built assets so no build step is needed. If you have updated organiser source templates, helper scripts are included under `_extensions/otr/`:

- `build-assets.py` — regenerates `otr-assets.scss` from the source `.pptx` slide template (requires Pillow with WebP support).
- `build-proceedings-docx.py` — regenerates `otr-proceedings-reference.docx` and `otr-proceedings-logo.png` from the source proceedings `.docx` template.

## License

Code and templates are released under the [MIT License](LICENSE). OTR Symposium logos and brand assets remain the property of OpenForum Europe / Open Technology Research.
