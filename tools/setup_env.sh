#!/bin/bash
# 新工作区一键装好开发环境（工作区被重置、或定时任务新开会话时运行）
#   bash tools/setup_env.sh
# 装好后：Godot 在 /home/claude/tools/godot，导出模板、假安卓 SDK、编辑器设置都就位。
# 签名钥匙：仓库里只放加密版 tools/release.keystore.enc；
#   设置环境变量 KEYSTORE_PASS=口令 再运行本脚本，会解密到 /home/claude/tools/release.keystore
set -e
REPO=$(cd "$(dirname "$0")/.." && pwd)
T=/home/claude/tools
mkdir -p $T
cd $T
GV=4.3-stable
if [ ! -x $T/godot ]; then
  echo "== 下载 Godot $GV"
  curl -sSL -o godot.zip "https://github.com/godotengine/godot/releases/download/$GV/Godot_v${GV}_linux.x86_64.zip"
  unzip -q -o godot.zip && mv Godot_v${GV}_linux.x86_64 godot && chmod +x godot && rm godot.zip
fi
TPL=~/.local/share/godot/export_templates/4.3.stable
if [ ! -f $TPL/android_release.apk ]; then
  echo "== 下载导出模板（约 1GB，需要几分钟）"
  curl -sSL -o tpl.tpz "https://github.com/godotengine/godot/releases/download/$GV/Godot_v${GV}_export_templates.tpz"
  mkdir -p $TPL && unzip -q -o tpl.tpz -d tpl && mv tpl/templates/* $TPL/ && rm -rf tpl tpl.tpz
fi
echo "== 安卓工具（apt）"
if ! command -v apksigner >/dev/null || ! command -v zipalign >/dev/null || ! command -v xvfb-run >/dev/null; then
  (sudo -n true 2>/dev/null && S=sudo || S=)
  $S apt-get update -qq >/dev/null 2>&1 || true
  $S apt-get install -y -qq apksigner zipalign adb xvfb ffmpeg >/dev/null 2>&1 || true
fi
SDK=$T/android-sdk
mkdir -p $SDK/build-tools/34.0.0 $SDK/platform-tools $SDK/cmdline-tools/latest/bin
ln -sf "$(command -v apksigner)" $SDK/build-tools/34.0.0/apksigner
ln -sf "$(command -v zipalign)" $SDK/build-tools/34.0.0/zipalign
ln -sf "$(command -v adb)" $SDK/platform-tools/adb
touch $SDK/cmdline-tools/latest/bin/sdkmanager && chmod +x $SDK/cmdline-tools/latest/bin/sdkmanager
JAVA_HOME_GUESS=$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")
mkdir -p ~/.config/godot
cat > ~/.config/godot/editor_settings-4.3.tres <<EOF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$SDK"
export/android/java_sdk_path = "$JAVA_HOME_GUESS"
EOF
pip install --break-system-packages -q pillow numpy scipy mido fonttools 2>/dev/null || true
if [ -n "$KEYSTORE_PASS" ] && [ -f $REPO/tools/release.keystore.enc ]; then
  openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -in $REPO/tools/release.keystore.enc -out $T/release.keystore -pass env:KEYSTORE_PASS
  echo "== 签名钥匙已解密"
fi
echo "== 导入资源"
cd $REPO && $T/godot --headless --path . --import >/dev/null 2>&1 || true
echo "== 完成"
ls -la $T
