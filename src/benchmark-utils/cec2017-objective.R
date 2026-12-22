make_cec2017_objective <- function(problem) {
  data_dir <- as.character(cecs:::get_cec_dirpath("cec2017"))
  function(x) {
    .C(
      "cecs",
      extdatadir = data_dir,
      suite = "",
      cec = 17L,
      problem = as.integer(problem),
      input = as.double(x),
      row = 1L,
      col = length(x),
      output = double(1),
      PACKAGE = "cecs"
    )$output
  }
}
