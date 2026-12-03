# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_executable(nccl_alltoall nccl_alltoall.f90)
set_openacc_options(nccl_alltoall separate)
target_compile_options(nccl_alltoall PRIVATE -cuda -cudalib=nccl)
target_link_options(nccl_alltoall PRIVATE -cuda -cudalib=nccl)
target_link_libraries(nccl_alltoall PRIVATE benchmark mpi_device MPI::MPI_Fortran)

if(BUILD_TESTING)
    add_test(NAME nccl_alltoall COMMAND "${MPIEXEC_EXECUTABLE}"
        ${MPIEXEC_NUMPROC_FLAG} ${OPENACC_MPI_TEST_RANKS} ${MPIEXEC_PREFLAGS}
        $<TARGET_FILE:nccl_alltoall> ${MPIEXEC_POSTFLAGS} 65536 5)
    set_example_test_properties(nccl_alltoall "gpu;mpi")
endif()
