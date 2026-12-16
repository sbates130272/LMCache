#!/bin/bash
# Install a deadsnakes CPython and AMD's ROCm torch into ubuntu:22.04.
#
# AMD publishes torch for ROCm 10.x on its own wheel index, next to ROCm itself
# as pip packages. torch depends on rocm[libraries], so installing it brings the
# HIP runtime with it: after this script the container holds what a user gets
# from `pip install torch --index-url <AMD index>`. The upstream vLLM ROCm image
# is built from the same packages.
#
# Env:
#   PYTHON_VERSION    CPython minor to install   (e.g. 3.12)
#   ROCM_WHEEL_INDEX  AMD wheel index
#   TORCH_ROCM_SPEC   exact torch requirement    (e.g. torch==2.15.0+rocm10.2.0)
set -euxo pipefail

: "${PYTHON_VERSION:?}" "${ROCM_WHEEL_INDEX:?}" "${TORCH_ROCM_SPEC:?}"

export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q --no-install-recommends \
    software-properties-common curl ca-certificates
add-apt-repository -y ppa:deadsnakes/ppa
apt-get update -q
apt-get install -y -q --no-install-recommends \
    "python${PYTHON_VERSION}" "python${PYTHON_VERSION}-dev"
curl -sS https://bootstrap.pypa.io/get-pip.py | "python${PYTHON_VERSION}"

"python${PYTHON_VERSION}" -m pip install --no-cache-dir \
    --index-url "${ROCM_WHEEL_INDEX}" "${TORCH_ROCM_SPEC}"
