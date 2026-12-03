# OpenMP with OpenACC

## What this example does

This functionality example demonstrates OpenMP host threads submitting independent tasks to OpenACC asynchronous queues on GPU 0. Each task waits for its queue before checking results; multiple host threads can use one GPU. It prints `PASSED` after validation and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. An NVIDIA GPU is required.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target hybrid_omp_acc
```

## Use

```sh
./build/bin/hybrid_omp_acc
```

The example uses a fixed workload and takes no command-line arguments.
