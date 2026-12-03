# Nested OpenACC parallelism

## What this example does

This functionality example demonstrates `gang(dim:2)` for independent tasks and `vector` for work inside each task. The program checks active entries and unused padding. It prints `PASSED` after validation and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. An NVIDIA GPU is required.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target alternative_nested_parallelism
```

## Use

```sh
./build/bin/alternative_nested_parallelism
```

The example uses a fixed workload and takes no command-line arguments.
