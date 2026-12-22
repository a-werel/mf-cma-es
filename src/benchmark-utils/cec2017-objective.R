make_cec2017_objective <- function(problem) {
  data_dir <- as.character(cecs:::get_cec_dirpath("cec2017"))
  function(points_in_columns) {
    points_in_rows <- t(as.matrix(points_in_columns))
    .C(
      "cecs",
      extdatadir = data_dir,
      suite = "",
      cec = 17L,
      problem = as.integer(problem),
      input = as.double(points_in_rows),
      row = nrow(points_in_rows),
      col = ncol(points_in_rows),
      output = double(nrow(points_in_rows)),
      PACKAGE = "cecs"
    )$output
  }
}

stop_if_cecs_is_not_patched <- function() {
  objective <- make_cec2017_objective(5)
  population <- matrix(runif(30), nrow = 10, ncol = 3)
  if (!identical(objective(population), apply(population, 2, objective))) {
    stop("Installed cecs evaluates populations incorrectly. Reinstall it with install_hpc_packages.sh, which applies patches/cecs-evaluate-each-point-once.patch.")
  }
}
