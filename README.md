# Apple Notes (iOS 26/27 1:1 还原版) — 纯 ARM64 汇编 Android 实现

[English Documentation](README.en.md) · [底层架构白皮书](docs/ARCHITECTURE.md) · [预编译签名 APK（base64 文本，`release/`）](release/iOSNotes_PureASM_arm64.apk.b64)

![Architecture](https://img.shields.io/badge/Arch-ARMv8--A%20AArch64-E09B00?style=flat-square)
![High-Level Code](https://img.shields.io/badge/Java%20%2F%20Kotlin%20%2F%20C%20%2F%20C%2B%2B-0%20Lines-success?style=flat-square)
![libc Dependency](https://img.shields.io/badge/libc%20%2F%20NEEDED%20Libs-0%20(Freestanding%20svc%20%230)-blue?style=flat-square)
![Page Alignment](https://img.shields.io/badge/Page%20Size-16KB%20Aligned-purple?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-lightgrey?style=flat-square)

完全使用 **13,800+ 行手写 ARMv8-A (`AArch64`) 原生汇编** 与 **5 个极简 Dalvik Smali 桥接文件** 构建的 Android 版高还原度 **Apple iOS 备忘录（Apple Notes）**。应用本体不含任何一行 Java、Kotlin、C 或 C++ 源码（`tests/` 下的 QEMU 测试桩为 C，不进 APK），原生共享库 `libiosnotes_arm64.so` 不依赖 `libc.so` 等任何外部动态库，所有数据持久化直接通过 Linux AArch64 `svc #0` 系统调用完成。

> 非官方学习项目，与 Apple Inc. 无关；Apple、iOS、Apple Notes、SF Symbols 为 Apple Inc. 的商标。

---

## 核心特性

- **零 Android Emoji · 100% 自绘 SF-Symbols 超采样矢量图标**：摒弃系统彩色卡通 Emoji，在纯 ARM64 汇编中通过 `64×64 ARGB_8888` `Bitmap` + `Canvas` + `Paint(ANTI_ALIAS_FLAG, Cap.ROUND, Join.ROUND)` 实时绘制全部 **23 款苹果备忘录矢量图标**（赭石金 `#E09B00` / 深色 `#FFD60A`）。
- **纯正 iOS `insetGrouped` 连续分组与时间轴**：还原 `#F2F2F7` / `#000000` 系统分组底色、连续圆角卡片、`52dp`（文件夹）与 `20dp`（备忘录）精确左缩进 `1px` 发丝分割线，完整支持 **`置顶`、`今天`、`过去 7 天`、`过去 30 天`** 时间分组及 **`iCloud` / `标签` / `置顶` 折叠展开**。
- **真实 iOS 画廊视图（`以画廊视图查看`）**：双列微缩白纸预览窗（实时渲染正文缩略排版、安全锁图标或手写矢量涂鸦缩略图），标题与日期独立呈现在纸张下方。
- **iOS 26/27 Liquid Glass 悬浮导航与右上角锚定下拉菜单**：3 层 `LayerDrawable` 高光折射液态玻璃材质精准用于顶部悬浮胶囊、底部拇指区搜索胶囊与新建圆钮、右上角锚定 `•••` 上下文弹出菜单及底部 `Aa` 格式面板，并内置 `0%..100%` 磨砂通透度实时调节滑块。
- **完整备忘录生产力工具链（全汇编原生实现）**：
  - **新建自定义文件夹（`新建文件夹`）**：支持创建并持久化最多 8 个自定义命名文件夹。
  - **横线与网格（`横线与网格`）**：基于 `BitmapDrawable` + `Shader$TileMode.REPEAT` 平铺渲染 **空白、横线、方格、点阵** 四种纸张纹理。
  - **120fps 实时手指手写涂鸦画布**：支持墨黑、金色、靛蓝、朱红、翠绿 5 色画笔与一键清空，笔迹归一化为 `0..1000` DPI 无关矢量线段跨重启持久化。
  - **`Aa` 排版面板、圆圈待办清单与圆角双列表格**：支持大标题/二级/副标题/正文/等宽字体、列表/引用块、可点击切换的 Canvas 圆圈待办（`○` / `●`）及 `| 列1 | 列2 |` 圆角双列表格。
  - **8 级撤销/重做环形栈（`↶` / `↷`）**、**ARM64 硬件 FPU 行内算式求值（输入 `expr =` 自动计算）**、**`#标签` 智能提取筛选**、**SplitMix64 64 位流加密锁（默认密码 `2727`）** 与 **Markdown 原生导出分享**。

---

## 系统架构图

```mermaid
flowchart TD
    UI["Android Window / View 树"] <-->|"JNINativeInterface_ 64位虚表直调"| ASM["libiosnotes_arm64.so (13,800+ 行纯 AArch64 汇编)"]
    DEX["classes.dex (5 个极简 Smali 桥接类 · 3.4 KB)"] -->|"7 个 static native 入口 (含浮点 s0/s1 手写坐标)"| ASM
    ASM -->|"64x64 ARGB_8888 Canvas + Paint"| SF["23 款自绘抗锯齿 SF-Symbols 矢量图标"]
    ASM -->|"3层 LayerDrawable + TileMode.REPEAT"| LG["iOS 26/27 Liquid Glass 与平铺横线网格纸张"]
    ASM -->|"ARMv8-A 硬件 FPU (fadd/fmul/fdiv)"| MATH["行内算式递归下降求值器 (=)"]
    ASM -->|"SplitMix64 Hash & XOR Stream Cipher"| LOCK["备忘录密码锁 (默认密码 2727)"]
    ASM -->|"Linux AArch64 svc #0 (openat/read/write/close)"| DB["notes_db_v4.bin & apple_note_export.md"]
```

---

## 快速体验（直接安装预编译 APK）

预编译的 V2+V3 签名、16KB 页对齐 ARM64 APK（约 `133 KB`）以 base64 文本存放在 [`release/iOSNotes_PureASM_arm64.apk.b64`](release/iOSNotes_PureASM_arm64.apk.b64)，一条命令还原并校验：

```bash
base64 -d release/iOSNotes_PureASM_arm64.apk.b64 > release/iOSNotes_PureASM_arm64.apk
echo "03ceaafdaadb6e9121d5e1d6e7eec7b08bcebe7f80f5a3ec86d345e4e1caee54  release/iOSNotes_PureASM_arm64.apk" | sha256sum -c -
adb install -r release/iOSNotes_PureASM_arm64.apk
```

> 提示：预置的加密备忘录《私人账号与备用金备忘》默认解锁密码为 **`2727`**。

---

## 从零汇编构建与 QEMU-AArch64 验证

### 1. 环境依赖（Ubuntu / Debian）

```bash
sudo apt-get update
sudo apt-get install -y \
  binutils-aarch64-linux-gnu \
  gcc-aarch64-linux-gnu \
  libc6-dev-arm64-cross \
  qemu-user \
  libsmali-java \
  openjdk-17-jdk
```

（打包 APK 另需 Android SDK `build-tools` 与 `platforms/android-34` 或更高版本，并通过 `ANDROID_SDK_ROOT` 指定路径。）

### 2. 静态 AAPCS64 寄存器审计与无依赖 `.so` 编译

```bash
make audit
make so

# 验证 0 外部动态库依赖（输出无任何 NEEDED 行）
aarch64-linux-gnu-readelf -d build/libiosnotes_arm64.so
```

### 3. 运行 10 项 QEMU-AArch64 全链路 CheckJNI 原生测试

在不连接真机的情况下，通过 `qemu-aarch64` 直接加载真实的 `libiosnotes_arm64.so` 执行冷启动、零 Emoji 校验、SF 矢量绘制、新建自定义文件夹、时间分组、画廊缩略图、平铺纸张网格、FPU 算式求值、120fps 浮点手写笔迹持久化、SplitMix64 解密与局部引用零泄漏审计：

```bash
make test
```

### 4. 一键编译签名 APK

```bash
make apk
# 输出路径: dist/iOSNotes_PureASM_arm64.apk
```

---

## 仓库目录结构

```text
.
├── AndroidManifest.xml                  # Android 应用清单 (minSdk 24, targetSdk 34)
├── Makefile                             # 审计、汇编链接、QEMU 测试与 APK 构建入口
├── build_apk.sh                         # 跨平台无 Gradle 纯命令行 APK 构建流水线
├── asm/
│   ├── arm64/
│   │   └── ios_notes_arm64.s            # 13,800+ 行纯手写 ARMv8-A AArch64 核心与 UI 引擎
│   └── smali/com/iosnotes/asm/
│       ├── MainActivity.smali           # Activity 生命周期与点击事件转发
│       ├── NativeBridge.smali           # System.loadLibrary 与 7 个 native 声明
│       ├── SearchWatcher.smali          # 搜索框 TextWatcher 桥接
│       ├── GlassSeekListener.smali      # 液态玻璃 SeekBar 滑块桥接
│       └── SketchTouchListener.smali    # 120fps 手写触摸防拦截与浮点坐标桥接
├── res/
│   ├── drawable/ic_launcher.xml         # 经典 iOS 备忘录黄顶白纸矢量桌面图标
│   └── values/strings.xml               # 应用名称资源
├── scripts/
│   └── audit_aapcs64.py                 # AAPCS64 被调用者保存寄存器与 12 位立即数静态审计器
├── tests/
│   └── qemu_arm64_test.c                # QEMU-AArch64 模拟 ART CheckJNI 的 10 套件集成测试桩
├── docs/
│   └── ARCHITECTURE.md                  # 系统调用、JNI 虚表偏移与二进制数据库格式白皮书
├── android_studio_ndk/
│   └── CMakeLists.txt                   # Android Studio / NDK 兼容工程描述
├── release/
│   └── iOSNotes_PureASM_arm64.apk       # 预编译 V2+V3 签名 ARM64 安装包
└── .github/workflows/
    └── build-and-test.yml               # GitHub Actions 自动化审计、QEMU 测试与构建流水线
```

---

## 开源许可

本项目采用 [MIT License](LICENSE) 授权开源。
