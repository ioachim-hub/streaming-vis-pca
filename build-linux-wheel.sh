#!/usr/bin/env bash
# Build the Linux wheel for one Python version into ./dist, e.g. ./build-linux-wheel.sh cp313
set -euo pipefail

python_tag="${1:-cp313}"
cd "$(dirname "$0")"
mkdir -p dist

podman run --rm -v "$PWD:/src:ro,z" -v "$PWD/dist:/out:z" \
  quay.io/pypa/manylinux_2_28_x86_64 bash -euxc "
    dnf -q -y install epel-release
    dnf -q -y --enablerepo=powertools install eigen3-devel
    cp -r /src /build && cd /build && rm -rf *.egg-info dist
    /opt/python/$python_tag-$python_tag/bin/python -m pip -q install build
    /opt/python/$python_tag-$python_tag/bin/python -m build --wheel --outdir /tmp/wheel .
    auditwheel repair -w /out /tmp/wheel/*.whl
  "
