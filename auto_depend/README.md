# Fortran module dependencies

## What this example does

This functionality example demonstrates CMake's automatic analysis of Fortran compilation dependencies. `bar.f90` uses the module defined in `foo.f90`. Even though `bar.f90` is listed first in `add_executable`, CMake builds the module before compiling its consumer. Developers do not need to write this dependency by hand.

## Requirements

NVIDIA HPC SDK and CMake 3.24+. This example does not require a GPU.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target auto_depend
```

To build this example independently:

```sh
cmake -S auto_depend -B build/auto_depend-standalone -DCMAKE_Fortran_COMPILER=nvfortran
cmake --build build/auto_depend-standalone --parallel 4
```

## Use

```sh
./build/bin/auto_depend
```

For the standalone build, run `./build/auto_depend-standalone/bin/auto_depend` instead. The program checks the imported module value and prints `PASSED`. CTest runs the same check. This example demonstrates dependency handling and does not measure build speed.
