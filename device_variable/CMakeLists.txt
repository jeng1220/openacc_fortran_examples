# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(device_variable device_variable.f90)
set_openacc_options(device_variable separate)

if(BUILD_TESTING)
    add_test(NAME device_variable COMMAND device_variable)
    set_example_test_properties(device_variable gpu)
endif()
