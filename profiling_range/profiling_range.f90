! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    use cudafor, only: cudaProfilerStart, cudaProfilerStop
    use openacc, only: acc_init, acc_device_nvidia
    implicit none
    integer, parameter :: kSize = 262144, kSteps = 30
    integer, parameter :: kFirstCapturedStep = 10, kLastCapturedStep = 20
    integer :: i, step
    integer, allocatable :: values(:)

    call acc_init(acc_device_nvidia)
    allocate (values(kSize))
    !$acc enter data create(values)
    !$acc parallel loop present(values) async(1)
    do i = 1, kSize
        values(i) = 0
    end do

    do step = 1, kSteps
        if (step == kFirstCapturedStep) then
            !$acc wait(1)
            call cudaProfilerStart()
        end if
        !$acc parallel loop present(values) async(1)
        do i = 1, kSize
            values(i) = values(i) + 1
        end do
        if (step == kLastCapturedStep) then
            !$acc wait(1)
            call cudaProfilerStop()
        end if
    end do
    !$acc wait(1)
    !$acc exit data copyout(values)
    if (any(values /= kSteps)) error stop 'Incorrect profiling result'
    deallocate (values)
    print '(a)', 'PASSED'
end program
