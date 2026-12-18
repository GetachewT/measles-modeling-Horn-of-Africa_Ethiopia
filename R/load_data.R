# Reading, validating and aggregating case data --------------------------------

#' Read a case file with columns `date` (YYYY-MM-DD) and `cases`
read_case_data <- function(path) {
  stopifnot(file.exists(path))
  df <- utils::read.csv(path, stringsAsFactors = FALSE)
  validate_case_data(df)
  df$date <- as.Date(df$date)
  df[order(df$date), c("date", "cases")]
}

#' Basic checks; stops with a clear message if something is wrong
validate_case_data <- function(df) {
  if (!all(c("date", "cases") %in% names(df))) {
    stop("Case data must have columns 'date' and 'cases'.")
  }
  if (anyNA(as.Date(df$date, optional = TRUE))) {
    stop("Some dates could not be parsed. Use the format YYYY-MM-DD.")
  }
  if (anyNA(df$cases)) stop("Missing values found in 'cases'.")
  if (any(df$cases < 0)) stop("Negative case counts found.")
  invisible(TRUE)
}

#' Aggregate to weeks starting on Monday, filling empty weeks with 0
to_weekly <- function(df) {
  df$week_start <- df$date - (as.integer(format(df$date, "%u")) - 1L)
  agg <- stats::aggregate(cases ~ week_start, data = df, FUN = sum)
  all_weeks <- data.frame(
    week_start = seq(min(agg$week_start), max(agg$week_start), by = 7)
  )
  out <- merge(all_weeks, agg, by = "week_start", all.x = TRUE)
  out$cases[is.na(out$cases)] <- 0
  out$week <- seq_len(nrow(out))
  out[, c("week", "week_start", "cases")]
}
