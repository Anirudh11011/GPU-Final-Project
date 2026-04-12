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

.PHONY: all all_with_mpi clean serial omp mpi cuda_naive cuda_opt

all: sobelf sobelf_omp sobelf_cuda_naive sobelf_cuda_opt

all_with_mpi: all sobelf_mpi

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

serial: sobelf
omp: sobelf_omp
mpi: sobelf_mpi
cuda_naive: sobelf_cuda_naive
cuda_opt: sobelf_cuda_opt

clean:
	rm -f sobelf sobelf_omp sobelf_mpi sobelf_cuda_naive sobelf_cuda_opt
