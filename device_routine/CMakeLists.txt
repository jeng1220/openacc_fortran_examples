# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(device_routine device_routine.f90)
set_openacc_options(device_routine separate)

if(BUILD_TESTING)
    add_test(NAME device_routine COMMAND device_routine)
    set_example_test_properties(device_routine gpu)
endif()
