! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    implicit none
    integer, parameter :: kIterations = 1000
    integer :: value, iteration

    value = 0
    do iteration = 1, kIterations
        call update_value(value)
        call excluded_work(value)
    end do
    if (value /= 11*kIterations) error stop 'Incorrect instrumented result'
    print '(a)', 'Use -Minstrument-exclude-func-list=excluded_work to omit its NVTX range.'
    print '(a)', 'PASSED'
end program

subroutine excluded_work(value)
    implicit none
    integer, intent(inout) :: value
    value = value + 10
end subroutine
