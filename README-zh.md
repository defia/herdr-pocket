# Herdr Pocket

Herdr Pocket 是基于 [NovaScale Android 1.2.0 Community](https://github.com/GalaxNet-Ltd/novascale-android/tree/v1.2.0-play.50) 的第三方 Android 客户端。应用内置 Tailscale，拥有独立的 tailnet 节点，无需 Android 的系统 VPN 权限。Community 构建无 Play Billing 和 Herdr 访问次数限制。

## 连接

1. 在应用里登录家中主机所属的 tailnet。
2. 点选主机，通过运行 Herdr 的账户完成 SSH 设置。可在应用设置生成密钥，再把公钥加到该账户。第一次连接时核对 SSH 主机指纹。
3. 主机行会直接打开 Herdr Core 的 Inbox。通过 Spaces 查看其他终端。主机右侧的详情按钮可进入 SSH 设置和 Herdr TUI。

## 构建

支持 Linux x86_64 和 Apple Silicon macOS。需要 JDK 17、Android SDK 36、Build Tools 36.0.0、NDK 28.2.13676358、Go 和 Rust 的两个 Android 目标。脚本会按上游记录拉取 Go 和 Zig 工具链。

```sh
./gradlew :app:assembleCommunityDebug :app:testCommunityDebugUnitTest
```

APK 位于 `app/build/outputs/apk/community/debug/app-community-debug.apk`，包名为 `dev.defia.herdrpocket.debug`。适用于 Android 9 以上的 arm64-v8a 和 x86_64 设备。

项目保留 [Apache-2.0 许可证](LICENSE) 和 [第三方许可说明](THIRD_PARTY_NOTICES.md)。

### ARM64 手机包

本地安装可以构建启用代码精简和资源压缩的 ARM64 APK。它使用与本机调试版相同的包名和签名，版本号提高时可以覆盖安装。

```sh
./gradlew :app:assembleCommunityRelease -PherdrPocketLocalArm64=true \
  -PNOVASCALE_VERSION_NAME=0.1.1 -PNOVASCALE_VERSION_CODE=2
```

APK 位于 `app/build/outputs/apk/community/release/app-community-release.apk`。

## 跟随上游更新

上游 Git 是 [GalaxNet-Ltd/novascale-android](https://github.com/GalaxNet-Ltd/novascale-android)，默认分支为 `main`。这个本地仓库的 `origin` 指向上游，自己的开发分支叫 `herdr-pocket`。

Herdr Pocket 0.1.1 的上游基线是 `v1.2.0-play.50`（`fedb4e8`）。截至 2026-12-22 核对，上游 `main` 与该标签指向同一提交。上游仓库用标签记录发布版本，Herdr Pocket 仍从这个源码构建 `community` 版。每次升级通常只需合并发布标签，再重新打包。遇到上游同时调整主机页、Herdr 会话界面或构建流程时，需要人工合并并回归测试。

### 拉取并合并

从 Herdr Pocket 仓库根目录执行。先用 `git status --short` 确认当前没有待处理的修改。

```sh
git remote -v
git status --short

# 首次克隆只取了一个标签。第一次更新时补全历史。
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  git fetch --unshallow --tags origin refs/heads/main:refs/remotes/origin/main
else
  git fetch --tags origin refs/heads/main:refs/remotes/origin/main
fi

git tag --list 'v*-play.*' --sort=-version:refname
```

GitHub 直连超时时，可用 `https_proxy=http://127.0.0.1:6789` 前缀重试那一条 `git fetch`。

从列表选一个正式发布标签，查看上游 [RELEASE.md](https://github.com/GalaxNet-Ltd/novascale-android/blob/main/RELEASE.md) 和目标标签的变更。在临时更新分支合并。下面用当前基线做命令示例，下次换成选中的新标签。

```sh
tag=v1.2.0-play.50
git log --oneline "herdr-pocket..$tag"
git switch -c "update/nova-$tag" herdr-pocket
git merge --no-edit "$tag"
```

如果有冲突，优先核对三处改动。

- `NovaScaleApp.kt`、`OnboardingScreen.kt`、`HerdrScreen.kt` 决定选主机后是否直达 Core、默认是否显示 Inbox，以及主机详情能否打开。
- `app/build.gradle.kts`、`app/src/community/res/` 保存独立包名、品牌和 ARM64 构建选项。
- `scripts/build-rust-core.sh`、`scripts/ensure-zig.sh` 和 `scripts/verify-debug-apk.sh` 保存 Apple Silicon 构建和 APK 校验适配。升级 Go、Zig、Rust 或 Android SDK/NDK 时，对照目标版本的锁定依赖和构建说明。

解决冲突后暂存相关文件，执行 `git merge --continue`，检查 `git diff --check herdr-pocket..HEAD`。

### 打包和验收

本机已验证的 JDK、SDK 和 Gradle 缓存在仓库旁边的 `.herdr-pocket-build/`。如果仍在这台 Mac 上构建，可以从仓库根目录设置环境。

```sh
build_env="$PWD/../.herdr-pocket-build"
export JAVA_HOME="$build_env/jdk/jdk-17.0.21.1+2/Contents/Home"
export ANDROID_HOME="$build_env/sdk"
export GRADLE_USER_HOME="$build_env/gradle"
```

正式打包时，用 Herdr Pocket 自己的版本号。上一个 APK 的版本是 `0.1.1`，`versionCode` 是 `2`。下面以 `0.1.2` 和 `3` 为例。

```sh
./gradlew :app:testCommunityDebugUnitTest
./gradlew :app:assembleCommunityRelease -PherdrPocketLocalArm64=true \
  -PNOVASCALE_VERSION_NAME=0.1.2 -PNOVASCALE_VERSION_CODE=3

apk=app/build/outputs/apk/community/release/app-community-release.apk
previous=dist/herdr-pocket-0.1.1-arm64.apk
tools="$ANDROID_HOME/build-tools/36.0.0"

./scripts/verify-debug-apk.sh "$apk" arm64-v8a
"$tools/aapt" dump badging "$apk" | awk '/^package:|^native-code:/'
"$tools/apksigner" verify --print-certs "$previous"
"$tools/apksigner" verify --print-certs "$apk"
```

- 覆盖安装需要包名 `dev.defia.herdrpocket.debug`、旧 APK 与新 APK 的签名证书 SHA-256 一致，以及新 `versionCode` 更高。本机目前沿用 `~/.android/debug.keystore`。换构建机器前，需要保留原签名密钥。
- 用装过旧版的模拟器或手机覆盖安装，确认现有配置保留。使用手机原来的 VPN 和蜂窝网络，登录或恢复 tailnet，点家里 Mac，打开 Inbox、Spaces 和一个已有终端，验证能接收输出与发送输入。
- 验证通过后，再保存新的 APK 和 SHA-256 摘要到本地 `dist/`。同时记录上游标签、Herdr Pocket 提交和 `versionCode`。保留上一次可用的 APK 和对应提交。需要让已升级设备回退时，用上一版源码重新打包，维持同签名并增加 `versionCode`，先验证旧代码能读取升级后的应用数据。

打包后用 `git status --short` 查看工作区。`app/libs/nova-tailnet.aar.buildinfo.txt` 可能因本机构建重新生成。若差异只有本机工具链或产物摘要，避免把这类生成差异带进上游合并提交。

最后把验证通过的分支快进合回日常分支。

```sh
git switch herdr-pocket
git merge --ff-only "update/nova-$tag"
```
