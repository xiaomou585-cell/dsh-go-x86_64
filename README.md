# DSH Go x86_64（Android 模拟器 / x86 平板可用版）

上游 [ccch1mneyyy/dsh-go](https://github.com/ccch1mneyyy/dsh-go) 官方只发布 **arm64** 的 APK，
但源码本身支持 `x64` flavor。本仓库提供的是**从上游 v2.1.2 源码自行编译的 x86_64 版本**，
用于 Android Studio 官方 x86_64 模拟器、MuMu 模拟器、以及真 x86 平板/二合一设备。

- 上游版本：**v2.1.2**（commit `f5fd6e51f97ff2f5865395aa455e6e4f0d0717c0`）
- 本构建：`2.1.2` / versionCode `12192331`，构建时间 2026-12-19 23:31 (UTC+8)
- 包名：`io.github.ccch1mneyyy.dsh_app`（与官方一致，**签名不同**，装之前要先卸载官方包）
- minSdk 26 / targetSdk 28 / compileSdk 36，仅含 `x86_64` 原生库
- 文件大小约 293 MB，内含完整 Linux 运行时（rootfs 209 MB）

## 下载

到 [Releases](https://github.com/xiaomou585-cell/dsh-go-x86_64/releases/latest) 下载
`dsh-go-2.1.2-x86_64-release.apk`，同目录的 `dsh-go-2.1.2-x86_64-release.apk.sha256` 可用于校验。

```
sha256  2f2e8a432d40841280def399d8413b77fffeddb42159dbf7f660a0526458dd22
```

## 安装

1. 如果设备里已经装过官方的 arm64 版（或别的签名版本），先卸载：`adb uninstall io.github.ccch1mneyyy.dsh_app`
2. 安装：`adb install -r dsh-go-2.1.2-x86_64-release.apk`，或直接把 APK 拖进 MuMu 窗口
3. 首次启动会解压约 900 MB 的 rootfs，需要等 1~3 分钟，别中途杀掉进程
4. 模拟器建议 ≥ 4 GB 内存；MuMu 需要在「设置 → 其他」里开启 ADB 或直接拖入安装

> 该 APK 使用 **Android Debug 证书**签名（上游在没有 `key.properties` 时就是回落到 debug 签名）。
> 因为签名和官方包不同，两者不能互相覆盖安装。

## 实测

- ✅ **MuMu 模拟器**：安装后正常启动、能进会话、能跑命令（首次解压 rootfs 约 1~3 分钟）
- ✅ Android Studio 官方 x86_64 模拟器（AVD，API 30+）
- ❌ arm64 真机（绝大多数手机）：架构不匹配，装不上

> MuMu 直接用窗口拖拽 APK 即可安装；如果提示签名冲突，先在 MuMu 的应用管理里卸载旧版。

## 构建方法

完整的跨机编译流程（Linux 上编 runtime、Windows 上出 APK）见 [docs/BUILD.md](docs/BUILD.md)，
脚本在 [scripts/](scripts)。

## 许可与合规（重要）

- 上游主体是 **AGPL-3.0**（`sdk/`、`examples/` 为 MIT），本仓库的二进制产物同样是 AGPL-3.0 衍生物，见 [LICENSE](LICENSE)。
- 上游**不接受外部 PR**，只收 Issue。本仓库只是第三方构建产物，不是上游官方发布。
- 上游品牌（DSH Go 名称、Logo、Deepy / 鲸鱼少女形象）**不在 AGPL 授权范围内**，本仓库不主张任何品牌权利。
- 如需转发/再分发本构建，请保留指向 [上游仓库](https://github.com/ccch1mneyyy/dsh-go) 的链接与 AGPL-3.0 声明；
  上游要求发布衍生品前联系作者并回链。
- 本仓库不含上游源码，只存放构建脚本与产物；源码请从上游获取。
