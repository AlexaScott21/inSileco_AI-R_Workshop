#' Count the records by year, status, and record type
#'
#' Counts the cleaned records in each combination of year, status, and record
#' type found in the data. Records with no status form a group of their own,
#' with a missing status, and so do records with no year. Years with no record
#' are absent: no zero counts are added.
#'
#' @param occurrences Data frame. The cleaned records, as returned by
#'   [clean_occurrences()]. Must have the columns `year`, `status` and
#'   `record_type`.
#'
#' @return A tibble with one row per year, status, and record type found,
#'   sorted by them, with the columns `year`, `status`, `record_type`, and
#'   `records` (integer), the number of records. `records` adds up to the
#'   number of rows of `occurrences`.
#' @export
summarise_records <- function(occurrences) {
  needed <- c("year", "status", "record_type")
  missing_cols <- setdiff(needed, names(occurrences))
  if (length(missing_cols) > 0) {
    stop("Column(s) not found in occurrences: ",
         paste(missing_cols, collapse = ", "), call. = FALSE)
  }

  # count() keeps missing values as a group of their own.
  counts <- dplyr::count(occurrences, dplyr::across(dplyr::all_of(needed)),
                         name = "records")
  counts$records <- as.integer(counts$records)

  counts[order(counts$year, counts$status, counts$record_type,
               na.last = TRUE), ]
}
