# Fortran arrays of pointers

## What this example does

This functionality example demonstrates pointer components that reference arrays of different lengths. Updating through each pointer changes its target; the program validates the targets and clears the pointer associations. This is a CPU Fortran example. It prints `PASSED` after validation and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. The workload does not require a GPU.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target array_of_pointers
```

## Use

```sh
./build/bin/array_of_pointers
```

The example uses a fixed workload and takes no command-line arguments.
