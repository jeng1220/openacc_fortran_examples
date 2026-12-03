# Copyright (c) 2026 Jeng Bai-Cheng. Modified for NVHPC benchmarks.
if [ -z "${NVHPC_ROOT:-}" ]; then
    if command -v nvfortran >/dev/null 2>&1; then
        NVHPC_ROOT=$(dirname "$(dirname "$(dirname "$(command -v nvfortran)")")")
    else
        printf '%s\n' 'Set NVHPC_ROOT to an installed SDK version directory before sourcing tools/env.sh.' >&2
        return 1
    fi
fi
if [ ! -x "$NVHPC_ROOT/compilers/bin/nvfortran" ]; then
    printf '%s\n' "Cannot find nvfortran under NVHPC_ROOT=$NVHPC_ROOT" >&2
    return 1
fi
export NVHPC_ROOT
export PATH="$NVHPC_ROOT/compilers/bin:$NVHPC_ROOT/cuda/bin:$NVHPC_ROOT/comm_libs/mpi/bin:$PATH"
