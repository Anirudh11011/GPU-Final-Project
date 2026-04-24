#!/bin/bash
set -euo pipefail

SMALL_INPUT_DEFAULT="images/original/200_s.gif"
LARGE_INPUT_DEFAULT="images/original/Mandelbrot-large.gif"

if [[ $# -gt 2 ]]; then
  echo "Usage: $0 [small_input.gif] [large_input.gif]"
  exit 1
fi

SMALL_INPUT="${1:-$SMALL_INPUT_DEFAULT}"
LARGE_INPUT="${2:-$LARGE_INPUT_DEFAULT}"

if [[ ! -f "$SMALL_INPUT" ]]; then
  echo "Error: small input not found: $SMALL_INPUT"
  exit 1
fi

if [[ ! -f "$LARGE_INPUT" ]]; then
  echo "Error: large input not found: $LARGE_INPUT"
  exit 1
fi

OUT_DIR="images/processed"
RESULT_DIR="images/results"
mkdir -p "$OUT_DIR" "$RESULT_DIR"

SOBEL_TOTAL_RESULTS="$RESULT_DIR/results_sobel_end_to_end.csv"
SOBEL_STAGE_RESULTS="$RESULT_DIR/results_sobel_compute_stage.csv"
GAUSSIAN_TOTAL_RESULTS="$RESULT_DIR/results_gaussian_end_to_end.csv"
GAUSSIAN_STAGE_RESULTS="$RESULT_DIR/results_gaussian_compute_stage.csv"
COMBINED_RESULTS="$RESULT_DIR/results_combined.csv"

echo "Sample,Input,Version,Resources,Time,Speedup" > "$SOBEL_TOTAL_RESULTS"
echo "Sample,Input,Version,Resources,Time,Speedup" > "$SOBEL_STAGE_RESULTS"
echo "Sample,Input,Version,Resources,Time,Speedup" > "$GAUSSIAN_TOTAL_RESULTS"
echo "Sample,Input,Version,Resources,Time,Speedup" > "$GAUSSIAN_STAGE_RESULTS"
echo "Filter,Approach,Sample,Input,Version,Resources,Time,Speedup" > "$COMBINED_RESULTS"

extract_metric_from_output() {
  local metric="$1"
  awk -v m="$metric" '$1 == m {print $2}' | tail -n 1
}

run_and_capture_output() {
  local cmd="$1"
  eval "$cmd"
}

calc_speedup() {
  local serial_time="$1"
  local variant_time="$2"
  awk -v s="$serial_time" -v v="$variant_time" 'BEGIN { printf "%.4f", s / v }'
}

append_result_rows() {
  local filter="$1"
  local sample="$2"
  local input_file="$3"
  local version="$4"
  local resources="$5"
  local total_time="$6"
  local stage_time="$7"
  local serial_total="$8"
  local serial_stage="$9"

  local total_speedup
  local stage_speedup
  total_speedup=$(calc_speedup "$serial_total" "$total_time")
  stage_speedup=$(calc_speedup "$serial_stage" "$stage_time")

  if [[ "$filter" == "Sobel" ]]; then
    echo "$sample,$input_file,$version,$resources,$total_time,$total_speedup" >> "$SOBEL_TOTAL_RESULTS"
    echo "$sample,$input_file,$version,$resources,$stage_time,$stage_speedup" >> "$SOBEL_STAGE_RESULTS"
  else
    echo "$sample,$input_file,$version,$resources,$total_time,$total_speedup" >> "$GAUSSIAN_TOTAL_RESULTS"
    echo "$sample,$input_file,$version,$resources,$stage_time,$stage_speedup" >> "$GAUSSIAN_STAGE_RESULTS"
  fi

  echo "$filter,End-to-End,$sample,$input_file,$version,$resources,$total_time,$total_speedup" >> "$COMBINED_RESULTS"
  echo "$filter,Compute-Only,$sample,$input_file,$version,$resources,$stage_time,$stage_speedup" >> "$COMBINED_RESULTS"
}

benchmark_one_sample() {
  local sample="$1"
  local input_file="$2"

  echo
  echo "Running sample: $sample ($input_file)"

  local serial_out
  local serial_output
  local serial_total
  local serial_stage

  serial_out="$OUT_DIR/${sample}-serial-sobel.gif"
  serial_output=$(run_and_capture_output "./sobelf '$input_file' '$serial_out'")
  serial_total=$(echo "$serial_output" | extract_metric_from_output "T")
  serial_stage=$(echo "$serial_output" | extract_metric_from_output "S")
  append_result_rows "Sobel" "$sample" "$input_file" "Serial" "1 CPU" "$serial_total" "$serial_stage" "$serial_total" "$serial_stage"

  for t in 2 4 8; do
    local omp_out
    local omp_output
    local omp_total
    local omp_stage

    omp_out="$OUT_DIR/${sample}-omp-${t}-sobel.gif"
    omp_output=$(run_and_capture_output "OMP_NUM_THREADS=$t ./sobelf_omp '$input_file' '$omp_out'")
    omp_total=$(echo "$omp_output" | extract_metric_from_output "T")
    omp_stage=$(echo "$omp_output" | extract_metric_from_output "S")
    append_result_rows "Sobel" "$sample" "$input_file" "OpenMP" "${t} threads" "$omp_total" "$omp_stage" "$serial_total" "$serial_stage"
  done

  if command -v mpicc >/dev/null 2>&1 && command -v mpirun >/dev/null 2>&1; then
    make sobelf_mpi
    for p in 2 4 8; do
      local mpi_out
      local mpi_output
      local mpi_total
      local mpi_stage

      mpi_out="$OUT_DIR/${sample}-mpi-${p}-sobel.gif"
      mpi_output=$(run_and_capture_output "mpirun -np $p ./sobelf_mpi '$input_file' '$mpi_out'")
      mpi_total=$(echo "$mpi_output" | extract_metric_from_output "T")
      mpi_stage=$(echo "$mpi_output" | extract_metric_from_output "S")
      append_result_rows "Sobel" "$sample" "$input_file" "MPI" "${p} processes" "$mpi_total" "$mpi_stage" "$serial_total" "$serial_stage"
    done
  else
    echo "$sample,$input_file,MPI,N/A,N/A,N/A" >> "$SOBEL_TOTAL_RESULTS"
    echo "$sample,$input_file,MPI,N/A,N/A,N/A" >> "$SOBEL_STAGE_RESULTS"
    echo "Sobel,End-to-End,$sample,$input_file,MPI,N/A,N/A,N/A" >> "$COMBINED_RESULTS"
    echo "Sobel,Compute-Only,$sample,$input_file,MPI,N/A,N/A,N/A" >> "$COMBINED_RESULTS"
  fi

  local cuda_naive_out
  local cuda_naive_output
  local cuda_naive_total
  local cuda_naive_stage
  cuda_naive_out="$OUT_DIR/${sample}-cuda-naive-sobel.gif"
  cuda_naive_output=$(run_and_capture_output "./sobelf_cuda_naive '$input_file' '$cuda_naive_out'")
  cuda_naive_total=$(echo "$cuda_naive_output" | extract_metric_from_output "T")
  cuda_naive_stage=$(echo "$cuda_naive_output" | extract_metric_from_output "S")
  append_result_rows "Sobel" "$sample" "$input_file" "CUDA naive" "GPU" "$cuda_naive_total" "$cuda_naive_stage" "$serial_total" "$serial_stage"

  local cuda_opt_out
  local cuda_opt_output
  local cuda_opt_total
  local cuda_opt_stage
  cuda_opt_out="$OUT_DIR/${sample}-cuda-opt-sobel.gif"
  cuda_opt_output=$(run_and_capture_output "./sobelf_cuda_opt '$input_file' '$cuda_opt_out'")
  cuda_opt_total=$(echo "$cuda_opt_output" | extract_metric_from_output "T")
  cuda_opt_stage=$(echo "$cuda_opt_output" | extract_metric_from_output "S")
  append_result_rows "Sobel" "$sample" "$input_file" "CUDA optimized" "GPU" "$cuda_opt_total" "$cuda_opt_stage" "$serial_total" "$serial_stage"

  local gauss_serial_out
  local gauss_serial_output
  local gauss_serial_total
  local gauss_serial_stage
  gauss_serial_out="$OUT_DIR/${sample}-serial-gaussian.gif"
  gauss_serial_output=$(run_and_capture_output "./gaussf '$input_file' '$gauss_serial_out'")
  gauss_serial_total=$(echo "$gauss_serial_output" | extract_metric_from_output "T")
  gauss_serial_stage=$(echo "$gauss_serial_output" | extract_metric_from_output "B")
  append_result_rows "Gaussian" "$sample" "$input_file" "Serial" "1 CPU" "$gauss_serial_total" "$gauss_serial_stage" "$gauss_serial_total" "$gauss_serial_stage"

  for t in 2 4 8; do
    local gauss_omp_out
    local gauss_omp_output
    local gauss_omp_total
    local gauss_omp_stage

    gauss_omp_out="$OUT_DIR/${sample}-omp-${t}-gaussian.gif"
    gauss_omp_output=$(run_and_capture_output "OMP_NUM_THREADS=$t ./gaussf_omp '$input_file' '$gauss_omp_out'")
    gauss_omp_total=$(echo "$gauss_omp_output" | extract_metric_from_output "T")
    gauss_omp_stage=$(echo "$gauss_omp_output" | extract_metric_from_output "B")
    append_result_rows "Gaussian" "$sample" "$input_file" "OpenMP" "${t} threads" "$gauss_omp_total" "$gauss_omp_stage" "$gauss_serial_total" "$gauss_serial_stage"
  done

  if command -v mpicc >/dev/null 2>&1 && command -v mpirun >/dev/null 2>&1; then
    make gaussf_mpi
    for p in 2 4 8; do
      local gauss_mpi_out
      local gauss_mpi_output
      local gauss_mpi_total
      local gauss_mpi_stage

      gauss_mpi_out="$OUT_DIR/${sample}-mpi-${p}-gaussian.gif"
      gauss_mpi_output=$(run_and_capture_output "mpirun -np $p ./gaussf_mpi '$input_file' '$gauss_mpi_out'")
      gauss_mpi_total=$(echo "$gauss_mpi_output" | extract_metric_from_output "T")
      gauss_mpi_stage=$(echo "$gauss_mpi_output" | extract_metric_from_output "B")
      append_result_rows "Gaussian" "$sample" "$input_file" "MPI" "${p} processes" "$gauss_mpi_total" "$gauss_mpi_stage" "$gauss_serial_total" "$gauss_serial_stage"
    done
  else
    echo "$sample,$input_file,MPI,N/A,N/A,N/A" >> "$GAUSSIAN_TOTAL_RESULTS"
    echo "$sample,$input_file,MPI,N/A,N/A,N/A" >> "$GAUSSIAN_STAGE_RESULTS"
    echo "Gaussian,End-to-End,$sample,$input_file,MPI,N/A,N/A,N/A" >> "$COMBINED_RESULTS"
    echo "Gaussian,Compute-Only,$sample,$input_file,MPI,N/A,N/A,N/A" >> "$COMBINED_RESULTS"
  fi

  local gauss_cuda_naive_out
  local gauss_cuda_naive_output
  local gauss_cuda_naive_total
  local gauss_cuda_naive_stage
  gauss_cuda_naive_out="$OUT_DIR/${sample}-cuda-naive-gaussian.gif"
  gauss_cuda_naive_output=$(run_and_capture_output "./gaussf_cuda_naive '$input_file' '$gauss_cuda_naive_out'")
  gauss_cuda_naive_total=$(echo "$gauss_cuda_naive_output" | extract_metric_from_output "T")
  gauss_cuda_naive_stage=$(echo "$gauss_cuda_naive_output" | extract_metric_from_output "B")
  append_result_rows "Gaussian" "$sample" "$input_file" "CUDA naive" "GPU" "$gauss_cuda_naive_total" "$gauss_cuda_naive_stage" "$gauss_serial_total" "$gauss_serial_stage"

  local gauss_cuda_opt_out
  local gauss_cuda_opt_output
  local gauss_cuda_opt_total
  local gauss_cuda_opt_stage
  gauss_cuda_opt_out="$OUT_DIR/${sample}-cuda-opt-gaussian.gif"
  gauss_cuda_opt_output=$(run_and_capture_output "./gaussf_cuda_opt '$input_file' '$gauss_cuda_opt_out'")
  gauss_cuda_opt_total=$(echo "$gauss_cuda_opt_output" | extract_metric_from_output "T")
  gauss_cuda_opt_stage=$(echo "$gauss_cuda_opt_output" | extract_metric_from_output "B")
  append_result_rows "Gaussian" "$sample" "$input_file" "CUDA optimized" "GPU" "$gauss_cuda_opt_total" "$gauss_cuda_opt_stage" "$gauss_serial_total" "$gauss_serial_stage"
}

echo "Building all targets..."
make -j sobelf sobelf_omp sobelf_cuda_naive sobelf_cuda_opt gaussf gaussf_omp gaussf_cuda_naive gaussf_cuda_opt

benchmark_one_sample "Small" "$SMALL_INPUT"
benchmark_one_sample "Large" "$LARGE_INPUT"

echo
echo "Saved results to:"
echo "  $SOBEL_TOTAL_RESULTS"
echo "  $SOBEL_STAGE_RESULTS"
echo "  $GAUSSIAN_TOTAL_RESULTS"
echo "  $GAUSSIAN_STAGE_RESULTS"
echo "  $COMBINED_RESULTS"

echo
echo "Preview: $COMBINED_RESULTS"
cat "$COMBINED_RESULTS"
