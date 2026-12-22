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
