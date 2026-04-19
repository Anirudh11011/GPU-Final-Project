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
