# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(alternative_nested_parallelism alternative_nested_parallelism.f90)
set_openacc_options(alternative_nested_parallelism separate)

if(BUILD_TESTING)
    add_test(NAME alternative_nested_parallelism COMMAND alternative_nested_parallelism)
    set_example_test_properties(alternative_nested_parallelism gpu)
endif()
