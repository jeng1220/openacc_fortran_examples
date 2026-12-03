# CPU and GPU loop execution

## What this example does

Performance comparison: `slow` runs CPU `DO` loops; `fast` runs GPU `DO CONCURRENT`. A third subroutine, `openacc_saxpy`, runs the same SAXPY operation with OpenACC. GPU calls include their data-transfer scopes in the timing.

The implementations are separate `slow` and `fast` subroutines; these names do not guarantee which runs faster.

## Requirements

NVIDIA HPC SDK, CMake 3.24+, and an NVIDIA GPU.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target do_concurrent
```

## Use

```sh
./build/bin/do_concurrent 262144 30
```

Optional arguments are `[elements] [repeats]`, defaulting to `262144 30`. Results use `cpu_do_seconds` and `gpu_do_concurrent_seconds`, plus `openacc_seconds`, their time ratio, and `PASSED` after validation.
