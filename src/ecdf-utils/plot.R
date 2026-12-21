library(ggplot2)

source(here::here("src", "common.R"))
source(here::here("src", "ecdf-utils", "ecdf.R"))

cec2017_function_classes <- list(
  "Functions: 1 - 3" = 1:3,
  "Functions: 4 - 10" = 4:10,
  "Functions: 11 - 20" = 11:20,
  "Functions: 21 - 30" = 21:30
)

plot_ecdf <- function(ecdf_data) {
  ggplot2::ggplot(ecdf_data, ggplot2::aes(x = budget_step, y = proportion_of_reached_targets, color = method)) +
    ggplot2::geom_point(ggplot2::aes(shape = method), size = 0.5) +
    ggplot2::geom_line(ggplot2::aes(linetype = method), linewidth = 1.2) +
    ggplot2::scale_colour_brewer(palette = "Dark2") +
    ggplot2::ylim(0, 1) +
    make_ew_theme() +
    ggplot2::labs(color = "Method", shape = "Method", linetype = "Method") +
    ggplot2::xlab("log10 of (f-evals / dimension)") +
    ggplot2::ylab("Proportion of function + target pairs")
}

compute_ecdf_per_panel <- function(solver_dirs, problems_per_panel, dimension) {
  ecdf_per_panel <- lapply(names(problems_per_panel), function(panel_name) {
    panel_ecdf <- compute_ecdf(solver_dirs, problems_per_panel[[panel_name]], dimension)
    panel_ecdf$panel <- panel_name
    panel_ecdf
  })
  ecdf_data <- do.call(rbind, ecdf_per_panel)
  ecdf_data$panel <- factor(ecdf_data$panel, levels = names(problems_per_panel))
  ecdf_data
}

plot_ecdf_per_panel <- function(solver_dirs, problems_per_panel, dimension) {
  compute_ecdf_per_panel(solver_dirs, problems_per_panel, dimension) |>
    plot_ecdf() +
    ggplot2::facet_wrap(~panel) +
    ggplot2::ggtitle(paste0("CEC: 17, Dimension: ", dimension))
}

plot_ecdf_per_function_class <- function(solver_dirs, dimension) {
  plot_ecdf_per_panel(solver_dirs, cec2017_function_classes, dimension)
}

plot_ecdf_per_problem <- function(solver_dirs, problems, dimension) {
  problems_per_panel <- setNames(as.list(problems), paste("Function:", problems))
  plot_ecdf_per_panel(solver_dirs, problems_per_panel, dimension)
}
