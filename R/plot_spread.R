#' Plot the watersheds reached each year and the fitted logistic curve
#'
#' Shows the watersheds reached by the end of each year as points, and the
#' logistic curve fitted by [fit_spread()] as a line:
#' `watersheds = asym / (1 + exp((xmid - year) / scal))`.
#'
#' @param spread Data frame. The output of [summarise_spread()], with the
#'   columns `year` and `watersheds`.
#' @param parameters Data frame. The output of [fit_spread()], with the
#'   columns `parameter` and `estimate`, and the parameters `asym`, `xmid` and
#'   `scal`.
#'
#' @return A ggplot.
#' @export
plot_spread <- function(spread, parameters) {
  missing_cols <- setdiff(c("year", "watersheds"), names(spread))
  if (length(missing_cols) > 0) {
    stop("Column(s) not found in spread: ",
         paste(missing_cols, collapse = ", "), call. = FALSE)
  }
  est <- stats::setNames(parameters$estimate, parameters$parameter)
  missing_par <- setdiff(c("asym", "xmid", "scal"), names(est))
  if (length(missing_par) > 0) {
    stop("Parameter(s) not found in parameters: ",
         paste(missing_par, collapse = ", "), call. = FALSE)
  }

  # The curve is drawn at 200 evenly spaced years, so it looks smooth.
  curve <- data.frame(
    year = seq(min(spread$year), max(spread$year), length.out = 200)
  )
  curve$watersheds <- est[["asym"]] /
    (1 + exp((est[["xmid"]] - curve$year) / est[["scal"]]))

  ggplot2::ggplot(spread, ggplot2::aes(x = year, y = watersheds)) +
    ggplot2::geom_line(data = curve, colour = "grey40") +
    ggplot2::geom_point() +
    ggplot2::labs(x = "Year", y = "Watersheds reached") +
    ggplot2::theme_minimal()
}
