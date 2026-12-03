# Calling routines on the GPU

## What this example does

This functionality example demonstrates an OpenACC `routine vector` called inside a `gang` loop. Each call updates a matrix column, and the program checks all results. It prints `PASSED` after validation and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. An NVIDIA GPU is required.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target device_routine
```

## Use

```sh
./build/bin/device_routine
```

The example uses a fixed workload and takes no command-line arguments.
