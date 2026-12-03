# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(auto_nvtx auto_nvtx.f90 workload.f90)
set(AUTO_NVTX_EXCLUDE_ROUTINES "excluded_work" CACHE STRING "Comma-separated Fortran routines excluded from NVTX instrumentation")
target_compile_options(auto_nvtx PRIVATE -Mnoautoinline -Minstrument -fPIC)
target_link_options(auto_nvtx PRIVATE -Wl,--export-dynamic -cudalib=nvtx)
if(AUTO_NVTX_EXCLUDE_ROUTINES)
    target_compile_options(auto_nvtx PRIVATE "-Minstrument-exclude-func-list=${AUTO_NVTX_EXCLUDE_ROUTINES}")
endif()

if(BUILD_TESTING)
    add_test(NAME auto_nvtx COMMAND auto_nvtx)
    set_example_test_properties(auto_nvtx cpu)
endif()
