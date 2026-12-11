make_cleaned <- function() {
  data.frame(
    year     = c(1990L, 1990L, 1993L, 1993L, 1994L, 1995L, NA),
    hybas_id = c("A", "A", "B", "A", NA, "C", "D"),
    stringsAsFactors = FALSE
  )
}

test_that("summarise_spread() returns one row per year, first to last", {
  out <- suppressMessages(summarise_spread(make_cleaned()))

  expect_named(out, c("year", "new_watersheds", "watersheds"))
  expect_equal(out$year, 1990:1995)
  expect_type(out$new_watersheds, "integer")
  expect_type(out$watersheds, "integer")
})

test_that("watersheds are counted in the year first reached, 0 when none", {
  out <- suppressMessages(summarise_spread(make_cleaned()))

  expect_equal(out$new_watersheds, c(1L, 0L, 0L, 1L, 0L, 1L))
  expect_equal(out$watersheds, c(1L, 1L, 1L, 2L, 2L, 3L))
  expect_equal(sum(out$new_watersheds), utils::tail(out$watersheds, 1))
})

test_that("records with no watershed or no year are reported", {
  expect_message(summarise_spread(make_cleaned()), "2 record\\(s\\) not used")
})

test_that("summarise_spread() errors when a column is missing", {
  expect_error(summarise_spread(data.frame(year = 1990L)), "hybas_id")
})
