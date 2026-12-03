# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
find_package(CUDAToolkit REQUIRED)
add_library(cuda_c_func SHARED cuda_c_func.cu)
set_target_properties(cuda_c_func PROPERTIES CUDA_RUNTIME_LIBRARY Shared)
target_link_libraries(cuda_c_func PRIVATE CUDA::cudart)

add_executable(cuda_c_binding cuda_c_binding.f90)
set_openacc_options(cuda_c_binding separate)
set_target_properties(cuda_c_binding PROPERTIES BUILD_RPATH_USE_ORIGIN TRUE)
target_link_libraries(cuda_c_binding PRIVATE cuda_c_func)

if(BUILD_TESTING)
    add_test(NAME cuda_c_binding COMMAND cuda_c_binding)
    set_example_test_properties(cuda_c_binding gpu)
endif()
