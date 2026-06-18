# FlashMLA Prebuilt Wheels

Prebuilt Linux wheels for [deepseek-ai/FlashMLA](https://github.com/deepseek-ai/FlashMLA), plus small helper scripts used to produce release artifacts.

Wheels are published as GitHub Release assets instead of being committed to this repository.

## Available Wheels

| FlashMLA | Python | PyTorch | CUDA runtime | CUDA toolkit | GPU arch | Platform |
| --- | --- | --- | --- | --- | --- | --- |
| 1.0.0+9241ae3 | 3.11, 3.12 | 2.11.0+cu130 | 13.0 | 13.1 | sm_90a, sm_100f | Linux x86_64 |

## Install

Download the wheel matching your Python version from the latest release, then install it with pip:

```bash
python -m pip install ./flash_mla-1.0.0+9241ae3-1torch211cu130cuda131sm90asm100f-cp311-cp311-linux_x86_64.whl
```

Use the `cp312` wheel for Python 3.12.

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
| `NVCC_THREADS` | `4` | Threads passed to nvcc. |
| `MAX_JOBS` | `$(nproc)` | Parallel build jobs. |

The generated wheel receives an extra build tag such as `1torch211cu130cuda131sm90asm100f`, making the relevant PyTorch, CUDA, and GPU architecture combination visible in the filename.

