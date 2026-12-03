! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    use openacc, only: acc_init, acc_device_nvidia
    implicit none
    integer, parameter :: kWidth = 16, kColumns = 8
    integer :: column, values(kWidth, kColumns)
    call acc_init(acc_device_nvidia)
    do column = 1, kColumns
        values(:, column) = column
    end do
    !$acc parallel loop gang copy(values)
    do column = 1, kColumns
        call increment_column(values(:, column), kWidth)
    end do
    do column = 1, kColumns
        if (any(values(:, column) /= column + 1)) error stop 'Incorrect device routine result'
    end do
    print '(a)', 'PASSED'
contains
    subroutine increment_column(values, n)
        !$acc routine vector
        integer, intent(in) :: n
        integer, intent(inout) :: values(n)
        integer :: i
        !$acc loop vector
        do i = 1, n
            values(i) = values(i) + 1
        end do
    end subroutine
end program
