# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_executable(do_concurrent do_concurrent.f90)
set_openacc_options(do_concurrent separate)
target_link_libraries(do_concurrent PRIVATE benchmark)
target_compile_options(do_concurrent PRIVATE -stdpar=gpu)
target_link_options(do_concurrent PRIVATE -stdpar=gpu)

if(BUILD_TESTING)
    add_test(NAME do_concurrent COMMAND do_concurrent 65536 5)
    set_example_test_properties(do_concurrent gpu)
endif()
