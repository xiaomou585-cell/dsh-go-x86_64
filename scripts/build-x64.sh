#!/usr/bin/env bash
# 在 Windows（Git Bash）+ 已就绪的 Flutter/Android SDK 环境下打 x86_64 release APK。
# 用法：DSHGO_HOME=D:/dsh-go-build bash scripts/build-x64.sh
set -uo pipefail

HOME_DIR="${DSHGO_HOME:-/d/dsh-go-build}"

export PATH="$HOME_DIR/bin:$HOME_DIR/flutter/bin:$PATH"
export ANDROID_HOME="$HOME_DIR/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export JAVA_HOME="${JAVA_HOME:-/c/Program Files/Eclipse Adoptium/jdk-17.0.21.10002-hotspot}"
export PATH="$JAVA_HOME/bin:$PATH"
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
export GRADLE_USER_HOME="$HOME_DIR/gradle-home"

cd "$HOME_DIR/dsh-go" || exit 1
bash tooling/build-apk.sh -f x64 --release --no-companion "$@"
