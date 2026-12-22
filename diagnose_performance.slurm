#!/bin/bash
#SBATCH --job-name=mf-cma-es-diagnose
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=128
#SBATCH --mem-per-cpu=1G
#SBATCH --time=00:30:00
#SBATCH --output=%x-%j.out

set -euo pipefail

unset R_HOME
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1

report_node() {
  echo "Rscript: $(command -v Rscript)"
  echo "Node: $(hostname), nproc: $(nproc)"
  lscpu | grep -E "^(Model name|Socket\(s\)|Core\(s\) per socket|Thread\(s\) per core|CPU\(s\)):"
  grep -E "^passwd" /etc/nsswitch.conf || true
}

main() {
  cd "$SLURM_SUBMIT_DIR"
  mkdir -p /tmp/R-cecs-data
  unzip -oq experiments/cba-vs-ppmf/cec2017.zip -d /tmp/R-cecs-data
  report_node
  srun --cpus-per-task="$SLURM_CPUS_PER_TASK" Rscript experiments/cba-vs-ppmf/diagnose.R
}

main
