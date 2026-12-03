! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    use iso_c_binding, only: c_int, c_intptr_t, c_ptr, c_loc
    use openacc, only: acc_init, acc_device_nvidia, acc_get_cuda_stream
    implicit none
    interface
        integer(c_int) function increment_device(values, n, stream) bind(C)
            import c_int, c_intptr_t, c_ptr
            type(c_ptr), value :: values
            integer(c_int), value :: n
            integer(c_intptr_t), value :: stream
        end function
    end interface
    integer(c_int), parameter :: kSize = 1024
    integer(c_int), allocatable, target :: values(:)
    integer(c_int) :: i, status

    call acc_init(acc_device_nvidia)
    allocate (values(kSize))
    !$acc enter data create(values)
    !$acc parallel loop present(values) async(1)
    do i = 1, kSize
        values(i) = i
    end do

    !$acc host_data use_device(values)
    status = increment_device(c_loc(values), kSize, acc_get_cuda_stream(1))
    !$acc end host_data
    if (status /= 0) error stop 'Shared library kernel launch failed'
    !$acc wait(1)
    !$acc exit data copyout(values)
    do i = 1, kSize
        if (values(i) /= i + 1) error stop 'Incorrect shared library result'
    end do
    deallocate (values)
    print '(a)', 'PASSED'
end program
