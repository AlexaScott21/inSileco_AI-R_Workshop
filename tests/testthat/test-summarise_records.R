make_cleaned <- function() {
  data.frame(
    key         = as.character(1:7),
    year        = c(1990L, 1990L, 1990L, 2021L, 2021L, 2021L, 2021L),
    status      = c("established", "established", NA, NA, NA,
                    "established", "unknown"),
    record_type = c("Specimen", "Specimen", "Specimen", "Literature",
                    "Literature", "Literature", "Literature"),
    stringsAsFactors = FALSE
  )
}

test_that("summarise_records() returns the expected columns and types", {
  out <- summarise_records(make_cleaned())

  expect_named(out, c("year", "status", "record_type", "records"))
  expect_type(out$year, "integer")
  expect_type(out$records, "integer")
})

test_that("one row per year, status, and record type found", {
  out <- summarise_records(make_cleaned())

  expect_equal(nrow(out), 5)
  expect_equal(sum(out$records), nrow(make_cleaned()))
  expect_equal(
    out$records[out$year == 1990 & out$status %in% "established"], 2L
  )
})

test_that("records with no status form a group of their own", {
  out <- summarise_records(make_cleaned())

  no_status <- out[is.na(out$status), ]
  expect_equal(nrow(no_status), 2)
  expect_equal(no_status$records[no_status$year == 2021], 2L)
})

test_that("years with no record are absent", {
  out <- summarise_records(make_cleaned())

  expect_equal(sort(unique(out$year)), c(1990L, 2021L))
  expect_false(any(out$records == 0))
})

test_that("summarise_records() errors when a column is missing", {
  cleaned <- make_cleaned()
  cleaned$record_type <- NULL
  expect_error(summarise_records(cleaned), "record_type")
})
