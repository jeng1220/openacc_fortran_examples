! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    implicit none
    type :: IntPointer
        integer, pointer :: values(:) => null()
    end type
    type(IntPointer) :: rows(3)
    integer, target :: first(5), second(3), third(6)
    integer :: row
    first = 1
    second = 2
    third = 3
    rows(1)%values => first
    rows(2)%values => second
    rows(3)%values => third
    do row = 1, 3
        rows(row)%values = rows(row)%values + row
    end do
    if (any(first /= 2) .or. any(second /= 4) .or. any(third /= 6)) error stop 'Incorrect pointer association'
    do row = 1, 3
        nullify (rows(row)%values)
    end do
    print '(a)', 'PASSED'
end program
