library(here)

source(here::here("src", "benchmark-utils", "run-repetition.R"))

specification <- read_benchmark_specification(here::here("experiments", "cba-vs-ppmf", "specification.yml"))

stop_if_any_run_failed <- function(outcomes) {
  failures <- Filter(function(outcome) inherits(outcome, "try-error"), outcomes)
  for (failure in failures) {
    message("Run failed: ", failure)
  }
  if (length(failures) > 0) {
    quit(status = 1)
  }
}

main <- function() {
  stop_if_cecs_is_not_patched()
  shard_index <- as.integer(Sys.getenv("SLURM_PROCID", "0"))
  shard_count <- as.integer(Sys.getenv("SLURM_NTASKS", "1"))
  worker_count <- as.integer(Sys.getenv("SLURM_CPUS_PER_TASK", parallel::detectCores()))
  runs <- select_runs_for_shard(list_benchmark_runs(specification), shard_index, shard_count)
  outcomes <- parallel::mclapply(split(runs, seq_len(nrow(runs))), function(run) {
    run_and_save_repetition(run, specification$solvers[[run$solver_id]], Sys.getenv("RESULTS_DIR"))
  }, mc.cores = worker_count, mc.preschedule = FALSE)
  stop_if_any_run_failed(outcomes)
}

main()
