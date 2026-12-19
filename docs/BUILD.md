# 从源码编译 x86_64 版 DSH Go

上游 `tooling/build-apk.sh -f x64` 就支持 x64（注释里写的是 emulator），但 release 包要求
`runtime/out/x86_64/` 里已经有编好的 Android 运行时。运行时必须在 **Linux** 上编（脚本里用
`proot`/`debootstrap` 一类的东西），APK 打包在 Windows/macOS/Linux 都能做。

本仓库记录的流程 = 云 Linux 机器编 runtime + 本地 Windows 打 APK。

## 0. 环境清单

| 组件 | 版本 | 说明 |
| --- | --- | --- |
| 源码 | 上游 v2.1.2 `f5fd6e51` | `codeload` 下 tar.gz 比 `git clone` 稳 |
| Flutter | 3.47.7 stable | |
| Android SDK | platform 36 / build-tools 36.0.0 / platform-tools | |
| NDK | 28.2.13676358 | 与 `app/android` 的 `ndkVersion` 一致即可 |
| JDK | 17 | |
| 运行时编译机 | Ubuntu 24.04，2 核 3 GB 足够 | 需要 `sudo`、`zstd`、`xz` |

## 1. 在 Linux 上编 Android 运行时

```bash
git clone --depth 1 https://github.com/ccch1mneyyy/dsh-go.git
cd dsh-go
sudo apt-get install -y zstd
bash runtime/build-runtime.sh x86_64     # 输出到 runtime/out/x86_64/
```

脚本默认走清华镜像，部分机房会被 403，改成官方源即可（`runtime/build-runtime.sh` 顶部的变量）：

```bash
export UBUNTU_MIRROR=https://cdimage.ubuntu.com/ubuntu-base/releases/24.04/release
export NODE_MIRROR=https://nodejs.org/dist
export NPM_REGISTRY=https://registry.npmjs.org
export UBUNTU_ARCHIVE_AMD64=https://archive.ubuntu.com/ubuntu
export UBUNTU_ARCHIVE_ARM64=https://ports.ubuntu.com/ubuntu-ports
export PBS_MIRROR=https://github.com/astral-sh/python-build-standalone/releases/download
```

常见坑：

- `FileNotFoundError: 'zstd'` → 装 `zstd`
- `UPDATE_DEB_LOCK=1` 可以让脚本重新解析 deb 版本（lock 里钉死的版本常被从 noble 源下架）
- 产物在 `runtime/out/x86_64/assets/runtime/`：`rootfs-x86_64.tar.xz` + `manifest.json` + `licenses/`，
  以及 `runtime/out/x86_64/jniLibs/x86_64/*.so`、`runtime/out/manifest.json`

传回打包机时把这几个路径打成一个包（tar 即可，xz 已经压缩过）：

```bash
cd runtime/out && tar -cf dshgo-x64-runtime.tar manifest.json x86_64
```

## 2. 在 Windows 上打 APK

```powershell
# 环境变量（每个新终端都要设）
$env:ANDROID_HOME='D:\dsh-go-build\android-sdk'
$env:ANDROID_SDK_ROOT=$env:ANDROID_HOME
$env:JAVA_HOME='C:\Program Files\Eclipse Adoptium\jdk-17.0.21-hotspot'
$env:PUB_HOSTED_URL='https://pub.flutter-io.cn'
$env:FLUTTER_STORAGE_BASE_URL='https://storage.flutter-io.cn'
$env:GRADLE_USER_HOME='D:\dsh-go-build\gradle-home'
$env:Path="D:\dsh-go-build\flutter\bin;$env:Path"
```

解包运行时到 `runtime\out\`（Windows 自带 `tar.exe` 是 bsdtar，**一定要用相对路径**，
写成 `-C D:\...` 会被当成远程主机报 `Cannot connect to D: resolve failed`）：

```powershell
Set-Location D:\dsh-go-build\dsh-go\runtime\out
tar.exe -xf ..\..\..\dl\dshgo-x64-runtime.tar -C .
```

先自检：

```bash
python3 -I tooling/check_runtime_bundle.py x64   # runtime verified: x64 (x86_64), schema 1, 5 files
```

然后打包（Git Bash 里跑）：

```bash
bash tooling/build-apk.sh -f x64 --release --no-companion
# 产物：app/build/app/outputs/flutter-apk/app-x64-release.apk
```

`--no-companion` 是因为仓库里没有 `app/assets/companion/whale-girl.zip`（授权素材不随仓库分发）。
没有 `key.properties` 时上游脚本回落到 debug 签名，所以不需要自建 keystore。

## 3. 本机踩过的坑（Windows）

1. **`dl.google.com` 大文件直接 0 字节**：Gradle 会先去 `google()` 拿 AGP 的 jar，`Read timed out`，
   每次白等 3~8 分钟。把 Google Maven 全量导到阿里云镜像（`scripts/gradle-mirrors.gradle` 放到
   `$GRADLE_USER_HOME/init.d/`），注意**只往 settings 级和主构建的 project 级加仓库**：
   `includeBuild` 出来的 Flutter Gradle 插件独立构建用了 `FAIL_ON_PROJECT_REPOS`，往它的 project 里塞
   仓库会直接报 `repository 'maven' was added by settings file`。
2. **`Could not close incremental caches` / Kotlin daemon 崩**：往 `app/android/gradle.properties` 追加
   `kotlin.incremental=false` 和 `kotlin.compiler.execution.strategy=in-process`，并删掉 `app\build` 重来。
3. **`flutter pub get` 报 symlink 不支持**：Win11 需要开发者模式
   （`HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock\AllowDevelopmentWithoutDevLicense=1`）。
4. **`tawcroot` 下载被重置**：用 `codeload` 下 `tawc.zip` 后 `python3 runtime/tawcroot/build.py --archive tawc.zip`。
5. Windows 自带 `tar.exe` 不能解 zip，也不能 `gzip -d`；解 zip 用 .NET `ZipFile::ExtractToDirectory`，
   解 .tar.gz 用 `GZipStream` 先转 .tar。
6. `git clone` 上游仓库中途会卡在 `index-pack`，改用
   `https://codeload.github.com/ccch1mneyyy/dsh-go/tar.gz/refs/heads/main`。
7. 长时间构建建议用 `Win32_Process::Create` 起成脱离会话的进程（或 `setsid`/`nohup`），
   否则父进程被回收时构建会被一起杀掉。
