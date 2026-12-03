! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
program main
    use iso_fortran_env, only: real64
    use benchmark, only: setup, report, wall_time
    implicit none
    integer :: n, repeats, variant, trial
    real(real64) :: started, elapsed(2), samples(2, 3)
    integer, allocatable :: values(:)
    call setup(n, repeats)
    allocate (values(n))
    !$acc enter data create(values)
    do trial = 0, 3
        do variant = 1, 2
            !$acc kernels present(values) async(1)
            values = 0
            !$acc end kernels
            !$acc wait(1)
            started = wall_time()
            if (variant == 1) then
                call slow(values, n, repeats)
            else
                call fast(values, n, repeats)
            end if
            !$acc wait(1)
            elapsed(variant) = wall_time() - started
            if (trial > 0) samples(variant, trial) = elapsed(variant)
            !$acc update self(values)
            if (any(values /= repeats)) error stop 'Incorrect async result'
        end do
    end do
    elapsed = minval(samples, dim=2)
    !$acc exit data delete(values)
    deallocate (values)
    call report([character(32) :: 'per_kernel_wait', 'batched_wait'], elapsed)
contains
    subroutine slow(values, n, repeats)
        integer, intent(in) :: n, repeats
        integer, intent(inout) :: values(n)
        integer :: i, step
        do step = 1, repeats
            !$acc parallel loop present(values) async(1)
            do i = 1, n
                values(i) = values(i) + 1
            end do
            !$acc wait(1)
        end do
    end subroutine

    subroutine fast(values, n, repeats)
        integer, intent(in) :: n, repeats
        integer, intent(inout) :: values(n)
        integer :: i, step
        do step = 1, repeats
            !$acc parallel loop present(values) async(1)
            do i = 1, n
                values(i) = values(i) + 1
            end do
        end do
        !$acc wait(1)
    end subroutine
end program
