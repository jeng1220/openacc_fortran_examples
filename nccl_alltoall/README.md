# GPU all-to-all communication

## What this example does

Performance comparison: `slow` uses CUDA-aware `MPI_Alltoall`; `fast` uses grouped NCCL send/receive calls. Both exchange the same number of integers with every rank; NCCL communicator setup is outside the timed calls.

The implementations are separate `slow` and `fast` subroutines; these names do not guarantee which runs faster.

## Requirements

NVIDIA HPC SDK, CMake 3.24+, and an NVIDIA GPU. Use the SDK's CUDA-aware MPI. NCCL and its Fortran module are also required.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target nccl_alltoall
```

## Use

Single GPU, multiple ranks (correctness only):

```sh
CUDA_VISIBLE_DEVICES=0 \
mpirun --map-by :OVERSUBSCRIBE -np 2 \
    -x NCCL_MULTI_RANK_GPU_ENABLE=1 \
    ./build/bin/nccl_alltoall 262144 30
```

`NCCL_MULTI_RANK_GPU_ENABLE=1` explicitly enables experimental GPU sharing, requiring NCCL 2.30+ and the setting on every rank; `-x` passes it to all ranks. Shared-GPU runs validate results and print `PASSED` without timing comparisons.

Two GPUs on one node (performance comparison):

```sh
CUDA_VISIBLE_DEVICES=0,1 \
mpirun --map-by :OVERSUBSCRIBE -np 2 \
    -x NCCL_MULTI_RANK_GPU_ENABLE=0 \
    ./build/bin/nccl_alltoall 262144 30
```

Each rank uses a different GPU. Setting `NCCL_MULTI_RANK_GPU_ENABLE=0` overrides any inherited sharing setting. Results include `mpi_alltoall_seconds`, `nccl_alltoall_seconds`, their time ratio, and `PASSED` after validation.

Optional arguments are `[elements] [repeats]`, defaulting to `262144 30`. GPU selection respects each rank's `CUDA_VISIBLE_DEVICES`, including reordered lists and UUID masks; GPU UUIDs identify shared devices. `--map-by :OVERSUBSCRIBE` only changes CPU slot allocation, not GPU sharing.

For the default single-rank correctness check, run `ctest --preset nvhpc -R '^nccl_alltoall$' -V`.
