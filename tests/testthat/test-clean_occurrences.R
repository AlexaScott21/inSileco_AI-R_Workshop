make_occurrences <- function(...) {
  occ <- data.frame(
    key              = c("00123", "456", "789", "1000", "1001", "1002"),
    date             = c("1996-10-29", "2004-7", "2004", "2010-5-3",
                         "2010-5-3", "2012-08-15"),
    state            = c("ON", "ONT", "QC", "Michigan", "Michigan", "Missouri"),
    status           = c(NA, "established", "failed", NA, NA, "extirpated"),
    recordType       = c("Specimen", "Literature", "Literature", "Literature",
                         "Literature", "Specimen"),
    hybas_id         = c("7070494800", "7070507040", "7070507040",
                         "7070494800", "7070494800", "7070507040"),
    decimalLatitude  = c("41.6", "42.1", "45.5", "43.0", "43.0", "38.6"),
    decimalLongitude = c("-87.6", "-88.0", "-73.6", "-86.2", "-86.2", "-90.2"),
    stringsAsFactors = FALSE
  )
  overrides <- list(...)
  occ[names(overrides)] <- overrides
  occ
}

clean_quietly <- function(...) suppressMessages(clean_occurrences(...))

test_that("clean_occurrences() returns the expected columns and types", {
  occ <- clean_quietly(make_occurrences())

  expect_named(occ, c("key", "date", "year", "month", "state", "status",
                      "record_type", "hybas_id", "latitude", "longitude"))
  expect_s3_class(occ$date, "Date")
  expect_type(occ$year, "integer")
  expect_type(occ$month, "integer")
  expect_type(occ$latitude, "double")
  expect_type(occ$key, "character")
  expect_equal(occ$key[1], "00123")
  expect_equal(occ$hybas_id[1], "7070494800")
})

test_that("partial dates are kept, and the month is missing when not given", {
  occ <- clean_quietly(make_occurrences(), exclude_status = character(0))

  expect_equal(occ$date[1:3], as.Date(c("1996-10-29", "2004-07-01",
                                        "2004-01-01")))
  expect_equal(occ$year[1:3], c(1996L, 2004L, 2004L))
  expect_equal(occ$month[1:3], c(10L, 7L, NA))
})

test_that("province codes are written in full", {
  occ <- clean_quietly(make_occurrences(), exclude_status = character(0))

  expect_equal(occ$state[1:3], c("Ontario", "Ontario", "Quebec"))
  expect_equal(occ$state[4], "Michigan")
})

test_that("excluded statuses are removed and missing statuses kept", {
  occ <- clean_quietly(make_occurrences())

  expect_false(any(occ$status %in% c("failed", "extirpated")))
  expect_true("00123" %in% occ$key)
  expect_true(is.na(occ$status[occ$key == "00123"]))
})

test_that("duplicates on coordinates and date keep only the first", {
  occ <- clean_quietly(make_occurrences())

  expect_true("1000" %in% occ$key)
  expect_false("1001" %in% occ$key)
})

test_that("no record is removed for where it is", {
  occ <- clean_quietly(make_occurrences(), exclude_status = character(0))

  # The Missouri record, on the Mississippi, is kept.
  expect_true("1002" %in% occ$key)
  expect_equal(nrow(occ), 5) # only the duplicate is removed
})

test_that("each step reports how many records it removes", {
  expect_message(clean_occurrences(make_occurrences()),
                 "Excluded statuses: removed 2 record")
  expect_message(clean_occurrences(make_occurrences()),
                 "Duplicates: removed 1 record")
})

test_that("bad coordinates warn and keep the row", {
  occ_in <- make_occurrences(decimalLatitude = c("41.6", "not a number",
                                                 "45.5", "43.0", "43.0",
                                                 "38.6"))
  expect_warning(occ <- clean_quietly(occ_in), "1 value")
  expect_true(is.na(occ$latitude[occ$key == "456"]))
})

test_that("clean_occurrences() errors when a column is missing", {
  occ_in <- make_occurrences()
  occ_in$hybas_id <- NULL
  expect_error(clean_quietly(occ_in), "hybas_id")
})
