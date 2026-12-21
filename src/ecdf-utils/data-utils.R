load_error_matrix <- function(solver_dir, problem, dimension) {
  result_file <- file.path(solver_dir, "M", paste0("M-", problem, "-D-", dimension, ".txt"))
  as.matrix(read.table(result_file, sep = ","))
}

load_problem_errors <- function(solver_dirs, problem, dimension) {
  errors_per_solver <- lapply(solver_dirs, load_error_matrix, problem, dimension)
  setNames(errors_per_solver, basename(solver_dirs))
}

load_benchmark_errors <- function(solver_dirs, problems, dimension) {
  lapply(problems, function(problem) load_problem_errors(solver_dirs, problem, dimension))
}
