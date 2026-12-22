#!/usr/bin/env bash
set -euo pipefail

android_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
version="0.17.0"
case "$(uname -s)-$(uname -m)" in
    Linux-x86_64)
        host="x86_64-linux"
        expected_sha="1cbe9df9f27e6b78d14ccbca43b6703a404ef79ef1c463de901d7f088d4e2026"
        ;;
    Darwin-arm64)
        host="aarch64-macos"
        expected_sha="b607e9b9234790a008116ae5bdb71c6243b84b9fb42a53a9e70fde41c06c536a"
        ;;
    *) echo "Unsupported Zig build host" >&2; exit 1 ;;
esac
archive_name="zig-${host}-${version}.tar.xz"
tools_dir="$android_root/native/nova-ghostty-zig/.tools"
install_dir="$tools_dir/zig-${host}-${version}"
archive="$tools_dir/$archive_name"

if [[ ! -x "$install_dir/zig" ]]; then
    mkdir -p "$tools_dir"
    if [[ ! -f "$archive" ]]; then
        curl --fail --location --output "$archive" \
            "https://ziglang.org/download/${version}/${archive_name}"
    fi
    actual_sha="$(sha256sum "$archive" | awk '{print $1}')"
    if [[ "$actual_sha" != "$expected_sha" ]]; then
        echo "Zig archive checksum mismatch: $actual_sha" >&2
        exit 1
    fi
    tar -xf "$archive" -C "$tools_dir"
fi

printf '%s\n' "$install_dir/zig"
