source(here::here("src", "benchmark-utils", "benchmark-runs.R"))

stop_if_runs_are_missing <- function(runs, results_dir) {
  run_files <- sapply(split(runs, seq_len(nrow(runs))), function(run) run_file_path(results_dir, run))
  missing_files <- run_files[!file.exists(run_files)]
  if (length(missing_files) > 0) {
    stop(length(missing_files), " runs have no results, e.g. ", paste(head(missing_files, 5), collapse = ", "))
  }
}

read_error_matrix <- function(results_dir, solver_id, problem, dimension, repetitions) {
  errors_per_repetition <- lapply(seq_len(repetitions), function(repetition) {
    run <- list(solver_id = solver_id, problem = problem, dimension = dimension, repetition = repetition)
    read.table(run_file_path(results_dir, run))[, 1]
  })
  do.call(cbind, errors_per_repetition)
}

save_error_matrix <- function(error_matrix, results_dir, solver_id, problem, dimension) {
  matrix_dir <- file.path(results_dir, "cec17", solver_id, "M")
  dir.create(matrix_dir, recursive = TRUE, showWarnings = FALSE)
  matrix_file <- file.path(matrix_dir, paste0("M-", problem, "-D-", dimension, ".txt"))
  write.table(error_matrix, matrix_file, sep = ",", col.names = FALSE, row.names = FALSE)
}

assemble_error_matrices <- function(specification, results_dir) {
  stop_if_runs_are_missing(list_benchmark_runs(specification), results_dir)
  cells <- unique(list_benchmark_runs(specification)[, c("solver_id", "problem", "dimension")])
  for (cell in split(cells, seq_len(nrow(cells)))) {
    error_matrix <- read_error_matrix(results_dir, cell$solver_id, cell$problem, cell$dimension, specification$repetitions)
    save_error_matrix(error_matrix, results_dir, cell$solver_id, cell$problem, cell$dimension)
  }
}
