#' Count the watersheds reached by the end of each year
#'
#' For each watershed (`hybas_id`), finds the year of its first record, then
#' counts the watersheds first reached each year and the watersheds reached so
#' far. Records with no watershed or no year are not used, and their number is
#' reported with a message.
#'
#' @param occurrences Data frame. The cleaned records, as returned by
#'   [clean_occurrences()]. Must have the columns `year` and `hybas_id`.
#'
#' @return A tibble with one row per year, from the first record to the last,
#'   with the columns `year`, `new_watersheds` (the watersheds first reached
#'   that year, 0 when none) and `watersheds` (the watersheds reached so far),
#'   all integers.
#' @export
summarise_spread <- function(occurrences) {
  needed <- c("year", "hybas_id")
  missing_cols <- setdiff(needed, names(occurrences))
  if (length(missing_cols) > 0) {
    stop("Column(s) not found in occurrences: ",
         paste(missing_cols, collapse = ", "), call. = FALSE)
  }

  usable <- !is.na(occurrences$hybas_id) & !is.na(occurrences$year)
  message("Spread: ", sum(!usable), " record(s) not used ",
          "(no watershed: ", sum(is.na(occurrences$hybas_id)),
          ", no year: ", sum(is.na(occurrences$year)), ")")
  if (!any(usable)) {
    stop("No record has both a watershed and a year.", call. = FALSE)
  }
  used <- occurrences[usable, ]

  # The year each watershed was first reached.
  first_year <- tapply(used$year, used$hybas_id, min)

  years <- seq(min(used$year), max(used$year))
  new_watersheds <- as.integer(table(factor(first_year, levels = years)))

  dplyr::tibble(
    year           = as.integer(years),
    new_watersheds = new_watersheds,
    watersheds     = as.integer(cumsum(new_watersheds))
  )
}
