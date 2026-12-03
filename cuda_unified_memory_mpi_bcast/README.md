# Managed memory with MPI broadcast

## What this example does

This functionality example demonstrates GPU updates to managed memory followed by `MPI_Bcast`. An OpenACC wait completes GPU work before MPI accesses the buffer, and every rank checks the broadcast values. It prints `PASSED` after validation and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. An NVIDIA GPU is required. Use the SDK's CUDA-aware MPI; CMake enables managed memory for this target.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target cuda_unified_memory_mpi_bcast
```

## Use

```sh
mpirun -np 2 ./build/bin/cuda_unified_memory_mpi_bcast 262144 30
```

Optional arguments are `[elements] [repeats]`, defaulting to `262144 30`. Multiple ranks may share one GPU.

GPU selection respects `CUDA_VISIBLE_DEVICES`, including reordered lists and UUID masks. Each rank selects `local_rank % visible_device_count` in its own visible list; GPU UUIDs identify ranks sharing a device, so separate per-rank masks are supported.

If CPU slots are insufficient on a local test machine, add `--map-by :OVERSUBSCRIBE` to `mpirun`. For a default one-rank correctness check, run `ctest --preset nvhpc -R '^cuda_unified_memory_mpi_bcast$' -V`.
