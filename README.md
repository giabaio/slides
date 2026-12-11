# `slides` - an `R` package to create `quarto` slides templates <img src="man/figures/logo.png" align="right" height="139" />

The package creates templated `quarto` slides, to be rendered to `html` (via `reveal.js`). The `xaringan` templates included in previous versions (up to 0.8.0) have been removed.

## `quarto`
Building on the work of Cara Thompson (for the package `samplespace`, which contains UCL Stats Science-themed slides), the template is based on `quarto` and `reveal.js` and it also uses the newest (2026) UCL official template. The way in which the slides are created is one and is based on the `slides` function `quarto_slides`. This takes as inputs the name of the file and the folder into which the presentation is to be saved.
```
slides::quarto_slides(
   file_name="index",
   directory="myslides"
)
```

### Settings for the `quarto` slides
The `yml` for the slides `qmd` file contains a few different blocks.

1. Dynamic attributes. 
These are the data that define the specific presentation such as: 
   - `title` 
   - `subtitle` (default at `""`; if present goes under the main title)
   - `shorttitle` (the text that goes into the footer) 
   - `date` (if `""` then today's date gets parsed and included in the title slides and in the footer; otherwise it must be an actual date, e.g. `2026-10-21`, because Quarto parses it: text such as "Term 2" would become 1 February 2001)
   - `conference` (a multi-item field, including details of the `name` of the conference, the `location` of the conference and the name of the `session`. Either of these can be left empty)
   - `shortconference` (a string with a shorter version of the conference name to go into the footer)
   - `postit` (a multi-item field with values `random-talks` and `social-media`; if either is set to `true`, then the post-it is included in the title page)
   - `slidesurl` (a multi-item field with values `show` and `url`, a link to the page at which the slides are hosted/available. If `show: false`, then nothing appears in the footer)
   - `decktape` (a potentially multi-item field with values to format the resulting pdf file when passed through `decktape`. Currently, only `footer-size` is set to `"0.6em"`, which is the default relative font size of the text in the footer under `decktape` and then pdf. This has no effect whatsoever on the html version of the slides).
   - `chunks` (a multi-item field with values to be passed onto the relevant css, in fact in `css/common.css`, to format `R` code and output in terms of font size and height of the block)
   - `math-numbers-font` (a logical switch to instruct `quarto` on whether numbers in maths mode (via LaTeX) should be formatted using the default maths font, which happen when the switch is `false`, or should inherit the main slides font, which happens when the switch is set to `true`).
   - `thank-you` (a multi-item field with values `show` and the name of the `file` containing the thank-you `gif` or `mp4`. If `show` is `true` then shows the thank-you slide at the end of the presentation, according to the value of `file`, whose options are `reese`, `phoebe`, `michelle`, `ted`, `ita` and `joey` --- can add as many as needed...). If a `gif` file is too large, can use instead `MP4` format -- and can use the file `gif2mp4` to convert.
   - `img-bg` (a logical switch to instruct whether compiled images should have a transparent background -- specifically helpful for the `ucl` template)
   - `bibliography` (the full path to the file containing the `bib` file with the references to be used, if needed)
   
2. (Semi-)Fixed attributes (these don't *need* to, but can be changed). These are stored in `assets/author.yml`, loaded via `metadata-files`. The title slide and the footer build all the links from the fields below, so no markdown links need to be written. Each contact field has an `icon`, which is shown exactly as written (by default a fontawesome icon, coloured with the CSS variable `--icon-<name>` set by the theme)
   - `author` (the name of the author, shown in the title slide and, via `{{< meta author >}}`, in the footer)
   - `institute` (with values `uni` (department and institution, shown in the title slide) and `abbr` (a short version, used in the footer via `{{< meta institute.abbr >}}`))
   - `email` (with values `address` and `icon`; the link is `mailto:<address>`)
   - `url` (a list of webpages, each with values `link` and `icon`)
   - `github` (a list of GitHub accounts, each with values `handle` and `icon`; the link is `https://github.com/<handle>`)
   - `mastodon` (with values `handle`, `server` and `icon`, both written without `@`; shown as `@<handle>@<server>`, with link `https://<server>/@<handle>`)
   - `x-twitter` (with values `handle` (written without `@`) and `icon`; link `https://x.com/<handle>`)
   - `linkedin` (with values `handle` and `icon`; link `https://www.linkedin.com/in/<handle>/`)
   - `orcid` (with values `show` (default `false`), `id` and `icon`; link `https://orcid.org/<id>`)
   - `date-format` (the `quarto` command to format the way in which the date should appear)
   - `footer` (the elements of the footer, built from the fields above, e.g. `&copy; {{< meta author >}} ({{< meta institute.abbr >}})` or `https://{{< meta mastodon.server >}}/@{{< meta mastodon.handle >}}`)

   NB: `url` and `github` must be written as lists (with the dash `-`), even with a single item: the footer uses the first one, e.g. `{{< meta url.1.link >}}` or `{{< meta github.1.handle >}}`. The social media fields are shown in the title slide in the order mastodon, x-twitter, linkedin (any of them can be left out). Multiple items in the same row of the title slide are separated by " | " (class `.contact-item` in `css/common.css`)
   
3. Computed attributes (from other parts of the yml file)
   - These are not written in the `yml`: they are computed automatically when the slides are rendered, by the `lua` filter `_extensions/slides-meta/slides-meta.lua`, which is run by all the themes (`ucl`, `gb` and `bmhe`). They are:
     - `date-as-string` (the date in long form, for the title slide, e.g. "11 December 2026")
     - `shortdate` (the date in short form, for the footer, e.g. "11 Dec 2026")
     - `shorttitle-string` and `shortconference-string` (`shorttitle` and `shortconference` followed by a separator, or empty if not given)
     - `slides-url` (the link to the slides, only if `slidesurl: show: true`)
   - The footer itself is still assembled in the `yml` (in `assets/author.yml`) from these pieces, using `{{< meta ... >}}`, so its order and content are changed there
   - Any of these fields can still be set by hand in the `yml` of a specific deck, in which case the computed value is not used. In particular, to show some text instead of the date, set `date-as-string` (e.g. `date-as-string: "Term 2"`): it is then also used in the footer, unless `shortdate` is set too
   - The separator, the format of the dates and the text and icon before the link to the slides are set in the `SETTINGS` block at the top of `slides-meta.lua`
   
The rest of the `yml` defines the format of the `revealjs` slide. The `_extensions` folder contains a number of subfolders, each defining a specific theme: 

- `gb` (old UCL template)
- `ucl` (current UCL theme)
- `bmhe` (summer school theme)

plus `slides-meta` (the computed attributes, see above), `math-numbers-text` (the font of numbers in maths), `jjallaire/code-visibility` and `quarto-ext/fontawesome`.

The title page can be modified by changing the template in `_extension/XXX/title-page.html`. The appearance of the actual slides can also be modified by adding the code 
```
- template: "assets/template.html"
```
where the file `assets/template.html` is added (from [here](https://github.com/quarto-dev/quarto-cli/blob/main/src/resources/formats/revealjs/pandoc/template.html)) and modified as required.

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
