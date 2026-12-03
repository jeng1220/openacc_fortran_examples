! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
module mpi_device
    use mpi
    use cudafor
    use openacc, only: acc_set_device_num, acc_init, acc_device_nvidia
    implicit none
    private
    public :: select_gpu
contains
    subroutine select_gpu(shared_gpu, require_distinct, allow_shared)
        logical, optional, intent(out) :: shared_gpu
        logical, optional, intent(in) :: require_distinct, allow_shared
        integer :: local_comm, local_rank, local_size, device_count, device_id, status
        type(cudaDeviceProp) :: properties
        character(len=16) :: device_uuid
        character(len=16), allocatable :: device_uuids(:)
        logical :: local_shared, any_shared, sharing_allowed, all_allow_sharing
        call MPI_Comm_split_type(MPI_COMM_WORLD, MPI_COMM_TYPE_SHARED, 0, MPI_INFO_NULL, local_comm, status)
        call check_status(status)
        call MPI_Comm_rank(local_comm, local_rank, status)
        call check_status(status)
        call MPI_Comm_size(local_comm, local_size, status)
        call check_status(status)
        status = cudaGetDeviceCount(device_count)
        if (status == cudaErrorNoDevice) call fail('No CUDA devices are visible to this rank')
        if (status /= cudaSuccess) call fail('CUDA device enumeration failed')
        if (device_count < 1) call fail('No CUDA devices are visible to this rank')
        device_id = mod(local_rank, device_count)
        status = cudaSetDevice(device_id)
        if (status /= cudaSuccess) call fail('CUDA device selection failed')
        status = cudaGetDeviceProperties(properties, device_id)
        if (status /= cudaSuccess) call fail('CUDA device identity query failed')
        device_uuid = properties%uuid
        allocate (device_uuids(local_size))
        call MPI_Allgather(device_uuid, len(device_uuid), MPI_BYTE, device_uuids, len(device_uuid), &
                           MPI_BYTE, local_comm, status)
        call check_status(status)
        local_shared = count(device_uuids == device_uuid) > 1
        deallocate (device_uuids)
        call MPI_Comm_free(local_comm, status)
        call check_status(status)
        call MPI_Allreduce(local_shared, any_shared, 1, MPI_LOGICAL, MPI_LOR, MPI_COMM_WORLD, status)
        call check_status(status)
        sharing_allowed = .false.
        if (present(allow_shared)) sharing_allowed = allow_shared
        call MPI_Allreduce(sharing_allowed, all_allow_sharing, 1, MPI_LOGICAL, MPI_LAND, MPI_COMM_WORLD, status)
        call check_status(status)
        if (present(require_distinct)) then
            if (require_distinct .and. any_shared .and. .not. all_allow_sharing) &
                call fail('NCCL requires distinct CUDA devices unless supported GPU sharing is explicitly enabled')
        end if
        call acc_set_device_num(device_id, acc_device_nvidia)
        call acc_init(acc_device_nvidia)
        if (present(shared_gpu)) shared_gpu = any_shared
    end subroutine

    subroutine check_status(status)
        integer, intent(in) :: status
        if (status /= MPI_SUCCESS) call fail('MPI device assignment operation failed')
    end subroutine

    subroutine fail(message)
        character(*), intent(in) :: message
        integer :: status
        print '(a)', message
        call MPI_Abort(MPI_COMM_WORLD, 1, status)
        error stop
    end subroutine
end module
