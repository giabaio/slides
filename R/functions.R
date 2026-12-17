#' Uses R to create HTML code to make space
#'
#' @param space The amount of vertical space to include (default to "-20px")
#' @export
#'
vspace=function(space="-20px") {
  paste('<span style="display:block; margin-top:',space,';"></span>')
}

#' Defines a LaTeX macro to typeset text using the default font
#' (as for the rest of the text in the slides)
#'
#' @param x The text of string to be inserted in the LaTeX equation. To colour
#' an equation with a colour defined in the .css file, use the MathJax command
#' \code{\\class}, eg \code{$\\class{color}{x^2}$}
#' @export
sftext=function(x) {
  paste0("\\style{font-family:inherit;}{\\text{",x,"}}")
}

#' Create a new Quarto slides project using a predefined template
#'
#' Creates a new folder with a Quarto project for slides from the template
#' included in the package (themes `ucl`, `gb` and `bmhe`). The settings shared
#' by all the decks are in `_quarto.yml`, the author's details in `authors/`
#' and the attributes of the specific deck (title, date, conference...) in the
#' `.qmd` file. A single presentation is a project with one `.qmd` file; for a
#' course (or any set of linked decks), more `.qmd` files can be added to the
#' same folder by copying the first one (see also `assets/dropdown.yml`).
#' This function is based heavily on Cara Thompson's package `samplespace`
#' developed specifically for UCL Stats Science
#'
#' @param file_name The file name for the .qmd file (with or without ".qmd" at
#' the end; the function takes care of that to avoid needing to remember
#' whether to include it or not!). Default to "index"
#' @param directory The directory where the project should be created.
#' Defaults to `here::here("slides")`. The code can handle different formats
#' for this string. It could be a full absolute path, eg `~/Desktop/test`, or
#' a relative path (eg `myslides`, which is then relative to the current
#' working directory). It can contain a trailing `/` or not. The directory
#' must not already contain a `_quarto.yml` or any `.qmd` file, so that
#' existing slides are never affected by the settings of the new project
#' @author Cara Thompson, Gianluca Baio
#' @export
#' @examples
#' \donttest{
#' make_slides("index",directory=tempfile("slides-test"))
#' }
make_slides=function(file_name="index",directory=here::here("slides")) {
  # Remove the .qmd ending if it was provided
  file_name=gsub(".qmd","",file_name,fixed=TRUE)
  if (!dir.exists(directory)) {
    dir.create(directory,recursive=TRUE)
  }
  # First normalises the path to the directory
  directory=normalizePath(directory)

  # Never creates a project in a folder that already has one or that already contains
  # slides (which would otherwise inherit the settings in the new '_quarto.yml')
  existing=c(
    list.files(directory,pattern="^_quarto\\.yml$"),
    list.files(directory,pattern="\\.qmd$")
  )
  if (length(existing)>0) {
    stop(
      "*** ",directory," already contains ",paste(existing,collapse=", ")," ***\n          \n",
      "I won't create a new project there. Please choose a different directory. ",
      "To add a deck to an existing project, copy one of its .qmd files (and change its attributes)."
    )
  }

  template=system.file("quarto",package="slides")

  # Main files (project settings, Rproj and the 'publish-slides' script) and the template qmd
  file.copy(
    from=file.path(template,c("_quarto.yml","slides.Rproj","publish-slides")),
    to=directory
  )
  file.copy(
    from=file.path(template,"template.qmd"),
    to=file.path(directory,paste0(file_name,".qmd"))
  )

  # Folders: images (also used by the themes, via '$img-path' in the .scss files), quarto
  # extensions (themes and filters), authors' details, assets and css
  for (f in c("images","_extensions","authors","assets","css")) {
    file.copy(from=file.path(template,f),to=directory,recursive=TRUE)
  }
  # The fontawesome extension is zipped in the package because some of its
  # file paths are longer than the 100 bytes allowed in a portable tarball
  utils::unzip(file.path(template,"fontawesome.zip"),exdir=directory)

  invisible(file.path(directory,paste0(file_name,".qmd")))
}

#' Create Quarto slides using a predefined template (deprecated)
#'
#' Deprecated: use \code{\link{make_slides}} instead. The arguments `assets`
#' and `css` are no longer used, because each set of slides is now a
#' separate project with its own folders (more decks can be added to the same
#' project by copying its .qmd file)
#'
#' @param file_name The file name for the .qmd file
#' @param directory The directory where the project should be created
#' @param assets No longer used
#' @param css No longer used
#' @author Cara Thompson, Gianluca Baio
#' @export
quarto_slides=function(file_name,directory=here::here("slides"),assets=TRUE,css=TRUE) {
  .Deprecated("make_slides",package="slides")
  if (!isTRUE(assets) || !isTRUE(css)) {
    warning("'assets' and 'css' are no longer used: the whole project is always created.")
  }
  make_slides(file_name=file_name,directory=directory)
}


#' Publish the slides onto a specific folder
#'
#' Copies the rendered slides onto a specific target, which is used to publish
#' the slides online. Rendering the project (e.g. with `quarto render` in its
#' folder) puts the slides and all the files they need in the folder `_deck`,
#' whose content is copied to `target`. If the project has a single deck, its
#' html file is renamed `index.html` in `target`
#'
#' @param target The path to the folder in which the slides should be copied
#' @param deck The folder with the rendered slides (default "_deck", as set in
#' `_quarto.yml`)
#' @author Gianluca Baio
#' @export
#' @examples
#' \dontrun{
#' publish_slides("~/Desktop/test")
#' }
#'
publish_slides=function(target,deck="_deck") {
  if (!dir.exists(deck)) {
    stop("There is no '",deck,"' folder here: render the project first (e.g. 'quarto render').")
  }
  # Create target directory if it doesn't exist
  if (!dir.exists(target)) {
    dir.create(target,recursive=TRUE)
  }

  # Copy the whole content of the rendered folder to the target
  file.copy(
    from=list.files(deck,full.names=TRUE,all.files=TRUE,no..=TRUE),
    to=target,
    recursive=TRUE,
    overwrite=TRUE
  )

  # A single deck: rename its html file to index.html (with several decks, eg a course,
  # the names are kept, as the decks link to each other)
  html=list.files(deck,pattern="\\.html$")
  if (length(html)==1 && html!="index.html") {
    file.rename(
      from=file.path(target,html),
      to=file.path(target,"index.html")
    )
  }
  invisible(target)
}


#' Prints the revealjs slides to pdf using decktape
#'
#' Prints the revealjs slides to pdf using `decktape` and (optionally)
#' compresses the resulting file with Ghostscript (both `decktape` and `gs`
#' must be installed on the machine). This mirrors the standalone
#' `revealjs2pdf` bash script
#'
#' @param filein The path to the html revealjs slides file
#' @param fileout The path to the pdf file to be created
#' @param size The size in pixels of the slides (default "1600x900")
#' @param pause The pause duration before the next slide (longer time may be
#' needed for the page to fully load to capture the whole content). Default to
#' "3000"
#' @param fragment Should fragments (frame animation) all be printed. Default
#' to TRUE (in which case there's a single slide per animation)
#' @param range The range of pages to be printed (e.g. "1-3,5-8")
#' @param compression The Ghostscript preset, from lowest to highest
#' resolution: "screen" (72 dpi), "ebook" (150 dpi, the default), "printer"
#' (300 dpi), "prepress" (300 dpi, preserves color profiles) or "default".
#' With "none", the pdf produced by `decktape` is kept as is (no compression)
#' @param dpi The image resolution cap in dpi, overriding the one implied by
#' `compression` (e.g. 200). Default to NULL (use the preset's)
#' @param images The image encoding: "lossless" (the default: sharpest
#' figures, larger files), "jpeg" (much smaller files, some blur on thin lines
#' and small text) or "auto" (Ghostscript decides per image, as in previous
#' versions of this function)
#' @param qfactor The JPEG quality factor, only used with `images="jpeg"`:
#' lower is better quality/larger file (e.g. 0.15 very good, 0.4 good, 0.76
#' small). Default to NULL (Ghostscript's for the preset)
#' @author Gianluca Baio
#' @export
#' @examples
#' \dontrun{
#' revealjs2pdf("index.html","slides.pdf")
#' revealjs2pdf("index.html","slides.pdf",images="jpeg",dpi=200,qfactor=0.2)
#' }
#'
revealjs2pdf=function(filein,fileout,size="1600x900",pause="3000",fragment=TRUE,range,
                      compression="ebook",dpi=NULL,images="lossless",qfactor=NULL) {
  compression=match.arg(compression,c("screen","ebook","printer","prepress","default","none"))
  images=match.arg(images,c("lossless","jpeg","auto"))
  if (!is.null(qfactor) && images!="jpeg") {
    warning("'qfactor' only applies with images=\"jpeg\"; ignoring it.")
    qfactor=NULL
  }

  # Build decktape arguments
  decktape_args=c("reveal","--size",size,"--pause",pause)
  if (isTRUE(fragment)) {
    decktape_args=c(decktape_args,"--fragments")
  }
  if (!missing(range) && !is.null(range)) {
    decktape_args=c(decktape_args,"--slides",as.character(range))
  }
  decktape_args=c(decktape_args,shQuote(filein),shQuote(fileout))

  # Run decktape
  message("Executing decktape...")
  res=system2("decktape",args=decktape_args)
  if (res!=0) {
    stop("Decktape execution failed with status code ",res)
  }

  # No compression: keep decktape's output as is
  if (compression=="none") {
    message("Done (uncompressed): ",fileout)
    return(invisible(fileout))
  }

  # Moves decktape's output to a temporary file, which is then compressed onto 'fileout'
  temp_out=tempfile(fileext=".pdf")
  file.copy(fileout,temp_out,overwrite=TRUE)

  gs_args=c("-sDEVICE=pdfwrite","-dCompatibilityLevel=1.4","-dNOPAUSE","-dQUIET","-dBATCH",
            paste0("-dPDFSETTINGS=/",compression))
  # Resolution cap (overrides the preset's)
  if (!is.null(dpi)) {
    gs_args=c(gs_args,"-dDownsampleColorImages=true","-dDownsampleGrayImages=true",
              paste0("-dColorImageResolution=",dpi),paste0("-dGrayImageResolution=",dpi))
  }
  # Image encoding
  filter=switch(images,lossless="/FlateEncode",jpeg="/DCTEncode",auto=NULL)
  if (!is.null(filter)) {
    gs_args=c(gs_args,"-dAutoFilterColorImages=false",paste0("-dColorImageFilter=",filter),
              "-dAutoFilterGrayImages=false",paste0("-dGrayImageFilter=",filter))
  }
  gs_args=c(gs_args,paste0("-sOutputFile=",shQuote(fileout)))
  if (!is.null(qfactor)) {
    dict=paste0("<< /QFactor ",qfactor," /Blend 1 /HSamples [1 1 1 1] /VSamples [1 1 1 1] >>")
    ps=paste0("<< /ColorImageDict ",dict," /GrayImageDict ",dict," >> setdistillerparams")
    gs_args=c(gs_args,"-c",shQuote(ps),"-f",shQuote(temp_out))
  } else {
    gs_args=c(gs_args,shQuote(temp_out))
  }

  message(sprintf("Compressing PDF with Ghostscript (preset /%s%s, images: %s%s)...",compression,
                  if (!is.null(dpi)) paste0(", ",dpi," dpi") else "",images,
                  if (!is.null(qfactor)) paste0(", QFactor ",qfactor) else ""))
  res_gs=system2("gs",args=gs_args)

  if (res_gs!=0) {
    # Restores decktape's (uncompressed) output
    file.copy(temp_out,fileout,overwrite=TRUE)
    warning("Ghostscript compression failed (status ",res_gs,"); kept the uncompressed pdf.")
  } else {
    message("Done: ",fileout)
  }
  # Clean up temporary file
  if (file.exists(temp_out)) {
    file.remove(temp_out)
  }
  invisible(fileout)
}

#' Reuse the results of slow model fits across renders
#'
#' Creates a version of a model-fitting function (e.g. `R2jags::jags` or
#' `survHE::fit.models`) that saves the result of each call and, in later
#' renders of the slides, reads it back instead of running the model again.
#' To use it in a deck, assign the result to the name of the original function
#' (e.g. `jags=cache_fit("jags","R2jags")`) in a chunk before the models are
#' fitted: the code shown on the slides is unchanged.
#'
#' Each call is saved in `fits/<deck>-<chunk label>-<n>.rds`, where `n` counts
#' the calls within the chunk. A saved result is reused only if the call is
#' written exactly as when it was saved; thus, changing the code of the call
#' (e.g. `n.iter` or `distr`) runs the model again. Changes to the *data* (or
#' to a model function defined elsewhere, e.g. the one passed as `model.file`)
#' are not detected: to force a re-run, delete the relevant files in `fits/`.
#' Calls in a chunk without a label, or outside a document, are always run.
#'
#' `cache_fit` is an alternative to the knitr chunk option `cache: true`, and
#' the two can be used in the same deck. The main differences are:
#' \itemize{
#'   \item `cache: true` saves the whole chunk (all its objects, its printed
#'   output and its figures) and re-runs it when the code or the options of the
#'   chunk change. `cache_fit` saves only the result of the model call, so the
#'   rest of the chunk (e.g. printing a summary or drawing a plot) still runs
#'   at each render, and the call is run again only when its own code changes
#'   (changes elsewhere in the chunk do not trigger it).
#'   \item `cache: true` keeps the folder `<deck>_cache/` (and the figures of
#'   the cached chunks in `<deck>_files/`) next to the qmd file. `cache_fit`
#'   only creates the folder `fits/`, which is never published.
#'   \item Neither detects changes in the data used by the chunk, unless (for
#'   `cache: true`) the chunk option `dependson` is set.
#' }
#' Thus, `cache_fit` is mostly useful for chunks that show their code and
#' output on the slides, where only the model fit is slow; `cache: true` is
#' simpler when the whole chunk is slow.
#'
#' @param fun_name The name of the function to cache, as a string (e.g. "jags")
#' @param pkg The package of the function, as a string (e.g. "R2jags")
#' @return A function with the same arguments as the original one
#' @author Gianluca Baio
#' @export
#' @examples
#' \dontrun{
#' jags=cache_fit("jags","R2jags")
#' fit.models=cache_fit("fit.models","survHE")
#' }
cache_fit=function(fun_name,pkg) {
  counter=new.env()
  counter$label=""
  counter$n=0
  function(...) {
    label=knitr::opts_current$get("label")
    # Runs the original function (e.g. R2jags::jags) on the call exactly as it was written,
    # so it sees the same arguments and environment as if it was called directly
    run=function() {
      cl=sys.call(-1)
      cl[[1]]=call("::",as.name(pkg),as.name(fun_name))
      eval(cl,parent.frame(2))
    }
    # Outside a document or in a chunk without a label: always runs the model
    if (is.null(label) || grepl("^unnamed-chunk",label)) {
      return(run())
    }
    # Counts the calls within the same chunk
    if (!identical(label,counter$label)) {
      counter$label=label
      counter$n=0
    }
    counter$n=counter$n+1
    deck=sub("\\..*$","",basename(knitr::current_input()))
    file=file.path("fits",paste0(deck,"-",label,"-",counter$n,".rds"))
    call=paste(deparse(sys.call()),collapse="\n")
    if (file.exists(file)) {
      saved=readRDS(file)
      if (identical(saved$call,call)) {
        return(saved$value)
      }
    }
    value=run()
    dir.create("fits",showWarnings=FALSE)
    saveRDS(list(call=call,value=value),file)
    value
  }
}
