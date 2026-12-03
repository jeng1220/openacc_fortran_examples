# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_executable(access_efficiency access_efficiency.f90)
set_openacc_options(access_efficiency separate)
target_link_libraries(access_efficiency PRIVATE benchmark)

if(BUILD_TESTING)
    add_test(NAME access_efficiency COMMAND access_efficiency 65536 5)
    set_example_test_properties(access_efficiency gpu)
endif()
