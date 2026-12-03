! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
subroutine update_value(value)
    implicit none
    integer, intent(inout) :: value
    value = value + 1
end subroutine
