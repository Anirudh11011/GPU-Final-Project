CC = gcc
MPICC = mpicc
NVCC = nvcc

CFLAGS = -O3 -Wall -Wextra -Iinclude
OMPFLAGS = -fopenmp
LDFLAGS = -lm

GIF_SOURCES = \
	src/dgif_lib.c \
	src/egif_lib.c \
	src/gif_err.c \
	src/gif_font.c \
	src/gif_hash.c \
	src/gifalloc.c \
	src/openbsd-reallocarray.c \
	src/quantize.c

SERIAL_SRC = src/serial_sobel.c
OMP_SRC = src/omp_sobel.c
MPI_SRC = src/mpi_sobel.c
CUDA_NAIVE_SRC = src/cuda_sobel_naive.cu
CUDA_OPT_SRC = src/cuda_sobel_opt.cu

SERIAL_GAUSSIAN_SRC = src/serial_gaussian.c
OMP_GAUSSIAN_SRC = src/omp_gaussian.c
MPI_GAUSSIAN_SRC = src/mpi_gaussian.c
CUDA_GAUSSIAN_NAIVE_SRC = src/cuda_gaussian_naive.cu
CUDA_GAUSSIAN_OPT_SRC = src/cuda_gaussian_opt.cu

.PHONY: all all_with_mpi clean serial omp mpi cuda_naive cuda_opt serial_gaussian omp_gaussian mpi_gaussian cuda_gaussian_naive cuda_gaussian_opt

all: sobelf sobelf_omp sobelf_cuda_naive sobelf_cuda_opt gaussf gaussf_omp gaussf_cuda_naive gaussf_cuda_opt

all_with_mpi: all sobelf_mpi gaussf_mpi

sobelf: $(SERIAL_SRC) $(GIF_SOURCES)
	$(CC) $(CFLAGS) -o $@ $(SERIAL_SRC) $(GIF_SOURCES) $(LDFLAGS)

sobelf_omp: $(OMP_SRC) $(GIF_SOURCES)
	$(CC) $(CFLAGS) $(OMPFLAGS) -o $@ $(OMP_SRC) $(GIF_SOURCES) $(LDFLAGS)

sobelf_mpi: $(MPI_SRC) $(GIF_SOURCES)
	$(MPICC) $(CFLAGS) -o $@ $(MPI_SRC) $(GIF_SOURCES) $(LDFLAGS)

sobelf_cuda_naive: $(CUDA_NAIVE_SRC) $(GIF_SOURCES)
	$(NVCC) -O3 -Iinclude -o $@ $(CUDA_NAIVE_SRC) $(GIF_SOURCES) -lm

sobelf_cuda_opt: $(CUDA_OPT_SRC) $(GIF_SOURCES)
	$(NVCC) -O3 -Iinclude -o $@ $(CUDA_OPT_SRC) $(GIF_SOURCES) -lm

gaussf: $(SERIAL_GAUSSIAN_SRC) $(GIF_SOURCES)
	$(CC) $(CFLAGS) -o $@ $(SERIAL_GAUSSIAN_SRC) $(GIF_SOURCES) $(LDFLAGS)

gaussf_omp: $(OMP_GAUSSIAN_SRC) $(GIF_SOURCES)
	$(CC) $(CFLAGS) $(OMPFLAGS) -o $@ $(OMP_GAUSSIAN_SRC) $(GIF_SOURCES) $(LDFLAGS)

gaussf_mpi: $(MPI_GAUSSIAN_SRC) $(GIF_SOURCES)
	$(MPICC) $(CFLAGS) -o $@ $(MPI_GAUSSIAN_SRC) $(GIF_SOURCES) $(LDFLAGS)

gaussf_cuda_naive: $(CUDA_GAUSSIAN_NAIVE_SRC) $(GIF_SOURCES)
	$(NVCC) -O3 -Iinclude -o $@ $(CUDA_GAUSSIAN_NAIVE_SRC) $(GIF_SOURCES) -lm

gaussf_cuda_opt: $(CUDA_GAUSSIAN_OPT_SRC) $(GIF_SOURCES)
	$(NVCC) -O3 -Iinclude -o $@ $(CUDA_GAUSSIAN_OPT_SRC) $(GIF_SOURCES) -lm

serial: sobelf
omp: sobelf_omp
mpi: sobelf_mpi
cuda_naive: sobelf_cuda_naive
cuda_opt: sobelf_cuda_opt
serial_gaussian: gaussf
omp_gaussian: gaussf_omp
mpi_gaussian: gaussf_mpi
cuda_gaussian_naive: gaussf_cuda_naive
cuda_gaussian_opt: gaussf_cuda_opt

clean:
	rm -f sobelf sobelf_omp sobelf_mpi sobelf_cuda_naive sobelf_cuda_opt gaussf gaussf_omp gaussf_mpi gaussf_cuda_naive gaussf_cuda_opt
