#' @keywords internal
"_PACKAGE"

# The packages below are not used by the R functions of the package, but by the
# template it creates (in particular 'assets/setup.R', at render time). They are
# listed in Imports (so they get installed together with 'slides') and these
# dummy imports avoid the R CMD check note about unused Imports
#' @importFrom ggplot2 ggplot
#' @importFrom scales pal_hue
#' @importFrom tikzDevice tikz
#' @importFrom magick image_read
#' @importFrom knitr opts_chunk
#' @importFrom rmarkdown metadata
#' @importFrom yaml read_yaml
NULL
