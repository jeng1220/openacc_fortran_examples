# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(profiling_range profiling_range.f90)
set_openacc_options(profiling_range separate)
target_compile_options(profiling_range PRIVATE -cuda)
target_link_options(profiling_range PRIVATE -cuda)

if(BUILD_TESTING)
    add_test(NAME profiling_range COMMAND profiling_range)
    set_example_test_properties(profiling_range gpu)
endif()
