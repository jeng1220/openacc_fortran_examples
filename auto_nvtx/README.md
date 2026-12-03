# Automatic NVTX instrumentation

## What this example does

This functionality example demonstrates automatic NVTX ranges for Fortran routines. `nvfortran -Minstrument` inserts function entry and exit calls; `-cudalib=nvtx` supplies their implementation from the SDK. No custom C++ callbacks are needed. `-fPIC` and `-Wl,--export-dynamic` make routine names available to the wrapper.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. Nsight Systems is needed to view the ranges. The CPU workload does not require a GPU.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target auto_nvtx
```

`auto_nvtx.f90` calls both `update_value` and `excluded_work`. The default build uses `nvfortran -Minstrument-exclude-func-list=excluded_work` to omit the latter routine's range while keeping other routines instrumented. The example exposes this flag through a CMake option:

```sh
cmake --preset nvhpc -DAUTO_NVTX_EXCLUDE_ROUTINES=excluded_work
cmake --build --preset nvhpc --target auto_nvtx
```

The compiler matches routine-name substrings; multiple patterns can be comma-separated. Set `-DAUTO_NVTX_EXCLUDE_ROUTINES=` to restore instrumentation for all routines. Exclusion removes the routine's own range; calls made inside an excluded routine can still produce ranges if their routines remain instrumented.

## Use

```sh
./build/bin/auto_nvtx
nsys profile --trace=nvtx -o build/auto_nvtx_trace ./build/bin/auto_nvtx
```

Open the report in Nsight Systems to inspect the ranges. The program and its CTest check print `PASSED` after validating the result; they do not compare execution speeds.
