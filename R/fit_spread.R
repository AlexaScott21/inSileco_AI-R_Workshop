#' Fit a logistic curve to the number of watersheds reached
#'
#' Fits `watersheds = asym / (1 + exp((xmid - year) / scal))` by nonlinear
#' least squares ([stats::nls()]), with starting values from the self-starting
#' model [stats::SSlogis()].
#'
#' @param spread Data frame. The output of [summarise_spread()]. Must have the
#'   columns `year` and `watersheds`.
#'
#' @return A tibble with one row per parameter and the columns `parameter`,
#'   `estimate` and `std_error`. The parameters are `asym`, the number of
#'   watersheds the count levels off at; `xmid`, the year the spread was
#'   fastest; and `scal`, the pace of the rise in years (the smaller, the
#'   faster).
#' @export
fit_spread <- function(spread) {
  needed <- c("year", "watersheds")
  missing_cols <- setdiff(needed, names(spread))
  if (length(missing_cols) > 0) {
    stop("Column(s) not found in spread: ",
         paste(missing_cols, collapse = ", "), call. = FALSE)
  }

  # SSlogis() is the same curve: Asym / (1 + exp((xmid - input) / scal)).
  fit <- stats::nls(watersheds ~ stats::SSlogis(year, asym, xmid, scal),
                    data = spread)

  coefs <- summary(fit)$coefficients
  dplyr::tibble(
    parameter = rownames(coefs),
    estimate  = unname(coefs[, "Estimate"]),
    std_error = unname(coefs[, "Std. Error"])
  )
}
