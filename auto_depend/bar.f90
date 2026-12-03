! Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC examples.
program main
    use foo, only: value
    implicit none
    if (value /= 123) error stop 'Incorrect module value'
    print '(a,i0)', 'PASSED: value from foo module = ', value
end program
