! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    use openacc, only: acc_init, acc_set_device_num, acc_device_nvidia
    implicit none
    integer, parameter :: kSize = 1024, kTasks = 8
    integer :: i, task
    integer, allocatable :: values(:, :)
    call acc_init(acc_device_nvidia)
    allocate (values(kSize, kTasks))
    !$acc enter data create(values)
    !$omp parallel do num_threads(4) private(i) schedule(dynamic)
    do task = 1, kTasks
        call acc_set_device_num(0, acc_device_nvidia)
        !$acc parallel loop present(values) async(task)
        do i = 1, kSize
            values(i, task) = task + i
        end do
        !$acc wait(task)
    end do
    !$omp end parallel do
    !$acc exit data copyout(values)
    do task = 1, kTasks
        do i = 1, kSize
            if (values(i, task) /= task + i) error stop 'Incorrect hybrid result'
        end do
    end do
    deallocate (values)
    print '(a)', 'PASSED'
end program
