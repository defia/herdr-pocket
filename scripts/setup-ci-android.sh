#!/usr/bin/env bash
set -euo pipefail

sdk_root="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/lib/android/sdk}}"
sdkmanager="$sdk_root/cmdline-tools/latest/bin/sdkmanager"

if [[ ! -x "$sdkmanager" ]]; then
    sdk_root="$RUNNER_TEMP/android-sdk"
    sdkmanager="$sdk_root/cmdline-tools/latest/bin/sdkmanager"
    archive="commandlinetools-linux-13114758_latest.zip"
    download_dir="$(mktemp -d "$RUNNER_TEMP/android-tools.XXXXXX")"
    trap 'rm -rf "$download_dir"' EXIT
    curl --fail --silent --show-error --location --retry 3 --connect-timeout 20 \
        --output "$download_dir/$archive" "https://dl.google.com/android/repository/$archive"
    (cd "$download_dir" && printf '5fdcc763663eefb86a5b8879697aa6088b041e70  %s\n' "$archive" | sha1sum --check -)
    unzip -q "$download_dir/$archive" -d "$download_dir"
    mkdir -p "$sdk_root/cmdline-tools"
    mv "$download_dir/cmdline-tools" "$sdk_root/cmdline-tools/latest"
fi

export ANDROID_HOME="$sdk_root" ANDROID_SDK_ROOT="$sdk_root"
# sdkmanager stops reading once all licenses are accepted.
(set +o pipefail; yes | "$sdkmanager" --sdk_root="$sdk_root" --licenses > /dev/null)
"$sdkmanager" --sdk_root="$sdk_root" --install "$@"
printf 'ANDROID_HOME=%s\nANDROID_SDK_ROOT=%s\nANDROID_NDK_HOME=%s\n' \
    "$sdk_root" "$sdk_root" "$sdk_root/ndk/28.2.13676358" >> "$GITHUB_ENV"
