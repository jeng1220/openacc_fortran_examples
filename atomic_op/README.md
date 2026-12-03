# OpenACC atomic updates

## What this example does

This functionality example demonstrates `atomic update` when parallel tasks increment shared histogram bins. The program checks the resulting counts. It prints `PASSED` after validation and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. An NVIDIA GPU is required.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target atomic_op
```

## Use

```sh
./build/bin/atomic_op
```

The example uses a fixed workload and takes no command-line arguments.
