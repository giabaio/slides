# `slides` - an `R` package to create `quarto` slides templates <img src="man/figures/logo.png" align="right" height="139" />

The package creates templated `quarto` slides, to be rendered to `html` (via `reveal.js`). The `xaringan` templates included in previous versions (up to 0.8.0) have been removed.

## `quarto`
Building on the work of Cara Thompson (for the package `samplespace`, which contains UCL Stats Science-themed slides), the template is based on `quarto` and `reveal.js` and it also uses the newest (2026) UCL official template. The slides are created with the `slides` function `make_slides`, which takes as inputs the name of the `qmd` file and the folder in which the project is to be created, e.g.
```
slides::make_slides(
   file_name="index",
   directory="myslides"
)
```
creates the folder `myslides` with the file `index.qmd`. The folder must not already contain a `_quarto.yml` or any `qmd` file, so that existing slides are never affected by the new project. The function `quarto_slides`, used in previous versions, is deprecated and simply calls `make_slides`.

### Structure of the project
Each set of slides is a `quarto` project, with the following files and folders:

- `index.qmd` (or the name given in `file_name`): the slides, with only the attributes of the specific deck in its `yml`
- `_quarto.yml`: the settings shared by all the decks in the folder (format, filters, footer and the defaults of the other attributes)
- `authors/gianluca-baio.yml`: the details of the author, loaded by the deck via `metadata-files`
- `assets/`, `css/`, `images/` and `_extensions/`: the files used by the themes
- `publish-slides`: a script to copy the rendered slides to the folder from which they are published (see below)

A single presentation is a project with one `qmd` file. For a course (or any set of linked presentations), more decks can be added to the same folder by copying the first `qmd` file and changing its attributes (see below for the dropdown menu linking all the decks). Any value set in `_quarto.yml` can be overridden in the `yml` of a specific deck (including the `format`, e.g. `format: gb-revealjs`). NB: when a key holds a *list* (e.g. `author` or `filters`), `quarto` concatenates the values rather than replacing them; thus, list-valued keys should be set in one place only.

### Settings for the `quarto` slides
The settings are split into a few different blocks.

1. Attributes of the deck (in the `yml` of the `qmd` file).
These are the data that define the specific presentation such as:
   - `title`
   - `subtitle` (default at `""`; if present goes under the main title)
   - `shorttitle` (the text that goes into the footer)
   - `date` (if `""` then today's date gets parsed and included in the title slides and in the footer; otherwise it must be an actual date, e.g. `2026-10-21`, because Quarto parses it: text such as "Term 2" would become 1 February 2001)
   - `conference` (a multi-item field, including details of the `name` of the conference, the `location` of the conference and the name of the `session`. Either of these can be left empty)
   - `shortconference` (a string with a shorter version of the conference name to go into the footer)
   - `metadata-files` (the file with the details of the author, in `authors/`; for a course, also `assets/dropdown.yml`, see below)

2. Settings shared by all the decks (in `_quarto.yml`). Any of these can be overridden in a specific deck:
   - `project` (the settings of the project: the decks to render, the output folder `_deck` and the folders copied there, see "Publishing the slides" below)
   - `format` (the theme: `ucl-revealjs`, `gb-revealjs` or `bmhe-revealjs`)
   - `execute: freeze: auto` (only the decks that have changed are re-run when the whole project is rendered)
   - `date-format` (the `quarto` command to format the way in which the date should appear)
   - `show-date` (a logical switch to instruct `quarto` on whether the date should be added to the title slide and the footer)
   - `postit` (a multi-item field with values `random-talks` and `social-media`; if either is set to `true`, then the post-it is included in the title page)
   - `slidesurl` (a multi-item field with values `show` and `url`, a link to the page at which the slides are hosted/available. If `show: false`, then nothing appears in the footer)
   - `decktape` (a potentially multi-item field with values to format the resulting pdf file when passed through `decktape`. Currently, only `footer-size` is set to `"0.6em"`, which is the default relative font size of the text in the footer under `decktape` and then pdf. This has no effect whatsoever on the html version of the slides).
   - `chunks` (a multi-item field with values to be passed onto the relevant css, in fact in `css/common.css`, to format `R` code and output in terms of font size and height of the block)
   - `math-numbers-font` (a logical switch to instruct `quarto` on whether numbers in maths mode (via LaTeX) should be formatted using the default maths font, which happen when the switch is `false`, or should inherit the main slides font, which happens when the switch is set to `true`).
   - `thank-you` (a multi-item field with values `show` and the name of the `file` containing the thank-you `gif` or `mp4`. If `show` is `true` then shows the thank-you slide at the end of the presentation, according to the value of `file`, whose options are `reese`, `phoebe`, `michelle`, `ted`, `ita` and `joey` --- can add as many as needed...). If a `gif` file is too large, can use instead `MP4` format -- and can use the file `gif2mp4` to convert.
   - `img-bg` (a logical switch to instruct whether compiled images should have a transparent background -- specifically helpful for the `ucl` template)
   - `bibliography` (the full path to the file containing the `bib` file with the references to be used, if needed)
   - `course-url` (the webpage of a course; if not `""`, a home icon linking to it is shown at the end of the footer, see below)
   - `footer` (the elements of the footer, see below)
   - `filters`, `lightbox` and `from` (other `quarto` settings: the `lua` filters run by all the decks, the lightbox for images and the extensions of markdown, e.g. emoji)

3. Details of the author (in `authors/gianluca-baio.yml`, loaded via `metadata-files`). For a deck by another author (e.g. a guest lecture), the file can be copied (e.g. to `authors/another-author.yml`), modified and loaded instead. The title slide and the footer build all the links from the fields below, so no markdown links need to be written. Each contact field has an `icon`, which is shown in the title slide exactly as written (by default a fontawesome icon, coloured with the CSS variable `--icon-<name>` set by the theme)
   - `author` (the name of the author, shown in the title slide and, via `{{< meta author >}}`, in the footer)
   - `institute` (with values `uni` (department and institution, shown in the title slide) and `abbr` (a short version, used in the footer via `{{< meta institute.abbr >}}`))
   - `email` (with values `address` and `icon`; the link is `mailto:<address>`)
   - `url` (a list of webpages, each with values `link` and `icon`)
   - `github` (a list of GitHub accounts, each with values `handle` and `icon`; the link is `https://github.com/<handle>`)
   - `mastodon` (with values `handle`, `server` and `icon`, both written without `@`; shown as `@<handle>@<server>`, with link `https://<server>/@<handle>`)
   - `x-twitter` (with values `handle` (written without `@`) and `icon`; link `https://x.com/<handle>`)
   - `linkedin` (with values `handle` and `icon`; link `https://www.linkedin.com/in/<handle>/`)
   - `orcid` (with values `show` (default `false`), `id` and `icon`; link `https://orcid.org/<id>`)

   NB: `url` and `github` must be written as lists (with the dash `-`), even with a single item: the footer uses the first one. The social media fields are shown in the title slide in the order mastodon, x-twitter, linkedin (any of them can be left out). Multiple items in the same row of the title slide are separated by " | " (class `.contact-item` in `css/common.css`)

4. Computed attributes (from other parts of the yml file)
   - These are not written in the `yml`: they are computed automatically when the slides are rendered, by the `lua` filter `_extensions/slides-meta/slides-meta.lua`, which is run by all the themes (`ucl`, `gb` and `bmhe`). They are:
     - `date-as-string` (the date in long form, for the title slide, e.g. "11 December 2026")
     - `shortdate` (the date in short form, for the footer, e.g. "11 Dec 2026")
     - `shorttitle-string` and `shortconference-string` (`shorttitle` and `shortconference` followed by a separator, or empty if not given; with `show-date: false`, the last of the two has no separator, as nothing follows it)
     - `slides-url` (the link to the slides, only if `slidesurl: show: true`)
     - `linkedin-link`, `mastodon-link`, `x-twitter-link`, `github-link`, `email-link` and `url-link` (the icons linking to the contact details of the author in the footer; each is empty if the author's file doesn't have that field)
     - `course-link` and `dropdown` (empty unless set up for a course, see below)
   - The footer itself is assembled in `_quarto.yml` from these pieces, using `{{< meta ... >}}`, so its order and content are changed there
   - Any of these fields can still be set by hand in the `yml` of a specific deck, in which case the computed value is not used. In particular, to show some text instead of the date, set `date-as-string` (e.g. `date-as-string: "Term 2"`): it is then also used in the footer, unless `shortdate` is set too
   - The separator, the format of the dates, the text and icon before the link to the slides and the icons, links and text shown on hover of the contact links in the footer are set in the `SETTINGS` block at the top of `slides-meta.lua`

### Courses
A course is simply a project with several decks. Two optional elements link the decks together:

- a dropdown menu in the footer, with links to all the decks: the list of decks is written in `assets/dropdown.yml`, which is then added to the `metadata-files` of each deck
- a link (home icon) at the end of the footer to the webpage of the course, which is shown when `course-url` in `_quarto.yml` is set to the address of the webpage (rather than `""`)

Both are left out of the footer when not set up, so nothing needs to change in the footer itself. The structure of the dropdown menu is in `css/dropdown.css` and its colours in `css/ucl.css`, `css/gb.css` and `css/bmhe.css`.

### Publishing the slides
Rendering the project (e.g. with `quarto render` in its folder, or rendering a deck from RStudio) puts the slides and all the files they need (the `html` files, the `*_files` folders, `images` and `css`) in the folder `_deck`, which is the one to publish. The folders copied to `_deck` are listed under `resources` in `_quarto.yml`; `_extensions` and `_freeze` (the results of the `R` code stored by `freeze: auto`) are excluded, as they are not needed by the slides. The script `publish-slides` (or the function `publish_slides`) copies the content of `_deck` to a target folder; if the project has a single deck, its `html` file is renamed `index.html` (with several decks, the names are kept, since the decks link to each other).

The `format` selects one of the themes in the `_extensions` folder, which contains a number of subfolders, each defining a specific theme:

- `gb` (old UCL template)
- `ucl` (current UCL theme)
- `bmhe` (summer school theme)

plus `slides-meta` (the computed attributes, see above), `math-numbers-text` (the font of numbers in maths), `jjallaire/code-visibility` and `quarto-ext/fontawesome`.

The title page can be modified by changing the template in `_extension/XXX/title-page.html`. The appearance of the actual slides can also be modified by adding the code
```
- template: "assets/template.html"
```
where the file `assets/template.html` is added (from [here](https://github.com/quarto-dev/quarto-cli/blob/main/src/resources/formats/revealjs/pandoc/template.html)) and modified as required.

### Slow computations
Rendering a single deck always re-runs all of its `R` code: `freeze: auto` only avoids re-running the decks that have not changed when the whole project is rendered. There are two ways of avoiding the re-run of slow computations; they can be used in the same deck.

1. The `knitr` chunk option `cache: true` saves the whole chunk (its objects, printed output and figures) and re-runs it only when the code or the options of the chunk change. It keeps the folder `<deck>_cache/` (and the figures of the cached chunks in `<deck>_files/`) next to the `qmd` file. This is the simplest option when the whole chunk is slow.

2. The function `cache_fit` (provided by the package) saves only the result of a model-fitting call (e.g. MCMC), while the rest of the chunk still runs at each render. This is useful for chunks that show their code and output on the slides, where only the model fit is slow. It is not used unless requested in a deck: adding to the setup chunk (after `library(slides)` and `source("assets/setup.R")`), e.g.
```r
jags=cache_fit("jags","R2jags")
fit.models=cache_fit("fit.models","survHE")
```
replaces `jags()` (or `fit.models()`) in that deck with a version that saves the result of each call in the folder `fits/` and, in later renders, reads it back instead of running the model again. The code shown on the slides is unchanged. Other model-fitting functions can be added in the same way, by giving the name of the function and of its package (see `?cache_fit`).
   - Each call is saved in `fits/<deck>-<chunk label>-<n>.rds`, where `n` counts the calls within the chunk; thus, the calls must be in chunks with a label (otherwise the model is always run)
   - A saved result is reused only if the call is written exactly as when it was saved; thus, changing e.g. `n.iter` or `distr` runs the model again (changes elsewhere in the chunk do not)
   - The folder `fits/` is not copied to `_deck` and so it is never published

Neither option detects changes in the data. For `cache: true`, the chunk option `dependson` can link a chunk to the chunks that prepare its data; for `cache_fit`, the relevant files in `fits/` should be deleted (deleting the whole folder re-runs all the models on the next render).

#### Figures
Figures are saved by default in `<deck>_files/figure-revealjs/`, as `<label>-1.png`, `<label>-2.png` etc. (where `<label>` is the label of the chunk). This folder belongs to `quarto`: it is replaced at each render (and moved to `_deck`), so it should never be linked directly from the slides. Figures that are slow to produce (e.g. those made with `tikz`) can instead be saved once in `images/`, by adding to the chunk the option `fig.path: "images/<deck>/"`. After rendering, the chunk can be set to `eval: false` and the figure included as a normal image, e.g. `![](images/<deck>/<label>-1.png)`. The chunk is kept, so that setting `eval: true` again regenerates the figure. NB: any object created by the chunk and used later in the deck (including in inline code) must then be computed in a separate chunk. Alternatively, when the computation is slow but the plot is not, the chunk can be split in two: a (cached) chunk for the computation and a separate chunk for the plot.

## Printing the `html` slides

The `revealjs` slides can be printed to pdf very efficiently using `decktape`. It's possible to use the default pathway from `quarto` (press `e` then print to pdf),
but this may not handle title page background or some formulae very well.

`decktape` is installed with
```
npm install -g decktape
```
and then can be used with command line such as
```
decktape reveal --size 1600x900 \
  "https://gianluca.statistica.it/slides/presentation/" \
  presentation.pdf
```

Useful flags include:
- `--size 1600x900` matches Quarto's default reveal width/height
- `--slides 1-30` if you want a range
- `--pause 1500` gives `MathJax` more time before each screenshot (bump this if any equation looks half-rendered)
- `--fragments true` renders each fragment step as its own page

NB: to use some of these, it may be helpful to use explicitly the command `decktape reveal` not just `decktape`.

This command can also be scripted, for instance as
```
#!/usr/bin/env bash
# render-pdf.sh
URL=${1:-"http://localhost:4321"}
OUT=${2:-"slides.pdf"}
decktape reveal --size 1600x900 --pause 1500 "$URL" "$OUT"
```
to make the pdf files. It may fail with sites hosted on `netlify`, as it doesn't want to give access to the
`xxx_files` folder. In that case, just do the local render.

For password protected sites can do
```
decktape https://user:password@site.com --options
```

The resulting `pdf` output is usually a large file, which can be compressed to a smaller one using Ghostscript. Both steps are done by the function `revealjs2pdf` (which mirrors the standalone `revealjs2pdf` bash script), e.g.
```
slides::revealjs2pdf("index.html","slides.pdf")                                   # 150 dpi, lossless images
slides::revealjs2pdf("index.html","slides.pdf",compression="printer")             # 300 dpi, lossless images
slides::revealjs2pdf("index.html","slides.pdf",images="jpeg",dpi=200,qfactor=0.2) # smaller file
slides::revealjs2pdf("index.html","slides.pdf",compression="none")                # no compression
```
