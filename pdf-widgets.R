if (!knitr::is_html_output(excludes = "epub")) {
  local({
    ganti <- function(x, ...) {
      if (inherits(x, "datatables")) {
        return(knitr::knit_print(knitr::kable(x$x$data, row.names = FALSE)))
      }
      knitr::asis_output("\n\n*Konten interaktif hanya tersedia di versi HTML.*\n\n")
    }
    for (p in c("htmlwidgets", "htmltools", "plotly")) {
      requireNamespace(p, quietly = TRUE)
    }
    for (k in c("htmlwidget", "plotly", "shiny.tag", "shiny.tag.list")) {
      registerS3method("knit_print", k, ganti, envir = asNamespace("knitr"))
    }
  })
}