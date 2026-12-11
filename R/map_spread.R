#' Map the records reached by the end of chosen years
#'
#' Draws one panel per year of `by_years`, each showing every record up to the
#' end of that year, coloured by the year of the record. Records with no year
#' or no coordinates cannot be placed and are not drawn; their number is
#' reported with a message.
#'
#' @param occurrences Data frame. The cleaned records, as returned by
#'   [clean_occurrences()], with the columns `year`, `latitude` and
#'   `longitude`.
#' @param by_years Numeric. The last year of each panel, in increasing order.
#'
#' @return A ggplot.
#' @export
map_spread <- function(occurrences, by_years) {
  missing_cols <- setdiff(c("year", "latitude", "longitude"), names(occurrences))
  if (length(missing_cols) > 0) {
    stop("Column(s) not found in occurrences: ",
         paste(missing_cols, collapse = ", "), call. = FALSE)
  }
  if (length(by_years) == 0 || anyNA(by_years) || is.unsorted(by_years,
                                                             strictly = TRUE)) {
    stop("by_years must be years in increasing order.", call. = FALSE)
  }

  usable <- !is.na(occurrences$year) & !is.na(occurrences$latitude) &
    !is.na(occurrences$longitude)
  message("Map: ", sum(!usable), " record(s) not drawn ",
          "(no year or no coordinates)")
  used <- occurrences[usable, c("year", "latitude", "longitude")]

  # One copy of the records up to the end of each year of by_years.
  panels <- lapply(by_years, function(y) {
    up_to <- used[used$year <= y, ]
    up_to$panel <- rep(paste("By the end of", y), nrow(up_to))
    up_to
  })
  panels <- do.call(rbind, panels)
  panels$panel <- factor(panels$panel,
                         levels = paste("By the end of", by_years))

  ggplot2::ggplot(panels,
                  ggplot2::aes(x = longitude, y = latitude, colour = year)) +
    ggplot2::geom_point(size = 0.6) +
    ggplot2::facet_wrap(ggplot2::vars(panel), drop = FALSE) +
    ggplot2::coord_quickmap(xlim = range(used$longitude),
                            ylim = range(used$latitude)) +
    ggplot2::scale_colour_viridis_c(name = "Year") +
    ggplot2::labs(x = "Longitude", y = "Latitude") +
    ggplot2::theme_bw()
}
