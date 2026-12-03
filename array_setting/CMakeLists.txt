# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_executable(array_setting array_setting.f90)
set_openacc_options(array_setting separate)
target_link_libraries(array_setting PRIVATE benchmark)

if(BUILD_TESTING)
    add_test(NAME array_setting COMMAND array_setting 65536 5)
    set_example_test_properties(array_setting gpu)
endif()
