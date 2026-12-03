# Focused GPU profiling

## What this example does

This functionality example demonstrates how to restrict NVIDIA profiling tools to a selected part of an application, avoiding unnecessary profiling data. The program performs 30 GPU iterations but calls `cudaProfilerStart()` before iteration 10 and `cudaProfilerStop()` after iteration 20.

OpenACC waits at both boundaries ensure that earlier queued work finishes before capture starts and that selected work finishes before capture stops. Initialization and the remaining iterations stay outside the selected range. This example demonstrates capture control and does not compare execution speeds.

## Requirements

NVIDIA HPC SDK, CMake 3.24+, and an NVIDIA GPU. Nsight Systems is needed to inspect the selected profiling range.

## Build

Run all commands from the repository root with the SDK tools in PATH:

```sh
cmake --preset nvhpc
cmake --build --preset nvhpc --target profiling_range
```

## Use

```sh
./build/bin/profiling_range
nsys profile --trace=cuda,openacc --capture-range=cudaProfilerApi --capture-range-end=stop -o build/ranges ./build/bin/profiling_range
```

Open the generated report in Nsight Systems to inspect the selected iterations. The capture-range options make the tool follow the profiler API calls. The program checks the result of all 30 iterations and prints `PASSED`. CTest runs this correctness check without collecting a profiler report.
