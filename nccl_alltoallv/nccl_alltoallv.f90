! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
program main
    use mpi
    use cudafor
    use iso_fortran_env, only: real64
    use benchmark, only: setup, report
    use mpi_device, only: select_gpu
    use nccl
    use openacc, only: acc_get_cuda_stream
    implicit none
    integer :: rank, world_size, ierr
    integer :: n, repeats, mode, i, peer, total, trial
    integer, allocatable :: sendbuf(:), recvbuf(:), counts(:), offsets(:)
    real(real64) :: started, local_seconds, elapsed(2), samples(2, 3)
    logical :: shared_gpu, allow_sharing
    character(len=8) :: sharing_option
    integer :: env_status, library_version
    type(ncclUniqueId) :: unique_id
    type(ncclComm) :: communicator
    integer(cuda_stream_kind) :: stream
    call MPI_Init(ierr)
    call check_mpi(ierr)
    call MPI_Comm_rank(MPI_COMM_WORLD, rank, ierr)
    call check_mpi(ierr)
    call MPI_Comm_size(MPI_COMM_WORLD, world_size, ierr)
    call check_mpi(ierr)
    call get_environment_variable('NCCL_MULTI_RANK_GPU_ENABLE', sharing_option, status=env_status)
    allow_sharing = env_status == 0 .and. trim(sharing_option) == '1'
    if (allow_sharing) then
        call check_nccl(ncclGetVersion(library_version))
        if (library_version < 23000) call fail('NCCL GPU sharing requires NCCL 2.30 or newer')
    end if
    call select_gpu(shared_gpu, require_distinct=.true., allow_shared=allow_sharing)
    call setup(n, repeats)
    if (world_size == 1 .and. rank == 0) print *, 'Single-rank correctness smoke test only'
    allocate (counts(world_size), offsets(world_size))
    total = 0
    do peer = 0, world_size - 1
        counts(peer + 1) = n - mod(rank + peer, n)
        offsets(peer + 1) = total
        total = total + counts(peer + 1)
    end do
    allocate (sendbuf(total), recvbuf(total))
    !$acc enter data create(sendbuf,recvbuf)
    if (rank == 0) call check_nccl(ncclGetUniqueId(unique_id))
    call MPI_Bcast(unique_id, int(sizeof(unique_id)), MPI_BYTE, 0, MPI_COMM_WORLD, ierr)
    call check_mpi(ierr)
    call check_nccl(ncclCommInitRank(communicator, world_size, unique_id, rank))
    stream = acc_get_cuda_stream(1)
    do trial = 0, 3
        do mode = 1, 2
            !$acc parallel loop present(sendbuf,recvbuf) async(1)
            do i = 1, total
                sendbuf(i) = rank + 1
                recvbuf(i) = 0
            end do
            !$acc wait(1)
            call MPI_Barrier(MPI_COMM_WORLD, ierr)
            call check_mpi(ierr)
            started = MPI_Wtime()
            if (mode == 1) then
                call slow()
            else
                call fast()
            end if
            local_seconds = MPI_Wtime() - started
            call MPI_Allreduce(local_seconds, elapsed(mode), 1, MPI_DOUBLE_PRECISION, MPI_MAX, MPI_COMM_WORLD, ierr)
            call check_mpi(ierr)
            if (trial > 0) samples(mode, trial) = elapsed(mode)
            !$acc update self(sendbuf,recvbuf)
            do peer = 0, world_size - 1
                if (any(recvbuf(offsets(peer + 1) + 1:offsets(peer + 1) + counts(peer + 1)) /= peer + 1)) &
                    call fail('Incorrect all-to-all result')
            end do
        end do
    end do
    elapsed = minval(samples, dim=2)
    if (rank == 0) then
        if (world_size > 1 .and. .not. shared_gpu) then
            call report([character(32) :: 'mpi_alltoallv', 'nccl_alltoallv'], elapsed)
        else
            print '(a)', 'PASSED: single-rank or shared-GPU correctness check only'
        end if
    end if
    call check_nccl(ncclCommDestroy(communicator))
    !$acc exit data delete(sendbuf,recvbuf)
    deallocate (sendbuf, recvbuf, counts, offsets)
    call MPI_Finalize(ierr)
contains
    subroutine slow()
        integer :: step
        do step = 1, repeats
            !$acc host_data use_device(sendbuf,recvbuf)
            call MPI_Alltoallv(sendbuf, counts, offsets, MPI_INTEGER, recvbuf, counts, offsets, &
                               MPI_INTEGER, MPI_COMM_WORLD, ierr)
            !$acc end host_data
            call check_mpi(ierr)
        end do
    end subroutine

    subroutine fast()
        integer :: step, peer
        do step = 1, repeats
            call check_nccl(ncclGroupStart())
            !$acc host_data use_device(sendbuf,recvbuf)
            do peer = 0, world_size - 1
                call check_nccl(ncclSend(sendbuf(offsets(peer + 1) + 1), int(counts(peer + 1), 8), &
                                         ncclInt, peer, communicator, stream))
                call check_nccl(ncclRecv(recvbuf(offsets(peer + 1) + 1), int(counts(peer + 1), 8), &
                                         ncclInt, peer, communicator, stream))
            end do
            !$acc end host_data
            call check_nccl(ncclGroupEnd())
            call check_cuda(cudaStreamSynchronize(stream))
        end do
    end subroutine

    subroutine fail(message)
        character(*), intent(in) :: message
        integer :: abort_status
        print *, message
        call MPI_Abort(MPI_COMM_WORLD, 1, abort_status)
        error stop
    end subroutine
    subroutine check_mpi(status)
        integer, intent(in) :: status
        if (status /= MPI_SUCCESS) call fail('MPI operation failed')
    end subroutine
    subroutine check_cuda(status)
        integer, intent(in) :: status
        if (status /= cudaSuccess) call fail('CUDA operation failed')
    end subroutine
    subroutine check_nccl(status)
        type(ncclResult), intent(in) :: status
        if (status /= ncclSuccess) call fail('NCCL operation failed')
    end subroutine
end program
