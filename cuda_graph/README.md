# CUDA Graph replay

## What this example does

Performance comparison: `slow` submits individual kernels; `fast` replays a captured CUDA Graph. Both execute the same increment workload. Capture and instantiation cost is reported separately as `graph_setup_seconds`.

The implementations are separate `slow` and `fast` subroutines; these names do not guarantee which runs faster.

## Requirements

NVIDIA HPC SDK, CMake 3.24+, and an NVIDIA GPU.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target cuda_graph
```

## Use

```sh
NVCOMPILER_ACC_USE_GRAPH=1 ./build/bin/cuda_graph 262144 30
```

Optional arguments are `[elements] [repeats]`, defaulting to `262144 30`. Results use `kernel_submission_seconds` and `graph_replay_seconds`, their time ratio, and `PASSED` after validation.
