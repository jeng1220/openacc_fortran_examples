# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(hybrid_omp_acc hybrid_omp_acc.f90)
set_openacc_options(hybrid_omp_acc separate)
target_compile_options(hybrid_omp_acc PRIVATE -mp)
target_link_options(hybrid_omp_acc PRIVATE -mp)

if(BUILD_TESTING)
    add_test(NAME hybrid_omp_acc COMMAND hybrid_omp_acc)
    set_example_test_properties(hybrid_omp_acc gpu)
endif()
