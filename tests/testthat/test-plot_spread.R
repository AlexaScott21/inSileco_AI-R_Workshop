make_spread <- function() {
  data.frame(year = 1990:1995, new_watersheds = c(1L, 0L, 2L, 3L, 1L, 0L),
             watersheds = c(1L, 1L, 3L, 6L, 7L, 7L))
}
make_parameters <- function() {
  data.frame(parameter = c("asym", "xmid", "scal"),
             estimate = c(7, 1992.5, 0.8), std_error = c(0.1, 0.1, 0.1))
}

test_that("plot_spread() returns a ggplot with points and a curve", {
  p <- plot_spread(make_spread(), make_parameters())

  expect_s3_class(p, "ggplot")
  geoms <- vapply(p$layers, function(l) class(l$geom)[1], character(1))
  expect_true(all(c("GeomPoint", "GeomLine") %in% geoms))
})

test_that("the curve follows the fitted parameters", {
  p <- plot_spread(make_spread(), make_parameters())
  curve <- p$layers[[1]]$data

  expect_equal(range(curve$year), c(1990, 1995))
  expect_equal(curve$watersheds,
               7 / (1 + exp((1992.5 - curve$year) / 0.8)))
})

test_that("the plot builds without warning", {
  p <- plot_spread(make_spread(), make_parameters())
  expect_no_warning(ggplot2::ggplot_build(p))
})

test_that("plot_spread() errors when a parameter is missing", {
  expect_error(plot_spread(make_spread(), make_parameters()[1:2, ]), "scal")
})
