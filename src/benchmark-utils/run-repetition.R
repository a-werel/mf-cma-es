source(here::here("src", "solvers", "nm-cma-es-vectorized.R"))
source(here::here("src", "ecdf-utils", "ecdf.R"))
source(here::here("src", "benchmark-utils", "benchmark-runs.R"))
source(here::here("src", "benchmark-utils", "cec2017-objective.R"))

cec2017_optimum <- function(problem) {
  100 * problem
}

cec_budget <- function(dimension) {
  10000 * dimension
}

seed_for_run <- function(run) {
  run$dimension * 100000 + run$problem * 100 + run$repetition
}

pad_best_values_to_full_budget <- function(best_values, evaluations_used, budget) {
  if (evaluations_used >= budget) {
    return(best_values)
  }
  evaluations_per_iteration <- evaluations_used / length(best_values)
  full_budget_iterations <- ceiling(budget / evaluations_per_iteration)
  c(best_values, rep(tail(best_values, 1), full_budget_iterations - length(best_values)))
}

record_errors_at_budget_fractions <- function(result, problem, dimension) {
  best_values <- pad_best_values_to_full_budget(result$diagnostic$bestVal[, 1], result$n.evals, cec_budget(dimension))
  recorded_iterations <- ceiling(budget_fractions * length(best_values))
  abs(best_values[recorded_iterations] - cec2017_optimum(problem))
}

run_repetition <- function(run, solver_control) {
  set.seed(seed_for_run(run))
  objective <- make_cec2017_objective(run$problem)
  starting_point <- runif(run$dimension, -100, 100)
  invisible(utils::capture.output(
    result <- nm_cma_es_vectorized(starting_point, objective, lower = -100, upper = 100, control = c(solver_control, vectorized = TRUE))
  ))
  record_errors_at_budget_fractions(result, run$problem, run$dimension)
}

save_errors_atomically <- function(errors, run_file) {
  dir.create(dirname(run_file), recursive = TRUE, showWarnings = FALSE)
  unfinished_file <- paste0(run_file, ".unfinished")
  write.table(errors, unfinished_file, col.names = FALSE, row.names = FALSE)
  file.rename(unfinished_file, run_file)
}

run_and_save_repetition <- function(run, solver_control, results_dir) {
  run_file <- run_file_path(results_dir, run)
  if (file.exists(run_file)) {
    return(run_file)
  }
  started_at <- Sys.time()
  save_errors_atomically(run_repetition(run, solver_control), run_file)
  elapsed_minutes <- round(as.numeric(Sys.time() - started_at, units = "mins"), 2)
  message(sprintf("Done %s D=%d F%d rep %d in %.2f min", run$solver_id, run$dimension, run$problem, run$repetition, elapsed_minutes))
  run_file
}
