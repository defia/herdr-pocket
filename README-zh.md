# Herdr Pocket

Herdr Pocket 是基于 [NovaScale Android 1.2.0 Community](https://github.com/GalaxNet-Ltd/novascale-android/tree/v1.2.0-play.50) 的第三方 Android 客户端。应用内置 Tailscale，拥有独立的 tailnet 节点，无需 Android 的系统 VPN 权限。Community 构建无 Play Billing 和 Herdr 访问次数限制。

## 下载

从 [GitHub Releases](https://github.com/defia/herdr-pocket/releases) 下载 [最新版 ARM64 APK](https://github.com/defia/herdr-pocket/releases/latest/download/herdr-pocket-arm64.apk)。该 APK 适用于 Android 9 及以上的 ARM64 手机。

云端发布版使用 Herdr Pocket 专用签名。GitHub APK 带有 Android 签名轮换记录，支持覆盖此前本地签名的 0.1.x APK。以后继续从 Releases 安装同一应用的较新版本。

## 连接

1. 在应用里登录家中主机所属的 tailnet。
2. 点选主机，通过运行 Herdr 的账户完成 SSH 设置。可在应用设置生成密钥，再把公钥加到该账户。第一次连接时核对 SSH 主机指纹。
3. 主机行会直接打开 Herdr Core 的 Inbox。通过 Spaces 查看其他终端。主机右侧的详情按钮可进入 SSH 设置和 Herdr TUI。
4. 首页「会话」会列出本次打开应用后点开过的 Core 终端。点一行可切回该终端。右侧的移除按钮会清掉这条记录，远端终端继续运行。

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

上游 Git 是 [GalaxNet-Ltd/novascale-android](https://github.com/GalaxNet-Ltd/novascale-android)，默认分支为 `main`。本仓库的 `origin` 指向 [defia/herdr-pocket](https://github.com/defia/herdr-pocket)，`upstream` 指向原项目。开发分支为 `herdr-pocket`。

Herdr Pocket 的上游基线是 `v1.2.0-play.50`（`fedb4e8`）。截至 2026-12-22 核对，上游 `main` 与该标签指向同一提交。上游仓库用标签记录发布版本，Herdr Pocket 仍从这个源码构建 `community` 版。每次升级通常只需合并上游发布标签，再通过 GitHub Actions 重新打包。遇到上游同时调整主机页、Herdr 会话界面或构建流程时，需要人工合并并回归测试。

### 拉取并合并

从 Herdr Pocket 仓库根目录执行。先用 `git status --short` 确认当前没有待处理的修改。

```sh
git remote -v
git status --short

# 首次克隆只取了一个标签。第一次更新时补全历史。
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  git fetch --unshallow --tags upstream refs/heads/main:refs/remotes/upstream/main
else
  git fetch --tags upstream refs/heads/main:refs/remotes/upstream/main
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

### 发布和验收

在更新分支验证后，快进合回日常分支。把标签替换为下一版号码。上游标签 `v*-play.*` 和 Herdr Pocket 的发布标签使用各自的版本号。

```sh
git switch herdr-pocket
git merge --ff-only "update/nova-$tag"
git push origin herdr-pocket

release_tag=herdr-pocket-v0.1.4
git tag -a "$release_tag" -m "Herdr Pocket ${release_tag#herdr-pocket-v}"
git push origin "$release_tag"
```

- 推送分支时，[Android Actions](https://github.com/defia/herdr-pocket/actions/workflows/android.yml) 运行单元测试并构建 ARM64 APK。推送 `herdr-pocket-vX.Y.Z` 标签时，同一流程还会签名并把 APK 与 SHA-256 校验文件上传到 [Releases](https://github.com/defia/herdr-pocket/releases)。`versionCode` 由标签计算，`X × 1,000,000 + Y × 1,000 + Z`。
- 下载 APK 并覆盖安装到一台已有旧版的设备。确认配置保留，连接家里的 Mac，打开 Inbox、Spaces 和首页会话中的多个终端，验证目录名和切换工作正常。
- 发布签名的私钥和密码保存在 Actions Secrets 与单独的离线备份中。签名轮换记录随源码公开。日常更新沿用包名 `dev.defia.herdrpocket.debug` 和发布签名。
- 回退时，在上一版可用代码上保留当前发布流程，使用更高的新版本标签打包，并先检查旧代码能读取升级后的应用数据。
