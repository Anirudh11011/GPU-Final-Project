## Problem Statement and Motivation (1 min)
Edge-aware and smoothing filters are both core building blocks in image processing. This project uses Sobel edge detection and Gaussian blur on GIF images as a practical parallel-computing case study. The workload is pixel-parallel, which makes it ideal for comparing CPU and GPU acceleration strategies.

## Project Goal and Scope (1 min)
The goal is to build one consistent GIF processing pipeline and implement two filters across multiple paradigms:

1. Sobel edge detection
2. Gaussian blur

Each filter is implemented in:

1. Serial
2. OpenMP
3. MPI
4. CUDA naive
5. CUDA optimized

Then all variants are benchmarked under one automation script.

## Algorithm Basics (2 min)

### Sobel
Sobel computes horizontal and vertical gradients using 3x3 kernels. Gradient magnitude is thresholded to produce edge maps.

### Gaussian Blur
Gaussian blur performs weighted neighborhood averaging (3x3 in this project) to smooth noise and fine texture while preserving larger structures.

## End-to-End Processing Pipeline (1 min)
Common flow for all variants:

1. Input GIF read/decode
2. Grayscale conversion
3. Filter stage (Sobel or Gaussian)
4. Output GIF reconstruction

This uniform flow enables fair timing comparisons.

## Architecture Overview (1.5 min)
Modular components:

1. I/O module (GIF read/write)
2. Filtering module (Sobel and Gaussian variants)
3. Timing output module
4. Benchmark automation script

Timing labels:

- L = load
- G = grayscale
- S = Sobel stage
- B = Gaussian stage
- E = export
- T = total

## Implementation Variants (2 min)

### Sobel files
- src/serial_sobel.c
- src/omp_sobel.c
- src/mpi_sobel.c
- src/cuda_sobel_naive.cu
- src/cuda_sobel_opt.cu

### Gaussian files
- src/serial_gaussian.c
- src/omp_gaussian.c
- src/mpi_gaussian.c
- src/cuda_gaussian_naive.cu
- src/cuda_gaussian_opt.cu

## Build and Run Demo Commands (1 min)
```bash
make
./run_benchmarks.sh images/original/200_s.gif
cat images/results_table_sobel.csv
cat images/results_table_gaussian.csv
cat images/results_table_combined.csv
```

## Benchmark Methodology (1.5 min)
Speedup is computed per filter against that filter's serial baseline:

$$
\text{Speedup} = \frac{T_{\text{serial}}}{T_{\text{variant}}}
$$

Automation script:

1. Builds all required binaries
2. Runs Sobel matrix (serial/OpenMP/MPI/CUDA)
3. Runs Gaussian matrix (serial/OpenMP/MPI/CUDA)
4. Produces three CSV artifacts

## Current Results Snapshot (2 min)
Input: images/original/200_s.gif

### Sobel
- Serial: 0.005100 (1.0x)
- OpenMP 2 threads: 0.005093 (1.0014x)
- OpenMP 4 threads: 0.004787 (1.0654x)
- OpenMP 8 threads: 0.004773 (1.0685x)
- CUDA naive: 0.113397 (0.0450x)
- CUDA optimized: 0.106233 (0.0480x)

### Gaussian
- Serial: 0.022230 (1.0x)
- OpenMP 2 threads: 0.023441 (0.9483x)
- OpenMP 4 threads: 0.017131 (1.2976x)
- OpenMP 8 threads: 0.026451 (0.8404x)
- CUDA naive: 0.145624 (0.1527x)
- CUDA optimized: 0.167496 (0.1327x)

### MPI
MPI source and build targets are implemented, but benchmark output is N/A in this environment due missing MPI toolchain.

## Interpretation (1.5 min)
Key takeaway: best backend depends on filter and workload size.

1. OpenMP performs best in this current small-image benchmark.
2. CUDA does not dominate for this workload due transfer and kernel-launch overhead.
3. Gaussian and Sobel have different scaling behavior.

## Challenges and Lessons Learned (1 min)
1. Keeping one consistent pipeline across all paradigms is crucial for fair benchmarking.
2. GPU optimization must be matched with sufficiently large workloads.
3. Benchmark automation greatly improves reproducibility and debugging speed.

## Future Work (1 min)
1. Run repeated trials and add statistical summaries.
2. Benchmark larger images and multi-image batches.
3. Add MPI-enabled environment measurements.
4. Add visual plots from combined CSV for final presentation.

## Closing (30 sec)
The project now supports both Sobel edge detection and Gaussian blur across serial, OpenMP, MPI, CUDA naive, and CUDA optimized implementations with reproducible benchmarks and unified reporting.
## Problem Statement and Motivation (1 min)
Edge detection is a fundamental operation in image processing, used in applications like computer vision, medical imaging, and object recognition. It highlights boundaries within images, making structural features easier to analyze. GIF/image filtering is a strong case study for parallel computing because it involves applying the same operation across many pixels, making it highly parallelizable and ideal for comparing different performance strategies.

## Project Goal and Scope (1 min)
The goal of this project was to implement a complete Sobel edge detection pipeline and evaluate its performance across multiple computing paradigms. Specifically, we built one consistent processing pipeline and implemented it using serial execution, OpenMP, MPI, and CUDA (both naive and optimized), then compared their performance.

## Sobel Algorithm Basics (1.5 min)
The Sobel operator detects edges by approximating image gradients. It uses two convolution kernels to compute intensity changes in the horizontal and vertical directions. The gradient magnitude is then calculated from these components, and thresholding is applied to determine which pixels represent edges. The output is an image highlighting strong intensity changes.

## End-to-End Processing Pipeline (1 min)
The pipeline processes images as follows:
- Input GIF → Read and decode frames
- Grayscale conversion → Simplifies computation by reducing color channels
- Sobel filtering → Computes gradients and detects edges
- Output GIF → Reconstructs processed frames into a final animation

Each stage ensures consistency across all implementations for fair comparison.

## Architecture Overview (1.5 min)
The project is modularized into:
- **I/O Module**: Handles reading and writing GIF files
- **Filtering Module**: Contains Sobel implementations
- **Timing Module**: Measures execution time for benchmarking
- **Benchmark Scripts**: Automate testing and performance comparison

This structure allows easy swapping of implementations while keeping the pipeline consistent.

## Implementation Variants (2 min)
- **Serial Baseline**: Single-threaded implementation used as a reference
- **OpenMP**: Multi-threaded CPU version using shared memory parallelism
- **MPI**: Distributed version using message passing (not executed in current run)
- **CUDA Naive**: Basic GPU implementation with straightforward parallel mapping
- **CUDA Optimized**: Improved GPU version with better memory usage and performance tuning

Each variant differs in how computation is distributed and how memory is accessed.

## Tech Stack and Toolchain (1 min)
- **Languages**: C and CUDA
- **Parallel Frameworks**: OpenMP, MPI, CUDA
- **Build System**: Makefile
- **Scripts**: Bash/Python scripts for benchmarking and automation

## Benchmark Methodology (1.5 min)
Performance was measured using consistent input datasets across all implementations. Timing labels represent total execution time of the pipeline or specific stages. Speedup is calculated as:
