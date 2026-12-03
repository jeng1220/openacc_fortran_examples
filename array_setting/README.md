# Array initialization

## What this example does

Performance comparison: `slow` uses whole-array assignment inside `kernels`; `fast` uses explicit nested loops with `collapse(4)`. Both initialize the same four-dimensional array, whose dimensions are derived from the requested element count.

The implementations are separate `slow` and `fast` subroutines; these names do not guarantee which runs faster.

## Requirements

NVIDIA HPC SDK, CMake 3.24+, and an NVIDIA GPU.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target array_setting
```

## Use

```sh
./build/bin/array_setting 262144 30
```

Optional arguments are `[elements] [repeats]`, defaulting to `262144 30`. Results use `array_kernels_seconds` and `collapsed_loops_seconds`, their time ratio, and `PASSED` after validation.
