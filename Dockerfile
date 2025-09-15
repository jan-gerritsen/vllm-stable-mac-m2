FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    VLLM_TARGET_DEVICE=cpu \
    OMP_NUM_THREADS=6 \
    FORCE_CUDA=0 \
    CMAKE_BUILD_PARALLEL_LEVEL=4 \
    PIP_USER=0 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential git cmake ninja-build python3-dev pkg-config \
      libnuma-dev numactl \
    && rm -rf /var/lib/apt/lists/*

RUN python -m pip install -U pip setuptools wheel

# Torch CPU (use a version you know exists)
RUN PIP_CONFIG_FILE=/dev/null \
    python -m pip install -i https://pypi.org/simple \
    --extra-index-url https://download.pytorch.org/whl/cpu \
    "torch==2.7.0+cpu" \
 || PIP_CONFIG_FILE=/dev/null \
    python -m pip install -i https://pypi.org/simple \
    --extra-index-url https://download.pytorch.org/whl/cpu \
    "torch==2.7.0"

COPY constraints.txt /tmp/constraints.txt
# vLLM from GitHub tag (avoids +cpu local-version issues), no deps so it won't re-pin torch
RUN PIP_CONFIG_FILE=/dev/null \
    python -m pip install -c /tmp/constraints.txt \
    "git+https://github.com/vllm-project/vllm.git@v0.10.0#egg=vllm"

# Hard-fail if import doesn’t work
RUN python - <<'PY'
import sys, platform
print("py:", sys.version, "arch:", platform.machine())
import torch, vllm
print("torch:", torch.__version__, "vllm:", vllm.__version__)
print("has inductor.config:", hasattr(getattr(torch, "_inductor", None), "config"))
PY

ENTRYPOINT ["python","-m","vllm.entrypoints.openai.api_server"]
