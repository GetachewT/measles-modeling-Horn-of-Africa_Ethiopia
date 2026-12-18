# Plot helpers (ggplot2) ---------------------------------------------------------

#' Save a plot to results/figures
save_plot <- function(p, filename, width = 8, height = 5) {
  dir <- here::here("results", "figures")
  ensure_dir(dir)
  ggplot2::ggsave(file.path(dir, filename), p, width = width, height = height, dpi = 300)
}

#' Deterministic SEIR trajectories
plot_seir <- function(sol, compartments = c("S", "E", "I", "R"),
                      title = "Deterministic SEIR model") {
  long <- do.call(rbind, lapply(compartments, function(cmp) {
    data.frame(time = sol$time, compartment = cmp, value = sol[[cmp]])
  }))
  long$compartment <- factor(long$compartment, levels = compartments)
  ggplot2::ggplot(long, ggplot2::aes(time, value, colour = compartment)) +
    ggplot2::geom_line(linewidth = 0.9) +
    ggplot2::labs(title = title, x = "Day", y = "People", colour = NULL) +
    ggplot2::theme_minimal()
}

#' Stochastic ensemble of infectious people, optionally with the deterministic curve
plot_stochastic <- function(sims, det_sol = NULL, det_scale = 1) {
  p <- ggplot2::ggplot(sims, ggplot2::aes(time, I, group = run)) +
    ggplot2::geom_line(alpha = 0.25, colour = "steelblue") +
    ggplot2::labs(title = "Stochastic SEIR: infectious people across runs",
                  x = "Day", y = "Infectious") +
    ggplot2::theme_minimal()
  if (!is.null(det_sol)) {
    p <- p + ggplot2::geom_line(
      data = data.frame(time = det_sol$time, I = det_sol$I * det_scale),
      ggplot2::aes(time, I), inherit.aes = FALSE, colour = "firebrick", linewidth = 1
    )
  }
  p
}

#' Histogram of final outbreak sizes
plot_final_sizes <- function(run_summary) {
  ggplot2::ggplot(run_summary, ggplot2::aes(final_size)) +
    ggplot2::geom_histogram(bins = 30, fill = "steelblue", colour = "white") +
    ggplot2::labs(title = "Distribution of outbreak sizes", x = "Total cases", y = "Runs") +
    ggplot2::theme_minimal()
}

#' Age-structured trajectories for one compartment
plot_age <- function(long, compartment = "I") {
  d <- long[long$compartment == compartment, ]
  ggplot2::ggplot(d, ggplot2::aes(time, value, colour = age_group)) +
    ggplot2::geom_line(linewidth = 0.9) +
    ggplot2::labs(title = paste("Age-structured SEIR:", compartment),
                  x = "Day", y = "People", colour = "Age group") +
    ggplot2::theme_minimal()
}

#' Observed vs fitted weekly cases
plot_fit <- function(fit) {
  ggplot2::ggplot(fit$data, ggplot2::aes(week)) +
    ggplot2::geom_col(ggplot2::aes(y = observed), fill = "grey70") +
    ggplot2::geom_line(ggplot2::aes(y = fitted), colour = "firebrick", linewidth = 1) +
    ggplot2::labs(title = "SEIR model fitted to weekly cases",
                  x = "Week", y = "Reported cases") +
    ggplot2::theme_minimal()
}

#' Infectious people over time for each scenario
plot_scenarios <- function(trajectories) {
  ggplot2::ggplot(trajectories, ggplot2::aes(time, I, colour = scenario)) +
    ggplot2::geom_line(linewidth = 0.9) +
    ggplot2::labs(title = "Vaccination scenarios", x = "Day",
                  y = "Infectious people", colour = NULL) +
    ggplot2::theme_minimal()
}

#' Attack rate (and outbreak probability) against vaccination coverage
plot_coverage_sweep <- function(det, stoch = NULL, hit = NULL) {
  p <- ggplot2::ggplot(det, ggplot2::aes(coverage, attack_rate)) +
    ggplot2::geom_line(linewidth = 1, colour = "steelblue") +
    ggplot2::labs(title = "Effect of vaccination coverage",
                  x = "Vaccination coverage", y = "Attack rate (deterministic)") +
    ggplot2::theme_minimal()
  if (!is.null(stoch)) {
    p <- p + ggplot2::geom_point(data = stoch,
                                 ggplot2::aes(coverage, prob_major_outbreak),
                                 colour = "firebrick") +
      ggplot2::geom_line(data = stoch,
                         ggplot2::aes(coverage, prob_major_outbreak),
                         colour = "firebrick", linetype = "dashed") +
      ggplot2::labs(subtitle = "Red: probability of a major outbreak (stochastic)")
  }
  if (!is.null(hit) && hit <= 1) {
    p <- p + ggplot2::geom_vline(xintercept = hit, linetype = "dotted")
  }
  p
}

#' Attack rate by age group for each age scenario
plot_age_scenarios <- function(df) {
  ggplot2::ggplot(df, ggplot2::aes(age_group, attack_rate, fill = scenario)) +
    ggplot2::geom_col(position = "dodge") +
    ggplot2::labs(title = "Attack rate by age group and scenario",
                  x = "Age group", y = "Attack rate", fill = NULL) +
    ggplot2::theme_minimal()
}
