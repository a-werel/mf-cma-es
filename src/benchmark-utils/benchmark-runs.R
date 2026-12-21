read_benchmark_specification <- function(specification_file) {
  yaml::read_yaml(specification_file)
}

list_benchmark_runs <- function(specification) {
  runs <- expand.grid(
    repetition = seq_len(specification$repetitions),
    problem = unlist(specification$problems),
    solver_id = names(specification$solvers),
    dimension = unlist(specification$dimensions),
    stringsAsFactors = FALSE
  )
  runs[order(runs$dimension, decreasing = TRUE), ]
}

select_runs_for_shard <- function(runs, shard_index, shard_count) {
  runs[seq_len(nrow(runs)) %% shard_count == shard_index, ]
}

run_file_path <- function(results_dir, run) {
  file.path(
    results_dir, "runs", run$solver_id,
    paste0("D-", run$dimension), paste0("P-", run$problem), paste0("rep-", run$repetition, ".txt")
  )
}
