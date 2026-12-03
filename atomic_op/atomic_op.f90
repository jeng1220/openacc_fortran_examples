! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    use openacc, only: acc_init, acc_device_nvidia
    implicit none
    integer, parameter :: kTasks = 4096, kBins = 16
    integer :: i, bin, tasks(kTasks), histogram(kBins)
    call acc_init(acc_device_nvidia)
    do i = 1, kTasks
        tasks(i) = 1 + mod(i - 1, kBins)
    end do
    histogram = 0
    !$acc parallel loop copyin(tasks) copy(histogram) private(bin)
    do i = 1, kTasks
        bin = tasks(i)
        !$acc atomic update
        histogram(bin) = histogram(bin) + 1
    end do
    if (any(histogram /= kTasks/kBins)) error stop 'Incorrect atomic updates'
    print '(a)', 'PASSED'
end program
