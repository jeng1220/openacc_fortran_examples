! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
program main
    use iso_fortran_env, only: real64
    use benchmark, only: setup, report, wall_time
    implicit none
    integer :: n, repeats, variant, trial
    real(real64) :: started, elapsed(2), samples(2, 3)
    integer :: width
    integer, allocatable :: values(:, :)
    call setup(n, repeats)
    width = max(2, int(sqrt(real(n))))
    allocate (values(width, width))
    !$acc enter data create(values)
    do trial = 0, 3
        do variant = 1, 2
            !$acc kernels present(values) async(1)
            values = 0
            !$acc end kernels
            !$acc wait(1)
            started = wall_time()
            if (variant == 1) then
                call slow(values, repeats)
            else
                call fast(values, repeats)
            end if
            !$acc wait(1)
            elapsed(variant) = wall_time() - started
            if (trial > 0) samples(variant, trial) = elapsed(variant)
            !$acc update self(values)
            if (any(values /= repeats)) error stop 'Incorrect memory access result'
        end do
    end do
    elapsed = minval(samples, dim=2)
    !$acc exit data delete(values)
    deallocate (values)
    call report([character(32) :: 'strided_access', 'contiguous_access'], elapsed)
contains
    subroutine slow(values, repeats)
        integer, intent(in) :: repeats
        integer, intent(inout) :: values(:, :)
        integer :: i, j, step, width
        width = size(values, 1)
        do step = 1, repeats
            !$acc parallel loop gang present(values) async(1)
            do i = 1, width
                !$acc loop vector
                do j = 1, width
                    values(i, j) = values(i, j) + 1
                end do
            end do
        end do
        !$acc wait(1)
    end subroutine

    subroutine fast(values, repeats)
        integer, intent(in) :: repeats
        integer, intent(inout) :: values(:, :)
        integer :: i, j, step, width
        width = size(values, 1)
        do step = 1, repeats
            !$acc parallel loop gang present(values) async(1)
            do j = 1, width
                !$acc loop vector
                do i = 1, width
                    values(i, j) = values(i, j) + 1
                end do
            end do
        end do
        !$acc wait(1)
    end subroutine

end program
