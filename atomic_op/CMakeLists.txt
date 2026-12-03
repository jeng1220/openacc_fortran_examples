# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(atomic_op atomic_op.f90)
set_openacc_options(atomic_op separate)

if(BUILD_TESTING)
    add_test(NAME atomic_op COMMAND atomic_op)
    set_example_test_properties(atomic_op gpu)
endif()
