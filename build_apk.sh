#!/usr/bin/env bash
# ============================================================================
#  Pure-Assembly Android APK Build Pipeline (Zero Java / Kotlin / C / C++)
#  1. Static AAPCS64 ABI register & immediate audit
#  2. Assembles ARMv8-A AArch64 native engine & UI -> libiosnotes_arm64.so
#  3. Assembles Dalvik VM Smali bytecode bridge     -> classes.dex
#  4. Compiles Android vector icon & manifest       -> resources (aapt2)
#  5. Packages, 16KB/4B zipaligns & V2/V3-signs     -> iOSNotes_PureASM_arm64.apk
# ============================================================================
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

# Auto-detect Android SDK location across CI, Linux, macOS, and custom envs
detect_android_sdk() {
    for cand in \
        "${ANDROID_SDK_ROOT:-}" \
        "${ANDROID_HOME:-}" \
        "$HOME/Android/Sdk" \
        "$HOME/Library/Android/sdk" \
        "/usr/local/lib/android/sdk" \
        "/usr/lib/android-sdk" \
        "/opt/android-sdk" \
        "/tmp/rocket_env/android-sdk"; do
        if [[ -n "$cand" && -d "$cand/build-tools" && -d "$cand/platforms" ]]; then
            echo "$cand"
            return 0
        fi
    done
    return 1
}

ANDROID_SDK="$(detect_android_sdk || true)"
if [[ -z "$ANDROID_SDK" ]]; then
    echo "ERROR: Android SDK not found. Set ANDROID_SDK_ROOT or ANDROID_HOME." >&2
    exit 1
fi

BUILD_TOOLS="${ANDROID_BUILD_TOOLS:-$(ls -1d "$ANDROID_SDK/build-tools/"* | sort -V | tail -n 1)}"
ANDROID_JAR="${ANDROID_PLATFORM_JAR:-$(ls -1 "$ANDROID_SDK/platforms/"android-*/android.jar | sort -V | tail -n 1)}"

OUT_DIR="${PROJECT_DIR}/dist"
WORK_DIR="${PROJECT_DIR}/build_apk_work"
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR/compiled_res" "$WORK_DIR/apk_root/lib/arm64-v8a" "$OUT_DIR"

echo "[0/6] Running Static AAPCS64 Register & Immediate Audit..."
python3 scripts/audit_aapcs64.py asm/arm64/ios_notes_arm64.s

echo "[1/6] Assembling Pure ARM64 (AArch64) Native Engine & iOS UI..."
aarch64-linux-gnu-as -W --fatal-warnings \
    asm/arm64/ios_notes_arm64.s \
    -o "$WORK_DIR/ios_notes_arm64.o"

aarch64-linux-gnu-ld -shared -Bsymbolic --no-undefined \
    -soname=libiosnotes_arm64.so \
    -z max-page-size=16384 \
    -z common-page-size=16384 \
    -z noexecstack \
    --strip-debug \
    "$WORK_DIR/ios_notes_arm64.o" \
    -o "$WORK_DIR/apk_root/lib/arm64-v8a/libiosnotes_arm64.so"

echo "[2/6] Assembling Pure Dalvik Smali Bytecode -> classes.dex..."
if [[ -n "${SMALI_JAR:-}" && -f "${SMALI_JAR}" ]]; then
    java -jar "$SMALI_JAR" assemble -a 24 asm/smali -o "$WORK_DIR/apk_root/classes.dex"
elif command -v smali >/dev/null 2>&1; then
    smali assemble -a 24 asm/smali -o "$WORK_DIR/apk_root/classes.dex"
elif [[ -f "/usr/share/java/smali.jar" ]]; then
    SMALI_CP="/usr/share/java/smali.jar:/usr/share/java/smali-util.jar:/usr/share/java/guava.jar:/usr/share/java/antlr3-runtime.jar:/usr/share/java/jcommander.jar"
    java -cp "$SMALI_CP" org.jf.smali.Main assemble -a 24 asm/smali -o "$WORK_DIR/apk_root/classes.dex"
else
    echo "ERROR: smali assembler not found. Install 'smali' / 'libsmali-java' or set SMALI_JAR." >&2
    exit 1
fi

echo "[3/6] Compiling Vector Apple Notes Icon & Manifest via aapt2..."
"$BUILD_TOOLS/aapt2" compile \
    --dir res \
    -o "$WORK_DIR/compiled_res/"

"$BUILD_TOOLS/aapt2" link \
    -I "$ANDROID_JAR" \
    --manifest AndroidManifest.xml \
    -o "$WORK_DIR/unaligned.apk" \
    "$WORK_DIR/compiled_res/"*.flat

echo "[4/6] Injecting classes.dex & uncompressed 16KB-ready libiosnotes_arm64.so..."
(
    cd "$WORK_DIR/apk_root"
    zip -q -9 "$WORK_DIR/unaligned.apk" classes.dex
    zip -q -0 "$WORK_DIR/unaligned.apk" lib/arm64-v8a/libiosnotes_arm64.so
)

echo "[5/6] Aligning ELF & APK boundaries via zipalign (-P 16 -v 4)..."
if "$BUILD_TOOLS/zipalign" --help 2>&1 | grep -q -- "-P"; then
    "$BUILD_TOOLS/zipalign" -f -P 16 4 "$WORK_DIR/unaligned.apk" "$WORK_DIR/aligned.apk"
else
    "$BUILD_TOOLS/zipalign" -f -p 4 "$WORK_DIR/unaligned.apk" "$WORK_DIR/aligned.apk"
fi

echo "[6/6] Signing APK (Android Signature Scheme V2 + V3)..."
KEYSTORE="${KEYSTORE_PATH:-$PROJECT_DIR/keystore/local_signing.jks}"
KEY_PASS="${KEYSTORE_PASS:-android}"
KEY_ALIAS="${KEY_ALIAS:-iosnotes_asm}"
if [[ ! -f "$KEYSTORE" ]]; then
    mkdir -p "$(dirname "$KEYSTORE")"
    keytool -genkeypair -v \
        -keystore "$KEYSTORE" \
        -storepass "$KEY_PASS" \
        -keypass "$KEY_PASS" \
        -alias "$KEY_ALIAS" \
        -keyalg RSA \
        -keysize 2048 \
        -validity 10000 \
        -dname "CN=iOSNotesPureASM, OU=ARM64Systems, O=OpenSource, C=US" >/dev/null 2>&1
fi

FINAL_APK="$OUT_DIR/iOSNotes_PureASM_arm64.apk"
"$BUILD_TOOLS/apksigner" sign \
    --ks "$KEYSTORE" \
    --ks-pass "pass:$KEY_PASS" \
    --key-pass "pass:$KEY_PASS" \
    --ks-key-alias "$KEY_ALIAS" \
    --v1-signing-enabled true \
    --v2-signing-enabled true \
    --v3-signing-enabled true \
    --out "$FINAL_APK" \
    "$WORK_DIR/aligned.apk"

"$BUILD_TOOLS/apksigner" verify --verbose "$FINAL_APK"
ls -lh "$FINAL_APK" "$WORK_DIR/apk_root/lib/arm64-v8a/libiosnotes_arm64.so" "$WORK_DIR/apk_root/classes.dex"
echo "SUCCESS: Built $FINAL_APK"
