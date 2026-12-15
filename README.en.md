# Apple Notes (iOS 26/27 1:1 Replica) — Pure ARM64 Assembly for Android

[简体中文说明](README.md) · [Architecture Whitepaper](docs/ARCHITECTURE.md) · [Pre-built Signed APK (base64 text, `release/`)](release/iOSNotes_PureASM_arm64.apk.b64)

![Architecture](https://img.shields.io/badge/Arch-ARMv8--A%20AArch64-E09B00?style=flat-square)
![High-Level Code](https://img.shields.io/badge/Java%20%2F%20Kotlin%20%2F%20C%20%2F%20C%2B%2B-0%20Lines-success?style=flat-square)
![libc Dependency](https://img.shields.io/badge/libc%20%2F%20NEEDED%20Libs-0%20(Freestanding%20svc%20%230)-blue?style=flat-square)
![Page Alignment](https://img.shields.io/badge/Page%20Size-16KB%20Aligned-purple?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-lightgrey?style=flat-square)

An Android replica of **Apple iOS Notes** built entirely in **13,800+ lines of hand-written ARMv8-A (`AArch64`) assembly** (`asm/arm64/ios_notes_arm64.s`) and **5 minimal Dalvik Smali bridge files** (`classes.dex` = `3.4 KB`).

- **Zero lines** of Java, Kotlin, C, or C++ in the application.
- **Zero dynamic library dependencies** (`0` `NEEDED` entries in ELF `.dynamic` — no `libc.so`, `libm.so`, or `libstdc++.so`), using raw Linux AArch64 `svc #0` syscalls (`openat`, `read`, `write`, `close`) and 16KB ELF page alignment for Android 15/16 compatibility.

---

## Highlights

1. **Zero Android Emojis — 100% Custom Supersampled SF-Symbols Vector Engine**: Draws all 23 Apple Notes icons in pure ARM64 assembly onto `64×64 ARGB_8888` bitmaps via `Canvas` + `Paint(ANTI_ALIAS_FLAG, Cap.ROUND, Join.ROUND)` tinted in Apple Notes Ochre-Gold (`#E09B00` Light / `#FFD60A` Dark).
2. **True iOS `insetGrouped` Cards & Time Buckets**: Authentic `#F2F2F7` / `#000000` grouped surfaces, continuous `#FFFFFF` / `#1C1C1E` rounded cards with `52dp` and `20dp` left-inset `1px` hairline dividers, collapsible sections (`iCloud`, `Tags`, `Pinned`), time buckets (`Pinned`, `Today`, `Previous 7 Days`, `Previous 30 Days`), and authentic 2-column **Gallery View** miniature paper previews.
3. **iOS 26/27 Liquid Glass Controls & Anchored Pull-Down Popovers**: 3-layer `LayerDrawable` specular Liquid Glass pills, thumb-zone floating search bar, top-right anchored `•••` pull-down context menus, bottom `Aa` typography sheet, and a live `0%..100%` Liquid Glass translucency slider.
4. **Full Feature Matrix in Pure Assembly**:
   - **Custom User Folders** (create & persist up to 8 named folders in `notes_db_v4.bin`).
   - **Tiled Paper Lines & Grids** (`BitmapDrawable` with `Shader$TileMode.REPEAT` for Blank, Ruled, Square Grid, and Dot Matrix paper).
   - **Live 120fps Touch Handwriting & Sketch Canvas** (5 Apple ink colors + Clear, DPI-independent `0..1000` vector stroke persistence).
   - **Interactive Checklists, 2-Column Rounded Tables, 8-Slot Undo/Redo Ring Buffer, Hardware FPU Math Notes (`=`), Smart `#Tags`, SplitMix64 PIN Lock (default PIN `2727`), and Markdown Export & Share**.

---

## Quick Install & Build

```bash
# Decode the pre-built V2+V3 signed ARM64 APK (~133 KB, stored as base64 text)
base64 -d release/iOSNotes_PureASM_arm64.apk.b64 > release/iOSNotes_PureASM_arm64.apk
echo "03ceaafdaadb6e9121d5e1d6e7eec7b08bcebe7f80f5a3ec86d345e4e1caee54  release/iOSNotes_PureASM_arm64.apk" | sha256sum -c -
adb install -r release/iOSNotes_PureASM_arm64.apk

# Run static AAPCS64 ABI audit + 10-suite QEMU-AArch64 CheckJNI runtime verification
make test

# Build signed APK from pure assembly sources (no Gradle required)
make apk
```

## License

Released under the [MIT License](LICENSE).

Unofficial educational project, not affiliated with Apple Inc. Apple, iOS, Apple Notes, and SF Symbols are trademarks of Apple Inc. The application itself contains no Java/Kotlin/C/C++; the QEMU test harness under `tests/` is C and is not shipped in the APK.
