#!/bin/bash
#SBATCH --job-name=mf-cma-es-cba-vs-ppmf
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=128
#SBATCH --mem-per-cpu=1G
#SBATCH --time=08:00:00
#SBATCH --output=%x-%j.out

set -euo pipefail

PROJECT_DIR="${SLURM_SUBMIT_DIR:-$(pwd)}"
EXPERIMENT_DIR="$PROJECT_DIR/experiments/cba-vs-ppmf"
CEC2017_DATA_URL="https://github.com/ewarchul/cecxx/raw/cxx/data/cec2017.zip"
CEC2017_DATA_ZIP="${CEC2017_DATA_ZIP:-$EXPERIMENT_DIR/cec2017.zip}"
CECS_DATA_DIR="/tmp/R-cecs-data"

export RESULTS_DIR="${RESULTS_DIR:-$EXPERIMENT_DIR/data}"
export PLOTS_DIR="${PLOTS_DIR:-$EXPERIMENT_DIR/plots}"
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1

prepare_r_environment() {
  if [[ -n "${R_MODULE:-}" ]]; then
    module load "$R_MODULE"
  fi
  unset R_HOME
  if ! command -v Rscript > /dev/null; then
    echo "Rscript is not in PATH. Submit the job from a shell where 'which Rscript' works, or set R_MODULE." >&2
    exit 1
  fi
}

check_r_packages() {
  Rscript -e '
    required_packages <- c("cecs", "here", "yaml", "ggplot2", "pracma", "logger", "rlang", "dqrng")
    missing_packages <- Filter(function(package) !requireNamespace(package, quietly = TRUE), required_packages)
    if (length(missing_packages) > 0) stop("Missing R packages: ", paste(missing_packages, collapse = ", "))
  '
}

download_cec2017_data_if_missing() {
  if [[ ! -f "$CEC2017_DATA_ZIP" ]]; then
    curl -fsSL -o "$CEC2017_DATA_ZIP" "$CEC2017_DATA_URL"
  fi
}

unpack_cec2017_data_on_every_node() {
  srun --ntasks-per-node=1 --cpus-per-task=1 \
    bash -c "mkdir -p '$CECS_DATA_DIR' && unzip -oq '$CEC2017_DATA_ZIP' -d '$CECS_DATA_DIR'"
}

run_benchmark_on_every_node() {
  srun --ntasks-per-node=1 --cpus-per-task="$SLURM_CPUS_PER_TASK" \
    Rscript experiments/cba-vs-ppmf/run.R
}

main() {
  cd "$PROJECT_DIR"
  prepare_r_environment
  check_r_packages
  download_cec2017_data_if_missing
  unpack_cec2017_data_on_every_node
  mkdir -p "$RESULTS_DIR" "$PLOTS_DIR"
  run_benchmark_on_every_node
  Rscript experiments/cba-vs-ppmf/plot.R
}

main
