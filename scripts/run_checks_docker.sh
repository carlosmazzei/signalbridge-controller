#!/usr/bin/env bash
# Run the CI checks locally inside the devcontainer image.
#
# Usage: scripts/run_checks_docker.sh
#
# Behind a TLS-intercepting proxy, set HTTPS_PROXY and EXTRA_CA_CERT (path to
# the proxy CA bundle). The repository is mounted read-only and copied inside the
# container, so host build directories and file ownership are left untouched.
set -euo pipefail

IMAGE="signalbridge-devcontainer"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [ ! -f "$REPO_ROOT/lib/pico-sdk/CMakeLists.txt" ] ||
   [ ! -f "$REPO_ROOT/lib/FreeRTOS-Kernel/CMakeLists.txt" ]; then
    echo "Submodules missing: run 'git submodule update --init --recursive'" >&2
    exit 1
fi

if ! docker info >/dev/null 2>&1; then
    echo "Docker daemon is not reachable (in a cloud session: 'dockerd &')" >&2
    exit 1
fi

build_args=()
run_args=()
if [ -n "${EXTRA_CA_CERT:-}" ]; then
    # Overlay the base image with the proxy CA; the Dockerfile stays unchanged.
    context="$(mktemp -d)"
    trap 'rm -rf "$context"' EXIT
    cp "$EXTRA_CA_CERT" "$context/ca.crt"
    cat > "$context/Dockerfile" <<'EOF'
FROM debian:trixie
COPY ca.crt /etc/ssl/proxy-ca.crt
RUN sed -i 's|http://|https://|g' /etc/apt/sources.list.d/debian.sources && \
    echo 'Acquire::https::CaInfo "/etc/ssl/proxy-ca.crt";' > /etc/apt/apt.conf.d/99proxy-ca
ENV CURL_CA_BUNDLE=/etc/ssl/proxy-ca.crt
EOF
    docker build -q -t signalbridge-base "$context"
    build_args+=(--build-context "debian:trixie=docker-image://signalbridge-base")
    # git and curl run inside the container too (picotool, MISRA addon).
    run_args+=(-e GIT_SSL_CAINFO=/etc/ssl/proxy-ca.crt -e CURL_CA_BUNDLE=/etc/ssl/proxy-ca.crt)
fi
if [ -n "${HTTPS_PROXY:-}" ]; then
    build_args+=(--network host --build-arg "http_proxy=$HTTPS_PROXY" --build-arg "https_proxy=$HTTPS_PROXY")
    run_args+=(--network host -e "https_proxy=$HTTPS_PROXY")
fi

docker build "${build_args[@]}" -t "$IMAGE" "$REPO_ROOT/.devcontainer"

docker run --rm -i --user root "${run_args[@]}" -v "$REPO_ROOT:/src:ro" "$IMAGE" bash -s <<'EOF'
set -uo pipefail
mkdir -p /workspace
tar -C /src --exclude='./build*' --exclude=./compile_commands.json -cf - . | tar -C /workspace --no-same-owner -xf -
cd /workspace
git config --global --add safe.directory '*'
export PICO_PLATFORM=rp2040 PICO_BOARD=pico PICO_TOOLCHAIN_PATH=/usr/bin
export PICO_SDK_PATH=/workspace/lib/pico-sdk FREERTOS_KERNEL_PATH=/workspace/lib/FreeRTOS-Kernel

bash .devcontainer/install_misra_addon.sh >/tmp/misra.log 2>&1 || { cat /tmp/misra.log; exit 1; }

failed=""
check() {
    local name="$1"
    shift
    echo "=== $name ==="
    if "$@"; then echo "--- $name: PASS"; else echo "--- $name: FAIL"; failed="$failed $name"; fi
}

check_format() {
    local status=0
    while IFS= read -r -d '' file; do
        uncrustify -q -c uncrustify.cfg --check "$file" >/dev/null || { echo "Not formatted: $file"; status=1; }
    done < <(find src include \( -name '*.c' -o -name '*.h' \) -print0)
    return "$status"
}

build_firmware() {
    cmake --preset pico-release && cmake --build --preset pico-release &&
        { [ compile_commands.json -ef build-release/compile_commands.json ] || cp build-release/compile_commands.json .; }
}

host_tests() {
    cmake --preset host-tests && cmake --build --preset host-tests && ctest --preset host-tests
}

check format check_format
check firmware build_firmware
check cppcheck ./scripts/run_cppcheck.sh
check tests host_tests

if [ -n "$failed" ]; then
    echo "Failed checks:$failed"
    exit 1
fi
echo "All checks passed"
EOF
