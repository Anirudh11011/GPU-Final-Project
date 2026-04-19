# GPU Final Project Report

## 1. Executive Summary

This project implements and evaluates Sobel edge detection for GIF images across multiple compute backends: serial CPU, OpenMP, MPI, CUDA naive, and CUDA optimized. The project goal is to compare performance and scalability while preserving a consistent image-processing workflow.

Based on the current benchmark output, the best-performing implementation is CUDA optimized with a speedup of **1.3196x** over serial for the measured workload. CUDA naive also performs strongly at **1.3015x**, while OpenMP gives modest gains only at higher thread count in this run. MPI support exists in the code and build flow, but benchmark output in the current environment is marked N/A.

## 2. Project Purpose

The core purpose is to build a practical high-performance image-filtering pipeline and compare parallel programming models for the same Sobel workload. The project is organized as an "Image Filtering Project" in all major implementations, and uses a shared timing/reporting strategy to make cross-version comparison straightforward.

Primary intent:

1. Build a correct Sobel-based GIF processing pipeline.
2. Implement multiple parallelization strategies.
3. Measure and compare performance with reproducible scripts.
4. Analyze whether optimization effort translates into measurable speedup.

## 3. Objectives and Completion Status

Because a separate proposal document is not present in the repository root, objective mapping is derived from implemented targets, scripts, and benchmark artifacts.

### 3.1 Planned/Intended Objectives (Inferred)

1. Establish serial baseline implementation.
2. Add shared-memory CPU parallelism (OpenMP).
3. Add distributed-memory CPU path (MPI).
4. Add GPU acceleration (CUDA naive).
5. Add optimized GPU variant (CUDA shared-memory tiling).
6. Build benchmarking automation and produce tabular results.

### 3.2 Completed Objectives

1. Serial implementation completed in src/serial_sobel.c.
2. OpenMP implementation completed in src/omp_sobel.c.
3. MPI implementation completed in src/mpi_sobel.c.
4. CUDA naive implementation completed in src/cuda_sobel_naive.cu.
5. CUDA optimized implementation completed in src/cuda_sobel_opt.cu.
6. Unified build targets completed in Makefile.
7. Automated benchmark table generation completed in run_benchmarks.sh.
8. Result artifact produced in images/results_table.csv.

## 4. System Architecture

## 4.1 High-Level Data Flow

For each run, the pipeline follows this sequence:

1. Load GIF and decode frames/pixels.
2. Convert image data to grayscale.
3. Apply Sobel edge detection.
4. Reconstruct and export output GIF.
5. Emit timing metrics per stage and total runtime.

The timing labels emitted are:

- L: Load
- G: Gray
- S: Sobel
- E: Export
- T: Total

## 4.2 Component Structure

### Core processing variants

- src/serial_sobel.c: single-thread CPU baseline.
- src/omp_sobel.c: CPU shared-memory parallelism.
- src/mpi_sobel.c: CPU distributed process parallelism.
- src/cuda_sobel_naive.cu: GPU Sobel with straightforward global-memory access.
- src/cuda_sobel_opt.cu: GPU Sobel with shared-memory tile optimization.

### GIF support and utilities

GIF parsing/writing is handled through sources and headers in src and include, integrated into all binaries through Makefile source lists.

### Build and orchestration

- Makefile: compilation and target orchestration.
- run_benchmarks.sh: compile, execute each variant, compute speedups, write CSV.
- run_test.sh, run_one_image_gif.sh, run_multi_images_gifs.sh: additional batch execution helpers.

## 5. Technical Stack

### 5.1 Languages

- C
- CUDA C/C++
- Bash (automation scripts)

### 5.2 Parallel/Compute Frameworks

- OpenMP
- MPI
- CUDA

### 5.3 Toolchain

- gcc
- mpicc
- nvcc
- make

### 5.4 Libraries

- math library (-lm)
- GIF processing code integrated from project sources/headers

## 6. Build and Run

## 6.1 Build Commands

```bash
make
```
Builds serial, OpenMP, CUDA naive, CUDA optimized.

```bash
make all_with_mpi
```
Builds all above plus MPI target (requires MPI toolchain).

```bash
make clean
```
Removes generated binaries.

## 6.2 Benchmark Command

```bash
./run_benchmarks.sh images/original/<input>.gif
```

This command:

1. Builds required targets.
2. Runs serial baseline and captures total runtime (T).
3. Runs OpenMP with 2, 4, 8 threads.
4. Runs MPI when available.
5. Runs CUDA naive and CUDA optimized.
6. Computes speedup as serial_time / variant_time.
7. Writes output table to images/results_table.csv.

## 7. Benchmark Methodology

## 7.1 Measurement Strategy

The project collects stage-level metrics from standard output for every binary. Benchmark aggregation script extracts total runtime (T) for speedup comparisons.

Speedup equation:

$$
\text{Speedup} = \frac{T_{\text{serial}}}{T_{\text{variant}}}
$$

## 7.2 Workload Inputs

Inputs are GIF files from images/original. Helper scripts include curated subsets and full-folder loops for broader testing.

## 7.3 Fairness Considerations

1. Same input image path used across variants in benchmark script.
2. Same output pipeline intent for all variants.
3. Uniform speedup reference against serial baseline.

## 8. Results

The current benchmark table in images/results_table.csv reports:

| Version | Resources | Time | Speedup |
|---|---|---:|---:|
| Serial | 1 CPU | 0.230182 | 1.0000 |
| OpenMP | 2 threads | 0.243756 | 0.9443 |
| OpenMP | 4 threads | 0.235740 | 0.9764 |
| OpenMP | 8 threads | 0.222914 | 1.0326 |
| MPI | N/A | N/A | N/A |
| CUDA naive | GPU | 0.176855 | 1.3015 |
| CUDA optimized | GPU | 0.174436 | 1.3196 |

## 9. Result Interpretation

## 9.1 Performance Highlights

1. Best observed implementation is CUDA optimized (1.3196x).
2. CUDA naive is close behind (1.3015x).
3. OpenMP gains are limited in this measured run, with only slight improvement at 8 threads.
4. MPI benchmark numbers are unavailable in current environment output.

## 9.2 What This Indicates

1. GPU offload is beneficial for this workload in current setup.
2. Shared-memory CUDA optimization yields measurable but modest improvement over naive GPU kernel.
3. CPU parallel scaling via OpenMP may be constrained by overhead, memory behavior, or workload granularity.

## 10. Architecture and Implementation Notes by Variant

## 10.1 Serial

Serial code provides the baseline correctness and timing reference.

## 10.2 OpenMP

OpenMP parallelizes Sobel loop regions using pragma directives with static scheduling over collapsed loop dimensions.

## 10.3 MPI

MPI implementation uses rank-based row distribution for processing and root-driven output behavior.

## 10.4 CUDA Naive

The naive CUDA path transfers grayscale data to device memory, runs a straightforward Sobel kernel, and copies output back to host.

## 10.5 CUDA Optimized

The optimized CUDA path introduces shared-memory tiling (18x18 tile for 16x16 block with halo) to reduce redundant global-memory accesses.

## 11. What the Project Achieved

1. Delivered a complete multi-backend Sobel framework.
2. Produced a reproducible benchmark pipeline and result table.
3. Demonstrated practical GPU acceleration over serial baseline.
4. Implemented both baseline and optimized GPU kernels for comparative study.
5. Preserved a consistent workflow and metric output format across implementations.

## 12. Limitations

1. No standalone proposal document found in repository for exact requirement traceability.
2. Current benchmark output includes only one concrete result table snapshot.
3. MPI entries are unavailable in current benchmark record.
4. Scaling analysis is limited without repeated trials and statistical summaries.
5. README currently contains minimal project documentation.

## 13. Recommended Next Steps

1. Add proposal file to repository and map each requirement explicitly to implementation and result evidence.
2. Run repeated benchmarks per image and report mean, median, standard deviation.
3. Produce per-stage comparative charts (L/G/S/E/T) across variants.
4. Add MPI-enabled environment results and communication-overhead analysis.
5. Extend documentation in README with architecture diagram and reproducibility section.
6. Explore deeper CUDA tuning (occupancy, block-size sweep, transfer overlap) and OpenMP scheduling/affinity tuning.

## 14. Reproducibility and Evidence Index

- Build configuration: Makefile
- Benchmark automation: run_benchmarks.sh
- Result table: images/results_table.csv
- Serial implementation: src/serial_sobel.c
- OpenMP implementation: src/omp_sobel.c
- MPI implementation: src/mpi_sobel.c
- CUDA naive implementation: src/cuda_sobel_naive.cu
- CUDA optimized implementation: src/cuda_sobel_opt.cu
- Batch test scripts: run_test.sh, run_one_image_gif.sh, run_multi_images_gifs.sh

## 15. Conclusion

This project successfully achieves its core technical aim: implementing and comparing multiple parallel Sobel edge-detection approaches on GIF images under a unified benchmark flow. The measured results validate that GPU variants outperform serial in the tested scenario, with CUDA optimized reaching the top result in the current table. The strongest next improvement is a more formal experimental report structure (proposal traceability, repeated trials, and statistical analysis) to strengthen performance claims and scalability conclusions.
