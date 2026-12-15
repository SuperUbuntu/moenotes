# 底层架构白皮书 (`docs/ARCHITECTURE.md`)

本文档详细记录本项目的无运行时（Freestanding）ELF 结构、Linux AArch64 系统调用、64 位 JNI 虚函数表偏移、自绘 SF-Symbols 超采样矢量渲染管线与 `notes_db_v4.bin` 二进制存储规范。

---

## 1. 纯粹性边界与双汇编协同架构

Android 应用运行在由 `Zygote` 孵化的 ART 虚拟机进程中。为实现 **0 行 Java / Kotlin / C / C++** 且不引入任何第三方框架，项目仅由两层纯汇编构成：

1. **Dalvik 字节码汇编桥接层 (`asm/smali/com/iosnotes/asm/*.smali`，编译后 `classes.dex` 仅 3.4 KB)**
   - `MainActivity.smali`：继承 `android.app.Activity` 并直接实现 `View$OnClickListener`，将生命周期 (`onCreate`、`onPause`、`onBackPressed`) 与控件点击 (`View.getId()`) 转发至原生层。
   - `SearchWatcher.smali`：实现 `TextWatcher`，实时转发搜索框输入。
   - `GlassSeekListener.smali`：实现 `SeekBar$OnSeekBarChangeListener`，驱动液态玻璃磨砂浓度 `0%..100%` 实时折射预览。
   - `SketchTouchListener.smali`：实现 `View$OnTouchListener`，调用父容器 `requestDisallowInterceptTouchEvent(true)` 解决滚动手势冲突，并将 `(actionMasked, x, y)` 以硬件浮点寄存器 `(s0, s1)` 传入 ARM64 汇编。
   - `NativeBridge.smali`：在 `<clinit>` 中调用 `System.loadLibrary("iosnotes_arm64")` 并声明 7 个 `static native` 入口。

2. **无依赖 ARMv8-A (`AArch64`) 原生引擎 (`asm/arm64/ios_notes_arm64.s`，13,800+ 行)**
   - 使用 `-shared -Bsymbolic --no-undefined -z max-page-size=16384 -z common-page-size=16384 -z noexecstack` 直接由 `aarch64-linux-gnu-ld` 链接。
   - `readelf -d libiosnotes_arm64.so` 中 **`NEEDED` 项严格为 0**：不链接 `libc.so`、`libm.so`、`libstdc++.so` 或 `liblog.so`，兼容 Android 15/16 的 16KB 内存页内核。

---

## 2. Linux AArch64 裸系统调用持久化与数据库 v4 格式

所有文件读写均通过 `x8` 装载系统调用号并执行 `svc #0` 陷入 Linux 内核完成：

| 系统调用 | AArch64 号 (`x8`) | 用途 |
| :--- | :--- | :--- |
| `SYS_openat` | `56` | 以 `AT_FDCWD (-100)` 打开或创建私有目录数据库与导出文件 (`0600`) |
| `SYS_close` | `57` | 关闭文件描述符 |
| `SYS_read` | `63` | 循环精确读取（自动处理 `-EINTR = -4` 信号中断重试） |
| `SYS_write` | `64` | 循环完整写入二进制记录与 `.md` 文件 |

### `notes_db_v4.bin` 二进制布局
- **Header (`0x140` = 320 字节)**：
  - `0x000`: `magic` = `0x4E4F5445` (`"NOTE"`)
  - `0x004`: `version` = `4`
  - `0x008`: `count` (`0..64`)、`0x00C`: `next_id`
  - `0x010`: `dark_mode` (`0` = iOS Light `#F2F2F7`, `1` = iOS OLED Dark `#000000`)
  - `0x014`: `sort_mode` (`0` = 按编辑日期分组, `1` = 按标题排序)
  - `0x018`: `glass_frost` (`0..100`，默认 `68%`)
  - `0x01C`: `view_mode` (`0` = 列表视图, `1` = 画廊视图)
  - `0x020`: `pin_hash` (`u64`，SplitMix64 64 位不可逆散列，默认密码 `"2727"`)
  - `0x028`: `cust_folder_count` (`0..8`)、`0x02C`: `fold_flags`（`iCloud` / `标签` / `置顶` 折叠位）
  - `0x040..0x13F`: `8 × 32B` 用户自定义文件夹 UTF-8 名称表
- **NoteRecord (`0x1600` = 5,632 字节 × 最多 64 条)**：
  - 元数据区 (`0x000..0x04F`)：`id`、`folder`、`pinned`、`deleted`、`updated_ms`、`date_str[40]`、`paper_style (0..3)`、`locked (0/1/2)`、`cipher_len`、`time_bucket (0..2)`。
  - 文本区：`title[240]` (`0x050`) + `body[4288]` (`0x140`)，UTF-8 安全截断保证不劈裂多字节汉字码点。
  - 矢量手写区 (`0x1200..0x15FF`)：`sketch_cnt` (`0..124`)、`sketch_open`、以及 `124 × 8B` 归一化矢量笔画段 `(u16 x0, u16 y0, u16 x1, u16 (y1 | pen_color << 12))`，坐标空间固定在 `0..1000`，跨任意屏幕 DPI 无损重放与缩略图渲染。

---

## 3. 64 位 `JNINativeInterface_` 虚表直调协议

汇编代码不依赖任何 C 头文件，直接通过 `[x0]` 解引用 `JNIEnv*` 获取函数表指针，并按 LP64 (`8` 字节指针槽位) 精确偏移调用：

- 局部引用帧管理：`PushLocalFrame (+152)` / `PopLocalFrame (+160)` / `DeleteLocalRef (+184)`，严格保证单次 UI 树构建不触碰 ART CheckJNI 默认局部引用上限，运行期泄漏严格为 `0`。
- 变参打包：全部统一走 `NewObjectA (+240)`、`CallObjectMethodA (+288)`、`CallBooleanMethodA (+312)`、`CallIntMethodA (+408)`、`CallVoidMethodA (+504)`、`CallStaticObjectMethodA (+928)`，在 16 字节对齐栈帧上构造 8 字节步长的 `jvalue` 数组，彻底规避不同平台 `va_list` 差异。
- UTF-8 ↔ UTF-16LE 编解码器：`asm_utf8_to_jstring` 与 `asm_jstring_to_utf8` 纯寄存器级实现完整的 1~4 字节 UTF-8 与 UTF-16 代理对（Surrogate Pair）双向互转。

---

## 4. 自绘 SF-Symbols 超采样矢量引擎与 Liquid Glass 材质栈

- **零 Android Emoji 污染**：`sf_make_icon_view` 在 `64×64 ARGB_8888` 画布上以 `Paint(ANTI_ALIAS_FLAG)` + `Cap.ROUND` + `Join.ROUND` 几何绘制全部 23 款 iOS 图标，再通过 `ImageView(FIT_CENTER)` 缩放到目标 dp 尺寸，获得细腻抗锯齿边缘。
- **平铺纸张纹理 (`ui_apply_paper_texture`)**：实时生成 `32dp × 32dp` 纹样位图，封装入 `BitmapDrawable` 并设置 `Shader$TileMode.REPEAT` 双向平铺，实现横线、方格与点阵纸张。
- **3 层 `LayerDrawable` 液态玻璃 (`ui_set_ios_glass`)**：由外层高光折射边缘（`TL_BR` 对角渐变）、`2px` 内缩半透明磨砂玻璃体、以及顶部镜面高光层叠加合成，并受 `glass_frost (0..100)` 动态调制 Alpha 曲线。
- **ARMv8-A 硬件浮点算式引擎 (`asm_solve_math_notes`)**：手写递归下降语法分析器（支持括号嵌套、`^` 幂运算、`* /` 乘除、`+ -` 加减与中文标签前缀自动跳过），全程使用 `fadd`、`fsub`、`fmul`、`fdiv`、`fneg` 双精度硬件指令求值。
