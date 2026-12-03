# CUDA-aware MPI point-to-point communication

## What this example does

Performance comparison: `slow` stages buffers through host memory; `fast` passes device buffers directly to `MPI_Sendrecv`. Both exchange the same rank-tagged data around a ring.

The implementations are separate `slow` and `fast` subroutines; these names do not guarantee which runs faster.

## Requirements

NVIDIA HPC SDK, CMake 3.24+, and an NVIDIA GPU. Use the SDK's CUDA-aware MPI.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target cuda_mpi_sendrecv
```

## Use

```sh
mpirun -np 2 ./build/bin/cuda_mpi_sendrecv 262144 30
```

Optional arguments are `[elements] [repeats]`, defaulting to `262144 30`. Results use `host_staging_seconds` and `device_buffers_seconds`, their time ratio, and `PASSED` after validation.

GPU selection respects `CUDA_VISIBLE_DEVICES`, including reordered lists and UUID masks. Each rank selects `local_rank % visible_device_count` in its own visible list; GPU UUIDs identify ranks sharing a device, so separate per-rank masks are supported.

Multiple MPI ranks may share one GPU.

Single-rank or shared-GPU runs validate correctness only and suppress timings. For a performance comparison, use multiple ranks on distinct GPUs. Run `ctest --preset nvhpc -R '^cuda_mpi_sendrecv$' -V` for the default one-rank check. If CPU slots are insufficient on a local test machine, add `--map-by :OVERSUBSCRIBE` to `mpirun`; this only changes CPU slot allocation.
