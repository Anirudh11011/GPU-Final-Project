#!/bin/bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 images/original/input.gif"
  exit 1
fi

INPUT="$1"
OUT_DIR="images/processed"
SOBEL_RESULTS="images/results_table_sobel.csv"
GAUSSIAN_RESULTS="images/results_table_gaussian.csv"
COMBINED_RESULTS="images/results_table_combined.csv"
mkdir -p "$OUT_DIR"

echo "Version,Resources,Time,Speedup" > "$SOBEL_RESULTS"
echo "Version,Resources,Time,Speedup" > "$GAUSSIAN_RESULTS"
echo "Filter,Version,Resources,Time,Speedup" > "$COMBINED_RESULTS"

extract_total() {
  awk '/^T / {print $2}' | tail -n 1
}

run_and_capture_total() {
  local cmd="$1"
  eval "$cmd" | extract_total
}

echo "Building all targets..."
make -j sobelf sobelf_omp sobelf_cuda_naive sobelf_cuda_opt gaussf gaussf_omp gaussf_cuda_naive gaussf_cuda_opt

BASE_OUT="$OUT_DIR/serial-sobel.gif"
SERIAL_T=$(run_and_capture_total "./sobelf '$INPUT' '$BASE_OUT'")
echo "Serial,1 CPU,$SERIAL_T,1.0" >> "$SOBEL_RESULTS"
echo "Sobel,Serial,1 CPU,$SERIAL_T,1.0" >> "$COMBINED_RESULTS"

for t in 2 4 8; do
  OUT="$OUT_DIR/omp-${t}-sobel.gif"
  OMP_T=$(run_and_capture_total "OMP_NUM_THREADS=$t ./sobelf_omp '$INPUT' '$OUT'")
  SPEED=$(awk -v s="$SERIAL_T" -v v="$OMP_T" 'BEGIN { printf "%.4f", s / v }')
  echo "OpenMP,${t} threads,$OMP_T,$SPEED" >> "$SOBEL_RESULTS"
  echo "Sobel,OpenMP,${t} threads,$OMP_T,$SPEED" >> "$COMBINED_RESULTS"
done

if command -v mpicc >/dev/null 2>&1 && command -v mpirun >/dev/null 2>&1; then
  make sobelf_mpi
  for p in 2 4 8; do
    OUT="$OUT_DIR/mpi-${p}-sobel.gif"
    MPI_T=$(run_and_capture_total "mpirun -np $p ./sobelf_mpi '$INPUT' '$OUT'")
    SPEED=$(awk -v s="$SERIAL_T" -v v="$MPI_T" 'BEGIN { printf "%.4f", s / v }')
    echo "MPI,${p} processes,$MPI_T,$SPEED" >> "$SOBEL_RESULTS"
  done
else
  echo "MPI,N/A,N/A,N/A" >> "$SOBEL_RESULTS"
fi

NAIVE_OUT="$OUT_DIR/cuda-naive-sobel.gif"
CUDA_NAIVE_T=$(run_and_capture_total "./sobelf_cuda_naive '$INPUT' '$NAIVE_OUT'")
NAIVE_SPEED=$(awk -v s="$SERIAL_T" -v v="$CUDA_NAIVE_T" 'BEGIN { printf "%.4f", s / v }')
echo "CUDA naive,GPU,$CUDA_NAIVE_T,$NAIVE_SPEED" >> "$SOBEL_RESULTS"
echo "Sobel,CUDA naive,GPU,$CUDA_NAIVE_T,$NAIVE_SPEED" >> "$COMBINED_RESULTS"

OPT_OUT="$OUT_DIR/cuda-opt-sobel.gif"
CUDA_OPT_T=$(run_and_capture_total "./sobelf_cuda_opt '$INPUT' '$OPT_OUT'")
OPT_SPEED=$(awk -v s="$SERIAL_T" -v v="$CUDA_OPT_T" 'BEGIN { printf "%.4f", s / v }')
echo "CUDA optimized,GPU,$CUDA_OPT_T,$OPT_SPEED" >> "$SOBEL_RESULTS"
echo "Sobel,CUDA optimized,GPU,$CUDA_OPT_T,$OPT_SPEED" >> "$COMBINED_RESULTS"

GAUSS_BASE_OUT="$OUT_DIR/serial-gaussian.gif"
GAUSS_SERIAL_T=$(run_and_capture_total "./gaussf '$INPUT' '$GAUSS_BASE_OUT'")
echo "Serial,1 CPU,$GAUSS_SERIAL_T,1.0" >> "$GAUSSIAN_RESULTS"
echo "Gaussian,Serial,1 CPU,$GAUSS_SERIAL_T,1.0" >> "$COMBINED_RESULTS"

for t in 2 4 8; do
  OUT="$OUT_DIR/omp-${t}-gaussian.gif"
  OMP_T=$(run_and_capture_total "OMP_NUM_THREADS=$t ./gaussf_omp '$INPUT' '$OUT'")
  SPEED=$(awk -v s="$GAUSS_SERIAL_T" -v v="$OMP_T" 'BEGIN { printf "%.4f", s / v }')
  echo "OpenMP,${t} threads,$OMP_T,$SPEED" >> "$GAUSSIAN_RESULTS"
  echo "Gaussian,OpenMP,${t} threads,$OMP_T,$SPEED" >> "$COMBINED_RESULTS"
done

if command -v mpicc >/dev/null 2>&1 && command -v mpirun >/dev/null 2>&1; then
  make gaussf_mpi
  for p in 2 4 8; do
    OUT="$OUT_DIR/mpi-${p}-gaussian.gif"
    MPI_T=$(run_and_capture_total "mpirun -np $p ./gaussf_mpi '$INPUT' '$OUT'")
    SPEED=$(awk -v s="$GAUSS_SERIAL_T" -v v="$MPI_T" 'BEGIN { printf "%.4f", s / v }')
    echo "MPI,${p} processes,$MPI_T,$SPEED" >> "$GAUSSIAN_RESULTS"
  done
else
  echo "MPI,N/A,N/A,N/A" >> "$GAUSSIAN_RESULTS"
fi

NAIVE_OUT="$OUT_DIR/cuda-naive-gaussian.gif"
CUDA_NAIVE_T=$(run_and_capture_total "./gaussf_cuda_naive '$INPUT' '$NAIVE_OUT'")
NAIVE_SPEED=$(awk -v s="$GAUSS_SERIAL_T" -v v="$CUDA_NAIVE_T" 'BEGIN { printf "%.4f", s / v }')
echo "CUDA naive,GPU,$CUDA_NAIVE_T,$NAIVE_SPEED" >> "$GAUSSIAN_RESULTS"
echo "Gaussian,CUDA naive,GPU,$CUDA_NAIVE_T,$NAIVE_SPEED" >> "$COMBINED_RESULTS"

OPT_OUT="$OUT_DIR/cuda-opt-gaussian.gif"
CUDA_OPT_T=$(run_and_capture_total "./gaussf_cuda_opt '$INPUT' '$OPT_OUT'")
OPT_SPEED=$(awk -v s="$GAUSS_SERIAL_T" -v v="$CUDA_OPT_T" 'BEGIN { printf "%.4f", s / v }')
echo "CUDA optimized,GPU,$CUDA_OPT_T,$OPT_SPEED" >> "$GAUSSIAN_RESULTS"
echo "Gaussian,CUDA optimized,GPU,$CUDA_OPT_T,$OPT_SPEED" >> "$COMBINED_RESULTS"

echo "Saved Sobel benchmark table to $SOBEL_RESULTS"
cat "$SOBEL_RESULTS"
echo
echo "Saved Gaussian benchmark table to $GAUSSIAN_RESULTS"
cat "$GAUSSIAN_RESULTS"
echo
echo "Saved combined benchmark table to $COMBINED_RESULTS"
cat "$COMBINED_RESULTS"
