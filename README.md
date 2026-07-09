# FlashMLA Prebuilt Wheels

Prebuilt Linux wheels for [deepseek-ai/FlashMLA](https://github.com/deepseek-ai/FlashMLA), plus small helper scripts used to produce release artifacts.

Wheels are published as GitHub Release assets instead of being committed to this repository.

## Available Wheels

| FlashMLA | Python | PyTorch | CUDA runtime | CUDA toolkit | GPU arch | Platform |
| --- | --- | --- | --- | --- | --- | --- |
| 1.0.0+9241ae3 | 3.11, 3.12 | 2.11.0+cu130 | 13.0 | 13.1 | sm_90a, sm_100f | Linux x86_64 |
| 1.0.0+9241ae3 | 3.11, 3.12 | 2.11.0+cu130 | 13.0 | 13.0 | sm_90a, sm_100f | Linux AArch64 |
| 1.0.0+9241ae3 | 3.11, 3.12 | 2.12.0+cu130 | 13.0 | 13.0 | sm_90a, sm_100f | Linux AArch64 |

## Install

Download the wheel matching your platform, Python, and PyTorch version from [GitHub Releases](https://github.com/Luosuu/flash-mla-wheels/releases), then install it with pip:

```bash
# x86_64, Python 3.11
python -m pip install ./flash_mla-1.0.0+9241ae3-1torch211cu130cuda131sm90asm100f-cp311-cp311-linux_x86_64.whl

# AArch64, Python 3.11, PyTorch 2.12
python -m pip install ./flash_mla-1.0.0+9241ae3-1torch212cu130cuda130sm90asm100f-cp311-cp311-linux_aarch64.whl
```

Use the `linux_aarch64` wheel on AArch64 and the `cp312` wheel for Python 3.12.

## Build

The build scripts assume PyTorch is already installed in the target Python environment.

```bash
PYTHON_BIN=python3.11 \
FLASH_MLA_REF=9241ae3 \
GPU_ARCH_TAG=sm90asm100f \
scripts/build_wheel.sh
```

Common environment variables:

| Variable | Default | Description |
| --- | --- | --- |
| `PYTHON_BIN` | `python3` | Python executable used for the build. |
| `FLASH_MLA_REF` | `9241ae3` | FlashMLA git ref to build. |
| `FLASH_MLA_REPO` | `https://github.com/deepseek-ai/FlashMLA.git` | FlashMLA repository URL. |
| `WORK_DIR` | `.build/flashmla` | Checkout/build directory. |
| `DIST_DIR` | `dist` | Output directory for wheel files. |
| `GPU_ARCH_TAG` | `sm90asm100f` | Architecture label inserted into the wheel build tag. |
| `CUDA_HOME` | `/usr/local/cuda` | CUDA toolkit directory containing `bin/nvcc`. |
| `NVCC_THREADS` | `4` | Threads passed to nvcc. |
| `MAX_JOBS` | `$(nproc)` | Parallel build jobs. |

The script automatically selects CUDA's `x86_64-linux` or `sbsa-linux` target headers based on the host architecture. The generated wheel receives an extra build tag such as `1torch212cu130cuda130sm90asm100f`, making the relevant PyTorch, CUDA, and GPU architecture combination visible in the filename. Tagged wheels accumulate in `dist`, while intermediate extension objects are cleaned on every run so builds cannot accidentally reuse objects compiled against a different PyTorch environment.
