#!/bin/bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 images/original/input.gif"
  exit 1
fi

INPUT="$1"
OUT_DIR="images/processed"
RESULTS="images/results_table.csv"
mkdir -p "$OUT_DIR"

echo "Version,Resources,Time,Speedup" > "$RESULTS"

extract_total() {
  awk '/^T / {print $2}' | tail -n 1
}

run_and_capture_total() {
  local cmd="$1"
  eval "$cmd" | extract_total
}

echo "Building all targets..."
make -j sobelf sobelf_omp sobelf_cuda_naive sobelf_cuda_opt

BASE_OUT="$OUT_DIR/serial-sobel.gif"
SERIAL_T=$(run_and_capture_total "./sobelf '$INPUT' '$BASE_OUT'")
echo "Serial,1 CPU,$SERIAL_T,1.0" >> "$RESULTS"

for t in 2 4 8; do
  OUT="$OUT_DIR/omp-${t}-sobel.gif"
  OMP_T=$(run_and_capture_total "OMP_NUM_THREADS=$t ./sobelf_omp '$INPUT' '$OUT'")
  SPEED=$(awk -v s="$SERIAL_T" -v v="$OMP_T" 'BEGIN { printf "%.4f", s / v }')
  echo "OpenMP,${t} threads,$OMP_T,$SPEED" >> "$RESULTS"
done

if command -v mpicc >/dev/null 2>&1 && command -v mpirun >/dev/null 2>&1; then
  make sobelf_mpi
  for p in 2 4 8; do
    OUT="$OUT_DIR/mpi-${p}-sobel.gif"
    MPI_T=$(run_and_capture_total "mpirun -np $p ./sobelf_mpi '$INPUT' '$OUT'")
    SPEED=$(awk -v s="$SERIAL_T" -v v="$MPI_T" 'BEGIN { printf "%.4f", s / v }')
    echo "MPI,${p} processes,$MPI_T,$SPEED" >> "$RESULTS"
  done
else
  echo "MPI,N/A,N/A,N/A" >> "$RESULTS"
fi

NAIVE_OUT="$OUT_DIR/cuda-naive-sobel.gif"
CUDA_NAIVE_T=$(run_and_capture_total "./sobelf_cuda_naive '$INPUT' '$NAIVE_OUT'")
NAIVE_SPEED=$(awk -v s="$SERIAL_T" -v v="$CUDA_NAIVE_T" 'BEGIN { printf "%.4f", s / v }')
echo "CUDA naive,GPU,$CUDA_NAIVE_T,$NAIVE_SPEED" >> "$RESULTS"

OPT_OUT="$OUT_DIR/cuda-opt-sobel.gif"
CUDA_OPT_T=$(run_and_capture_total "./sobelf_cuda_opt '$INPUT' '$OPT_OUT'")
OPT_SPEED=$(awk -v s="$SERIAL_T" -v v="$CUDA_OPT_T" 'BEGIN { printf "%.4f", s / v }')
echo "CUDA optimized,GPU,$CUDA_OPT_T,$OPT_SPEED" >> "$RESULTS"

echo "Saved benchmark table to $RESULTS"
cat "$RESULTS"
