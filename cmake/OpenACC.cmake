# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
function(set_fortran_modules target)
    set(module_dir "${CMAKE_CURRENT_BINARY_DIR}/modules/${target}")
    file(MAKE_DIRECTORY "${module_dir}")
    set_target_properties(${target} PROPERTIES Fortran_MODULE_DIRECTORY "${module_dir}")
    target_include_directories(${target} PUBLIC "${module_dir}")
endfunction()

function(set_openacc_options target memory)
    target_compile_options(${target} PRIVATE
        "$<$<COMPILE_LANGUAGE:Fortran>:-acc;-gpu=${OPENACC_GPU},mem:${memory};-Minfo=accel>")
    target_link_options(${target} PRIVATE -acc "-gpu=${OPENACC_GPU},mem:${memory}")
endfunction()

function(set_example_test_properties name labels)
    set_tests_properties(${name} PROPERTIES
        LABELS "${labels}" PASS_REGULAR_EXPRESSION "PASSED"
        WORKING_DIRECTORY "${CMAKE_BINARY_DIR}" TIMEOUT 120)
    if("gpu" IN_LIST labels)
        set_tests_properties(${name} PROPERTIES RUN_SERIAL TRUE)
    endif()
endfunction()
