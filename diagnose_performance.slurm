#!/bin/bash
#SBATCH --job-name=mf-cma-es-diagnose
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=128
#SBATCH --mem-per-cpu=1G
#SBATCH --time=00:30:00
#SBATCH --output=%x-%j.out

set -euo pipefail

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

report_node() {
  echo "Rscript: $(command -v Rscript)"
  echo "Node: $(hostname)"
  grep -E "^Cpus_allowed_list" /proc/self/status
  lscpu | grep -E "^(Model name|Socket\(s\)|Core\(s\) per socket|Thread\(s\) per core|CPU\(s\)):"
  grep -E "^passwd" /etc/nsswitch.conf || true
}

main() {
  cd "$SLURM_SUBMIT_DIR"
  prepare_r_environment
  mkdir -p /tmp/R-cecs-data
  unzip -oq experiments/cba-vs-ppmf/cec2017.zip -d /tmp/R-cecs-data
  report_node
  srun --cpus-per-task="$SLURM_CPUS_PER_TASK" Rscript experiments/cba-vs-ppmf/diagnose.R
}

main
