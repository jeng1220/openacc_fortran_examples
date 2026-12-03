! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
module device_state
    implicit none
    integer :: increment_value = 123
    !$acc declare copyin(increment_value)
contains
    integer function increment(value) result(updated)
        !$acc routine seq
        integer, intent(in) :: value
        updated = value + increment_value
    end function
end module

program main
    use device_state, only: increment_value, increment
    use openacc, only: acc_init, acc_device_nvidia
    implicit none
    integer, parameter :: kSize = 128
    integer :: i, values(kSize)
    call acc_init(acc_device_nvidia)
    increment_value = 7
    !$acc update device(increment_value)
    do i = 1, kSize
        values(i) = i
    end do
    !$acc parallel loop copy(values)
    do i = 1, kSize
        values(i) = increment(values(i))
    end do
    do i = 1, kSize
        if (values(i) /= i + 7) error stop 'Incorrect device module variable'
    end do
    print '(a)', 'PASSED'
end program
