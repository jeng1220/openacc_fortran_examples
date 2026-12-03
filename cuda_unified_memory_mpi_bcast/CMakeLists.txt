# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
add_executable(cuda_unified_memory_mpi_bcast cuda_unified_memory_mpi_bcast.f90)
set_openacc_options(cuda_unified_memory_mpi_bcast managed)
target_compile_options(cuda_unified_memory_mpi_bcast PRIVATE -cuda)
target_link_options(cuda_unified_memory_mpi_bcast PRIVATE -cuda)
target_link_libraries(cuda_unified_memory_mpi_bcast PRIVATE mpi_device MPI::MPI_Fortran)

if(BUILD_TESTING)
    add_test(NAME cuda_unified_memory_mpi_bcast COMMAND "${MPIEXEC_EXECUTABLE}"
        ${MPIEXEC_NUMPROC_FLAG} ${OPENACC_MPI_TEST_RANKS} ${MPIEXEC_PREFLAGS}
        $<TARGET_FILE:cuda_unified_memory_mpi_bcast> ${MPIEXEC_POSTFLAGS} 65536 5)
    set_example_test_properties(cuda_unified_memory_mpi_bcast "gpu;mpi")
endif()
