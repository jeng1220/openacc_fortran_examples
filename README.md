# OpenACC Fortran Examples

Author: Jeng Bai-Cheng

An example code is worth a thousand words. This repository intends to host fundamental, but useful examples. Each example is just a few dozen lines of code. Most of them come from my past experience in HPC projects, but readers do not need to have the HPC background to understand the examples.

## Requirements

- NVIDIA HPC SDK, with its compilers available in PATH.
- CMake 3.24 or newer.

MPI and NCCL examples use the corresponding components supplied with the SDK. See each example's README for its usage.

To add the SDK compiler, CUDA, and MPI tools to PATH, run the following from the repository root. Replace the placeholder with your SDK version directory:

```sh
export NVHPC_ROOT="/path/to/nvhpc/Linux_x86_64/<version>"
source tools/env.sh
```

Use `source` so the settings apply to the current shell. If `nvfortran` is already in PATH, the script can infer `NVHPC_ROOT` and the export can be omitted. Skip this step if your SDK environment is already configured.

## Build

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc
```

Executables and other build outputs stay in `build/`. To build one example, add `--target acc_async` to the build command.

## Use

```sh
./build/bin/acc_async 262144 30
ctest --preset nvhpc
```

The 19 examples fall into two groups:

- **Performance comparisons (8):** [acc_async](acc_async/README.md), [access_efficiency](access_efficiency/README.md), [array_setting](array_setting/README.md), [cuda_graph](cuda_graph/README.md), [cuda_mpi_sendrecv](cuda_mpi_sendrecv/README.md), [do_concurrent](do_concurrent/README.md), [nccl_alltoall](nccl_alltoall/README.md), [nccl_alltoallv](nccl_alltoallv/README.md).
- **Functionality and tool demonstrations (11):** [alternative_nested_parallelism](alternative_nested_parallelism/README.md), [array_of_pointers](array_of_pointers/README.md), [atomic_op](atomic_op/README.md), [auto_depend](auto_depend/README.md), [auto_nvtx](auto_nvtx/README.md), [cuda_c_binding](cuda_c_binding/README.md), [cuda_unified_memory_mpi_bcast](cuda_unified_memory_mpi_bcast/README.md), [device_routine](device_routine/README.md), [device_variable](device_variable/README.md), [hybrid_omp_acc](hybrid_omp_acc/README.md), [profiling_range](profiling_range/README.md).

Performance examples separate implementations into `slow` and `fast` subroutines; the names do not guarantee a speedup. `do_concurrent` also includes an OpenACC subroutine. Output identifies each implementation and its elapsed time. Demonstrations validate results without speed comparisons. See each linked README for commands and any profiling flags.

MPI GPU assignment respects each rank's `CUDA_VISIBLE_DEVICES` and checks GPU UUIDs. Pure MPI permits multiple ranks on one GPU; NCCL requires distinct GPUs per local rank by default. Single-rank or shared-GPU communication runs check correctness only and omit performance results. CTest uses small workloads and one MPI rank by default; see the MPI/NCCL READMEs for multi-rank usage and the explicit NCCL sharing option.
