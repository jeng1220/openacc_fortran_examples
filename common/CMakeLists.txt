# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_library(benchmark STATIC benchmark.f90)
set_fortran_modules(benchmark)
set_openacc_options(benchmark separate)

if(OPENACC_ENABLE_MPI)
    add_library(mpi_device STATIC mpi_device.f90)
    set_fortran_modules(mpi_device)
    set_openacc_options(mpi_device separate)
    target_compile_options(mpi_device PRIVATE -cuda)
    target_link_options(mpi_device PUBLIC -cuda)
    target_link_libraries(mpi_device PUBLIC MPI::MPI_Fortran)
endif()
