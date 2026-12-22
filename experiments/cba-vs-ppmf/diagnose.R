library(here)

source(here::here("src", "solvers", "nm-cma-es-vectorized.R"))
source(here::here("src", "benchmark-utils", "cec2017-objective.R"))

diagnostic_dimension <- 30
diagnostic_iterations <- 70
diagnostic_problem <- 5
worker_count <- as.integer(Sys.getenv("SLURM_CPUS_PER_TASK", "1"))

objective_variants <- list(
  "cecs::cec2017 (stary)" = function() function(x) cecs::cec2017(diagnostic_problem, x),
  "bezposrednio .C (nowy)" = function() make_cec2017_objective(diagnostic_problem)
)

measure_microseconds_per_call <- function(call, repetitions = 10000) {
  1e6 * system.time(for (index in seq_len(repetitions)) call())[["elapsed"]] / repetitions
}

report_single_call_costs <- function() {
  cat("BLAS:", extSoftVersion()[["BLAS"]], "\nLAPACK:", La_library(), "\n")
  point <- runif(diagnostic_dimension, -100, 100)
  cat(sprintf("Sys.info(): %.1f us na wywolanie\n", measure_microseconds_per_call(Sys.info)))
  for (variant_name in names(objective_variants)) {
    objective <- objective_variants[[variant_name]]()
    cat(sprintf("%s: %.1f us na ewaluacje\n", variant_name, measure_microseconds_per_call(function() objective(point))))
  }
}

run_short_solver <- function(objective) {
  started_at <- proc.time()
  invisible(utils::capture.output(nm_cma_es_vectorized(
    runif(diagnostic_dimension, -100, 100), objective, lower = -100, upper = 100,
    control = list(maxiter = diagnostic_iterations, sigma_updater = "cba", diag.bestVal = TRUE)
  )))
  used <- proc.time() - started_at
  c(wall = used[["elapsed"]], cpu = used[["user.self"]] + used[["sys.self"]])
}

measure_parallel_runs <- function(variant_name, process_count) {
  timings <- parallel::mclapply(seq_len(process_count), function(index) {
    set.seed(index)
    run_short_solver(objective_variants[[variant_name]]())
  }, mc.cores = process_count, mc.preschedule = FALSE)
  timings <- do.call(rbind, timings)
  cat(sprintf(
    "%-24s procesy=%3d  czas=%6.1f s  CPU=%6.1f s  CPU/czas=%.2f\n",
    variant_name, process_count, mean(timings[, "wall"]), mean(timings[, "cpu"]),
    mean(timings[, "cpu"]) / mean(timings[, "wall"])
  ))
}

main <- function() {
  report_single_call_costs()
  for (variant_name in names(objective_variants)) {
    for (process_count in unique(c(1, worker_count))) {
      measure_parallel_runs(variant_name, process_count)
    }
  }
}

main()
