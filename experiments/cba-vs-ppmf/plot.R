library(here)

source(here::here("src", "benchmark-utils", "assemble-results.R"))
source(here::here("src", "ecdf-utils", "report.R"))

specification <- read_benchmark_specification(here::here("experiments", "cba-vs-ppmf", "specification.yml"))

main <- function() {
  results_dir <- Sys.getenv("RESULTS_DIR")
  assemble_error_matrices(specification, results_dir)
  solver_dirs <- file.path(results_dir, "cec17", names(specification$solvers))
  save_ecdf_report(solver_dirs, unlist(specification$dimensions), Sys.getenv("PLOTS_DIR"))
}

main()
