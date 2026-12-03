! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
module benchmark
    use iso_fortran_env, only: real64, int64
    use openacc, only: acc_get_num_devices, acc_device_nvidia, acc_init
    implicit none
    private
    public :: setup, report, wall_time
contains
    function wall_time() result(seconds)
        real(real64) :: seconds
        integer(int64) :: ticks, rate
        call system_clock(ticks, rate)
        seconds = real(ticks, real64)/real(rate, real64)
    end function

    subroutine setup(n, repeats)
        integer, intent(out) :: n, repeats
        integer :: status
        character(64) :: argument
        n = 262144
        repeats = 30
        if (command_argument_count() > 2) error stop 'Usage: executable [elements] [repeats]'
        if (command_argument_count() >= 1) then
            call get_command_argument(1, argument)
            read (argument, *, iostat=status) n
            if (status /= 0) error stop 'Invalid element count'
        end if
        if (command_argument_count() == 2) then
            call get_command_argument(2, argument)
            read (argument, *, iostat=status) repeats
            if (status /= 0) error stop 'Invalid repeat count'
        end if
        if (n < 1 .or. n > 16777216 .or. repeats < 1 .or. repeats > 10000) &
            error stop 'Require 1 <= elements <= 16777216 and 1 <= repeats <= 10000'
        if (acc_get_num_devices(acc_device_nvidia) < 1) error stop 'An NVIDIA GPU is required'
        call acc_init(acc_device_nvidia)
    end subroutine

    subroutine report(names, seconds)
        character(*), intent(in) :: names(:)
        real(real64), intent(in) :: seconds(:)
        integer :: variant
        if (size(names) /= size(seconds)) error stop 'Timing labels do not match results'
        do variant = 1, size(names)
            print '(a,es14.6)', trim(names(variant))//'_seconds = ', seconds(variant)
        end do
        do variant = 2, size(names)
            if (seconds(variant) > 0) &
                print '(a,f10.3)', trim(names(1))//'_over_'//trim(names(variant))//' = ', seconds(1)/seconds(variant)
        end do
        print '(a)', 'PASSED'
    end subroutine
end module
