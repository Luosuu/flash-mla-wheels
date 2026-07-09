#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-python3}"
FLASH_MLA_REPO="${FLASH_MLA_REPO:-https://github.com/deepseek-ai/FlashMLA.git}"
FLASH_MLA_REF="${FLASH_MLA_REF:-9241ae3}"
WORK_DIR="${WORK_DIR:-${ROOT_DIR}/.build/flashmla}"
DIST_DIR="${DIST_DIR:-${ROOT_DIR}/dist}"
GPU_ARCH_TAG="${GPU_ARCH_TAG:-sm90asm100f}"
CUDA_HOME="${CUDA_HOME:-/usr/local/cuda}"

export NVCC_THREADS="${NVCC_THREADS:-4}"
export MAX_JOBS="${MAX_JOBS:-$(nproc)}"
export CUDA_HOME

NVCC="${CUDA_HOME}/bin/nvcc"
if [ ! -x "${NVCC}" ]; then
    echo "Could not find nvcc at ${NVCC}; set CUDA_HOME to the CUDA toolkit directory" >&2
    exit 1
fi
export PATH="${CUDA_HOME}/bin:${PATH}"

if [ ! -d "${WORK_DIR}/.git" ]; then
    git clone --recursive "${FLASH_MLA_REPO}" "${WORK_DIR}"
fi

git -C "${WORK_DIR}" fetch --tags --force origin
git -C "${WORK_DIR}" checkout "${FLASH_MLA_REF}"
git -C "${WORK_DIR}" submodule update --init --recursive

"${PYTHON_BIN}" -m pip install --upgrade pip 'setuptools<82' wheel packaging ninja

case "$(uname -m)" in
    aarch64|arm64)
        CUDA_TARGET="sbsa-linux"
        ;;
    x86_64|amd64)
        CUDA_TARGET="x86_64-linux"
        ;;
    *)
        CUDA_TARGET=""
        ;;
esac

CUDA_TARGET_INCLUDE=""
if [ -n "${CUDA_TARGET}" ] && [ -d "${CUDA_HOME}/targets/${CUDA_TARGET}/include" ]; then
    CUDA_TARGET_INCLUDE="${CUDA_HOME}/targets/${CUDA_TARGET}/include"
fi
if [ -n "${CUDA_TARGET_INCLUDE}" ] && [ -d "${CUDA_TARGET_INCLUDE}/cccl" ]; then
    export CPATH="${CUDA_TARGET_INCLUDE}/cccl:${CPATH:-}"
    export CPLUS_INCLUDE_PATH="${CUDA_TARGET_INCLUDE}/cccl:${CPLUS_INCLUDE_PATH:-}"
fi

TORCH_CUDA_TAG="$("${PYTHON_BIN}" - <<'PY'
import torch

torch_version = torch.__version__.split("+", 1)[0]
cuda_version = torch.version.cuda or ""

torch_digits = "".join(torch_version.split(".")[:2])
cuda_digits = "".join(cuda_version.split(".")[:2])
if not torch_digits or not cuda_digits:
    raise SystemExit("PyTorch with CUDA support is required")

print(f"torch{torch_digits}cu{cuda_digits}")
PY
)"

NVCC_TAG="$("${NVCC}" --version | sed -n 's/.*release \([0-9]\+\)\.\([0-9]\+\).*/cuda\1\2/p' | tail -1)"
if [ -z "${NVCC_TAG}" ]; then
    echo "Could not detect nvcc version" >&2
    exit 1
fi

BUILD_TAG="1${TORCH_CUDA_TAG}${NVCC_TAG}${GPU_ARCH_TAG}"

mkdir -p "${DIST_DIR}"
RAW_DIST_DIR="${WORK_DIR}/dist"
rm -rf "${WORK_DIR}/build" "${WORK_DIR}/flash_mla.egg-info" "${RAW_DIST_DIR}"

(
    cd "${WORK_DIR}"
    "${PYTHON_BIN}" setup.py bdist_wheel --dist-dir "${RAW_DIST_DIR}"
)

WHEEL_PATH="$(find "${RAW_DIST_DIR}" -maxdepth 1 -name 'flash_mla-*.whl' | head -1)"
if [ -z "${WHEEL_PATH}" ]; then
    echo "Could not find built flash_mla wheel in ${RAW_DIST_DIR}" >&2
    exit 1
fi

"${PYTHON_BIN}" "${ROOT_DIR}/scripts/add_wheel_build_tag.py" "${WHEEL_PATH}" "${BUILD_TAG}" --out-dir "${DIST_DIR}"
