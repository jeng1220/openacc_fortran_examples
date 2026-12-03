# Calling a shared library from OpenACC Fortran

## What this example does

This functionality example demonstrates calling a separately built shared library through `ISO_C_BINDING` and `bind(C)`. `host_data use_device` supplies the device address, and the OpenACC CUDA stream orders the library kernel after the Fortran kernel. It prints `PASSED` after validation and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. An NVIDIA GPU is required.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target cuda_c_binding
```

## Use

```sh
./build/bin/cuda_c_binding
```

CMake builds `build/lib/libcuda_c_func.so` and links the executable with a relative build-tree library lookup path. No extra `LD_LIBRARY_PATH` setting is needed for this library.
