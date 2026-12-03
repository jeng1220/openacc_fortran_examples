# Fortran array access order

## What this example does

Performance comparison: `slow` maps vector lanes to the strided second index; `fast` maps them to the contiguous first index. The square array size is derived from the requested element count.

The implementations are separate `slow` and `fast` subroutines; these names do not guarantee which runs faster.

## Requirements

NVIDIA HPC SDK, CMake 3.24+, and an NVIDIA GPU.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target access_efficiency
```

## Use

```sh
./build/bin/access_efficiency 262144 30
```

Optional arguments are `[elements] [repeats]`, defaulting to `262144 30`. Results use `strided_access_seconds` and `contiguous_access_seconds`, their time ratio, and `PASSED` after validation.
