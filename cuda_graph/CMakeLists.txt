# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_executable(cuda_graph cuda_graph.f90)
set_openacc_options(cuda_graph separate)
target_link_libraries(cuda_graph PRIVATE benchmark)

if(BUILD_TESTING)
    add_test(NAME cuda_graph COMMAND cuda_graph 65536 5)
    set_example_test_properties(cuda_graph gpu)
    set_tests_properties(cuda_graph PROPERTIES ENVIRONMENT "NVCOMPILER_ACC_USE_GRAPH=1")
endif()
