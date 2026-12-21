library(here)

source(here::here("src", "ecdf-utils", "report.R"))

benchmark_dir <- here::here("experiments", "benchmarks")
solver_names <- c("nm-cma-es-ppmf-w-linear", "vanilla-cma-es-csa-hsig", "vanilla-cma-es-ppmf-hsig")
dimensions <- c(10, 30, 50)

extract_benchmark_data_if_missing <- function() {
  if (!dir.exists(file.path(benchmark_dir, "data"))) {
    unzip(file.path(benchmark_dir, "publication-experiments-data.zip"), exdir = benchmark_dir)
  }
}

main <- function() {
  extract_benchmark_data_if_missing()
  solver_dirs <- file.path(benchmark_dir, "data", "cec17", solver_names)
  save_ecdf_report(solver_dirs, dimensions, file.path(benchmark_dir, "plots"))
}

main()
