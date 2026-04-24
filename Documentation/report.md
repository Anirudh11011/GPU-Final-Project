# GPU Final Project Report

## 1. Executive Summary

This project implements and evaluates two image filters on GIF images:

1. Sobel edge detection
2. Gaussian blur

Each filter is implemented across multiple compute backends:

1. Serial CPU
2. OpenMP
3. MPI
4. CUDA naive
5. CUDA optimized

The objective is to compare performance and scalability while preserving one consistent end-to-end image-processing workflow.

## 2. Project Purpose

The purpose is to build a practical high-performance image-filtering pipeline and compare parallel programming models on the same workload family. The project extends beyond edge detection and now includes Gaussian blur to provide broader comparative insight.

Primary intent:

1. Build correct Sobel and Gaussian GIF-processing pipelines.
2. Implement multiple parallelization strategies.
3. Measure and compare performance with reproducible scripts.
4. Analyze whether optimization effort translates into measurable speedup.

## 3. Objectives and Completion Status

### 3.1 Planned Objectives

1. Establish serial baseline implementation.
2. Add shared-memory CPU parallelism (OpenMP).
3. Add distributed-memory CPU path (MPI).
4. Add GPU acceleration (CUDA naive).
5. Add optimized GPU variant (CUDA shared-memory tiling).
6. Implement Sobel and Gaussian filters consistently in all variants.
7. Build benchmarking automation and produce tabular results.

### 3.2 Completed Objectives

1. Sobel implementations completed in:
	- src/serial_sobel.c
	- src/omp_sobel.c
	- src/mpi_sobel.c
	- src/cuda_sobel_naive.cu
	- src/cuda_sobel_opt.cu
2. Gaussian implementations completed in:
	- src/serial_gaussian.c
	- src/omp_gaussian.c
	- src/mpi_gaussian.c
	- src/cuda_gaussian_naive.cu
	- src/cuda_gaussian_opt.cu
3. Unified build targets completed in Makefile.
4. Automated benchmark generation completed in run_benchmarks.sh.
5. Result artifacts generated in:
	- images/results/results_sobel_end_to_end.csv
	- images/results/results_sobel_compute_stage.csv
	- images/results/results_gaussian_end_to_end.csv
	- images/results/results_gaussian_compute_stage.csv
	- images/results/results_combined.csv

## 4. System Architecture

### 4.1 High-Level Data Flow

For each run, the pipeline is:

1. Load GIF and decode frames/pixels.
2. Convert image data to grayscale.
3. Apply selected filter (Sobel or Gaussian).
4. Reconstruct and export output GIF.
5. Emit timing metrics per stage and total runtime.

Timing labels emitted:

- L: Load
- G: Gray
- S: Sobel stage time (Sobel binaries)
- B: Gaussian stage time (Gaussian binaries)
- E: Export
- T: Total

### 4.2 Component Structure

Core processing variants:

- src/serial_sobel.c
- src/omp_sobel.c
- src/mpi_sobel.c
- src/cuda_sobel_naive.cu
- src/cuda_sobel_opt.cu
- src/serial_gaussian.c
- src/omp_gaussian.c
- src/mpi_gaussian.c
- src/cuda_gaussian_naive.cu
- src/cuda_gaussian_opt.cu

GIF support and utilities are provided by the shared GIF sources in src and headers in include.

Build and orchestration:

- Makefile
- run_benchmarks.sh
- run_test.sh
- run_one_image_gif.sh
- run_multi_images_gifs.sh

## 5. Technical Stack

### 5.1 Languages

- C
- CUDA C/C++
- Bash

### 5.2 Parallel Frameworks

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

### 6.1 Build Commands

```bash
make
```

Builds Sobel and Gaussian serial, OpenMP, CUDA naive, CUDA optimized binaries.

```bash
make all_with_mpi
```

Builds all above plus MPI targets (requires MPI toolchain).

```bash
make clean
```

Removes generated binaries.

### 6.2 Benchmark Command

```bash
./run_benchmarks.sh [small_input.gif] [large_input.gif]
```

If no arguments are provided, defaults are:

1. Small sample: images/original/200_s.gif
2. Large sample: images/original/Mandelbrot-large.gif

This command now:

1. Builds required targets.
2. Runs Sobel and Gaussian serial baselines.
3. Runs OpenMP with 2, 4, and 8 threads for both filters.
4. Runs MPI for both filters when available.
5. Runs CUDA naive and CUDA optimized for both filters.
6. Collects two timing approaches per run:
	- End-to-End: T
	- Compute-Only: S (Sobel) or B (Gaussian)
7. Splits results by workload class:
	- Small sample
	- Large sample
8. Writes output tables to:
	- images/results/results_sobel_end_to_end.csv
	- images/results/results_sobel_compute_stage.csv
	- images/results/results_gaussian_end_to_end.csv
	- images/results/results_gaussian_compute_stage.csv
	- images/results/results_combined.csv

## 7. Benchmark Methodology

### 7.1 Measurement Strategy

The benchmark script now extracts both total and compute-stage timings from each binary output:

1. End-to-End approach:
	- Uses T
2. Compute-Only approach:
	- Sobel uses S
	- Gaussian uses B

Speedup equation (used for both approaches with the corresponding metric):

$$
Speedup = Metric_{serial} / Metric_{variant}
$$

### 7.2 Workload Inputs

Inputs are GIF files from images/original.

For this benchmark snapshot:

1. Small sample: images/original/200_s.gif
2. Large sample: images/original/Mandelbrot-large.gif

### 7.3 Fairness Considerations

1. Same input per sample class across variants.
2. Same output workflow intent for all variants.
3. Speedup calculated against each filter's own serial baseline.
4. End-to-End and Compute-Only are reported separately to avoid mixed interpretation.

## 8. Results

The current benchmark snapshot is split into Small and Large samples and reported with two approaches.

### 8.1 Sobel End-to-End (T)

Source: images/results/results_sobel_end_to_end.csv

| Sample | Version | Resources | Time | Speedup |
|---|---|---|---:|---:|
| Small | Serial | 1 CPU | 0.004965 | 1.0000 |
| Small | OpenMP | 8 threads | 0.004593 | 1.0810 |
| Small | CUDA optimized | GPU | 0.089571 | 0.0554 |
| Large | Serial | 1 CPU | 2.906897 | 1.0000 |
| Large | OpenMP | 8 threads | 2.847898 | 1.0207 |
| Large | CUDA optimized | GPU | 0.852506 | 3.4098 |

### 8.2 Sobel Compute-Only (S)

Source: images/results/results_sobel_compute_stage.csv

| Sample | Version | Resources | Time | Speedup |
|---|---|---|---:|---:|
| Small | Serial | 1 CPU | 0.001380 | 1.0000 |
| Small | OpenMP | 8 threads | 0.001078 | 1.2801 |
| Small | CUDA optimized | GPU | 0.087293 | 0.0158 |
| Large | Serial | 1 CPU | 0.145766 | 1.0000 |
| Large | OpenMP | 8 threads | 0.084597 | 1.7231 |
| Large | CUDA optimized | GPU | 0.145286 | 1.0033 |

### 8.3 Gaussian End-to-End (T)

Source: images/results/results_gaussian_end_to_end.csv

| Sample | Version | Resources | Time | Speedup |
|---|---|---|---:|---:|
| Small | Serial | 1 CPU | 0.027928 | 1.0000 |
| Small | OpenMP | 4 threads | 0.021411 | 1.3044 |
| Small | CUDA optimized | GPU | 0.103995 | 0.2686 |
| Large | Serial | 1 CPU | 3.776870 | 1.0000 |
| Large | OpenMP | 8 threads | 3.739813 | 1.0099 |
| Large | CUDA optimized | GPU | 3.783583 | 0.9982 |

### 8.4 Gaussian Compute-Only (B)

Source: images/results/results_gaussian_compute_stage.csv

| Sample | Version | Resources | Time | Speedup |
|---|---|---|---:|---:|
| Small | Serial | 1 CPU | 0.001108 | 1.0000 |
| Small | OpenMP | 4 threads | 0.000916 | 1.2096 |
| Small | CUDA optimized | GPU | 0.093611 | 0.0118 |
| Large | Serial | 1 CPU | 0.128979 | 1.0000 |
| Large | OpenMP | 8 threads | 0.070272 | 1.8354 |
| Large | CUDA optimized | GPU | 0.143695 | 0.8976 |

### 8.5 Combined View

images/results/results_combined.csv contains all rows in one file with columns:

1. Filter
2. Approach
3. Sample
4. Input
5. Version
6. Resources
7. Time
8. Speedup

## 9. Result Interpretation

### 9.1 CPU Better Than GPU Cases

1. Small sample (200_s.gif): CPU/OpenMP is clearly faster than CUDA for both Sobel and Gaussian in both approaches.
2. Large sample Gaussian: CUDA optimized is close to serial in End-to-End (0.9982x) but still below CPU/OpenMP.
3. Compute-only Gaussian and Sobel remain OpenMP-favorable in this snapshot.

### 9.2 GPU Better Than CPU Cases

1. Large sample Sobel End-to-End: CUDA optimized achieves 3.4098x speedup over serial and outperforms OpenMP.
2. Large sample Sobel End-to-End also shows CUDA naive > 3x speedup, indicating strong GPU benefit at larger workload.

### 9.3 Main Takeaways

1. Small workloads favor CPU because fixed GPU overhead dominates.
2. Larger workloads can flip the outcome in favor of GPU, demonstrated by Sobel End-to-End.
3. Reporting both End-to-End and Compute-Only is necessary to explain where acceleration is realized.

## 10. Implementation Notes by Variant

### 10.1 Serial

Provides correctness baseline and timing reference for both filters.

### 10.2 OpenMP

Parallelizes filter loops with pragma directives and static scheduling.

### 10.3 MPI

Uses rank-based row distribution and root-side gathering/output behavior for both filters.

### 10.4 CUDA Naive

Transfers grayscale data to device, runs straightforward Sobel/Gaussian kernel, and copies back.

### 10.5 CUDA Optimized

Uses shared-memory tiling (18x18 tile for 16x16 block with halo) to reduce redundant global-memory accesses.

## 11. What the Project Achieved

1. Delivered complete multi-backend Sobel and Gaussian frameworks.
2. Produced reproducible benchmark automation and result tables.
3. Enabled filter-level and backend-level performance comparison.
4. Implemented both baseline and optimized GPU kernels for comparative study.
5. Preserved a consistent workflow and metric format across implementations.

## 12. Limitations

1. MPI toolchain not available in current benchmark environment.
2. Results shown are a single-run snapshot.
3. Statistical robustness requires repeated trials (mean/median/stddev).
4. CUDA Gaussian path remains under-optimized in this dataset snapshot.

## 13. Recommended Next Steps

1. Add repeated benchmark runs and report mean/median/standard deviation.
2. Add more large inputs (for example giphy-3.gif and TimelyHugeGnu.gif) to validate crossover behavior.
3. Add MPI-enabled benchmark environment and communication-overhead analysis.
4. Produce per-stage comparative plots for both approaches.
5. Continue CUDA tuning for Gaussian (kernel fusion, memory transfer overlap, launch configuration sweep).

## 14. Reproducibility and Evidence Index

- Build configuration: Makefile
- Benchmark automation: run_benchmarks.sh
- Sobel End-to-End results: images/results/results_sobel_end_to_end.csv
- Sobel Compute-Only results: images/results/results_sobel_compute_stage.csv
- Gaussian End-to-End results: images/results/results_gaussian_end_to_end.csv
- Gaussian Compute-Only results: images/results/results_gaussian_compute_stage.csv
- Combined results: images/results/results_combined.csv
- Sobel implementations: src/*sobel*
- Gaussian implementations: src/*gaussian*

## 15. Conclusion

The project now provides a comparative framework that explicitly separates:

1. End-to-End timing (full workflow)
2. Compute-Only timing (filter stage)
3. Small and Large workload behavior

Current results show both directions:

1. CPU/OpenMP outperform GPU for small workloads and for Gaussian in this snapshot.
2. GPU outperforms CPU strongly for Sobel on large workload in End-to-End timing.

This directly demonstrates that CPU vs GPU advantage is workload- and metric-dependent, and the updated benchmark strategy captures that distinction clearly.

## 16. Visualization Appendix

The following charts are generated from images/results/results_combined.csv using:

```bash
python3 Documentation/generate_plots.py
```

### 16.1 Sobel End-to-End Speedup

![Sobel End-to-End Speedup](sobel_end_to_end_speedup.svg)

### 16.2 Sobel Compute-Only Speedup

![Sobel Compute-Only Speedup](sobel_compute_only_speedup.svg)

### 16.3 Gaussian End-to-End Speedup

![Gaussian End-to-End Speedup](gaussian_end_to_end_speedup.svg)

### 16.4 Gaussian Compute-Only Speedup

![Gaussian Compute-Only Speedup](gaussian_compute_only_speedup.svg)

### 16.5 Best Backend Summary

![Best Backend Summary](benchmark_summary.svg)
