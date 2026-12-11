#' Clean the occurrence records
#'
#' Cleans the raw occurrence records, read with every column as text. The
#' rules are applied in this order, and each reports with a message how many
#' records it removes:
#'
#' 1. `date` becomes a `Date`. Partial dates are kept: `"2004-7"` becomes
#'    2004-07-01 and `"2004"` becomes 2004-01-01. `year` comes from the date,
#'    and `month` too when the date gives one; otherwise `month` is missing,
#'    not January.
#' 2. Province codes are written in full: `ON` and `ONT` become `Ontario`, `QC`
#'    becomes `Quebec`.
#' 3. Records whose `status` is in `exclude_status` are removed. Records with
#'    no status are kept, and their status stays missing.
#' 4. Records with the same coordinates and date are duplicates: only the
#'    first is kept. Records with a missing coordinate or date are never
#'    treated as duplicates.
#'
#' No record is removed for where it is: records far from the Great Lakes are
#' kept. `decimalLatitude` and `decimalLongitude` are converted to numbers,
#' with a warning if a value cannot be.
#'
#' @param occurrences Data frame. The records as read, every column as text.
#'   Must have the columns `key`, `date`, `state`, `status`, `recordType`,
#'   `hybas_id`, `decimalLatitude` and `decimalLongitude`.
#' @param exclude_status Character. The statuses to remove.
#'
#' @return A tibble with one row per record kept and the columns `key`,
#'   `date` (Date), `year` and `month` (integer), `state`, `status`,
#'   `record_type`, `hybas_id`, `latitude` and `longitude` (numeric).
#' @export
clean_occurrences <- function(occurrences,
                              exclude_status = c("failed", "extirpated",
                                                 "eradicated")) {
  needed <- c("key", "date", "state", "status", "recordType", "hybas_id",
              "decimalLatitude", "decimalLongitude")
  missing_cols <- setdiff(needed, names(occurrences))
  if (length(missing_cols) > 0) {
    stop("Column(s) not found in occurrences: ",
         paste(missing_cols, collapse = ", "), call. = FALSE)
  }

  occ <- dplyr::tibble(
    key         = as.character(occurrences$key),
    date_text   = trimws(as.character(occurrences$date)),
    state       = as.character(occurrences$state),
    status      = as.character(occurrences$status),
    record_type = as.character(occurrences$recordType),
    hybas_id    = as.character(occurrences$hybas_id),
    latitude    = to_number(occurrences$decimalLatitude, "decimalLatitude"),
    longitude   = to_number(occurrences$decimalLongitude, "decimalLongitude")
  )

  # 1. date becomes a Date; partial dates are set to the first day.
  n_before <- nrow(occ)
  parts <- strsplit(occ$date_text, "-", fixed = TRUE)
  date_part <- function(i) {
    suppressWarnings(as.integer(vapply(parts, function(p) p[i], character(1))))
  }
  y <- date_part(1)
  m <- date_part(2)
  d <- date_part(3)
  occ$date <- as.Date(
    sprintf("%04d-%02d-%02d", y, dplyr::coalesce(m, 1L), dplyr::coalesce(d, 1L)),
    format = "%Y-%m-%d"
  )
  occ$year  <- as.integer(format(occ$date, "%Y"))
  occ$month <- dplyr::if_else(is.na(m), NA_integer_,
                              as.integer(format(occ$date, "%m")))
  n_unread <- sum(is.na(occ$date) & !is.na(occ$date_text) & occ$date_text != "")
  if (n_unread > 0) {
    message("Dates: ", n_unread, " date(s) could not be read and are missing ",
            "(the records are kept)")
  }
  report_removed("Dates", n_before, nrow(occ))

  # 2. Province codes written in full.
  n_before <- nrow(occ)
  occ$state <- dplyr::case_when(
    occ$state %in% c("ON", "ONT") ~ "Ontario",
    occ$state %in% "QC"           ~ "Quebec",
    TRUE                          ~ occ$state
  )
  report_removed("Province codes", n_before, nrow(occ))

  # 3. Remove the excluded statuses; a missing status is kept.
  n_before <- nrow(occ)
  occ <- occ[is.na(occ$status) | !(occ$status %in% exclude_status), ]
  report_removed("Excluded statuses", n_before, nrow(occ))

  # 4. Duplicates: same coordinates and date; the first is kept.
  n_before <- nrow(occ)
  complete <- !is.na(occ$latitude) & !is.na(occ$longitude) & !is.na(occ$date)
  dup <- duplicated(occ[c("latitude", "longitude", "date")]) & complete
  occ <- occ[!dup, ]
  report_removed("Duplicates", n_before, nrow(occ))

  occ[c("key", "date", "year", "month", "state", "status", "record_type",
        "hybas_id", "latitude", "longitude")]
}

#' Convert text to numbers, warning about values that cannot be converted
#'
#' @param x Character. The values to convert.
#' @param name Character. Column name, used in the warning.
#' @return A numeric vector the length of `x`.
#' @noRd
to_number <- function(x, name) {
  num <- suppressWarnings(as.numeric(x))
  n_bad <- sum(is.na(num) & !is.na(x) & trimws(x) != "")
  if (n_bad > 0) {
    warning(n_bad, " value(s) in ", name,
            " could not be converted to numbers and are now NA", call. = FALSE)
  }
  num
}

#' Report how many records a cleaning step removed
#'
#' @param step Character. Name of the step.
#' @param n_before,n_after Integer. Number of records before and after.
#' @return `NULL`, invisibly; called for its message.
#' @noRd
report_removed <- function(step, n_before, n_after) {
  message(step, ": removed ", n_before - n_after, " record(s), ",
          n_after, " left")
  invisible(NULL)
}
