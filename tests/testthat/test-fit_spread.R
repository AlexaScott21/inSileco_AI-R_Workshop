make_spread <- function() {
  years <- 1990:2026
  set.seed(1)
  curve <- 200 / (1 + exp((2005 - years) / 5))
  data.frame(year = years,
             watersheds = curve + stats::rnorm(length(years), sd = 2))
}

test_that("fit_spread() returns one row per parameter", {
  out <- fit_spread(make_spread())

  expect_named(out, c("parameter", "estimate", "std_error"))
  expect_equal(out$parameter, c("asym", "xmid", "scal"))
  expect_type(out$estimate, "double")
  expect_true(all(out$std_error > 0))
})

test_that("fit_spread() recovers the parameters of a known curve", {
  expect_no_warning(out <- fit_spread(make_spread()))

  est <- stats::setNames(out$estimate, out$parameter)
  expect_equal(est[["asym"]], 200, tolerance = 0.02)
  expect_equal(est[["xmid"]], 2005, tolerance = 0.001)
  expect_equal(est[["scal"]], 5, tolerance = 0.05)
})

test_that("fit_spread() errors when a column is missing", {
  expect_error(fit_spread(data.frame(year = 1990:2000)), "watersheds")
})
