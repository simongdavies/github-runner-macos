#!/bin/bash
# Runs as root inside the Ubuntu guest.
set -euo pipefail

case "${1:-install}" in
    install)
        export DEBIAN_FRONTEND=noninteractive
        if ! dpkg-query -W -f='${Version}' clang-23 >/dev/null 2>&1; then
            work_dir="$(mktemp -d)"
            trap 'rm -rf "$work_dir"' EXIT
            apt-get -o DPkg::Lock::Timeout=300 install -y --no-install-recommends wget
            curl --fail --silent --show-error --location https://apt.llvm.org/llvm.sh -o "$work_dir/llvm.sh"
            bash "$work_dir/llvm.sh" 23
        fi
        # llvm.sh does not install the LLVM development files or extra Clang tools.
        apt-get -o DPkg::Lock::Timeout=300 install -y --no-install-recommends \
            llvm-23 llvm-23-dev clang-23 clangd-23 lld-23 lldb-23 \
            clang-tools-23 clang-tidy-23 clang-format-23
        ;;
    verify) ;;
    *)
        echo "Usage: tart-guest-llvm.sh [install|verify]" >&2
        exit 1
        ;;
esac

for tool in llvm-config-23 clang-23 clangd-23 ld.lld-23 lldb-23 clang-query-23 clang-tidy-23 clang-format-23; do
    version="$("$tool" --version)"
    if ! grep -Eq '(^|[^0-9])23\.[0-9]+' <<<"$version"; then
        echo "Unexpected LLVM version from $tool: $version" >&2
        exit 1
    fi
done
