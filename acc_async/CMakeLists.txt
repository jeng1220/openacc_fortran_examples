# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_executable(acc_async acc_async.f90)
set_openacc_options(acc_async separate)
target_link_libraries(acc_async PRIVATE benchmark)

if(BUILD_TESTING)
    add_test(NAME acc_async COMMAND acc_async 65536 5)
    set_example_test_properties(acc_async gpu)
endif()
