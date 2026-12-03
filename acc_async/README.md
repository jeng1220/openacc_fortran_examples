# Asynchronous OpenACC submission

## What this example does

Performance comparison: `slow` waits after every kernel; `fast` submits kernels asynchronously and waits once after the batch.

The implementations are separate `slow` and `fast` subroutines; these names do not guarantee which runs faster.

## Requirements

NVIDIA HPC SDK, CMake 3.24+, and an NVIDIA GPU.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target acc_async
```

## Use

```sh
./build/bin/acc_async 262144 30
```

Optional arguments are `[elements] [repeats]`, defaulting to `262144 30`. Results use `per_kernel_wait_seconds` and `batched_wait_seconds`, their time ratio, and `PASSED` after validation.
