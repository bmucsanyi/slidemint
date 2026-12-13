# slidemint

`slidemint` is my Beamer theme for slide decks.

## Requirements

LuaLaTeX, `fontspec`, `unicode-math`, `biblatex` with `biber`, `minted` v3 with
the Catppuccin Pygments styles, `tikz`, and the font families Plus Jakarta Sans,
Roboto Condensed, and MesloLGS NF. The frame titles need the variable fonts of
Roboto Condensed, `RobotoCondensed-VariableFont_wght.ttf` and
`RobotoCondensed-Italic-VariableFont_wght.ttf` (because they're set at weight
350).

## Installation

From the repo root:

```sh
l3build install
```

This installs the theme and `slidemintfonts.sty` into the user TeX tree, where
`kpsewhich beamerthemeslidemint.sty` finds them. For a deck that travels, vendor
the six files into its source.

## Usage

```tex
\documentclass[11pt,aspectratio=169,notheorems]{beamer}
\usetheme[palette = latte]{slidemint}
\usepackage{macromint}
\usepackage{figmint}
\addbibresource{references.bib}
\slidemintsetup{
  footer-left = {\textcopyright~Author, 2026},
}

\title{Talk title}
\author{Author}

\begin{document}
\maketitle

\begin{frame}
  \frametitle{Frame title}
  Content with a citation \citep{key}, and one in the footer.\citef{key}
\end{frame}

\begin{frame}[fragile]
  \frametitle{Code}
  \begin{minted}{python}
def loss(theta):
    return norm(theta)
  \end{minted}
\end{frame}

\begin{frame}[allowframebreaks]
  \frametitle{References}
  \printbibliography[heading=none]
\end{frame}
\end{document}
```

The palettes are `latte`, `frappe`, `macchiato`, `mocha`, and `minimalist`,
which is my own fork of `latte`.

Citations go through biblatex with biber, in author-year style with the natbib
commands `\citep` and `\citet`, and `\printbibliography` on a reference frame.
`\citef{key}` sets the cited entries in the footer of the frame instead, one
line each. `cite-highlight` names a family name to
set in bold there.

## Public interface

- The option `palette`.
- `\slidemintsetup` with the keys `footer-left` and `cite-highlight`.
- `\citef{keys}`.
- `ribbon`, and `alignedblock`, `alignedalertblock`, and `alignedexampleblock`,
  which take the height of the body and the title:
  `\begin{alignedblock}{3cm}{Title}`.
- `\SlidemintTextbf`, `\SlidemintTextit`, and `\SlidemintEmph`, colored
  emphasis. `\textbf`, `\textit`, and `\emph` keep their meaning.
- `\SlidemintCodeFont`.
- `\ifSlidemintDarkMode`, true under `frappe`, `macchiato`, and `mocha`.
- The semantic colors: `SlidemintText`, `SlidemintSubtext`, `SlidemintMuted`,
  `SlidemintBase`, `SlidemintSurface`, `SlidemintPanel`, `SlidemintCrust`,
  `SlidemintSurfaceZero` to `SlidemintSurfaceTwo`, `SlidemintOverlayZero` to
  `SlidemintOverlayTwo`, `SlidemintAccent`, `SlidemintHeading`,
  `SlidemintListMarker`, `SlidemintStrong`, `SlidemintEmphasis`,
  `SlidemintStrongEmphasis`, `SlidemintLink`, `SlidemintExternalLink`,
  `SlidemintOnAccent`, `SlidemintAlert`, `SlidemintRule`,
  `SlidemintBlockTitle`, `SlidemintBlockBody`, `SlidemintAlertTitle`,
  `SlidemintAlertBody`, `SlidemintExampleTitle`, `SlidemintExampleBody`,
  `SlidemintCodeBody`, `SlidemintRibbonBody`, `SlidemintRibbonEdge`, and the
  fourteen Catppuccin hues of the palette, `SlidemintRosewater` to
  `SlidemintLavender`.
- `slidemintfonts.sty`.

## Tests

From the repo root:

```sh
l3build check
```

The tests are l3build regression tests. The tests need checkouts of `figmint`
and `macromint` next to this repo, the `.venv` above, the three font families, and
`biber`.

## License

Apache 2.0.
