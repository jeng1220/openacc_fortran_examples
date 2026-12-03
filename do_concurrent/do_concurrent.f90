! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
program main
    use iso_fortran_env, only: real64
    use benchmark, only: setup, report, wall_time
    implicit none
    integer :: n, repeats, variant, trial
    real, allocatable :: x(:), y(:)
    real(real64) :: started, elapsed(3), samples(3, 3)
    call setup(n, repeats)
    allocate (x(n), y(n))
    x = 2.0
    do trial = 0, 3
        do variant = 1, 3
            y = 0.0
            started = wall_time()
            select case (variant)
            case (1)
                call slow(x, y, n, repeats)
            case (2)
                call fast(x, y, n, repeats)
            case (3)
                call openacc_saxpy(x, y, n, repeats)
            end select
            elapsed(variant) = wall_time() - started
            if (trial > 0) samples(variant, trial) = elapsed(variant)
            if (any(y /= real(repeats))) error stop 'Incorrect SAXPY result'
        end do
    end do
    elapsed = minval(samples, dim=2)
    call report([character(32) :: 'cpu_do', 'gpu_do_concurrent', 'openacc'], elapsed)
    deallocate (x, y)
contains
    subroutine slow(x, y, n, repeats)
        integer, intent(in) :: n, repeats
        real, intent(in) :: x(n)
        real, intent(inout) :: y(n)
        integer :: i, step
        do step = 1, repeats
            do i = 1, n
                y(i) = y(i) + 0.5*x(i)
            end do
        end do
    end subroutine

    subroutine fast(x, y, n, repeats)
        integer, intent(in) :: n, repeats
        real, intent(in) :: x(n)
        real, intent(inout) :: y(n)
        integer :: i, step
        !$acc data copyin(x) copy(y)
        do step = 1, repeats
            do concurrent(i=1:n)
                y(i) = y(i) + 0.5*x(i)
            end do
        end do
        !$acc wait
        !$acc end data
    end subroutine

    subroutine openacc_saxpy(x, y, n, repeats)
        integer, intent(in) :: n, repeats
        real, intent(in) :: x(n)
        real, intent(inout) :: y(n)
        integer :: i, step
        !$acc data copyin(x) copy(y)
        do step = 1, repeats
            !$acc parallel loop present(x,y) async(1)
            do i = 1, n
                y(i) = y(i) + 0.5*x(i)
            end do
        end do
        !$acc wait(1)
        !$acc end data
    end subroutine
end program
