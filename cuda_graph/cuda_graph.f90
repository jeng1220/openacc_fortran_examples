! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
program main
    use iso_fortran_env, only: real64
    use benchmark, only: setup, report, wall_time
    use openacc, only: acc_graph_t, accx_async_begin_capture, accx_async_end_capture, &
                       accx_graph_launch, accx_graph_delete
    implicit none
    integer :: n, repeats, i, step, mode, trial
    integer, allocatable :: values(:)
    type(acc_graph_t) :: graph
    real(real64) :: started, elapsed(2), setup_seconds, samples(2, 3)
    call setup(n, repeats)
    allocate (values(n))
    !$acc enter data create(values)
    call reset_values()
    started = wall_time()
    call accx_async_begin_capture(1)
    do step = 1, repeats
        call enqueue()
    end do
    call accx_async_end_capture(1, graph)
    setup_seconds = wall_time() - started
    call accx_graph_launch(graph, 1)
    !$acc wait(1)
    do trial = 0, 3
        do mode = 1, 2
            call reset_values()
            started = wall_time()
            if (mode == 1) then
                call slow()
            else
                call fast()
            end if
            !$acc wait(1)
            elapsed(mode) = wall_time() - started
            if (trial > 0) samples(mode, trial) = elapsed(mode)
            !$acc update self(values)
            if (any(values /= 10*repeats)) error stop 'Incorrect CUDA graph result'
        end do
    end do
    elapsed = minval(samples, dim=2)
    print '(a,es14.6)', 'graph_setup_seconds = ', setup_seconds
    call report([character(32) :: 'kernel_submission', 'graph_replay'], elapsed)
    call accx_graph_delete(graph)
    !$acc exit data delete(values)
    deallocate (values)
contains
    subroutine slow()
        integer :: replay, iteration
        do replay = 1, 10
            do iteration = 1, repeats
                call enqueue()
            end do
        end do
        !$acc wait(1)
    end subroutine

    subroutine fast()
        integer :: replay
        do replay = 1, 10
            call accx_graph_launch(graph, 1)
        end do
        !$acc wait(1)
    end subroutine

    subroutine enqueue()
        !$acc parallel loop present(values) async(1)
        do i = 1, n
            values(i) = values(i) + 1
        end do
    end subroutine
    subroutine reset_values()
        !$acc kernels present(values) async(1)
        values = 0
        !$acc end kernels
        !$acc wait(1)
    end subroutine
end program
