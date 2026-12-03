# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(array_of_pointers array_of_pointers.f90)

if(BUILD_TESTING)
    add_test(NAME array_of_pointers COMMAND array_of_pointers)
    set_example_test_properties(array_of_pointers cpu)
endif()
