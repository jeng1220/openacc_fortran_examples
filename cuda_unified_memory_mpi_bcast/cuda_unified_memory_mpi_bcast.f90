! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    use mpi
    use mpi_device, only: select_gpu
    implicit none
    integer :: rank, n, repeats, i, step, status, ierr
    integer, allocatable :: values(:)
    character(len=64) :: argument
    call MPI_Init(ierr)
    call check_mpi(ierr)
    call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierr)
    call check_mpi(ierr)
    call select_gpu()
    n = 262144
    repeats = 30
    if (command_argument_count() > 2) call fail('Usage: executable [elements] [repeats]')
    if (command_argument_count() >= 1) then
        call get_command_argument(1, argument)
        read (argument, *, iostat=status) n
        if (status /= 0) call fail('Invalid element count')
    end if
    if (command_argument_count() == 2) then
        call get_command_argument(2, argument)
        read (argument, *, iostat=status) repeats
        if (status /= 0) call fail('Invalid repeat count')
    end if
    if (n < 1 .or. n > 16777216 .or. repeats < 1 .or. repeats > 10000) call fail('Invalid workload size')
    allocate (values(n))
    do step = 1, repeats
        !$acc parallel loop async(1)
        do i = 1, n
            values(i) = rank + step
        end do
        !$acc wait(1)
        call MPI_Bcast(values, n, MPI_INTEGER, 0, MPI_COMM_WORLD, ierr)
        call check_mpi(ierr)
        if (any(values /= step)) call fail('Incorrect managed-memory broadcast')
    end do
    deallocate (values)
    if (rank == 0) print '(a)', 'PASSED'
    call MPI_Finalize(ierr)
contains
    subroutine check_mpi(status)
        integer, intent(in) :: status
        if (status /= MPI_SUCCESS) call fail('MPI operation failed')
    end subroutine
    subroutine fail(message)
        character(*), intent(in) :: message
        integer :: status
        print '(a)', message
        call MPI_Abort(MPI_COMM_WORLD, 1, status)
        error stop
    end subroutine
end program
