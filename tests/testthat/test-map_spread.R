make_cleaned <- function() {
  data.frame(
    year      = c(1990L, 1994L, 2000L, 2010L, NA, 2012L),
    latitude  = c(46.7, 42.0, 46.5, 38.0, 41.0, NA),
    longitude = c(-92.1, -87.6, -72.0, -90.2, -83.0, -80.0)
  )
}

test_that("map_spread() returns one panel per year of by_years", {
  p <- suppressMessages(map_spread(make_cleaned(), by_years = c(1995, 2010)))

  expect_s3_class(p, "ggplot")
  expect_equal(levels(p$data$panel),
               c("By the end of 1995", "By the end of 2010"))
})

test_that("each panel shows every record up to the end of its year", {
  p <- suppressMessages(map_spread(make_cleaned(), by_years = c(1995, 2010)))

  n <- table(p$data$panel)
  expect_equal(as.integer(n), c(2L, 4L))
  expect_true(all(p$data$year[p$data$panel == "By the end of 1995"] <= 1995))
})

test_that("records with no year or coordinates are reported, not drawn", {
  expect_message(map_spread(make_cleaned(), by_years = 2015),
                 "2 record\\(s\\) not drawn")
  p <- suppressMessages(map_spread(make_cleaned(), by_years = 2015))
  expect_no_warning(ggplot2::ggplot_build(p))
})

test_that("map_spread() errors when by_years is not increasing", {
  expect_error(map_spread(make_cleaned(), by_years = c(2005, 1995)),
               "increasing")
})
