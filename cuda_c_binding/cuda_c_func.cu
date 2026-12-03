// Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
#include <cuda_runtime.h>

#include <cstdint>

__global__ void increment_kernel(int* values, int n) {
    const int index = blockIdx.x * blockDim.x + threadIdx.x;
    if (index < n) values[index] += 1;
}

extern "C" int increment_device(int* values, int n, std::intptr_t stream_handle) {
    const auto stream = reinterpret_cast<cudaStream_t>(stream_handle);
    increment_kernel<<<(n + 255) / 256, 256, 0, stream>>>(values, n);
    return static_cast<int>(cudaGetLastError());
}
