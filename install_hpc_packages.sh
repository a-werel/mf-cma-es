#!/bin/bash

set -euo pipefail

CRAN_MIRROR="https://cloud.r-project.org"
CRAN_PACKAGES="'here', 'yaml', 'ggplot2', 'pracma', 'logger', 'rlang', 'stringr', 'dqrng'"
CEC2013_REPOSITORY="https://github.com/ewarchul/cec2013.git"
CECS_REPOSITORY="https://codeberg.org/ewarchul/cecs.git"
CECS_VERSION_0_2_5_COMMIT="c9ea97d"
CECS_PATCH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/patches/cecs-evaluate-each-point-once.patch"

prepare_r_environment() {
  if [[ -n "${R_MODULE:-}" ]]; then
    module load "$R_MODULE"
  fi
  unset R_HOME
}

create_user_library() {
  USER_LIBRARY="$(Rscript -e 'cat(path.expand(Sys.getenv("R_LIBS_USER")))')"
  mkdir -p "$USER_LIBRARY"
  echo "Installing R packages into $USER_LIBRARY"
}

install_missing_cran_packages() {
  Rscript -e "
    missing_packages <- setdiff(c($CRAN_PACKAGES), rownames(installed.packages()))
    if (length(missing_packages) > 0) {
      install.packages(missing_packages, lib = '$USER_LIBRARY', repos = '$CRAN_MIRROR', Ncpus = 4)
    }
  "
}

install_from_git() {
  local repository="$1"
  local commit="$2"
  local patch_file="${3:-}"
  local source_dir
  source_dir="$(mktemp -d)"
  git clone --quiet "$repository" "$source_dir"
  git -C "$source_dir" checkout --quiet "$commit"
  if [[ -n "$patch_file" ]]; then
    git -C "$source_dir" apply "$patch_file"
  fi
  R CMD INSTALL -l "$USER_LIBRARY" "$source_dir"
  rm -rf "$source_dir"
}

check_installed_packages() {
  Rscript -e "
    required_packages <- c($CRAN_PACKAGES, 'cec2013', 'cecs')
    missing_packages <- Filter(function(package) !requireNamespace(package, quietly = TRUE), required_packages)
    if (length(missing_packages) > 0) stop('Still missing R packages: ', paste(missing_packages, collapse = ', '))
    cat('All R packages are installed.\n')
  "
}

main() {
  prepare_r_environment
  create_user_library
  install_missing_cran_packages
  install_from_git "$CEC2013_REPOSITORY" HEAD
  install_from_git "$CECS_REPOSITORY" "$CECS_VERSION_0_2_5_COMMIT" "$CECS_PATCH"
  check_installed_packages
}

main
