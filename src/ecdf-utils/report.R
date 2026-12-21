source(here::here("src", "ecdf-utils", "plot.R"))

cec2017_problems <- 1:30

save_ecdf_plots <- function(solver_dirs, dimension, plots_dir) {
  ggplot2::ggsave(
    file.path(plots_dir, paste0("ecdf-cec17-function-classes-D-", dimension, ".pdf")),
    plot_ecdf_per_function_class(solver_dirs, dimension),
    width = 14, height = 10
  )
  ggplot2::ggsave(
    file.path(plots_dir, paste0("ecdf-cec17-problems-D-", dimension, ".pdf")),
    plot_ecdf_per_problem(solver_dirs, cec2017_problems, dimension),
    width = 28, height = 20
  )
}

compute_area_under_ecdf_per_dimension <- function(solver_dirs, dimensions) {
  areas_per_dimension <- lapply(dimensions, function(dimension) {
    areas <- compute_area_under_ecdf(compute_ecdf(solver_dirs, cec2017_problems, dimension))
    areas$dimension <- dimension
    areas
  })
  do.call(rbind, areas_per_dimension)
}

save_ecdf_report <- function(solver_dirs, dimensions, plots_dir) {
  dir.create(plots_dir, showWarnings = FALSE, recursive = TRUE)
  for (dimension in dimensions) {
    save_ecdf_plots(solver_dirs, dimension, plots_dir)
  }
  areas <- compute_area_under_ecdf_per_dimension(solver_dirs, dimensions)
  write.csv(areas, file.path(plots_dir, "area-under-ecdf-cec17.csv"), row.names = FALSE)
}
