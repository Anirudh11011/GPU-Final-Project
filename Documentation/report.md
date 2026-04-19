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
	- images/results_table_sobel.csv
	- images/results_table_gaussian.csv
	- images/results_table_combined.csv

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
./run_benchmarks.sh images/original/<input>.gif
```

This command:

1. Builds required targets.
2. Runs Sobel and Gaussian serial baselines.
3. Runs OpenMP with 2, 4, and 8 threads for both filters.
4. Runs MPI for both filters when available.
5. Runs CUDA naive and CUDA optimized for both filters.
6. Computes speedup as serial_time/filter_variant_time (per filter baseline).
7. Writes output tables to:
	- images/results_table_sobel.csv
	- images/results_table_gaussian.csv
	- images/results_table_combined.csv

## 7. Benchmark Methodology

### 7.1 Measurement Strategy

The benchmark script extracts total runtime T from each binary output.

Speedup equation:

$$
Speedup = T_{serial} / T_{variant}
$$

### 7.2 Workload Inputs

Inputs are GIF files from images/original.

### 7.3 Fairness Considerations

1. Same input image path across variants.
2. Same output workflow intent for all variants.
3. Speedup calculated against each filter's own serial baseline.

## 8. Results

The current benchmark snapshot for input images/original/200_s.gif is:

### 8.1 Sobel (images/results_table_sobel.csv)

| Version | Resources | Time | Speedup |
|---|---|---:|---:|
| Serial | 1 CPU | 0.005085 | 1.0000 |
| OpenMP | 2 threads | 0.004927 | 1.0321 |
| OpenMP | 4 threads | 0.004711 | 1.0794 |
| OpenMP | 8 threads | 0.004705 | 1.0808 |
| MPI | N/A | N/A | N/A |
| CUDA naive | GPU | 0.129969 | 0.0391 |
| CUDA optimized | GPU | 0.106763 | 0.0476 |

### 8.2 Gaussian (images/results_table_gaussian.csv)

| Version | Resources | Time | Speedup |
|---|---|---:|---:|
| Serial | 1 CPU | 0.024930 | 1.0000 |
| OpenMP | 2 threads | 0.024532 | 1.0162 |
| OpenMP | 4 threads | 0.021598 | 1.1543 |
| OpenMP | 8 threads | 0.024220 | 1.0293 |
| MPI | N/A | N/A | N/A |
| CUDA naive | GPU | 0.125661 | 0.1984 |
| CUDA optimized | GPU | 0.092825 | 0.2686 |

### 8.3 Combined

The combined file images/results_table_combined.csv includes both Sobel and Gaussian entries for side-by-side visualization.

## 9. Result Interpretation

### 9.1 Highlights

1. Sobel best measured entry in this run: OpenMP 8 threads (1.0808x).
2. Gaussian best measured entry in this run: OpenMP 4 threads (1.1543x).
3. MPI entries are unavailable in current environment output.

### 9.2 Observations

1. Best backend depends on filter and workload size.
2. CUDA is not always faster for small images due to transfer and launch overhead.
3. OpenMP scaling is non-linear and thread-count sensitive.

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
3. Statistical robustness requires repeated trials.
4. Small-image workloads can underrepresent GPU advantages.

## 13. Recommended Next Steps

1. Add repeated benchmark runs and report mean/median/standard deviation.
2. Add larger images and multi-image batches for scaling analysis.
3. Add MPI-enabled benchmark environment and communication-overhead analysis.
4. Produce per-stage comparative plots (L/G/S/B/E/T as applicable).
5. Continue CUDA tuning (block sweep, overlap, occupancy) and OpenMP tuning.

## 14. Reproducibility and Evidence Index

- Build configuration: Makefile
- Benchmark automation: run_benchmarks.sh
- Sobel results: images/results_table_sobel.csv
- Gaussian results: images/results_table_gaussian.csv
- Combined results: images/results_table_combined.csv
- Sobel implementations: src/*sobel*
- Gaussian implementations: src/*gaussian*

## 15. Conclusion

The project now provides a complete comparative framework for Sobel edge detection and Gaussian blur across serial, OpenMP, MPI, CUDA naive, and CUDA optimized backends. The benchmark flow is automated and reproducible, and current results show that the best-performing approach depends on filter characteristics and workload size. The next major improvement is stronger experimental methodology through repeated runs, expanded workloads, and statistical reporting.
