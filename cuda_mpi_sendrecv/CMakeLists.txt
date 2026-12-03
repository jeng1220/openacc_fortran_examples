# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
add_executable(cuda_mpi_sendrecv cuda_mpi_sendrecv.f90)
set_openacc_options(cuda_mpi_sendrecv separate)
target_compile_options(cuda_mpi_sendrecv PRIVATE -cuda)
target_link_options(cuda_mpi_sendrecv PRIVATE -cuda)
target_link_libraries(cuda_mpi_sendrecv PRIVATE benchmark mpi_device MPI::MPI_Fortran)

if(BUILD_TESTING)
    add_test(NAME cuda_mpi_sendrecv COMMAND "${MPIEXEC_EXECUTABLE}"
        ${MPIEXEC_NUMPROC_FLAG} ${OPENACC_MPI_TEST_RANKS} ${MPIEXEC_PREFLAGS}
        $<TARGET_FILE:cuda_mpi_sendrecv> ${MPIEXEC_POSTFLAGS} 65536 5)
    set_example_test_properties(cuda_mpi_sendrecv "gpu;mpi")
endif()
