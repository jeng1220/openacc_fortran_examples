# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_executable(nccl_alltoallv nccl_alltoallv.f90)
set_openacc_options(nccl_alltoallv separate)
target_compile_options(nccl_alltoallv PRIVATE -cuda -cudalib=nccl)
target_link_options(nccl_alltoallv PRIVATE -cuda -cudalib=nccl)
target_link_libraries(nccl_alltoallv PRIVATE benchmark mpi_device MPI::MPI_Fortran)

if(BUILD_TESTING)
    add_test(NAME nccl_alltoallv COMMAND "${MPIEXEC_EXECUTABLE}"
        ${MPIEXEC_NUMPROC_FLAG} ${OPENACC_MPI_TEST_RANKS} ${MPIEXEC_PREFLAGS}
        $<TARGET_FILE:nccl_alltoallv> ${MPIEXEC_POSTFLAGS} 65536 5)
    set_example_test_properties(nccl_alltoallv "gpu;mpi")
endif()
