#' Download a raw data file
#'
#' Downloads the file at `url` and saves it, unchanged, at `path`. The file is
#' first downloaded to a temporary file and only moved to `path` once the
#' download has succeeded and is not empty, so a failed download never leaves
#' a broken file behind.
#'
#' @param url Character. URL of the file to download.
#' @param path Character. File to write, relative to the project root. Its
#'   folder is created when missing, and an existing file is overwritten.
#'
#' @return `path`, invisibly.
#' @export
download_data <- function(url, path) {
  tmp <- tempfile()
  on.exit(unlink(tmp), add = TRUE)

  status <- tryCatch(
    utils::download.file(url, tmp, mode = "wb", quiet = TRUE),
    error = function(e) {
      stop("Download failed for ", url, ": ", conditionMessage(e), call. = FALSE)
    },
    warning = function(w) {
      stop("Download failed for ", url, ": ", conditionMessage(w), call. = FALSE)
    }
  )
  if (status != 0) {
    stop("Download failed for ", url, " (status ", status, ")", call. = FALSE)
  }

  size <- file.size(tmp)
  if (is.na(size) || size == 0) {
    stop("Downloaded file is empty: ", url, call. = FALSE)
  }

  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  if (!file.copy(tmp, path, overwrite = TRUE)) {
    stop("Could not write ", path, call. = FALSE)
  }

  message("Downloaded ", format(structure(size, class = "object_size"),
                                units = "auto"), " to ", path)
  invisible(path)
}
