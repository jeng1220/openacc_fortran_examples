! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    use openacc, only: acc_init, acc_device_nvidia
    implicit none
    integer, parameter :: kTasks = 8, kWidth = 16
    integer :: i, task
    integer :: lengths(kTasks), values(kWidth, kTasks)
    call acc_init(acc_device_nvidia)
    do task = 1, kTasks
        lengths(task) = task + 1
    end do
    values = 0
    !$acc parallel loop gang(dim:2) copyin(lengths) copy(values)
    do task = 1, kTasks
        !$acc loop vector
        do i = 1, lengths(task)
            values(i, task) = task
        end do
    end do
    do task = 1, kTasks
        if (any(values(1:lengths(task), task) /= task)) error stop 'Incorrect nested work'
        if (any(values(lengths(task) + 1:kWidth, task) /= 0)) error stop 'Incorrect padding'
    end do
    print '(a)', 'PASSED'
end program
