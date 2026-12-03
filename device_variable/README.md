# Module variables on the GPU

## What this example does

This functionality example demonstrates `declare copyin` for a module variable, `update device` after a host change, and access to that variable from a GPU routine. The program checks the updated values. It prints `PASSED` after validation and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. An NVIDIA GPU is required.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target device_variable
```

## Use

```sh
./build/bin/device_variable
```

The example uses a fixed workload and takes no command-line arguments.
