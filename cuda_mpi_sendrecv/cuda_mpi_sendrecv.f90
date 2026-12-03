! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
program main
    use mpi
    use iso_fortran_env, only: real64
    use benchmark, only: setup, report
    use mpi_device, only: select_gpu
    implicit none
    integer :: rank, world_size, ierr
    integer :: n, repeats, mode, i, source, destination, trial
    integer, allocatable :: sendbuf(:), recvbuf(:)
    logical :: shared_gpu
    real(real64) :: started, local_seconds, elapsed(2), samples(2, 3)
    call MPI_Init(ierr)
    call check_mpi(ierr)
    call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierr)
    call check_mpi(ierr)
    call MPI_Comm_size(MPI_COMM_WORLD, world_size, ierr)
    call check_mpi(ierr)
    call select_gpu(shared_gpu)
    call setup(n, repeats)
    if (world_size == 1 .and. rank == 0) print *, 'Single-rank correctness smoke test only'
    allocate (sendbuf(n), recvbuf(n))
    source = mod(rank + 1, world_size)
    destination = mod(rank + world_size - 1, world_size)
    !$acc enter data create(sendbuf,recvbuf)
    do trial = 0, 3
        do mode = 1, 2
            !$acc parallel loop present(sendbuf,recvbuf) async(1)
            do i = 1, n
                sendbuf(i) = rank + 1
                recvbuf(i) = 0
            end do
            !$acc wait(1)
            call MPI_Barrier(MPI_COMM_WORLD, ierr)
            call check_mpi(ierr)
            started = MPI_Wtime()
            if (mode == 1) then
                call slow()
            else
                call fast()
            end if
            local_seconds = MPI_Wtime() - started
            call MPI_Allreduce(local_seconds, elapsed(mode), 1, MPI_DOUBLE_PRECISION, MPI_MAX, MPI_COMM_WORLD, ierr)
            call check_mpi(ierr)
            if (trial > 0) samples(mode, trial) = elapsed(mode)
            !$acc update self(sendbuf,recvbuf)
            if (any(recvbuf /= source + 1)) call fail('Incorrect sendrecv result')
        end do
    end do
    elapsed = minval(samples, dim=2)
    if (rank == 0) then
        if (world_size > 1 .and. .not. shared_gpu) then
            call report([character(32) :: 'host_staging', 'device_buffers'], elapsed)
        else
            print '(a)', 'PASSED: single-rank or shared-GPU correctness check only'
        end if
    end if

    !$acc exit data delete(sendbuf,recvbuf)
    deallocate (sendbuf, recvbuf)
    call MPI_Finalize(ierr)
contains
    subroutine slow()
        integer :: step
        do step = 1, repeats
            !$acc update self(sendbuf) async(1)
            !$acc wait(1)
            call MPI_Sendrecv(sendbuf, n, MPI_INTEGER, destination, 0, recvbuf, n, MPI_INTEGER, &
                              source, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE, ierr)
            call check_mpi(ierr)
            !$acc update device(recvbuf) async(1)
            !$acc wait(1)
        end do
    end subroutine

    subroutine fast()
        integer :: step
        do step = 1, repeats
            !$acc host_data use_device(sendbuf,recvbuf)
            call MPI_Sendrecv(sendbuf, n, MPI_INTEGER, destination, 0, recvbuf, n, MPI_INTEGER, &
                              source, 0, MPI_COMM_WORLD, MPI_STATUS_IGNORE, ierr)
            !$acc end host_data
            call check_mpi(ierr)
        end do
    end subroutine

    subroutine fail(message)
        character(*), intent(in) :: message
        integer :: abort_status
        print *, message
        call MPI_Abort(MPI_COMM_WORLD, 1, abort_status)
        error stop
    end subroutine
    subroutine check_mpi(status)
        integer, intent(in) :: status
        if (status /= MPI_SUCCESS) call fail('MPI operation failed')
    end subroutine
end program
