source(here::here("src", "ecdf-utils", "data-utils.R"))

budget_fractions <- c(0.01, 0.02, 0.03, 0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0)
budget_steps <- log10(10000) * budget_fractions
threshold_spacing_in_log10 <- 0.2

compute_error_thresholds <- function(problem_errors, error_floor = 1e-8) {
  final_budget_step <- length(budget_steps)
  best_final_error <- min(sapply(problem_errors, function(errors) min(errors[final_budget_step, ])))
  worst_initial_error <- max(sapply(problem_errors, function(errors) max(errors[1, ])))
  lowest_exponent <- log10(max(best_final_error, error_floor)) / threshold_spacing_in_log10
  highest_exponent <- log10(worst_initial_error) / threshold_spacing_in_log10
  10^(threshold_spacing_in_log10 * seq(lowest_exponent, highest_exponent))
}

count_reached_targets <- function(errors, thresholds) {
  sapply(seq_along(budget_steps), function(budget_step) {
    sum(outer(errors[budget_step, ], thresholds, "<"))
  })
}

compute_solver_ecdf <- function(solver_name, benchmark_errors, thresholds_per_problem) {
  reached_targets_per_problem <- mapply(function(problem_errors, thresholds) {
    count_reached_targets(problem_errors[[solver_name]], thresholds)
  }, benchmark_errors, thresholds_per_problem)
  all_targets_per_problem <- mapply(function(problem_errors, thresholds) {
    length(thresholds) * ncol(problem_errors[[solver_name]])
  }, benchmark_errors, thresholds_per_problem)
  rowSums(as.matrix(reached_targets_per_problem)) / sum(all_targets_per_problem)
}

compute_ecdf <- function(solver_dirs, problems, dimension) {
  benchmark_errors <- load_benchmark_errors(solver_dirs, problems, dimension)
  thresholds_per_problem <- lapply(benchmark_errors, compute_error_thresholds)
  ecdf_per_solver <- lapply(basename(solver_dirs), function(solver_name) {
    data.frame(
      method = solver_name,
      budget_step = budget_steps,
      proportion_of_reached_targets = compute_solver_ecdf(solver_name, benchmark_errors, thresholds_per_problem)
    )
  })
  do.call(rbind, ecdf_per_solver)
}

compute_area_under_ecdf <- function(ecdf_data) {
  ecdf_per_solver <- split(ecdf_data, ecdf_data$method)
  data.frame(
    method = names(ecdf_per_solver),
    area_under_ecdf = sapply(ecdf_per_solver, function(solver_ecdf) {
      pracma::trapz(solver_ecdf$budget_step, solver_ecdf$proportion_of_reached_targets)
    }),
    row.names = NULL
  )
}
