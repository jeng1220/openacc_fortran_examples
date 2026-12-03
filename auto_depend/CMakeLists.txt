# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
cmake_minimum_required(VERSION 3.24)
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    project(auto_depend LANGUAGES Fortran)
    set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
endif()
add_executable(auto_depend bar.f90 foo.f90)

if(BUILD_TESTING)
    add_test(NAME auto_depend COMMAND auto_depend)
    set_tests_properties(auto_depend PROPERTIES LABELS cpu PASS_REGULAR_EXPRESSION "PASSED")
endif()
