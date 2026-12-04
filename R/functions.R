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

#' Create Quarto slides using a predefined template
#'
#' Create Quarto slides from the template included in the package (themes
#' `ucl`, `gb` and `bmhe`). This function is based heavily on Cara Thompson's
#' package `samplespace` developed specifically for UCL Stats Science
#'
#' @param file_name The file name for your .qmd file (with or without ".qmd" at
#' the end; the function takes care of that to avoid needing to remember
#' whether to include it or not!)
#' @param directory The directory where the files should be created.
#' Defaults to `here::here("slides")`. The code can handle different formats
#' for this string. It could be a full absolute path, eg `~/Desktop/test`, or
#' a relative path (eg `myslides`, which is then relative to the current
#' working directory). It can contain a trailing `/` or not -- if needed it
#' is added automatically to ensure all the relevant files can be copied
#' over in the right path
#' @param assets A logical value to instruct R to also copy over the
#' 'assets' folder - if set to FALSE, it will not, which may be helpful
#' when creating a single folder with several lecture slides and thus only the
#' existing version of 'assets' may need to be kept in
#' @param css A logical value to instruct R to also copy over the
#' 'css' folder - if set to FALSE, it will not, which may be helpful
#' when creating a single folder with several lecture slides and thus only the
#' existing version of 'assets' may need to be kept in
#' @author Cara Thompson, Gianluca Baio
#' @export
#' @examples
#' \donttest{
#' quarto_slides("test",directory=tempfile("slides-test"))
#' }
quarto_slides=function(file_name,directory=here::here("slides"),assets=TRUE,css=TRUE) {
  # Remove the .qmd ending if it was provided
  file_name=gsub(".qmd","",file_name,fixed=TRUE)
  if (!dir.exists(directory)) {
    dir.create(directory,recursive=TRUE)
  }
  # First normalises the path to the directory
  directory=normalizePath(directory)

  # NB: file.path (not here::here, which would prepend the project root to an absolute path)
  if (file.exists(file.path(directory,paste0(file_name,".qmd")))) {
    # Prompt to choose a different file name!
    stop(
      "*** ",file.path(directory,paste0(file_name,".qmd")),
      " already exists! ***\n          \nI won't overwrite your existing file. \nPlease choose a different directory or file name for your new slides (or delete/rename the existing file). "
    )
  }

  template=system.file("quarto",package="slides")

  # Main files (template qmd, Rproj and the 'publish-slides' script)
  file.copy(
    from=file.path(template,c("gb-slides.qmd","slides.Rproj","publish-slides")),
    to=directory
  )
  file.rename(file.path(directory,"gb-slides.qmd"),file.path(directory,paste0(file_name,".qmd")))

  # Images (also used by the themes, via '$img-path' in the .scss files)
  file.copy(from=file.path(template,"images"),to=directory,recursive=TRUE)

  # Quarto extensions (themes and filters)
  file.copy(from=file.path(template,"_extensions"),to=directory,recursive=TRUE)
  # The fontawesome extension is zipped in the package because some of its
  # file paths are longer than the 100 bytes allowed in a portable tarball
  utils::unzip(file.path(template,"fontawesome.zip"),exdir=directory)

  if (assets) {
    file.copy(from=file.path(template,"assets"),to=directory,recursive=TRUE)
  }
  if (css) {
    file.copy(from=file.path(template,"css"),to=directory,recursive=TRUE)
  }
  invisible(file.path(directory,paste0(file_name,".qmd")))
}


#' Publish the slides onto a specific folder
#'
#' Copies the relevant files/folders onto a specific target, which is used to
#' publish the slides online
#'
#' @param target The path to the folder in which the relevant files and folders
#' should be copied.
#' @author Gianluca Baio
#' @export
#' @examples
#' \dontrun{
#' publish_slides("~/Desktop/test")
#' }
#'
publish_slides <- function(target) {
  # Create target directory if it doesn't exist
  if (!dir.exists(target)) {
    dir.create(target, recursive = TRUE)
  }

  # Find the base name by looking for *_files
  files_in_dir <- list.files(".")
  files_dir_match <- grep("_files$", files_in_dir, value = TRUE)
  base_name <- sub("_files$", "", files_dir_match[1])

  # Files/folders to copy (matching your bash script: html, _files, images, css)
  files_to_copy <- c(
    paste0(base_name, ".html"),
    paste0(base_name, "_files"),
    "images",
    "css"
  )

  # Filter to only copy items that actually exist in the current folder
  files_to_copy <- files_to_copy[files_to_copy %in% files_in_dir]

  # Copy files/folders to target
  file.copy(
    from = files_to_copy,
    to = target,
    recursive = TRUE,
    overwrite = TRUE
  )

  # Conditionally rename the html file to index.html if basename != "index"
  if (base_name != "index") {
    file.rename(
      from = file.path(target, paste0(base_name, ".html")),
      to = file.path(target, "index.html")
    )
  }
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
