// ============================================================================
//  Apple Notes (iOS 26/27 Edition) for Android — 1:1 Pixel-Faithful Replica
//  Version      : 4.0.0-apple-notes-1to1 (100% Pure Assembly: 0 Java/Kotlin/C/C++)
//  Architecture : ARMv8-A / AArch64 (LP64, AAPCS64, Position-Independent PIC)
//  Dependencies : ZERO libc / ZERO C++ runtime (Freestanding 16KB-aligned ELF)
//  Highlights   :
//    • 100% Custom Canvas+Paint SF-Symbols Vector Icons (Zero Android Emojis!)
//    • True iOS Inset-Grouped Continuous Cards (#F2F2F7/#000000 + 52dp/20dp
//      hairline insets) + Time Buckets ("置顶", "今天", "过去 7 天", "过去 30 天")
//    • Authentic iOS Gallery View (miniature white paper window + title below)
//    • Floating Translucent Liquid Glass Pills & Top-Right Anchored `•••`
//      Pull-Down Context Popovers + Bottom `Aa` Typography Format Sheet
//    • Tiled Paper Lines & Grids ("横线与网格": Blank, Ruled, Grid, Dots)
//    • Live 120fps Finger Handwriting & Sketch Canvas (5 Apple Inks + Eraser,
//      persisted as DPI-independent vector strokes via Linux ARM64 svc #0)
//    • User-Creatable Custom Folders ("新建文件夹"), Undo/Redo Ring Buffer,
//      Inline FPU Math Notes (`=`), iOS Tables, #Tags & SplitMix64 PIN Lock
// ============================================================================

    .arch armv8-a
    .text
    .align 2

// ----------------------------------------------------------------------------
//  1. Linux AArch64 Syscalls & File Flags
// ----------------------------------------------------------------------------
    .equ SYS_openat,            56
    .equ SYS_close,             57
    .equ SYS_read,              63
    .equ SYS_write,             64

    .equ AT_FDCWD,              -100
    .equ O_RDONLY,              0x0000
    .equ O_WR_CREAT_TRUNC,      0x0241
    .equ FILE_MODE_0600,        0x0180

// ----------------------------------------------------------------------------
//  2. JNINativeInterface_ 64-bit VTable Offsets
// ----------------------------------------------------------------------------
    .equ JNI_FindClass,                 48
    .equ JNI_ExceptionClear,            136
    .equ JNI_PushLocalFrame,            152
    .equ JNI_PopLocalFrame,             160
    .equ JNI_NewGlobalRef,              168
    .equ JNI_DeleteGlobalRef,           176
    .equ JNI_DeleteLocalRef,            184
    .equ JNI_NewObjectA,                240
    .equ JNI_GetMethodID,               264
    .equ JNI_CallObjectMethodA,         288
    .equ JNI_CallBooleanMethodA,        312
    .equ JNI_CallIntMethodA,            408
    .equ JNI_CallVoidMethodA,           504
    .equ JNI_GetFieldID,                752
    .equ JNI_GetFloatField,             816
    .equ JNI_GetStaticMethodID,         904
    .equ JNI_CallStaticObjectMethodA,   928
    .equ JNI_CallStaticLongMethodA,     1072
    .equ JNI_GetStaticFieldID,          1152
    .equ JNI_GetStaticObjectField,      1160
    .equ JNI_NewString,                 1304
    .equ JNI_GetStringLength,           1312
    .equ JNI_GetStringChars,            1320
    .equ JNI_ReleaseStringChars,        1328
    .equ JNI_NewObjectArray,            1376
    .equ JNI_SetObjectArrayElement,     1392
    .equ JNI_NewIntArray,               1432
    .equ JNI_SetIntArrayRegion,         1688

// ----------------------------------------------------------------------------
//  3. Android View / Gravity / Layout Constants
// ----------------------------------------------------------------------------
    .equ MATCH_PARENT,          -1
    .equ WRAP_CONTENT,          -2
    .equ ORIENTATION_HORIZONTAL, 0
    .equ ORIENTATION_VERTICAL,   1

    .equ GRAVITY_CENTER_H,      1
    .equ GRAVITY_LEFT,          3
    .equ GRAVITY_RIGHT,         5
    .equ GRAVITY_CENTER_V,      16
    .equ GRAVITY_CENTER,        17
    .equ GRAVITY_TOP,           48
    .equ GRAVITY_BOTTOM,        80
    .equ GRAVITY_TOP_LEFT,      51
    .equ GRAVITY_TOP_RIGHT,     53
    .equ GRAVITY_BOTTOM_LEFT,   83
    .equ GRAVITY_BOTTOM_RIGHT,  85
    .equ GRAVITY_BOTTOM_CENTER, 81

    .equ TYPEFACE_NORMAL,       0
    .equ TYPEFACE_BOLD,         1
    .equ SYSUI_LIGHT_BARS,      0x2010
    .equ FLOAT_ONE_BITS,        0x3F800000

// ----------------------------------------------------------------------------
//  4. Custom SF-Symbols Vector Icon IDs (Drawn via Canvas+Paint, Zero Emojis!)
// ----------------------------------------------------------------------------
    .equ SF_FOLDER,             1
    .equ SF_QUICKNOTE,          2
    .equ SF_CHEVRON_LEFT,       3
    .equ SF_CHEVRON_RIGHT,      4
    .equ SF_CHEVRON_DOWN,       5
    .equ SF_COMPOSE,            6
    .equ SF_NEW_FOLDER,         7
    .equ SF_ELLIPSIS_CIRCLE,    8
    .equ SF_SHARE,              9
    .equ SF_SEARCH,             10
    .equ SF_CHECKLIST,          11
    .equ SF_CHECK_EMPTY,        12
    .equ SF_CHECK_FILLED,       13
    .equ SF_TABLE,              14
    .equ SF_SKETCH,             15
    .equ SF_PIN,                16
    .equ SF_LOCK,               17
    .equ SF_TRASH,              18
    .equ SF_UNDO,               19
    .equ SF_REDO,               20
    .equ SF_GALLERY,            21
    .equ SF_LINES_GRID,         22
    .equ SF_CHECKMARK,          23

// ----------------------------------------------------------------------------
//  5. Database v4 Layout (Custom Folders + Vector Sketch Strokes)
// ----------------------------------------------------------------------------
    .equ DB_MAGIC,              0x4E4F5445
    .equ DB_VERSION,            4
    .equ MAX_NOTES,             64
    .equ MAX_CUSTOM_FOLDERS,    8
    .equ MAX_TAGS,              16
    .equ MAX_SKETCH_SEGS,       124

    .equ DB_HDR_MAGIC,          0x000       // u32
    .equ DB_HDR_VERSION,        0x004       // u32 (4)
    .equ DB_HDR_COUNT,          0x008       // u32
    .equ DB_HDR_NEXT_ID,        0x00C       // u32
    .equ DB_HDR_DARK_MODE,      0x010       // u32 (0=iOS Light, 1=iOS Dark)
    .equ DB_HDR_SORT_MODE,      0x014       // u32 (0=按编辑日期, 1=按标题)
    .equ DB_HDR_GLASS_FROST,    0x018       // u32 (0..100, default 68)
    .equ DB_HDR_VIEW_MODE,      0x01C       // u32 (0=列表视图, 1=画廊视图)
    .equ DB_HDR_PIN_HASH,       0x020       // u64
    .equ DB_HDR_CUST_FCOUNT,    0x028       // u32 (0..8 user folders)
    .equ DB_HDR_FOLD_FLAGS,     0x02C       // u32 (bit0=iCloud folded, bit1=Tags folded, bit2=Pinned folded)
    .equ DB_HDR_CUST_FNAMES,    0x040       // 8 * 32B = 256 bytes
    .equ DB_HDR_SIZE,           0x140       // 320 bytes

    .equ NOTE_OFF_ID,           0x000       // u32
    .equ NOTE_OFF_FOLDER,       0x004       // u32 (1=备忘录, 2=工作, 3=个人, 4=旅行, 5=快速备忘录, 10..17=自定义文件夹)
    .equ NOTE_OFF_PINNED,       0x008       // u32
    .equ NOTE_OFF_DELETED,      0x00C       // u32
    .equ NOTE_OFF_UPDATED_MS,   0x010       // i64
    .equ NOTE_OFF_DATE_STR,     0x018       // char[40]
    .equ NOTE_DATE_CAP,         40
    .equ NOTE_OFF_PAPER,        0x040       // u32 (0=空白, 1=横线, 2=方格, 3=点阵)
    .equ NOTE_OFF_LOCKED,       0x044       // u32 (0=unlocked, 1=locked_ram_plain, 2=locked_ram_cipher)
    .equ NOTE_OFF_CIPHER_LEN,   0x048       // u32
    .equ NOTE_OFF_BUCKET,       0x04C       // u32 (0=今天, 1=过去 7 天, 2=过去 30 天)
    .equ NOTE_OFF_TITLE,        0x050       // char[240]
    .equ NOTE_TITLE_CAP,        240
    .equ NOTE_OFF_BODY,         0x140       // char[4288]
    .equ NOTE_BODY_CAP,         4288
    .equ NOTE_OFF_SKETCH_CNT,   0x1200      // u32 (0..124)
    .equ NOTE_OFF_SKETCH_OPEN,  0x1204      // u32 (0/1)
    .equ NOTE_OFF_SKETCH_DATA,  0x1208      // 124 * 8B (u16 x0, u16 y0, u16 x1, u8 y1_hi/color, ...) -> wait: 8B = s16 x0, s16 y0, s16 x1, s16 y1_and_color!
    .equ NOTE_STRUCT_SIZE,      0x1600      // 5632 bytes

// ----------------------------------------------------------------------------
//  6. Theme Slots & Liquid Glass Roles
// ----------------------------------------------------------------------------
    .equ THEME_BG_GROUPED,      0           // #F2F2F7 / #000000
    .equ THEME_BG_CARD,         1           // #FFFFFF / #1C1C1E
    .equ THEME_BG_PAPER,        2           // #FFFFFF / #000000
    .equ THEME_TEXT_PRIMARY,    3           // #000000 / #FFFFFF
    .equ THEME_TEXT_SECONDARY,  4           // #8E8E93 / #8E8E93
    .equ THEME_TEXT_TERTIARY,   5           // #C7C7CC / #48484A
    .equ THEME_ACCENT,          6           // #E09B00 / #FFD60A (iPhone Notes Gold)
    .equ THEME_DIVIDER,         7           // #E5E5EA / #38383A
    .equ THEME_DESTRUCTIVE,     8           // #FF3B30 / #FF453A
    .equ THEME_PAPER_LINE,      9           // #E8E8ED / #242426
    .equ THEME_SCRIM,           10          // #26000000 / #66000000

    .equ GLASS_FLOATING_PILL,   0           // Translucent floating Liquid Glass bar/pill
    .equ GLASS_POPOVER_MENU,    1           // Top-right anchored iOS pull-down popover
    .equ GLASS_BOTTOM_SHEET,    2           // Bottom `Aa` / Glass / PIN sheet
    .equ GLASS_GOLD_CIRCLE,     3           // Done checkmark golden pill
    .equ GLASS_INSET_CARD,      4           // Clean solid/subtle iOS inset-grouped card

// ----------------------------------------------------------------------------
//  7. Screens, Overlays, Folders & Action IDs (All <= 4095 for 12-bit imm!)
// ----------------------------------------------------------------------------
    .equ SCREEN_FOLDERS,        0
    .equ SCREEN_NOTES_LIST,     1
    .equ SCREEN_EDITOR,         2

    .equ MODAL_NONE,            0
    .equ MODAL_LIST_MORE,       1           // Top-right anchored `•••` popover on List/Folders
    .equ MODAL_EDITOR_MORE,     2           // Top-right anchored `•••` popover on Editor
    .equ MODAL_FORMAT_AA,       3           // Bottom `Aa` Typography Format Sheet
    .equ MODAL_NEW_FOLDER,      4           // "新建文件夹" input sheet
    .equ MODAL_GLASS_TUNER,     5           // Liquid Glass translucency slider sheet
    .equ MODAL_PIN_PAD,         6           // 4-digit Lock sheet
    .equ MODAL_STATS,           7           // Note insights & Markdown sheet

    .equ PIN_PURPOSE_OPEN,      1
    .equ PIN_PURPOSE_TOGGLE,    2

    .equ FOLDER_ALL_ICLOUD,     0
    .equ FOLDER_NOTES,          1
    .equ FOLDER_WORK,           2
    .equ FOLDER_PERSONAL,       3
    .equ FOLDER_TRAVEL,         4
    .equ FOLDER_QUICK,          5
    .equ FOLDER_CUSTOM_BASE,    10          // 10..17 (8 user-created folders!)
    .equ FOLDER_TAG_BASE,       50          // 50..65 (#tags)
    .equ FOLDER_TRASH,          99

    // Action IDs (1001..3899, all <= 4095)
    .equ ID_GO_FOLDERS,         1001
    .equ ID_TOGGLE_THEME,       1002
    .equ ID_TOGGLE_SORT,        1003
    .equ ID_CLEAR_SEARCH,       1004
    .equ ID_NEW_NOTE,           1005
    .equ ID_EMPTY_TRASH,        1006
    .equ ID_TOGGLE_GALLERY,     1007
    .equ ID_OPEN_MORE_MENU,     1008
    .equ ID_CLOSE_MODAL,        1009
    .equ ID_JUMP_SEARCH,        1010
    .equ ID_OPEN_NEW_FOLDER,    1011
    .equ ID_CONFIRM_NEW_FOLDER, 1012
    .equ ID_OPEN_GLASS_SHEET,   1013
    .equ ID_FOLD_ICLOUD,        1014
    .equ ID_FOLD_TAGS,          1015
    .equ ID_FOLD_PINNED,        1016
    .equ ID_FROST_CLEAR,        1023
    .equ ID_FROST_BALANCED,     1024
    .equ ID_FROST_TINTED,       1025

    .equ ID_OPEN_FOLDER_BASE,   1100        // 1100..1199
    .equ ID_OPEN_NOTE_BASE,     2000        // 2000..2063

    .equ ID_ED_BACK,            3001
    .equ ID_ED_DONE,            3002
    .equ ID_ED_PIN,             3003
    .equ ID_ED_MOVE_FOLDER,     3004
    .equ ID_ED_DELETE,          3005
    .equ ID_ED_RESTORE,         3006
    .equ ID_ED_CYCLE_PAPER,     3007        // 横线与网格: 空白 -> 横线 -> 方格 -> 点阵
    .equ ID_ED_LOCK_TOGGLE,     3008
    .equ ID_ED_OPEN_STATS,      3009
    .equ ID_ED_SHARE_MD,        3010

    .equ ID_BAR_AA,             3011        // Open `Aa` Format Sheet
    .equ ID_BAR_CHECKLIST,      3012        // Insert Checklist item
    .equ ID_BAR_TABLE,          3013        // Insert iOS 2x2 Table
    .equ ID_BAR_MATH,           3014        // Solve inline `=` Math Notes
    .equ ID_BAR_SKETCH,         3015        // Toggle live Handwriting Sketch Pad
    .equ ID_ED_UNDO,            3016
    .equ ID_ED_REDO,            3017
    .equ ID_ED_TOGGLE_CHARCNT,  3018
    .equ ID_ED_COPY,            3019

    // `Aa` Typography Sheet Options (3030..3038)
    .equ ID_AA_TITLE,           3030        // 大标题
    .equ ID_AA_HEADING,         3031        // 二级标题
    .equ ID_AA_SUBHEAD,         3032        // 副标题
    .equ ID_AA_BODY,            3033        // 正文
    .equ ID_AA_MONO,            3034        // 等宽字体
    .equ ID_AA_BULLET,          3035        // • 项目符号
    .equ ID_AA_DASH,            3036        // — 短划线列表
    .equ ID_AA_NUMBER,          3037        // 1. 编号列表
    .equ ID_AA_QUOTE,           3038        // ▍ 引用块

    // Sketch Pad Controls (3050..3056)
    .equ ID_SKETCH_PEN_BLACK,   3050
    .equ ID_SKETCH_PEN_GOLD,    3051
    .equ ID_SKETCH_PEN_BLUE,    3052
    .equ ID_SKETCH_PEN_RED,     3053
    .equ ID_SKETCH_PEN_GREEN,   3054
    .equ ID_SKETCH_CLEAR,       3055

    .equ ID_CHECK_TOGGLE_BASE,  3500        // 3500..3531
    .equ ID_PIN_DIGIT_BASE,     3700        // 3700..3709
    .equ ID_PIN_BACKSPACE,      3710

.macro STORE_SYM reg, sym
    adrp    x16, \sym
    str     \reg, [x16, :lo12:\sym]
.endm

.macro LOAD_SYM reg, sym
    adrp    x16, \sym
    ldr     \reg, [x16, :lo12:\sym]
.endm

// ============================================================================
//  MODULE A: CORE MEMORY, UTF-8 / UTF-16LE CODEC & TEXT HELPERS
// ============================================================================

    .global asm_strlen
    .type asm_strlen, %function
asm_strlen:
    mov     x1, x0
    cbz     x0, 3f
1:  ldrb    w2, [x1]
    cbz     w2, 2f
    add     x1, x1, #1
    b       1b
2:  sub     x0, x1, x0
    ret
3:  mov     x0, #0
    ret

    .type asm_memzero, %function
asm_memzero:
    cbz     x1, 2f
1:  strb    wzr, [x0], #1
    subs    x1, x1, #1
    b.ne    1b
2:  ret

    .type asm_memcpy, %function
asm_memcpy:
    cbz     x2, 2f
1:  ldrb    w3, [x1], #1
    strb    w3, [x0], #1
    subs    x2, x2, #1
    b.ne    1b
2:  ret

    .global asm_strcpy_cap
    .type asm_strcpy_cap, %function
asm_strcpy_cap:
    cbz     x2, 5f
    mov     x3, #0
    sub     x4, x2, #1
    cbz     x1, 4f
1:  cmp     x3, x4
    b.hs    2f
    ldrb    w5, [x1, x3]
    cbz     w5, 4f
    strb    w5, [x0, x3]
    add     x3, x3, #1
    b       1b
2:  ldrb    w5, [x1, x3]
    and     w6, w5, #0xC0
    cmp     w6, #0x80
    b.ne    4f
3:  cbz     x3, 4f
    sub     x3, x3, #1
    ldrb    w5, [x0, x3]
    and     w6, w5, #0xC0
    cmp     w6, #0x80
    b.eq    3b
4:  strb    wzr, [x0, x3]
    mov     x0, x3
    ret
5:  mov     x0, #0
    ret

    .global asm_strcat_cap
    .type asm_strcat_cap, %function
asm_strcat_cap:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    mov     x20, x1
    mov     x9, x2
    mov     x10, #0
1:  cmp     x10, x9
    b.hs    2f
    ldrb    w11, [x19, x10]
    cbz     w11, 3f
    add     x10, x10, #1
    b       1b
3:  add     x0, x19, x10
    mov     x1, x20
    sub     x2, x9, x10
    mov     x20, x10
    bl      asm_strcpy_cap
    add     x0, x0, x20
    b       4f
2:  mov     x0, x9
4:  ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .global asm_u32_to_dec
    .type asm_u32_to_dec, %function
asm_u32_to_dec:
    mov     w8, w0
    mov     x0, x1
    mov     w1, w8
    sub     sp, sp, #32
    mov     x2, sp
    mov     w3, #0
    mov     w4, #10
    cbnz    w1, 1f
    mov     w5, #'0'
    strb    w5, [x0]
    strb    wzr, [x0, #1]
    mov     x0, #1
    add     sp, sp, #32
    ret
1:  cbz     w1, 2f
    udiv    w5, w1, w4
    msub    w6, w5, w4, w1
    add     w6, w6, #'0'
    strb    w6, [x2, x3]
    add     w3, w3, #1
    mov     w1, w5
    b       1b
2:  mov     w5, #0
    mov     w6, w3
3:  cbz     w6, 4f
    sub     w6, w6, #1
    ldrb    w7, [x2, x6]
    strb    w7, [x0, x5]
    add     w5, w5, #1
    b       3b
4:  strb    wzr, [x0, x3]
    uxtw    x0, w3
    add     sp, sp, #32
    ret

    .global asm_strcmp_utf8
    .type asm_strcmp_utf8, %function
asm_strcmp_utf8:
1:  ldrb    w2, [x0], #1
    ldrb    w3, [x1], #1
    sub     w4, w2, #'A'
    cmp     w4, #25
    b.hi    2f
    add     w2, w2, #32
2:  sub     w4, w3, #'A'
    cmp     w4, #25
    b.hi    3f
    add     w3, w3, #32
3:  subs    w4, w2, w3
    b.ne    4f
    cbnz    w2, 1b
    mov     w0, #0
    ret
4:  mov     w0, w4
    ret

    .global asm_strcasestr_utf8
    .type asm_strcasestr_utf8, %function
asm_strcasestr_utf8:
    cbz     x1, .Lsh
    ldrb    w2, [x1]
    cbz     w2, .Lsh
    cbz     x0, .Lsm
.Lso:
    ldrb    w2, [x0]
    cbz     w2, .Lsm
    mov     x3, x0
    mov     x4, x1
.Lsi:
    ldrb    w5, [x4], #1
    cbz     w5, .Lsh
    ldrb    w6, [x3], #1
    cbz     w6, .Lsm
    sub     w7, w5, #'A'
    cmp     w7, #25
    b.hi    1f
    add     w5, w5, #32
1:  sub     w7, w6, #'A'
    cmp     w7, #25
    b.hi    2f
    add     w6, w6, #32
2:  cmp     w5, w6
    b.eq    .Lsi
    add     x0, x0, #1
    b       .Lso
.Lsh:
    mov     w0, #1
    ret
.Lsm:
    mov     w0, #0
    ret

    .global asm_count_utf8_stats
    .type asm_count_utf8_stats, %function
asm_count_utf8_stats:
    mov     w1, #0
    mov     w2, #0
    mov     w3, #0
    cbz     x0, 4f
1:  ldrb    w4, [x0], #1
    cbz     w4, 3f
    cmp     w4, #'\r'
    b.eq    1b
    cmp     w4, #'\n'
    b.ne    2f
    cbz     w3, 1b
    add     w1, w1, #1
    mov     w3, #0
    b       1b
2:  and     w5, w4, #0xC0
    cmp     w5, #0x80
    b.eq    1b
    add     w2, w2, #1
    cmp     w4, #' '
    b.eq    1b
    mov     w3, #1
    b       1b
3:  add     w1, w1, w3
4:  mov     w0, w2
    ret

    .global asm_extract_preview
    .type asm_extract_preview, %function
asm_extract_preview:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    cbz     x1, .Lep_e
1:  ldrb    w3, [x1]
    cbz     w3, .Lep_e
    cmp     w3, #' '
    b.eq    2f
    cmp     w3, #'\n'
    b.eq    2f
    cmp     w3, #'\r'
    b.eq    2f
    cmp     w3, #'\t'
    b.ne    3f
2:  add     x1, x1, #1
    b       1b
3:  mov     x4, #0
    sub     x5, x2, #1
    mov     w8, #0
4:  cmp     x4, x5
    b.hs    6f
    ldrb    w3, [x1], #1
    cbz     w3, 8f
    cmp     w3, #'\r'
    b.eq    4b
    cmp     w3, #'\n'
    b.eq    5f
    cmp     w3, #'\t'
    b.eq    5f
    cmp     w3, #' '
    b.eq    5f
    mov     w8, #0
    strb    w3, [x0, x4]
    add     x4, x4, #1
    b       4b
5:  cbnz    w8, 4b
    mov     w8, #1
    mov     w3, #' '
    strb    w3, [x0, x4]
    add     x4, x4, #1
    b       4b
6:  ldrb    w3, [x1]
    and     w6, w3, #0xC0
    cmp     w6, #0x80
    b.ne    8f
7:  cbz     x4, 8f
    sub     x4, x4, #1
    ldrb    w3, [x0, x4]
    and     w6, w3, #0xC0
    cmp     w6, #0x80
    b.eq    7b
8:  strb    wzr, [x0, x4]
    cbz     x4, .Lep_e
    ldp     x29, x30, [sp], #16
    ret
.Lep_e:
    adrp    x1, str_no_extra_text
    add     x1, x1, :lo12:str_no_extra_text
    bl      asm_strcpy_cap
    ldp     x29, x30, [sp], #16
    ret

    .global asm_utf8_to_jstring
    .type asm_utf8_to_jstring, %function
asm_utf8_to_jstring:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    adrp    x2, g_utf16_scratch
    add     x2, x2, :lo12:g_utf16_scratch
    mov     x3, #0
    mov     x4, #8180
    cbz     x1, .Lu8_f
.Lu8_l:
    cmp     x3, x4
    b.hs    .Lu8_f
    ldrb    w5, [x1], #1
    cbz     w5, .Lu8_f
    tbnz    w5, #7, .Lu8_m
    strh    w5, [x2, x3, lsl #1]
    add     x3, x3, #1
    b       .Lu8_l
.Lu8_m:
    and     w6, w5, #0xE0
    cmp     w6, #0xC0
    b.ne    1f
    ldrb    w7, [x1]
    cbz     w7, .Lu8_f
    add     x1, x1, #1
    and     w5, w5, #0x1F
    and     w7, w7, #0x3F
    orr     w8, w7, w5, lsl #6
    strh    w8, [x2, x3, lsl #1]
    add     x3, x3, #1
    b       .Lu8_l
1:  and     w6, w5, #0xF0
    cmp     w6, #0xE0
    b.ne    2f
    ldrb    w7, [x1]
    cbz     w7, .Lu8_f
    ldrb    w8, [x1, #1]
    cbz     w8, .Lu8_f
    add     x1, x1, #2
    and     w5, w5, #0x0F
    and     w7, w7, #0x3F
    and     w8, w8, #0x3F
    lsl     w5, w5, #12
    orr     w5, w5, w7, lsl #6
    orr     w8, w5, w8
    strh    w8, [x2, x3, lsl #1]
    add     x3, x3, #1
    b       .Lu8_l
2:  and     w6, w5, #0xF8
    cmp     w6, #0xF0
    b.ne    3f
    ldrb    w7, [x1]
    cbz     w7, .Lu8_f
    ldrb    w8, [x1, #1]
    cbz     w8, .Lu8_f
    ldrb    w9, [x1, #2]
    cbz     w9, .Lu8_f
    add     x1, x1, #3
    and     w5, w5, #0x07
    and     w7, w7, #0x3F
    and     w8, w8, #0x3F
    and     w9, w9, #0x3F
    lsl     w5, w5, #18
    orr     w5, w5, w7, lsl #12
    orr     w5, w5, w8, lsl #6
    orr     w5, w5, w9
    sub     w5, w5, #0x10000
    lsr     w10, w5, #10
    mov     w11, #0xD800
    add     w10, w10, w11
    and     w11, w5, #0x3FF
    mov     w12, #0xDC00
    add     w11, w11, w12
    strh    w10, [x2, x3, lsl #1]
    add     x3, x3, #1
    strh    w11, [x2, x3, lsl #1]
    add     x3, x3, #1
    b       .Lu8_l
3:  mov     w8, #0xFFFD
    strh    w8, [x2, x3, lsl #1]
    add     x3, x3, #1
    b       .Lu8_l
.Lu8_f:
    mov     x0, x19
    mov     x1, x2
    mov     w2, w3
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewString]
    blr     x9
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .global asm_jstring_to_utf8
    .type asm_jstring_to_utf8, %function
asm_jstring_to_utf8:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     x22, x3
    cbz     x22, .Lj_0
    strb    wzr, [x21]
    cbz     x20, .Lj_0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_GetStringLength]
    mov     x0, x19
    mov     x1, x20
    blr     x9
    mov     w23, w0
    cbz     w23, .Lj_0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_GetStringChars]
    mov     x0, x19
    mov     x1, x20
    mov     x2, #0
    blr     x9
    mov     x24, x0
    cbz     x24, .Lj_0
    mov     w4, #0
    mov     x5, #0
    sub     x6, x22, #1
.Lj_l:
    cmp     w4, w23
    b.hs    .Lj_r
    ldrh    w7, [x24, w4, uxtw #1]
    add     w4, w4, #1
    cmp     w7, #0x7F
    b.hi    1f
    cmp     x5, x6
    b.hs    .Lj_r
    strb    w7, [x21, x5]
    add     x5, x5, #1
    b       .Lj_l
1:  cmp     w7, #0x7FF
    b.hi    2f
    add     x8, x5, #2
    cmp     x8, x6
    b.hi    .Lj_r
    lsr     w9, w7, #6
    orr     w9, w9, #0xC0
    and     w10, w7, #0x3F
    orr     w10, w10, #0x80
    strb    w9, [x21, x5]
    add     x5, x5, #1
    strb    w10, [x21, x5]
    add     x5, x5, #1
    b       .Lj_l
2:  and     w9, w7, #0xFC00
    mov     w10, #0xD800
    cmp     w9, w10
    b.ne    3f
    cmp     w4, w23
    b.hs    3f
    ldrh    w11, [x24, w4, uxtw #1]
    and     w12, w11, #0xFC00
    mov     w13, #0xDC00
    cmp     w12, w13
    b.ne    3f
    add     x8, x5, #4
    cmp     x8, x6
    b.hi    .Lj_r
    add     w4, w4, #1
    and     w7, w7, #0x3FF
    and     w11, w11, #0x3FF
    lsl     w7, w7, #10
    orr     w7, w7, w11
    add     w7, w7, #0x10000
    lsr     w9, w7, #18
    orr     w9, w9, #0xF0
    strb    w9, [x21, x5]
    add     x5, x5, #1
    lsr     w9, w7, #12
    and     w9, w9, #0x3F
    orr     w9, w9, #0x80
    strb    w9, [x21, x5]
    add     x5, x5, #1
    lsr     w9, w7, #6
    and     w9, w9, #0x3F
    orr     w9, w9, #0x80
    strb    w9, [x21, x5]
    add     x5, x5, #1
    and     w9, w7, #0x3F
    orr     w9, w9, #0x80
    strb    w9, [x21, x5]
    add     x5, x5, #1
    b       .Lj_l
3:  add     x8, x5, #3
    cmp     x8, x6
    b.hi    .Lj_r
    lsr     w9, w7, #12
    orr     w9, w9, #0xE0
    strb    w9, [x21, x5]
    add     x5, x5, #1
    lsr     w9, w7, #6
    and     w9, w9, #0x3F
    orr     w9, w9, #0x80
    strb    w9, [x21, x5]
    add     x5, x5, #1
    and     w9, w7, #0x3F
    orr     w9, w9, #0x80
    strb    w9, [x21, x5]
    add     x5, x5, #1
    b       .Lj_l
.Lj_r:
    strb    wzr, [x21, x5]
    mov     x22, x5
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_ReleaseStringChars]
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    blr     x9
    mov     x0, x22
    b       .Lj_o
.Lj_0:
    mov     x0, #0
.Lj_o:
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

// ============================================================================
//  MODULE B: ARM64 HARDWARE FPU MATH NOTES SOLVER (`=`)
// ============================================================================

    .global asm_f64_to_str
    .type asm_f64_to_str, %function
asm_f64_to_str:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     x20, #0
    fcmp    d0, d0
    b.vs    .Lf_err
    fcmp    d0, #0.0
    b.ge    1f
    fneg    d0, d0
    mov     w9, #'-'
    strb    w9, [x19], #1
    mov     x20, #1
1:  adrp    x9, fp_const_10000
    ldr     d1, [x9, :lo12:fp_const_10000]
    adrp    x9, fp_const_half
    ldr     d2, [x9, :lo12:fp_const_half]
    fmul    d3, d0, d1
    fadd    d3, d3, d2
    fcvtzs  x21, d3
    cmp     x21, #0
    b.lt    .Lf_err
    mov     x9, #10000
    udiv    x22, x21, x9
    msub    x21, x22, x9, x21
    sub     sp, sp, #32
    mov     x10, sp
    mov     w11, #0
    mov     x12, #10
    cbnz    x22, 2f
    mov     w13, #'0'
    strb    w13, [x19], #1
    add     x20, x20, #1
    b       4f
2:  cbz     x22, 3f
    udiv    x13, x22, x12
    msub    x14, x13, x12, x22
    add     w14, w14, #'0'
    strb    w14, [x10, w11, uxtw]
    add     w11, w11, #1
    mov     x22, x13
    b       2b
3:  cbz     w11, 4f
    sub     w11, w11, #1
    ldrb    w14, [x10, w11, uxtw]
    strb    w14, [x19], #1
    add     x20, x20, #1
    b       3b
4:  add     sp, sp, #32
    cbz     x21, .Lf_end
    mov     w9, #'.'
    strb    w9, [x19], #1
    add     x20, x20, #1
    mov     w9, #1000
    udiv    w10, w21, w9
    msub    w21, w10, w9, w21
    add     w10, w10, #'0'
    strb    w10, [x19, #0]
    mov     w9, #100
    udiv    w10, w21, w9
    msub    w21, w10, w9, w21
    add     w10, w10, #'0'
    strb    w10, [x19, #1]
    mov     w9, #10
    udiv    w10, w21, w9
    msub    w21, w10, w9, w21
    add     w10, w10, #'0'
    strb    w10, [x19, #2]
    add     w10, w21, #'0'
    strb    w10, [x19, #3]
    mov     x11, #4
5:  cbz     x11, .Lf_end
    sub     x12, x11, #1
    ldrb    w10, [x19, x12]
    cmp     w10, #'0'
    b.ne    6f
    mov     x11, x12
    b       5b
6:  add     x19, x19, x11
    add     x20, x20, x11
.Lf_end:
    strb    wzr, [x19]
    mov     x0, x20
    b       .Lf_out
.Lf_err:
    mov     x0, #0
.Lf_out:
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret

    .type math_skip_ws, %function
math_skip_ws:
    ldr     x1, [x0, #0]
    ldr     x2, [x0, #8]
1:  cmp     x1, x2
    b.hs    2f
    ldrb    w3, [x1]
    cmp     w3, #' '
    b.eq    3f
    cmp     w3, #'\t'
    b.ne    2f
3:  add     x1, x1, #1
    b       1b
2:  str     x1, [x0, #0]
    ret

    .type math_parse_primary, %function
math_parse_primary:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    str     x19, [sp, #16]
    mov     x19, x0
    bl      math_skip_ws
    ldr     x1, [x19, #0]
    ldr     x2, [x19, #8]
    cmp     x1, x2
    b.hs    .Lmp_e
    ldrb    w3, [x1]
    cmp     w3, #'('
    b.ne    .Lmp_n
    add     x1, x1, #1
    str     x1, [x19, #0]
    mov     x0, x19
    bl      math_parse_expr
    mov     x0, x19
    bl      math_skip_ws
    ldr     x1, [x19, #0]
    ldr     x2, [x19, #8]
    cmp     x1, x2
    b.hs    .Lmp_e
    ldrb    w3, [x1]
    cmp     w3, #')'
    b.ne    .Lmp_e
    add     x1, x1, #1
    str     x1, [x19, #0]
    b       .Lmp_o
.Lmp_n:
    fmov    d0, xzr
    fmov    d1, #10.0
    mov     w4, #0
1:  cmp     x1, x2
    b.hs    2f
    ldrb    w3, [x1]
    cmp     w3, #','
    b.ne    11f
    cbz     w4, 2f
    add     x1, x1, #1
    b       1b
11: sub     w5, w3, #'0'
    cmp     w5, #9
    b.hi    2f
    ucvtf   d2, w5
    fmul    d0, d0, d1
    fadd    d0, d0, d2
    add     w4, w4, #1
    add     x1, x1, #1
    b       1b
2:  cmp     x1, x2
    b.hs    4f
    ldrb    w3, [x1]
    cmp     w3, #'.'
    b.ne    4f
    add     x1, x1, #1
    fmov    d3, #10.0
3:  cmp     x1, x2
    b.hs    4f
    ldrb    w3, [x1]
    sub     w5, w3, #'0'
    cmp     w5, #9
    b.hi    4f
    ucvtf   d2, w5
    fdiv    d2, d2, d3
    fadd    d0, d0, d2
    fmul    d3, d3, d1
    add     w4, w4, #1
    add     x1, x1, #1
    b       3b
4:  cbz     w4, .Lmp_e
    str     x1, [x19, #0]
    b       .Lmp_o
.Lmp_e:
    mov     w9, #1
    str     w9, [x19, #16]
    fmov    d0, xzr
.Lmp_o:
    ldr     x19, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .type math_parse_unary, %function
math_parse_unary:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    bl      math_skip_ws
    mov     w20, #0
    ldr     x1, [x19, #0]
    ldr     x2, [x19, #8]
    cmp     x1, x2
    b.hs    1f
    ldrb    w3, [x1]
    cmp     w3, #'-'
    b.ne    2f
    mov     w20, #1
    add     x1, x1, #1
    str     x1, [x19, #0]
    b       1f
2:  cmp     w3, #'+'
    b.ne    1f
    add     x1, x1, #1
    str     x1, [x19, #0]
1:  mov     x0, x19
    bl      math_parse_primary
    cbz     w20, 3f
    fneg    d0, d0
3:  str     d0, [sp, #-16]!
    mov     x0, x19
    bl      math_skip_ws
    ldr     d0, [sp], #16
    ldr     x1, [x19, #0]
    ldr     x2, [x19, #8]
    cmp     x1, x2
    b.hs    4f
    ldrb    w3, [x1]
    cmp     w3, #'%'
    b.ne    4f
    add     x1, x1, #1
    str     x1, [x19, #0]
    adrp    x9, fp_const_100
    ldr     d1, [x9, :lo12:fp_const_100]
    fdiv    d0, d0, d1
4:  ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .type math_parse_power, %function
math_parse_power:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    str     x19, [sp, #16]
    mov     x19, x0
    bl      math_parse_unary
    str     d0, [sp, #-16]!
    mov     x0, x19
    bl      math_skip_ws
    ldr     d0, [sp], #16
    ldr     x1, [x19, #0]
    ldr     x2, [x19, #8]
    cmp     x1, x2
    b.hs    4f
    ldrb    w3, [x1]
    cmp     w3, #'^'
    b.ne    4f
    add     x1, x1, #1
    str     x1, [x19, #0]
    str     d0, [sp, #-16]!
    mov     x0, x19
    bl      math_parse_unary
    fcvtzs  w4, d0
    ldr     d1, [sp], #16
    cmp     w4, #64
    b.gt    3f
    cmp     w4, #-64
    b.lt    3f
    fmov    d0, #1.0
    mov     w5, #0
    cmp     w4, #0
    b.ge    1f
    neg     w4, w4
    mov     w5, #1
1:  cbz     w4, 2f
    fmul    d0, d0, d1
    sub     w4, w4, #1
    b       1b
2:  cbz     w5, 4f
    fmov    d2, #1.0
    fdiv    d0, d2, d0
    b       4f
3:  mov     w9, #1
    str     w9, [x19, #16]
4:  ldr     x19, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .type math_parse_term, %function
math_parse_term:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    bl      math_parse_power
.Lmt_l:
    str     d0, [sp, #-16]!
    mov     x0, x19
    bl      math_skip_ws
    ldr     d0, [sp], #16
    ldr     x1, [x19, #0]
    ldr     x2, [x19, #8]
    cmp     x1, x2
    b.hs    .Lmt_o
    ldrb    w3, [x1]
    cmp     w3, #'*'
    b.ne    1f
    mov     w20, #1
    add     x1, x1, #1
    str     x1, [x19, #0]
    b       .Lmt_r
1:  cmp     w3, #'/'
    b.ne    2f
    mov     w20, #2
    add     x1, x1, #1
    str     x1, [x19, #0]
    b       .Lmt_r
2:  cmp     w3, #0xC3
    b.ne    .Lmt_o
    add     x4, x1, #1
    cmp     x4, x2
    b.hs    .Lmt_o
    ldrb    w5, [x1, #1]
    cmp     w5, #0x97
    b.ne    3f
    mov     w20, #1
    add     x1, x1, #2
    str     x1, [x19, #0]
    b       .Lmt_r
3:  cmp     w5, #0xB7
    b.ne    .Lmt_o
    mov     w20, #2
    add     x1, x1, #2
    str     x1, [x19, #0]
.Lmt_r:
    str     d0, [sp, #-16]!
    mov     x0, x19
    bl      math_parse_power
    ldr     d1, [sp], #16
    cmp     w20, #1
    b.ne    4f
    fmul    d0, d1, d0
    b       .Lmt_l
4:  fcmp    d0, #0.0
    b.ne    5f
    mov     w9, #1
    str     w9, [x19, #16]
    b       .Lmt_o
5:  fdiv    d0, d1, d0
    b       .Lmt_l
.Lmt_o:
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .type math_parse_expr, %function
math_parse_expr:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    bl      math_parse_term
.Lme_l:
    str     d0, [sp, #-16]!
    mov     x0, x19
    bl      math_skip_ws
    ldr     d0, [sp], #16
    ldr     x1, [x19, #0]
    ldr     x2, [x19, #8]
    cmp     x1, x2
    b.hs    .Lme_o
    ldrb    w3, [x1]
    cmp     w3, #'+'
    b.ne    1f
    mov     w20, #1
    add     x1, x1, #1
    str     x1, [x19, #0]
    b       .Lme_r
1:  cmp     w3, #'-'
    b.ne    .Lme_o
    mov     w20, #2
    add     x1, x1, #1
    str     x1, [x19, #0]
.Lme_r:
    str     d0, [sp, #-16]!
    mov     x0, x19
    bl      math_parse_term
    ldr     d1, [sp], #16
    cmp     w20, #1
    b.ne    2f
    fadd    d0, d1, d0
    b       .Lme_l
2:  fsub    d0, d1, d0
    b       .Lme_l
.Lme_o:
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .global math_eval_slice
    .type math_eval_slice, %function
math_eval_slice:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    mov     x2, x0
1:  cmp     x2, x1
    b.hs    4f
    ldrb    w3, [x2]
    cmp     w3, #':'
    b.ne    2f
    add     x0, x2, #1
    add     x2, x2, #1
    b       1b
2:  cmp     w3, #0xEF
    b.ne    3f
    add     x4, x2, #2
    cmp     x4, x1
    b.hs    3f
    ldrb    w5, [x2, #1]
    cmp     w5, #0xBC
    b.ne    3f
    ldrb    w5, [x2, #2]
    cmp     w5, #0x9A
    b.ne    3f
    add     x0, x2, #3
    add     x2, x2, #3
    b       1b
3:  add     x2, x2, #1
    b       1b
4:  cmp     x0, x1
    b.hs    .Lms_f
    ldrb    w3, [x0]
    sub     w4, w3, #'0'
    cmp     w4, #9
    b.ls    5f
    cmp     w3, #'('
    b.eq    5f
    cmp     w3, #'-'
    b.eq    5f
    cmp     w3, #'.'
    b.eq    5f
    add     x0, x0, #1
    b       4b
5:  str     x0, [sp, #16]
    str     x1, [sp, #24]
    str     wzr, [sp, #32]
    add     x0, sp, #16
    bl      math_parse_expr
    str     d0, [sp, #40]
    add     x0, sp, #16
    bl      math_skip_ws
    ldr     d0, [sp, #40]
    ldr     w2, [sp, #32]
    cbnz    w2, .Lms_f
    ldr     x2, [sp, #16]
    ldr     x3, [sp, #24]
    cmp     x2, x3
    b.ne    .Lms_f
    fcmp    d0, d0
    b.vs    .Lms_f
    mov     w0, #1
    ldp     x29, x30, [sp], #48
    ret
.Lms_f:
    mov     w0, #0
    ldp     x29, x30, [sp], #48
    ret

    .global asm_solve_math_notes
    .type asm_solve_math_notes, %function
asm_solve_math_notes:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    mov     x19, x0
    mov     x20, x1
    adrp    x21, g_math_out_buf
    add     x21, x21, :lo12:g_math_out_buf
    strb    wzr, [x21]
    mov     w22, #0
    mov     x23, x19
.Lsm_ln:
    ldrb    w9, [x23]
    cbz     w9, .Lsm_fin
    mov     x24, x23
1:  ldrb    w9, [x24]
    cbz     w9, 2f
    cmp     w9, #'\n'
    b.eq    2f
    add     x24, x24, #1
    b       1b
2:  mov     x25, x24
3:  cmp     x25, x23
    b.ls    .Lsm_cp
    sub     x9, x25, #1
    ldrb    w10, [x9]
    cmp     w10, #' '
    b.eq    4f
    cmp     w10, #'\t'
    b.eq    4f
    cmp     w10, #'\r'
    b.ne    5f
4:  mov     x25, x9
    b       3b
5:  sub     x9, x25, #1
    ldrb    w10, [x9]
    cmp     w10, #'='
    b.ne    .Lsm_cp
    cmp     x9, x23
    b.ls    .Lsm_cp
    sub     x11, x9, #1
    ldrb    w12, [x11]
    cmp     w12, #'='
    b.eq    .Lsm_cp
    mov     x0, x23
    mov     x1, x9
    bl      math_eval_slice
    cbz     w0, .Lsm_cp
    adrp    x0, g_num_str_buf
    add     x0, x0, :lo12:g_num_str_buf
    bl      asm_f64_to_str
    cbz     x0, .Lsm_cp
    sub     x26, x25, x23
    adrp    x0, g_line_tmp_buf
    add     x0, x0, :lo12:g_line_tmp_buf
    mov     x1, x23
    add     x2, x26, #1
    bl      asm_strcpy_cap
    mov     x0, x21
    adrp    x1, g_line_tmp_buf
    add     x1, x1, :lo12:g_line_tmp_buf
    mov     x2, x20
    bl      asm_strcat_cap
    mov     x0, x21
    adrp    x1, str_single_space
    add     x1, x1, :lo12:str_single_space
    mov     x2, x20
    bl      asm_strcat_cap
    mov     x0, x21
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    mov     x2, x20
    bl      asm_strcat_cap
    add     w22, w22, #1
    b       .Lsm_af
.Lsm_cp:
    sub     x26, x24, x23
    cbz     x26, .Lsm_af
    adrp    x0, g_line_tmp_buf
    add     x0, x0, :lo12:g_line_tmp_buf
    mov     x1, x23
    add     x2, x26, #1
    bl      asm_strcpy_cap
    mov     x0, x21
    adrp    x1, g_line_tmp_buf
    add     x1, x1, :lo12:g_line_tmp_buf
    mov     x2, x20
    bl      asm_strcat_cap
.Lsm_af:
    ldrb    w9, [x24]
    cbz     w9, .Lsm_fin
    mov     x0, x21
    adrp    x1, str_single_nl
    add     x1, x1, :lo12:str_single_nl
    mov     x2, x20
    bl      asm_strcat_cap
    add     x23, x24, #1
    b       .Lsm_ln
.Lsm_fin:
    cbz     w22, 6f
    mov     x0, x19
    mov     x1, x21
    mov     x2, x20
    bl      asm_strcpy_cap
6:  mov     w0, w22
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret

// ============================================================================
//  MODULE C: #HASHTAGS, CHECKLISTS, TABLES, UNDO RING & MARKDOWN
// ============================================================================

    .type is_tag_delim, %function
is_tag_delim:
    cmp     w0, #0x20
    b.ls    1f
    cmp     w0, #'#'
    b.eq    1f
    cmp     w0, #','
    b.eq    1f
    cmp     w0, #'.'
    b.eq    1f
    cmp     w0, #';'
    b.eq    1f
    cmp     w0, #':'
    b.eq    1f
    cmp     w0, #'!'
    b.eq    1f
    cmp     w0, #'?'
    b.eq    1f
    cmp     w0, #')'
    b.eq    1f
    cmp     w0, #'('
    b.eq    1f
    cmp     w0, #']'
    b.eq    1f
    cmp     w0, #'['
    b.eq    1f
    mov     w0, #0
    ret
1:  mov     w0, #1
    ret

    .global asm_collect_hashtags
    .type asm_collect_hashtags, %function
asm_collect_hashtags:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    str     x25, [sp, #64]
    STORE_SYM wzr, g_tag_total
    mov     w19, #0
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w20, [x9, #DB_HDR_COUNT]
.Ltg_n:
    cmp     w19, w20
    b.hs    .Ltg_d
    mov     w0, w19
    bl      db_get_note_ptr
    mov     x21, x0
    ldr     w9, [x21, #NOTE_OFF_DELETED]
    cbnz    w9, .Ltg_nx
    ldr     w9, [x21, #NOTE_OFF_LOCKED]
    cmp     w9, #2
    b.eq    .Ltg_nx
    add     x22, x21, #NOTE_OFF_BODY
.Ltg_s:
    ldrb    w9, [x22]
    cbz     w9, .Ltg_nx
    cmp     w9, #'#'
    b.ne    .Ltg_a
    add     x10, x21, #NOTE_OFF_BODY
    cmp     x22, x10
    b.eq    .Ltg_e
    ldrb    w11, [x22, #-1]
    cmp     w11, #' '
    b.ls    .Ltg_e
    b       .Ltg_a
.Ltg_e:
    adrp    x23, g_tag_tmp
    add     x23, x23, :lo12:g_tag_tmp
    mov     w10, #'#'
    strb    w10, [x23]
    mov     x24, #1
    add     x22, x22, #1
1:  cmp     x24, #28
    b.hs    2f
    ldrb    w0, [x22]
    cmp     w0, #0xEF
    b.eq    2f
    cmp     w0, #0xE3
    b.eq    2f
    mov     w25, w0
    bl      is_tag_delim
    cbnz    w0, 2f
    strb    w25, [x23, x24]
    add     x24, x24, #1
    add     x22, x22, #1
    b       1b
2:  strb    wzr, [x23, x24]
    cmp     x24, #2
    b.lo    .Ltg_s
    ldrb    w9, [x23, #1]
    sub     w9, w9, #'0'
    cmp     w9, #9
    b.ls    .Ltg_s
    LOAD_SYM w24, g_tag_total
    mov     w25, #0
3:  cmp     w25, w24
    b.hs    .Ltg_i
    adrp    x0, g_tag_table
    add     x0, x0, :lo12:g_tag_table
    uxtw    x17, w25
    add     x0, x0, x17, lsl #5
    mov     x1, x23
    bl      asm_strcmp_utf8
    cbnz    w0, 4f
    adrp    x9, g_tag_counts
    add     x9, x9, :lo12:g_tag_counts
    ldr     w10, [x9, w25, uxtw #2]
    add     w10, w10, #1
    str     w10, [x9, w25, uxtw #2]
    b       .Ltg_s
4:  add     w25, w25, #1
    b       3b
.Ltg_i:
    cmp     w24, #MAX_TAGS
    b.hs    .Ltg_s
    adrp    x0, g_tag_table
    add     x0, x0, :lo12:g_tag_table
    uxtw    x17, w24
    add     x0, x0, x17, lsl #5
    mov     x1, x23
    mov     x2, #32
    bl      asm_strcpy_cap
    adrp    x9, g_tag_counts
    add     x9, x9, :lo12:g_tag_counts
    mov     w10, #1
    str     w10, [x9, w24, uxtw #2]
    add     w24, w24, #1
    STORE_SYM w24, g_tag_total
    b       .Ltg_s
.Ltg_a:
    add     x22, x22, #1
    b       .Ltg_s
.Ltg_nx:
    add     w19, w19, #1
    b       .Ltg_n
.Ltg_d:
    LOAD_SYM w0, g_tag_total
    ldr     x25, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #80
    ret

    .global asm_note_has_tag
    .type asm_note_has_tag, %function
asm_note_has_tag:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    LOAD_SYM w9, g_tag_total
    cmp     w1, w9
    b.hs    1f
    ldr     w9, [x0, #NOTE_OFF_LOCKED]
    cmp     w9, #2
    b.eq    1f
    add     x0, x0, #NOTE_OFF_BODY
    adrp    x2, g_tag_table
    add     x2, x2, :lo12:g_tag_table
    uxtw    x17, w1
    add     x1, x2, x17, lsl #5
    bl      asm_strcasestr_utf8
    ldp     x29, x30, [sp], #16
    ret
1:  mov     w0, #0
    ldp     x29, x30, [sp], #16
    ret

    .global asm_checklist_stats
    .type asm_checklist_stats, %function
asm_checklist_stats:
    mov     w1, #0
    mov     w2, #0
    cbz     x0, .Lcs_d
.Lcs_l:
1:  ldrb    w3, [x0]
    cbz     w3, .Lcs_d
    cmp     w3, #' '
    b.eq    2f
    cmp     w3, #'\t'
    b.ne    3f
2:  add     x0, x0, #1
    b       1b
3:  cmp     w3, #0xE2
    b.ne    5f
    ldrb    w4, [x0, #1]
    cmp     w4, #0x97
    b.ne    5f
    ldrb    w5, [x0, #2]
    cmp     w5, #0x8B
    b.ne    4f
    add     w2, w2, #1
    b       5f
4:  cmp     w5, #0x8F
    b.ne    5f
    add     w2, w2, #1
    add     w1, w1, #1
5:  ldrb    w3, [x0]
    cbz     w3, .Lcs_d
    add     x0, x0, #1
    cmp     w3, #'\n'
    b.ne    5b
    b       .Lcs_l
.Lcs_d:
    mov     w0, w2
    ret

    .global asm_get_checklist_item
    .type asm_get_checklist_item, %function
asm_get_checklist_item:
    mov     w4, #0
    cbz     x0, .Lgc_0
.Lgc_l:
1:  ldrb    w5, [x0]
    cbz     w5, .Lgc_0
    cmp     w5, #' '
    b.eq    2f
    cmp     w5, #'\t'
    b.ne    3f
2:  add     x0, x0, #1
    b       1b
3:  cmp     w5, #0xE2
    b.ne    .Lgc_s
    ldrb    w6, [x0, #1]
    cmp     w6, #0x97
    b.ne    .Lgc_s
    ldrb    w7, [x0, #2]
    cmp     w7, #0x8B
    b.eq    .Lgc_h
    cmp     w7, #0x8F
    b.ne    .Lgc_s
.Lgc_h:
    cmp     w4, w1
    b.eq    .Lgc_e
    add     w4, w4, #1
.Lgc_s:
    ldrb    w5, [x0]
    cbz     w5, .Lgc_0
    add     x0, x0, #1
    cmp     w5, #'\n'
    b.ne    .Lgc_s
    b       .Lgc_l
.Lgc_e:
    mov     w8, #1
    cmp     w7, #0x8F
    csinc   w8, w8, w8, ne
    add     x0, x0, #3
    ldrb    w5, [x0]
    cmp     w5, #' '
    b.ne    4f
    add     x0, x0, #1
4:  mov     x9, #0
    sub     x10, x3, #1
5:  cmp     x9, x10
    b.hs    6f
    ldrb    w5, [x0], #1
    cbz     w5, 6f
    cmp     w5, #'\n'
    b.eq    6f
    cmp     w5, #'\r'
    b.eq    6f
    strb    w5, [x2, x9]
    add     x9, x9, #1
    b       5b
6:  strb    wzr, [x2, x9]
    mov     w0, w8
    ret
.Lgc_0:
    mov     w0, #0
    ret

    .global asm_toggle_checklist_n
    .type asm_toggle_checklist_n, %function
asm_toggle_checklist_n:
    mov     w2, #0
    cbz     x0, .Ltn_0
.Ltn_l:
1:  ldrb    w3, [x0]
    cbz     w3, .Ltn_0
    cmp     w3, #' '
    b.eq    2f
    cmp     w3, #'\t'
    b.ne    3f
2:  add     x0, x0, #1
    b       1b
3:  cmp     w3, #0xE2
    b.ne    .Ltn_s
    ldrb    w4, [x0, #1]
    cmp     w4, #0x97
    b.ne    .Ltn_s
    ldrb    w5, [x0, #2]
    cmp     w5, #0x8B
    b.eq    .Ltn_m
    cmp     w5, #0x8F
    b.ne    .Ltn_s
.Ltn_m:
    cmp     w2, w1
    b.ne    4f
    eor     w5, w5, #0x04
    strb    w5, [x0, #2]
    mov     w0, #1
    ret
4:  add     w2, w2, #1
.Ltn_s:
    ldrb    w3, [x0]
    cbz     w3, .Ltn_0
    add     x0, x0, #1
    cmp     w3, #'\n'
    b.ne    .Ltn_s
    b       .Ltn_l
.Ltn_0:
    mov     w0, #0
    ret

// Parses pipe table lines `| cellA | cellB |` in body x0:
// w1 = row_ordinal (-1 to count table rows), x2 = col0_out, x3 = col1_out, w4 = cap
    .global asm_get_table_row
    .type asm_get_table_row, %function
asm_get_table_row:
    mov     w5, #0                  // row count
    cbz     x0, .Lgtr_end
.Lgtr_ln:
    ldrb    w6, [x0]
    cbz     w6, .Lgtr_end
    cmp     w6, #'|'
    b.ne    .Lgtr_sk
    // Ignore markdown separator row `|---`
    ldrb    w7, [x0, #1]
    cmp     w7, #'-'
    b.eq    .Lgtr_sk
    cmp     w1, #0
    b.lt    1f
    cmp     w5, w1
    b.eq    .Lgtr_ext
1:  add     w5, w5, #1
.Lgtr_sk:
    ldrb    w6, [x0]
    cbz     w6, .Lgtr_end
    add     x0, x0, #1
    cmp     w6, #'\n'
    b.ne    .Lgtr_sk
    b       .Lgtr_ln

.Lgtr_ext:
    add     x0, x0, #1              // skip first '|'
2:  ldrb    w6, [x0]
    cmp     w6, #' '
    b.ne    3f
    add     x0, x0, #1
    b       2b
3:  mov     w7, #0
    sub     w8, w4, #1
4:  cmp     w7, w8
    b.hs    5f
    ldrb    w6, [x0]
    cbz     w6, 5f
    cmp     w6, #'\n'
    b.eq    5f
    cmp     w6, #'|'
    b.eq    5f
    strb    w6, [x2, w7, uxtw]
    add     w7, w7, #1
    add     x0, x0, #1
    b       4b
5:  // Trim trailing spaces of col0
6:  cbz     w7, 7f
    sub     w9, w7, #1
    ldrb    w6, [x2, w9, uxtw]
    cmp     w6, #' '
    b.ne    7f
    mov     w7, w9
    b       6b
7:  strb    wzr, [x2, w7, uxtw]
    // Advance to '|' for col1
8:  ldrb    w6, [x0]
    cbz     w6, 13f
    cmp     w6, #'\n'
    b.eq    13f
    add     x0, x0, #1
    cmp     w6, #'|'
    b.ne    8b
9:  ldrb    w6, [x0]
    cmp     w6, #' '
    b.ne    10f
    add     x0, x0, #1
    b       9b
10: mov     w7, #0
11: cmp     w7, w8
    b.hs    12f
    ldrb    w6, [x0]
    cbz     w6, 12f
    cmp     w6, #'\n'
    b.eq    12f
    cmp     w6, #'|'
    b.eq    12f
    strb    w6, [x3, w7, uxtw]
    add     w7, w7, #1
    add     x0, x0, #1
    b       11b
12: cbz     w7, 13f
    sub     w9, w7, #1
    ldrb    w6, [x3, w9, uxtw]
    cmp     w6, #' '
    b.ne    13f
    mov     w7, w9
    b       12b
13: strb    wzr, [x3, w7, uxtw]
    mov     w0, #1
    ret

.Lgtr_end:
    cmp     w1, #0
    csel    w0, w5, wzr, lt
    ret

// ----------------------------------------------------------------------------
//  8-Level Undo / Redo Ring Buffer for Current Active Note
//  Each UndoSlot = 4608 bytes (240B title + 4288B body + 4B sketch_cnt + pad)
// ----------------------------------------------------------------------------
    .equ UNDO_SLOT_SIZE,        4608
    .equ MAX_UNDO_SLOTS,        8

    .global undo_reset_for_note
    .type undo_reset_for_note, %function
undo_reset_for_note:
    STORE_SYM wzr, g_undo_count
    STORE_SYM wzr, g_undo_cursor
    ret

    .global undo_push_snapshot
    .type undo_push_snapshot, %function
undo_push_snapshot:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]

    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x19, x0                 // NoteRecord*

    LOAD_SYM w20, g_undo_cursor
    cmp     w20, #MAX_UNDO_SLOTS
    b.lo    1f
    // Shift slots 1..7 -> 0..6
    adrp    x21, g_undo_ring
    add     x21, x21, :lo12:g_undo_ring
    mov     x0, x21
    mov     x22, #UNDO_SLOT_SIZE
    add     x1, x21, x22
    mov     x2, #(UNDO_SLOT_SIZE * 7)
    bl      asm_memcpy
    mov     w20, #7
1:
    adrp    x21, g_undo_ring
    add     x21, x21, :lo12:g_undo_ring
    mov     x9, #UNDO_SLOT_SIZE
    uxtw    x10, w20
    madd    x21, x10, x9, x21

    mov     x0, x21
    add     x1, x19, #NOTE_OFF_TITLE
    mov     x2, #NOTE_TITLE_CAP
    bl      asm_memcpy

    add     x0, x21, #240
    add     x1, x19, #NOTE_OFF_BODY
    mov     x2, #NOTE_BODY_CAP
    bl      asm_memcpy

    ldr     w9, [x19, #NOTE_OFF_SKETCH_CNT]
    mov     x10, #4528
    str     w9, [x21, x10]

    add     w20, w20, #1
    STORE_SYM w20, g_undo_cursor
    STORE_SYM w20, g_undo_count

    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret

    .global undo_apply_delta
    .type undo_apply_delta, %function
undo_apply_delta:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     w22, w0                 // -1 = Undo, +1 = Redo

    LOAD_SYM w20, g_undo_cursor
    LOAD_SYM w21, g_undo_count
    cbz     w21, .Luad_0

    cmp     w22, #0
    b.gt    .Luad_redo
    // If cursor == count, push current live state first if space allows so Redo returns to it!
    cmp     w20, w21
    b.ne    1f
    cmp     w21, #MAX_UNDO_SLOTS
    b.hs    1f
    bl      undo_push_snapshot
    LOAD_SYM w20, g_undo_cursor
    sub     w20, w20, #1            // step over just-pushed current snapshot
1:  cmp     w20, #0
    b.le    .Luad_0
    sub     w20, w20, #1
    b       .Luad_restore

.Luad_redo:
    add     w9, w20, #1
    cmp     w9, w21
    b.hs    .Luad_0
    mov     w20, w9

.Luad_restore:
    STORE_SYM w20, g_undo_cursor
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x19, x0

    adrp    x21, g_undo_ring
    add     x21, x21, :lo12:g_undo_ring
    mov     x9, #UNDO_SLOT_SIZE
    uxtw    x10, w20
    madd    x21, x10, x9, x21

    add     x0, x19, #NOTE_OFF_TITLE
    mov     x1, x21
    mov     x2, #NOTE_TITLE_CAP
    bl      asm_memcpy

    add     x0, x19, #NOTE_OFF_BODY
    add     x1, x21, #240
    mov     x2, #NOTE_BODY_CAP
    bl      asm_memcpy

    mov     x10, #4528
    ldr     w9, [x21, x10]
    str     w9, [x19, #NOTE_OFF_SKETCH_CNT]

    bl      db_save
    mov     w0, #1
    b       .Luad_out
.Luad_0:
    mov     w0, #0
.Luad_out:
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret

// Markdown Builder
    .global asm_build_markdown
    .type asm_build_markdown, %function
asm_build_markdown:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    strb    wzr, [x20]
    mov     x0, x20
    adrp    x1, str_md_h1
    add     x1, x1, :lo12:str_md_h1
    mov     x2, x21
    bl      asm_strcat_cap
    add     x1, x19, #NOTE_OFF_TITLE
    ldrb    w9, [x1]
    cbnz    w9, 1f
    adrp    x1, str_untitled_note
    add     x1, x1, :lo12:str_untitled_note
1:  mov     x0, x20
    mov     x2, x21
    bl      asm_strcat_cap
    mov     x0, x20
    adrp    x1, str_double_newline
    add     x1, x1, :lo12:str_double_newline
    mov     x2, x21
    bl      asm_strcat_cap
    add     x22, x19, #NOTE_OFF_BODY
.Lmd_l:
    ldrb    w9, [x22]
    cbz     w9, .Lmd_f
    mov     x23, x22
2:  ldrb    w9, [x23]
    cbz     w9, 3f
    cmp     w9, #'\n'
    b.eq    3f
    add     x23, x23, #1
    b       2b
3:  ldrb    w9, [x22]
    cmp     w9, #0xE2
    b.ne    .Lmd_cp
    ldrb    w10, [x22, #1]
    cmp     w10, #0x97
    b.ne    .Lmd_cp
    ldrb    w11, [x22, #2]
    cmp     w11, #0x8B
    b.ne    4f
    mov     x0, x20
    adrp    x1, str_md_todo_open
    add     x1, x1, :lo12:str_md_todo_open
    mov     x2, x21
    bl      asm_strcat_cap
    add     x22, x22, #3
    ldrb    w9, [x22]
    cmp     w9, #' '
    b.ne    .Lmd_cp
    add     x22, x22, #1
    b       .Lmd_cp
4:  cmp     w11, #0x8F
    b.ne    .Lmd_cp
    mov     x0, x20
    adrp    x1, str_md_todo_done
    add     x1, x1, :lo12:str_md_todo_done
    mov     x2, x21
    bl      asm_strcat_cap
    add     x22, x22, #3
    ldrb    w9, [x22]
    cmp     w9, #' '
    b.ne    .Lmd_cp
    add     x22, x22, #1
.Lmd_cp:
    sub     x24, x23, x22
    cbz     x24, .Lmd_n
    adrp    x0, g_line_tmp_buf
    add     x0, x0, :lo12:g_line_tmp_buf
    mov     x1, x22
    add     x2, x24, #1
    bl      asm_strcpy_cap
    mov     x0, x20
    adrp    x1, g_line_tmp_buf
    add     x1, x1, :lo12:g_line_tmp_buf
    mov     x2, x21
    bl      asm_strcat_cap
.Lmd_n:
    ldrb    w9, [x23]
    cbz     w9, .Lmd_f
    mov     x0, x20
    adrp    x1, str_single_nl
    add     x1, x1, :lo12:str_single_nl
    mov     x2, x21
    bl      asm_strcat_cap
    add     x22, x23, #1
    b       .Lmd_l
.Lmd_f:
    mov     x0, x20
    bl      asm_strlen
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

// ============================================================================
//  MODULE D: SPLITMIX64 LOCK, CUSTOM FOLDERS & LINUX ARM64 SYSCALL DB v4
// ============================================================================

    .global asm_hash_pin64
    .type asm_hash_pin64, %function
asm_hash_pin64:
    movz    x1, #0x9DC5
    movk    x1, #0x811C, lsl #16
    movk    x1, #0x229C, lsl #32
    movk    x1, #0xCBF2, lsl #48
    movz    x2, #0x01B3
    movk    x2, #0x0000, lsl #16
    movk    x2, #0x0100, lsl #32
1:  ldrb    w3, [x0], #1
    cbz     w3, 2f
    eor     x1, x1, x3
    mul     x1, x1, x2
    b       1b
2:  eor     x1, x1, x1, lsr #30
    movz    x2, #0xE5B9
    movk    x2, #0x1CE4, lsl #16
    movk    x2, #0x476D, lsl #32
    movk    x2, #0xBF58, lsl #48
    mul     x1, x1, x2
    eor     x1, x1, x1, lsr #27
    movz    x2, #0x13BB
    movk    x2, #0x11EB, lsl #16
    movk    x2, #0x31DF, lsl #32
    movk    x2, #0x94D0, lsl #48
    mul     x0, x1, x2
    eor     x0, x0, x0, lsr #31
    cbnz    x0, 3f
    mov     x0, #1
3:  ret

    .global asm_cipher_xor
    .type asm_cipher_xor, %function
asm_cipher_xor:
    cbz     x1, 2f
    uxtw    x3, w3
    eor     x4, x2, x3, lsl #17
    movz    x5, #0x7C15
    movk    x5, #0x7F4A, lsl #16
    movk    x5, #0x79B9, lsl #32
    movk    x5, #0x9E37, lsl #48
    movz    x6, #0xE5B9
    movk    x6, #0x1CE4, lsl #16
    movk    x6, #0x476D, lsl #32
    movk    x6, #0xBF58, lsl #48
1:  add     x4, x4, x5
    eor     x7, x4, x4, lsr #30
    mul     x7, x7, x6
    eor     x7, x7, x7, lsr #27
    ldrb    w8, [x0]
    eor     w8, w8, w7
    strb    w8, [x0], #1
    subs    x1, x1, #1
    b.ne    1b
2:  ret

    .type sys_openat, %function
sys_openat:
    sxtw    x0, w0
    mov     x8, #SYS_openat
    svc     #0
    ret

    .type sys_close, %function
sys_close:
    sxtw    x0, w0
    mov     x8, #SYS_close
    svc     #0
    ret

    .type sys_read_exact, %function
sys_read_exact:
    mov     x9, x0
    mov     x10, x1
    mov     x11, x2
    mov     x12, #0
1:  cbz     x11, 2f
    sxtw    x0, w9
    mov     x1, x10
    mov     x2, x11
    mov     x8, #SYS_read
    svc     #0
    cmp     x0, #-4
    b.eq    1b
    cmp     x0, #0
    b.le    2f
    add     x10, x10, x0
    sub     x11, x11, x0
    add     x12, x12, x0
    b       1b
2:  mov     x0, x12
    ret

    .type sys_write_all, %function
sys_write_all:
    mov     x9, x0
    mov     x10, x1
    mov     x11, x2
    mov     x12, #0
1:  cbz     x11, 2f
    sxtw    x0, w9
    mov     x1, x10
    mov     x2, x11
    mov     x8, #SYS_write
    svc     #0
    cmp     x0, #-4
    b.eq    1b
    cmp     x0, #0
    b.le    2f
    add     x10, x10, x0
    sub     x11, x11, x0
    add     x12, x12, x0
    b       1b
2:  mov     x0, x12
    ret

    .global db_get_note_ptr
    .type db_get_note_ptr, %function
db_get_note_ptr:
    adrp    x1, g_notes_db
    add     x1, x1, :lo12:g_notes_db
    add     x1, x1, #DB_HDR_SIZE
    mov     x2, #NOTE_STRUCT_SIZE
    uxtw    x0, w0
    madd    x0, x0, x2, x1
    ret

    .global db_save
    .type db_save, %function
db_save:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]

    adrp    x1, g_db_filepath
    add     x1, x1, :lo12:g_db_filepath
    ldrb    w2, [x1]
    cbz     w2, .Lds_e
    mov     w0, #AT_FDCWD
    mov     w2, #O_WR_CREAT_TRUNC
    mov     w3, #FILE_MODE_0600
    bl      sys_openat
    cmp     x0, #0
    b.lt    .Lds_e
    mov     w19, w0

    adrp    x20, g_notes_db
    add     x20, x20, :lo12:g_notes_db
    ldr     w21, [x20, #DB_HDR_COUNT]
    mov     w9, #MAX_NOTES
    cmp     w21, w9
    csel    w21, w21, w9, ls
    str     w21, [x20, #DB_HDR_COUNT]

    mov     w0, w19
    mov     x1, x20
    mov     x2, #DB_HDR_SIZE
    bl      sys_write_all
    cmp     x0, #DB_HDR_SIZE
    b.ne    .Lds_ce

    mov     w22, #0
.Lds_lp:
    cmp     w22, w21
    b.hs    .Lds_ok
    mov     w0, w22
    bl      db_get_note_ptr
    mov     x23, x0
    ldr     w9, [x23, #NOTE_OFF_LOCKED]
    cmp     w9, #1
    b.ne    1f

    adrp    x24, g_io_record_scratch
    add     x24, x24, :lo12:g_io_record_scratch
    mov     x0, x24
    mov     x1, x23
    mov     x2, #NOTE_STRUCT_SIZE
    bl      asm_memcpy
    add     x0, x24, #NOTE_OFF_BODY
    bl      asm_strlen
    str     w0, [x24, #NOTE_OFF_CIPHER_LEN]
    str     w0, [x23, #NOTE_OFF_CIPHER_LEN]
    mov     w9, #2
    str     w9, [x24, #NOTE_OFF_LOCKED]
    mov     x1, x0
    add     x0, x24, #NOTE_OFF_BODY
    ldr     x2, [x20, #DB_HDR_PIN_HASH]
    ldr     w3, [x24, #NOTE_OFF_ID]
    bl      asm_cipher_xor

    mov     w0, w19
    mov     x1, x24
    mov     x2, #NOTE_STRUCT_SIZE
    bl      sys_write_all
    mov     x9, #NOTE_STRUCT_SIZE
    cmp     x0, x9
    b.ne    .Lds_ce
    b       2f
1:  mov     w0, w19
    mov     x1, x23
    mov     x2, #NOTE_STRUCT_SIZE
    bl      sys_write_all
    mov     x9, #NOTE_STRUCT_SIZE
    cmp     x0, x9
    b.ne    .Lds_ce
2:  add     w22, w22, #1
    b       .Lds_lp

.Lds_ok:
    mov     w0, w19
    bl      sys_close
    mov     w0, #1
    b       .Lds_o
.Lds_ce:
    mov     w0, w19
    bl      sys_close
.Lds_e:
    mov     w0, #0
.Lds_o:
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

    .global db_write_markdown_file
    .type db_write_markdown_file, %function
db_write_markdown_file:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    mov     x20, x1
    adrp    x1, g_md_filepath
    add     x1, x1, :lo12:g_md_filepath
    ldrb    w9, [x1]
    cbz     w9, 1f
    mov     w0, #AT_FDCWD
    mov     w2, #O_WR_CREAT_TRUNC
    mov     w3, #FILE_MODE_0600
    bl      sys_openat
    cmp     x0, #0
    b.lt    1f
    str     w0, [sp, #-16]!
    mov     x1, x19
    mov     x2, x20
    bl      sys_write_all
    ldr     w0, [sp], #16
    bl      sys_close
1:  ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

// Adds a new custom user folder (x0 = utf8_name) -> w0 = new folder_code (10..17) or 0
    .global db_add_custom_folder
    .type db_add_custom_folder, %function
db_add_custom_folder:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    cbz     x19, .Ldacf_0
    ldrb    w9, [x19]
    cbz     w9, .Ldacf_0

    adrp    x20, g_notes_db
    add     x20, x20, :lo12:g_notes_db
    ldr     w9, [x20, #DB_HDR_CUST_FCOUNT]
    cmp     w9, #MAX_CUSTOM_FOLDERS
    b.hs    .Ldacf_0

    add     x0, x20, #DB_HDR_CUST_FNAMES
    uxtw    x17, w9
    add     x0, x0, x17, lsl #5
    mov     x1, x19
    mov     x2, #32
    str     w9, [sp, #-16]!
    bl      asm_strcpy_cap
    ldr     w9, [sp], #16

    add     w10, w9, #1
    str     w10, [x20, #DB_HDR_CUST_FCOUNT]
    add     w19, w9, #FOLDER_CUSTOM_BASE
    bl      db_save
    mov     w0, w19
    b       .Ldacf_o
.Ldacf_0:
    mov     w0, #0
.Ldacf_o:
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

// Seeds realistic everyday iPhone Notes across Pinned, Today, Previous 7 Days, Previous 30 Days
    .global db_seed_defaults
    .type db_seed_defaults, %function
db_seed_defaults:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]

    adrp    x19, g_notes_db
    add     x19, x19, :lo12:g_notes_db
    mov     x0, x19
    mov     x1, #DB_HDR_SIZE
    bl      asm_memzero

    movz    w0, #0x5445
    movk    w0, #0x4E4F, lsl #16
    str     w0, [x19, #DB_HDR_MAGIC]
    mov     w0, #DB_VERSION
    str     w0, [x19, #DB_HDR_VERSION]
    mov     w0, #7
    str     w0, [x19, #DB_HDR_COUNT]
    mov     w0, #8
    str     w0, [x19, #DB_HDR_NEXT_ID]
    str     wzr, [x19, #DB_HDR_DARK_MODE]
    str     wzr, [x19, #DB_HDR_SORT_MODE]
    mov     w0, #68
    str     w0, [x19, #DB_HDR_GLASS_FROST]
    str     wzr, [x19, #DB_HDR_VIEW_MODE]
    str     wzr, [x19, #DB_HDR_CUST_FCOUNT]
    str     wzr, [x19, #DB_HDR_FOLD_FLAGS]

    adrp    x0, str_default_pin
    add     x0, x0, :lo12:str_default_pin
    bl      asm_hash_pin64
    str     x0, [x19, #DB_HDR_PIN_HASH]

.macro SEED_V4 idx, id, folder, pin, paper, lock, bucket, ms_lo, d_sym, t_sym, b_sym
    mov     w0, #\idx
    bl      db_get_note_ptr
    mov     x20, x0
    mov     x1, #NOTE_STRUCT_SIZE
    bl      asm_memzero
    mov     w0, #\id
    str     w0, [x20, #NOTE_OFF_ID]
    mov     w0, #\folder
    str     w0, [x20, #NOTE_OFF_FOLDER]
    mov     w0, #\pin
    str     w0, [x20, #NOTE_OFF_PINNED]
    mov     w0, #\paper
    str     w0, [x20, #NOTE_OFF_PAPER]
    mov     w0, #\lock
    str     w0, [x20, #NOTE_OFF_LOCKED]
    mov     w0, #\bucket
    str     w0, [x20, #NOTE_OFF_BUCKET]
    movz    x0, #\ms_lo
    movk    x0, #0x019B, lsl #32
    str     x0, [x20, #NOTE_OFF_UPDATED_MS]
    add     x0, x20, #NOTE_OFF_DATE_STR
    adrp    x1, \d_sym
    add     x1, x1, :lo12:\d_sym
    mov     x2, #NOTE_DATE_CAP
    bl      asm_strcpy_cap
    add     x0, x20, #NOTE_OFF_TITLE
    adrp    x1, \t_sym
    add     x1, x1, :lo12:\t_sym
    mov     x2, #NOTE_TITLE_CAP
    bl      asm_strcpy_cap
    add     x0, x20, #NOTE_OFF_BODY
    adrp    x1, \b_sym
    add     x1, x1, :lo12:\b_sym
    mov     x2, #NOTE_BODY_CAP
    bl      asm_strcpy_cap
.endm

    // Pinned (1 note), Today (2 notes), Previous 7 Days (2 notes), Previous 30 Days (1 locked note), Quick Note (1)
    SEED_V4 0, 1, FOLDER_TRAVEL,   1, 1, 0, 0, 0x1700, n0_d, n0_t, n0_b
    SEED_V4 1, 2, FOLDER_NOTES,    0, 0, 0, 0, 0x1600, n1_d, n1_t, n1_b
    SEED_V4 2, 3, FOLDER_WORK,     0, 2, 0, 0, 0x1500, n2_d, n2_t, n2_b
    SEED_V4 3, 4, FOLDER_PERSONAL, 0, 0, 0, 1, 0x1400, n3_d, n3_t, n3_b
    SEED_V4 4, 5, FOLDER_WORK,     0, 1, 0, 1, 0x1300, n4_d, n4_t, n4_b
    SEED_V4 5, 6, FOLDER_PERSONAL, 0, 0, 1, 2, 0x1200, n5_d, n5_t, n5_b
    SEED_V4 6, 7, FOLDER_QUICK,    0, 3, 0, 1, 0x1100, n6_d, n6_t, n6_b

    // Seed a pretty decorative vector signature curve on Quick Note #6!
    mov     w0, #6
    bl      db_get_note_ptr
    mov     w9, #4
    mov     x10, #NOTE_OFF_SKETCH_CNT
    str     w9, [x0, x10]
    mov     x10, #NOTE_OFF_SKETCH_DATA
    add     x10, x0, x10
    // Segment 0..3: smooth golden wave curve (x0,y0,x1,y1 in 0..1000; color=1 gold in top bits of y1)
    mov     w11, #120
    mov     w12, #620
    orr     w11, w11, w12, lsl #16
    str     w11, [x10, #0]
    mov     w11, #280
    mov     w12, #(360 | (1 << 12))
    orr     w11, w11, w12, lsl #16
    str     w11, [x10, #4]

    mov     w11, #280
    mov     w12, #360
    orr     w11, w11, w12, lsl #16
    str     w11, [x10, #8]
    mov     w11, #480
    mov     w12, #(660 | (1 << 12))
    orr     w11, w11, w12, lsl #16
    str     w11, [x10, #12]

    mov     w11, #480
    mov     w12, #660
    orr     w11, w11, w12, lsl #16
    str     w11, [x10, #16]
    mov     w11, #700
    mov     w12, #(340 | (1 << 12))
    orr     w11, w11, w12, lsl #16
    str     w11, [x10, #20]

    mov     w11, #700
    mov     w12, #340
    orr     w11, w11, w12, lsl #16
    str     w11, [x10, #24]
    mov     w11, #880
    mov     w12, #(520 | (1 << 12))
    orr     w11, w11, w12, lsl #16
    str     w11, [x10, #28]

    bl      db_save

    // Encrypt Note 5 in RAM after initial disk write so it requires PIN 2727
    mov     w0, #5
    bl      db_get_note_ptr
    mov     x20, x0
    ldr     w1, [x20, #NOTE_OFF_CIPHER_LEN]
    add     x0, x20, #NOTE_OFF_BODY
    ldr     x2, [x19, #DB_HDR_PIN_HASH]
    ldr     w3, [x20, #NOTE_OFF_ID]
    bl      asm_cipher_xor
    mov     w0, #2
    str     w0, [x20, #NOTE_OFF_LOCKED]

    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .global db_load_or_init
    .type db_load_or_init, %function
db_load_or_init:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]

    LOAD_SYM w9, g_db_loaded
    cbnz    w9, .Ldl_d
    mov     w9, #1
    STORE_SYM w9, g_db_loaded

    adrp    x1, g_db_filepath
    add     x1, x1, :lo12:g_db_filepath
    mov     w0, #AT_FDCWD
    mov     w2, #O_RDONLY
    mov     w3, #0
    bl      sys_openat
    cmp     x0, #0
    b.lt    .Ldl_s
    mov     w19, w0

    adrp    x20, g_notes_db
    add     x20, x20, :lo12:g_notes_db
    mov     w0, w19
    mov     x1, x20
    mov     x2, #DB_HDR_SIZE
    bl      sys_read_exact
    cmp     x0, #DB_HDR_SIZE
    b.ne    .Ldl_cs

    ldr     w0, [x20, #DB_HDR_MAGIC]
    movz    w1, #0x5445
    movk    w1, #0x4E4F, lsl #16
    cmp     w0, w1
    b.ne    .Ldl_cs

    ldr     w0, [x20, #DB_HDR_VERSION]
    cmp     w0, #DB_VERSION
    b.ne    .Ldl_cs

    ldr     w0, [x20, #DB_HDR_COUNT]
    cmp     w0, #MAX_NOTES
    b.hi    .Ldl_cs

    mov     x2, #NOTE_STRUCT_SIZE
    uxtw    x0, w0
    mul     x2, x0, x2
    cbz     x2, .Ldl_ok
    str     x2, [sp, #-16]!
    mov     w0, w19
    add     x1, x20, #DB_HDR_SIZE
    bl      sys_read_exact
    ldr     x9, [sp], #16
    cmp     x0, x9
    b.ne    .Ldl_cs

.Ldl_ok:
    mov     w0, w19
    bl      sys_close
    b       .Ldl_d
.Ldl_cs:
    mov     w0, w19
    bl      sys_close
.Ldl_s:
    bl      db_seed_defaults
.Ldl_d:
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .global db_note_matches_folder
    .type db_note_matches_folder, %function
db_note_matches_folder:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    ldr     w2, [x0, #NOTE_OFF_DELETED]
    cmp     w1, #FOLDER_TRASH
    b.ne    1f
    cmp     w2, #0
    cset    w0, ne
    ldp     x29, x30, [sp], #16
    ret
1:  cbnz    w2, .Lnm_0
    cmp     w1, #FOLDER_ALL_ICLOUD
    b.ne    2f
    // All iCloud includes all non-deleted notes except standalone Quick Notes (or includes all iCloud folders)
    ldr     w3, [x0, #NOTE_OFF_FOLDER]
    cmp     w3, #FOLDER_QUICK
    cset    w0, ne
    ldp     x29, x30, [sp], #16
    ret
2:  sub     w3, w1, #FOLDER_TAG_BASE
    cmp     w3, #MAX_TAGS
    b.hs    3f
    mov     w1, w3
    bl      asm_note_has_tag
    ldp     x29, x30, [sp], #16
    ret
3:  ldr     w3, [x0, #NOTE_OFF_FOLDER]
    cmp     w3, w1
    cset    w0, eq
    ldp     x29, x30, [sp], #16
    ret
.Lnm_0:
    mov     w0, #0
    ldp     x29, x30, [sp], #16
    ret

    .global db_count_folder
    .type db_count_folder, %function
db_count_folder:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     w19, w0
    mov     w20, #0
    mov     w21, #0
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w22, [x9, #DB_HDR_COUNT]
1:  cmp     w21, w22
    b.hs    2f
    mov     w0, w21
    bl      db_get_note_ptr
    mov     w1, w19
    bl      db_note_matches_folder
    add     w20, w20, w0
    add     w21, w21, #1
    b       1b
2:  mov     w0, w20
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret

// Query notes matching (w0 = folder_code, w1 = pinned_filter, w2 = bucket_filter, x3 = out_indices)
// bucket_filter: -1 = any bucket, 0 = 今天, 1 = 过去 7 天, 2 = 过去 30 天
    .global db_query_notes_v4
    .type db_query_notes_v4, %function
db_query_notes_v4:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     w19, w0                 // folder
    mov     w20, w1                 // pinned (-1/0/1)
    mov     w27, w2                 // bucket (-1/0/1/2)
    mov     x21, x3                 // out_indices
    mov     w22, #0
    mov     w23, #0
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w24, [x9, #DB_HDR_COUNT]
    ldr     w25, [x9, #DB_HDR_SORT_MODE]

.Lqv_l:
    cmp     w23, w24
    b.hs    .Lqv_s
    mov     w0, w23
    bl      db_get_note_ptr
    mov     x26, x0
    mov     w1, w19
    bl      db_note_matches_folder
    cbz     w0, .Lqv_n

    cmp     w20, #0
    b.lt    1f
    ldr     w0, [x26, #NOTE_OFF_PINNED]
    cmp     w0, #0
    cset    w0, ne
    cmp     w0, w20
    b.ne    .Lqv_n
1:  cmp     w27, #0
    b.lt    2f
    ldr     w0, [x26, #NOTE_OFF_BUCKET]
    cmp     w0, w27
    b.ne    .Lqv_n
2:  adrp    x1, g_search_query
    add     x1, x1, :lo12:g_search_query
    ldrb    w2, [x1]
    cbz     w2, .Lqv_ok
    add     x0, x26, #NOTE_OFF_TITLE
    bl      asm_strcasestr_utf8
    cbnz    w0, .Lqv_ok
    ldr     w9, [x26, #NOTE_OFF_LOCKED]
    cmp     w9, #2
    b.eq    .Lqv_n
    add     x0, x26, #NOTE_OFF_BODY
    adrp    x1, g_search_query
    add     x1, x1, :lo12:g_search_query
    bl      asm_strcasestr_utf8
    cbz     w0, .Lqv_n
.Lqv_ok:
    str     w23, [x21, w22, uxtw #2]
    add     w22, w22, #1
.Lqv_n:
    add     w23, w23, #1
    b       .Lqv_l

.Lqv_s:
    cmp     w22, #2
    b.lo    .Lqv_o
    mov     w23, #1
.Lqs_o:
    cmp     w23, w22
    b.hs    .Lqv_o
    ldr     w24, [x21, w23, uxtw #2]
    sub     w26, w23, #1
.Lqs_i:
    cmp     w26, #0
    b.lt    .Lqs_p
    ldr     w0, [x21, w26, uxtw #2]
    bl      db_get_note_ptr
    mov     x19, x0
    mov     w0, w24
    bl      db_get_note_ptr
    mov     x28, x0

    cbnz    w25, .Lqs_t
    ldr     x0, [x19, #NOTE_OFF_UPDATED_MS]
    ldr     x1, [x28, #NOTE_OFF_UPDATED_MS]
    cmp     x0, x1
    b.ge    .Lqs_p
    b       .Lqs_sh
.Lqs_t:
    add     x0, x19, #NOTE_OFF_TITLE
    add     x1, x28, #NOTE_OFF_TITLE
    bl      asm_strcmp_utf8
    cmp     w0, #0
    b.le    .Lqs_p
.Lqs_sh:
    ldr     w0, [x21, w26, uxtw #2]
    add     w1, w26, #1
    str     w0, [x21, w1, uxtw #2]
    sub     w26, w26, #1
    b       .Lqs_i
.Lqs_p:
    add     w1, w26, #1
    str     w24, [x21, w1, uxtw #2]
    add     w23, w23, #1
    b       .Lqs_o
.Lqv_o:
    mov     w0, w22
    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret

    .type folder_name_utf8, %function
folder_name_utf8:
    // Custom folders 10..17
    sub     w2, w0, #FOLDER_CUSTOM_BASE
    cmp     w2, #MAX_CUSTOM_FOLDERS
    b.hs    1f
    adrp    x0, g_notes_db
    add     x0, x0, :lo12:g_notes_db
    add     x0, x0, #DB_HDR_CUST_FNAMES
    uxtw    x17, w2
    add     x0, x0, x17, lsl #5
    ret
1:  sub     w2, w0, #FOLDER_TAG_BASE
    cmp     w2, #MAX_TAGS
    b.hs    2f
    adrp    x0, g_tag_table
    add     x0, x0, :lo12:g_tag_table
    uxtw    x17, w2
    add     x0, x0, x17, lsl #5
    ret
2:  cmp     w0, #FOLDER_ALL_ICLOUD
    b.eq    .Lfn_0
    cmp     w0, #FOLDER_WORK
    b.eq    .Lfn_2
    cmp     w0, #FOLDER_PERSONAL
    b.eq    .Lfn_3
    cmp     w0, #FOLDER_TRAVEL
    b.eq    .Lfn_4
    cmp     w0, #FOLDER_QUICK
    b.eq    .Lfn_5
    cmp     w0, #FOLDER_TRASH
    b.eq    .Lfn_99
    adrp    x0, str_folder_notes
    add     x0, x0, :lo12:str_folder_notes
    ret
.Lfn_0:
    adrp    x0, str_folder_all
    add     x0, x0, :lo12:str_folder_all
    ret
.Lfn_2:
    adrp    x0, str_folder_work
    add     x0, x0, :lo12:str_folder_work
    ret
.Lfn_3:
    adrp    x0, str_folder_personal
    add     x0, x0, :lo12:str_folder_personal
    ret
.Lfn_4:
    adrp    x0, str_folder_travel
    add     x0, x0, :lo12:str_folder_travel
    ret
.Lfn_5:
    adrp    x0, str_folder_quick
    add     x0, x0, :lo12:str_folder_quick
    ret
.Lfn_99:
    adrp    x0, str_folder_trash
    add     x0, x0, :lo12:str_folder_trash
    ret

// ============================================================================
//  MODULE E: JNI CACHE, SF-SYMBOLS VECTOR ENGINE, TILED PAPER & LIQUID GLASS
// ============================================================================

    .global theme_color
    .type theme_color, %function
theme_color:
    adrp    x1, g_notes_db
    add     x1, x1, :lo12:g_notes_db
    ldr     w2, [x1, #DB_HDR_DARK_MODE]
    and     w2, w2, #1
    lsl     w0, w0, #1
    add     w0, w0, w2
    adrp    x1, g_theme_palette
    add     x1, x1, :lo12:g_theme_palette
    ldr     w0, [x1, w0, uxtw #2]
    ret

    .global dp_to_px
    .type dp_to_px, %function
dp_to_px:
    cbz     w0, 2f
    adrp    x1, g_screen_density
    ldr     s1, [x1, :lo12:g_screen_density]
    scvtf   s0, w0
    fmul    s0, s0, s1
    cmp     w0, #0
    b.lt    1f
    fmov    s2, #0.5
    fadd    s0, s0, s2
    fcvtzs  w0, s0
    cmp     w0, #1
    mov     w1, #1
    csel    w0, w0, w1, ge
    ret
1:  fcvtzs  w0, s0
    ret
2:  mov     w0, #0
    ret

    .type jni_find_global_class, %function
jni_find_global_class:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_FindClass]
    blr     x9
    cbz     x0, 1f
    mov     x20, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewGlobalRef]
    mov     x0, x19
    mov     x1, x20
    blr     x9
    mov     x9, x0
    ldr     x10, [x19]
    ldr     x10, [x10, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x20
    mov     x20, x9
    blr     x10
    mov     x0, x20
    b       2f
1:  ldr     x9, [x19]
    ldr     x9, [x9, #JNI_ExceptionClear]
    mov     x0, x19
    blr     x9
    mov     x0, #0
2:  ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

    .type jni_get_method, %function
jni_get_method:
    ldr     x9, [x0]
    ldr     x9, [x9, #JNI_GetMethodID]
    br      x9

    .type jni_get_static_method, %function
jni_get_static_method:
    ldr     x9, [x0]
    ldr     x9, [x9, #JNI_GetStaticMethodID]
    br      x9

    .type jni_replace_global_ref, %function
jni_replace_global_ref:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    ldr     x1, [x20]
    cbz     x1, 1f
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteGlobalRef]
    mov     x0, x19
    blr     x9
    str     xzr, [x20]
1:  cbz     x21, 2f
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewGlobalRef]
    mov     x0, x19
    mov     x1, x21
    blr     x9
    str     x0, [x20]
2:  ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret

.macro CACHE_CLASS dst_sym, str_sym
    mov     x0, x19
    adrp    x1, \str_sym
    add     x1, x1, :lo12:\str_sym
    bl      jni_find_global_class
    STORE_SYM x0, \dst_sym
.endm

.macro CACHE_METHOD dst_sym, cls_sym, name_sym, sig_sym
    mov     x0, x19
    LOAD_SYM x1, \cls_sym
    adrp    x2, \name_sym
    add     x2, x2, :lo12:\name_sym
    adrp    x3, \sig_sym
    add     x3, x3, :lo12:\sig_sym
    bl      jni_get_method
    STORE_SYM x0, \dst_sym
.endm

.macro CACHE_STATIC_METHOD dst_sym, cls_sym, name_sym, sig_sym
    mov     x0, x19
    LOAD_SYM x1, \cls_sym
    adrp    x2, \name_sym
    add     x2, x2, :lo12:\name_sym
    adrp    x3, \sig_sym
    add     x3, x3, :lo12:\sig_sym
    bl      jni_get_static_method
    STORE_SYM x0, \dst_sym
.endm

.macro CACHE_STATIC_OBJ dst_sym, cls_sym, fname_sym, fsig_sym
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_GetStaticFieldID]
    mov     x0, x19
    LOAD_SYM x1, \cls_sym
    adrp    x2, \fname_sym
    add     x2, x2, :lo12:\fname_sym
    adrp    x3, \fsig_sym
    add     x3, x3, :lo12:\fsig_sym
    blr     x9
    mov     x2, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_GetStaticObjectField]
    mov     x0, x19
    LOAD_SYM x1, \cls_sym
    blr     x9
    mov     x2, x0
    mov     x0, x19
    adrp    x1, \dst_sym
    add     x1, x1, :lo12:\dst_sym
    bl      jni_replace_global_ref
.endm

    .global jni_init_once
    .type jni_init_once, %function
jni_init_once:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]

    mov     x19, x0
    mov     x20, x1

    LOAD_SYM x9, g_jni_ready
    cbnz    x9, .Ljio_m

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #128
    blr     x9

    CACHE_CLASS cls_Object,             cn_Object
    CACHE_CLASS cls_Activity,           cn_Activity
    CACHE_CLASS cls_File,               cn_File
    CACHE_CLASS cls_Resources,          cn_Resources
    CACHE_CLASS cls_DisplayMetrics,     cn_DisplayMetrics
    CACHE_CLASS cls_Window,             cn_Window
    CACHE_CLASS cls_View,               cn_View
    CACHE_CLASS cls_ViewGroup,          cn_ViewGroup
    CACHE_CLASS cls_FrameLayout,        cn_FrameLayout
    CACHE_CLASS cls_FrameLP,            cn_FrameLP
    CACHE_CLASS cls_LinearLayout,       cn_LinearLayout
    CACHE_CLASS cls_LayoutParams,       cn_LayoutParams
    CACHE_CLASS cls_ScrollView,         cn_ScrollView
    CACHE_CLASS cls_HScrollView,        cn_HScrollView
    CACHE_CLASS cls_TextView,           cn_TextView
    CACHE_CLASS cls_EditText,           cn_EditText
    CACHE_CLASS cls_ImageView,          cn_ImageView
    CACHE_CLASS cls_ScaleType,          cn_ScaleType
    CACHE_CLASS cls_SeekBar,            cn_SeekBar
    CACHE_CLASS cls_Bitmap,             cn_Bitmap
    CACHE_CLASS cls_BmpConfig,          cn_BmpConfig
    CACHE_CLASS cls_Canvas,             cn_Canvas
    CACHE_CLASS cls_Paint,              cn_Paint
    CACHE_CLASS cls_PaintStyle,         cn_PaintStyle
    CACHE_CLASS cls_PaintCap,           cn_PaintCap
    CACHE_CLASS cls_PaintJoin,          cn_PaintJoin
    CACHE_CLASS cls_BitmapDrawable,     cn_BitmapDrawable
    CACHE_CLASS cls_TileMode,           cn_TileMode
    CACHE_CLASS cls_Drawable,           cn_Drawable
    CACHE_CLASS cls_GradientDrawable,   cn_GradientDrawable
    CACHE_CLASS cls_GDOrient,           cn_GDOrient
    CACHE_CLASS cls_LayerDrawable,      cn_LayerDrawable
    CACHE_CLASS cls_Typeface,           cn_Typeface
    CACHE_CLASS cls_TruncateAt,         cn_TruncateAt
    CACHE_CLASS cls_Toast,              cn_Toast
    CACHE_CLASS cls_ClipboardManager,   cn_ClipboardManager
    CACHE_CLASS cls_ClipData,           cn_ClipData
    CACHE_CLASS cls_IMM,                cn_IMM
    CACHE_CLASS cls_Intent,             cn_Intent
    CACHE_CLASS cls_System,             cn_System
    CACHE_CLASS cls_Date,               cn_Date
    CACHE_CLASS cls_SimpleDateFormat,   cn_SimpleDateFormat
    CACHE_CLASS cls_SearchWatcher,      cn_SearchWatcher
    CACHE_CLASS cls_GlassSeekListener,  cn_GlassSeekListener
    CACHE_CLASS cls_SketchTouchListener,cn_SketchTouchListener

    // Methods
    CACHE_METHOD mid_Object_toString,       cls_Object,         mn_toString,            ms_ret_String
    CACHE_METHOD mid_Act_getFilesDir,       cls_Activity,       mn_getFilesDir,         ms_ret_File
    CACHE_METHOD mid_Act_getResources,      cls_Activity,       mn_getResources,        ms_ret_Resources
    CACHE_METHOD mid_Act_getWindow,         cls_Activity,       mn_getWindow,           ms_ret_Window
    CACHE_METHOD mid_Act_setContentView,    cls_Activity,       mn_setContentView,      ms_View_V
    CACHE_METHOD mid_Act_getSystemService,  cls_Activity,       mn_getSystemService,    ms_String_Object
    CACHE_METHOD mid_Act_startActivity,     cls_Activity,       mn_startActivity,       ms_Intent_V

    CACHE_METHOD mid_File_getAbsPath,       cls_File,           mn_getAbsolutePath,     ms_ret_String
    CACHE_METHOD mid_Res_getDisplayMetrics, cls_Resources,      mn_getDisplayMetrics,   ms_ret_DM

    CACHE_METHOD mid_Win_setStatusBarColor, cls_Window,         mn_setStatusBarColor,   ms_I_V
    CACHE_METHOD mid_Win_setNavBarColor,    cls_Window,         mn_setNavBarColor,      ms_I_V
    CACHE_METHOD mid_Win_getDecorView,      cls_Window,         mn_getDecorView,        ms_ret_View

    CACHE_METHOD mid_View_init,             cls_View,           mn_init,                ms_Context_V
    CACHE_METHOD mid_View_setBgColor,       cls_View,           mn_setBackgroundColor,  ms_I_V
    CACHE_METHOD mid_View_setBackground,    cls_View,           mn_setBackground,       ms_Drawable_V
    CACHE_METHOD mid_View_setPadding,       cls_View,           mn_setPadding,          ms_IIII_V
    CACHE_METHOD mid_View_setId,            cls_View,           mn_setId,               ms_I_V
    CACHE_METHOD mid_View_setOnClick,       cls_View,           mn_setOnClickListener,  ms_OnClick_V
    CACHE_METHOD mid_View_setOnTouch,       cls_View,           mn_setOnTouchListener,  ms_OnTouch_V
    CACHE_METHOD mid_View_setSysUiVis,      cls_View,           mn_setSystemUiVis,      ms_I_V
    CACHE_METHOD mid_View_getWindowToken,   cls_View,           mn_getWindowToken,      ms_ret_IBinder
    CACHE_METHOD mid_View_setMinHeight,     cls_View,           mn_setMinimumHeight,    ms_I_V
    CACHE_METHOD mid_View_setElevation,     cls_View,           mn_setElevation,        ms_F_V
    CACHE_METHOD mid_View_invalidate,       cls_View,           mn_invalidate,          ms_V_V

    CACHE_METHOD mid_VG_addView,            cls_ViewGroup,      mn_addView,             ms_View_V
    CACHE_METHOD mid_VG_addViewLP,          cls_ViewGroup,      mn_addView,             ms_ViewLP_V
    CACHE_METHOD mid_VG_removeAllViews,     cls_ViewGroup,      mn_removeAllViews,      ms_V_V

    CACHE_METHOD mid_FL_init,               cls_FrameLayout,    mn_init,                ms_Context_V
    CACHE_METHOD mid_FLP_init3,             cls_FrameLP,        mn_init,                ms_III_V
    CACHE_METHOD mid_FLP_setMargins,        cls_FrameLP,        mn_setMargins,          ms_IIII_V

    CACHE_METHOD mid_LL_init,               cls_LinearLayout,   mn_init,                ms_Context_V
    CACHE_METHOD mid_LL_setOrientation,     cls_LinearLayout,   mn_setOrientation,      ms_I_V
    CACHE_METHOD mid_LL_setGravity,         cls_LinearLayout,   mn_setGravity,          ms_I_V

    CACHE_METHOD mid_LP_init2,              cls_LayoutParams,   mn_init,                ms_II_V
    CACHE_METHOD mid_LP_init3,              cls_LayoutParams,   mn_init,                ms_IIF_V
    CACHE_METHOD mid_LP_setMargins,         cls_LayoutParams,   mn_setMargins,          ms_IIII_V

    CACHE_METHOD mid_SV_init,               cls_ScrollView,     mn_init,                ms_Context_V
    CACHE_METHOD mid_SV_setFillViewport,    cls_ScrollView,     mn_setFillViewport,     ms_Z_V
    CACHE_METHOD mid_SV_setVScrollBar,      cls_ScrollView,     mn_setVScrollBar,       ms_Z_V

    CACHE_METHOD mid_HSV_init,              cls_HScrollView,    mn_init,                ms_Context_V
    CACHE_METHOD mid_HSV_setHScrollBar,     cls_HScrollView,    mn_setHScrollBar,       ms_Z_V

    CACHE_METHOD mid_TV_init,               cls_TextView,       mn_init,                ms_Context_V
    CACHE_METHOD mid_TV_setText,            cls_TextView,       mn_setText,             ms_CharSeq_V
    CACHE_METHOD mid_TV_getText,            cls_TextView,       mn_getText,             ms_ret_CharSeq
    CACHE_METHOD mid_TV_setTextColor,       cls_TextView,       mn_setTextColor,        ms_I_V
    CACHE_METHOD mid_TV_setTextSize,        cls_TextView,       mn_setTextSize,         ms_F_V
    CACHE_METHOD mid_TV_setTypeface,        cls_TextView,       mn_setTypeface,         ms_TypefaceI_V
    CACHE_METHOD mid_TV_setGravity,         cls_TextView,       mn_setGravity,          ms_I_V
    CACHE_METHOD mid_TV_setSingleLine,      cls_TextView,       mn_setSingleLine,       ms_Z_V
    CACHE_METHOD mid_TV_setMaxLines,        cls_TextView,       mn_setMaxLines,         ms_I_V
    CACHE_METHOD mid_TV_setEllipsize,       cls_TextView,       mn_setEllipsize,        ms_Trunc_V
    CACHE_METHOD mid_TV_setLineSpacing,     cls_TextView,       mn_setLineSpacing,      ms_FF_V
    CACHE_METHOD mid_TV_setHint,            cls_TextView,       mn_setHint,             ms_CharSeq_V
    CACHE_METHOD mid_TV_setHintColor,       cls_TextView,       mn_setHintTextColor,    ms_I_V
    CACHE_METHOD mid_TV_addTextWatcher,     cls_TextView,       mn_addTextListener,     ms_Watcher_V

    CACHE_METHOD mid_ET_init,               cls_EditText,       mn_init,                ms_Context_V
    CACHE_METHOD mid_ET_setSelection,       cls_EditText,       mn_setSelection,        ms_I_V

    CACHE_METHOD mid_IV_init,               cls_ImageView,      mn_init,                ms_Context_V
    CACHE_METHOD mid_IV_setBitmap,          cls_ImageView,      mn_setImageBitmap,      ms_Bmp_V
    CACHE_METHOD mid_IV_setScaleType,       cls_ImageView,      mn_setScaleType,        ms_Scale_V

    CACHE_METHOD mid_SB_init,               cls_SeekBar,        mn_init,                ms_Context_V
    CACHE_METHOD mid_SB_setMax,             cls_SeekBar,        mn_setMax,              ms_I_V
    CACHE_METHOD mid_SB_setProgress,        cls_SeekBar,        mn_setProgress,         ms_I_V
    CACHE_METHOD mid_SB_setListener,        cls_SeekBar,        mn_setSeekListener,     ms_SeekLis_V

    CACHE_STATIC_METHOD mid_Bmp_create,     cls_Bitmap,         mn_createBitmap,        ms_BmpCreate
    CACHE_METHOD mid_Bmp_eraseColor,        cls_Bitmap,         mn_eraseColor,          ms_I_V

    CACHE_METHOD mid_Canvas_init,           cls_Canvas,         mn_init,                ms_Bmp_V
    CACHE_METHOD mid_Canvas_drawLine,       cls_Canvas,         mn_drawLine,            ms_FFFFPaint_V
    CACHE_METHOD mid_Canvas_drawCircle,     cls_Canvas,         mn_drawCircle,          ms_FFFPaint_V
    CACHE_METHOD mid_Canvas_drawRRect,      cls_Canvas,         mn_drawRoundRect,       ms_6FPaint_V

    CACHE_METHOD mid_Paint_init,            cls_Paint,          mn_init,                ms_I_V
    CACHE_METHOD mid_Paint_setColor,        cls_Paint,          mn_setColor,            ms_I_V
    CACHE_METHOD mid_Paint_setStyle,        cls_Paint,          mn_setStyle,            ms_PStyle_V
    CACHE_METHOD mid_Paint_setStrokeW,      cls_Paint,          mn_setStrokeWidth,      ms_F_V
    CACHE_METHOD mid_Paint_setCap,          cls_Paint,          mn_setStrokeCap,        ms_PCap_V
    CACHE_METHOD mid_Paint_setJoin,         cls_Paint,          mn_setStrokeJoin,       ms_PJoin_V

    CACHE_METHOD mid_BD_init,               cls_BitmapDrawable, mn_init,                ms_ResBmp_V
    CACHE_METHOD mid_BD_setTileXY,          cls_BitmapDrawable, mn_setTileModeXY,       ms_Tile2_V

    CACHE_METHOD mid_GD_initColors,         cls_GradientDrawable, mn_init,              ms_OrientInts_V
    CACHE_METHOD mid_GD_setCornerRadius,    cls_GradientDrawable, mn_setCornerRadius,   ms_F_V

    CACHE_METHOD mid_LD_init,               cls_LayerDrawable,  mn_init,                ms_DrawArr_V
    CACHE_METHOD mid_LD_setInset,           cls_LayerDrawable,  mn_setLayerInset,       ms_IIIII_V

    CACHE_STATIC_METHOD mid_Toast_makeText, cls_Toast,          mn_makeText,            ms_Toast_make
    CACHE_METHOD mid_Toast_show,            cls_Toast,          mn_show,                ms_V_V
    CACHE_STATIC_METHOD mid_Clip_newPlain,  cls_ClipData,       mn_newPlainText,        ms_Clip_new
    CACHE_METHOD mid_CM_setPrimaryClip,     cls_ClipboardManager, mn_setPrimaryClip,    ms_Clip_set
    CACHE_METHOD mid_IMM_hideSoftInput,     cls_IMM,            mn_hideSoftInput,       ms_IBinderI_Z

    CACHE_METHOD mid_Intent_init,           cls_Intent,         mn_init,                ms_String_V
    CACHE_METHOD mid_Intent_setType,        cls_Intent,         mn_setType,             ms_String_Intent
    CACHE_METHOD mid_Intent_putExtra,       cls_Intent,         mn_putExtra,            ms_SS_Intent
    CACHE_STATIC_METHOD mid_Intent_chooser, cls_Intent,         mn_createChooser,       ms_Chooser

    CACHE_STATIC_METHOD mid_Sys_curTimeMs,  cls_System,         mn_currentTimeMillis,   ms_ret_J
    CACHE_METHOD mid_Date_init,             cls_Date,           mn_init,                ms_J_V
    CACHE_METHOD mid_SDF_init,              cls_SimpleDateFormat, mn_init,              ms_String_V
    CACHE_METHOD mid_SDF_format,            cls_SimpleDateFormat, mn_format,            ms_Date_String

    LOAD_SYM x1, cls_SearchWatcher
    cbz     x1, 1f
    mov     x0, x19
    adrp    x2, mn_init
    add     x2, x2, :lo12:mn_init
    adrp    x3, ms_Activity_V
    add     x3, x3, :lo12:ms_Activity_V
    bl      jni_get_method
    STORE_SYM x0, mid_SW_init
1:  LOAD_SYM x1, cls_GlassSeekListener
    cbz     x1, 2f
    mov     x0, x19
    adrp    x2, mn_init
    add     x2, x2, :lo12:mn_init
    adrp    x3, ms_Activity_V
    add     x3, x3, :lo12:ms_Activity_V
    bl      jni_get_method
    STORE_SYM x0, mid_GSL_init
2:  LOAD_SYM x1, cls_SketchTouchListener
    cbz     x1, 3f
    mov     x0, x19
    adrp    x2, mn_init
    add     x2, x2, :lo12:mn_init
    adrp    x3, ms_Activity_V
    add     x3, x3, :lo12:ms_Activity_V
    bl      jni_get_method
    STORE_SYM x0, mid_STL_init
3:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_GetFieldID]
    mov     x0, x19
    LOAD_SYM x1, cls_DisplayMetrics
    adrp    x2, fn_density
    add     x2, x2, :lo12:fn_density
    adrp    x3, fs_F
    add     x3, x3, :lo12:fs_F
    blr     x9
    STORE_SYM x0, fid_DM_density

    CACHE_STATIC_OBJ obj_Typeface_BOLD, cls_Typeface,   fn_DEFAULT_BOLD, fs_Typeface
    CACHE_STATIC_OBJ obj_Typeface_NORM, cls_Typeface,   fn_DEFAULT,      fs_Typeface
    CACHE_STATIC_OBJ obj_Typeface_MONO, cls_Typeface,   fn_MONOSPACE,    fs_Typeface
    CACHE_STATIC_OBJ obj_Truncate_END,  cls_TruncateAt, fn_END,          fs_TruncateAt
    CACHE_STATIC_OBJ obj_Orient_TL_BR,  cls_GDOrient,   fn_TL_BR,        fs_GDOrient
    CACHE_STATIC_OBJ obj_Orient_TOP_BOT,cls_GDOrient,   fn_TOP_BOTTOM,   fs_GDOrient
    CACHE_STATIC_OBJ obj_ARGB_8888,     cls_BmpConfig,  fn_ARGB_8888,    fs_BmpConfig
    CACHE_STATIC_OBJ obj_Style_STROKE,  cls_PaintStyle, fn_STROKE,       fs_PaintStyle
    CACHE_STATIC_OBJ obj_Style_FILL,    cls_PaintStyle, fn_FILL,         fs_PaintStyle
    CACHE_STATIC_OBJ obj_Cap_ROUND,     cls_PaintCap,   fn_ROUND,        fs_PaintCap
    CACHE_STATIC_OBJ obj_Join_ROUND,    cls_PaintJoin,  fn_ROUND,        fs_PaintJoin
    CACHE_STATIC_OBJ obj_Tile_REPEAT,   cls_TileMode,   fn_REPEAT,       fs_TileMode
    CACHE_STATIC_OBJ obj_Scale_FIT,     cls_ScaleType,  fn_FIT_CENTER,   fs_ScaleType

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
    mov     x9, #1
    STORE_SYM x9, g_jni_ready

.Ljio_m:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #32
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_getResources
    mov     x3, #0
    blr     x9
    cbz     x0, .Ljio_f
    mov     x21, x0
    mov     x0, x19
    adrp    x1, g_resources_ref
    add     x1, x1, :lo12:g_resources_ref
    mov     x2, x21
    bl      jni_replace_global_ref

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x21
    LOAD_SYM x2, mid_Res_getDisplayMetrics
    mov     x3, #0
    blr     x9
    cbz     x0, .Ljio_f
    mov     x1, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_GetFloatField]
    mov     x0, x19
    LOAD_SYM x2, fid_DM_density
    blr     x9
    adrp    x9, g_screen_density
    str     s0, [x9, :lo12:g_screen_density]

.Ljio_f:
    adrp    x9, g_db_filepath
    add     x9, x9, :lo12:g_db_filepath
    ldrb    w10, [x9]
    cbnz    w10, .Ljio_p
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_getFilesDir
    mov     x3, #0
    blr     x9
    cbz     x0, .Ljio_p
    mov     x1, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    LOAD_SYM x2, mid_File_getAbsPath
    mov     x3, #0
    blr     x9
    cbz     x0, .Ljio_p
    mov     x1, x0
    mov     x0, x19
    adrp    x2, g_db_filepath
    add     x2, x2, :lo12:g_db_filepath
    mov     x3, #460
    bl      asm_jstring_to_utf8

    adrp    x0, g_md_filepath
    add     x0, x0, :lo12:g_md_filepath
    adrp    x1, g_db_filepath
    add     x1, x1, :lo12:g_db_filepath
    mov     x2, #460
    bl      asm_strcpy_cap

    adrp    x0, g_db_filepath
    add     x0, x0, :lo12:g_db_filepath
    adrp    x1, str_db_filename
    add     x1, x1, :lo12:str_db_filename
    mov     x2, #512
    bl      asm_strcat_cap

    adrp    x0, g_md_filepath
    add     x0, x0, :lo12:g_md_filepath
    adrp    x1, str_md_filename
    add     x1, x1, :lo12:str_md_filename
    mov     x2, #512
    bl      asm_strcat_cap

.Ljio_p:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
    bl      db_load_or_init
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret

// ============================================================================
//  SF-SYMBOLS ANTI-ALIASED VECTOR DRAWING ENGINE (64x64 Supersampled Canvas)
// ============================================================================

// cvs_line(x0=env, x1=canvas, x2=paint, w3=x0, w4=y0, w5=x1, w6=y1)
    .type cvs_line, %function
cvs_line:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    scvtf   s0, w3
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #16]
    scvtf   s0, w4
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #24]
    scvtf   s0, w5
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #32]
    scvtf   s0, w6
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #40]
    str     x2, [sp, #48]
    ldr     x9, [x0]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    LOAD_SYM x2, mid_Canvas_drawLine
    add     x3, sp, #16
    blr     x9
    ldp     x29, x30, [sp], #64
    ret

// cvs_circle(x0=env, x1=canvas, x2=paint, w3=cx, w4=cy, w5=r)
    .type cvs_circle, %function
cvs_circle:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    scvtf   s0, w3
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #16]
    scvtf   s0, w4
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #24]
    scvtf   s0, w5
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #32]
    str     x2, [sp, #40]
    ldr     x9, [x0]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    LOAD_SYM x2, mid_Canvas_drawCircle
    add     x3, sp, #16
    blr     x9
    ldp     x29, x30, [sp], #48
    ret

// cvs_rrect(x0=env, x1=canvas, x2=paint, w3=l, w4=t, w5=r, w6=b, w7=rad)
    .type cvs_rrect, %function
cvs_rrect:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    scvtf   s0, w3
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #16]
    scvtf   s0, w4
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #24]
    scvtf   s0, w5
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #32]
    scvtf   s0, w6
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #40]
    scvtf   s0, w7
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #48]
    str     x9, [sp, #56]
    str     x2, [sp, #64]
    ldr     x9, [x0]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    LOAD_SYM x2, mid_Canvas_drawRRect
    add     x3, sp, #16
    blr     x9
    ldp     x29, x30, [sp], #80
    ret

// Helper macro to invoke cvs_line concisely inside sf_make_icon_view
.macro VLINE x0i, y0i, x1i, y1i
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #\x0i
    mov     w4, #\y0i
    mov     w5, #\x1i
    mov     w6, #\y1i
    bl      cvs_line
.endm

// sf_make_icon_view(x0=env, x1=ctx, w2=sf_id, w3=color_argb, w4=size_dp) -> x0=ImageView
    .global sf_make_icon_view
    .type sf_make_icon_view, %function
sf_make_icon_view:
    stp     x29, x30, [sp, #-128]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0                 // env
    mov     x20, x1                 // ctx
    mov     w21, w2                 // sf_id
    mov     w22, w3                 // color_argb
    mov     w23, w4                 // size_dp

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #24
    blr     x9

    // bmp = Bitmap.createBitmap(64, 64, ARGB_8888)
    mov     x9, #64
    LOAD_SYM x10, obj_ARGB_8888
    str     x9,  [sp, #96]
    str     x9,  [sp, #104]
    str     x10, [sp, #112]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallStaticObjectMethodA]
    mov     x0, x19
    LOAD_SYM x1, cls_Bitmap
    LOAD_SYM x2, mid_Bmp_create
    add     x3, sp, #96
    blr     x9
    mov     x24, x0                 // bmp

    // canvas = new Canvas(bmp)
    str     x24, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_Canvas
    LOAD_SYM x2, mid_Canvas_init
    add     x3, sp, #96
    blr     x9
    mov     x25, x0                 // canvas

    // paint = new Paint(ANTI_ALIAS_FLAG = 1)
    mov     x9, #1
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_Paint
    LOAD_SYM x2, mid_Paint_init
    add     x3, sp, #96
    blr     x9
    mov     x26, x0                 // paint

    sxtw    x9, w22
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setColor
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x9, obj_Style_STROKE
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setStyle
    add     x3, sp, #96
    blr     x9

    // Default stroke width = 4.6f on 64x64 (~1.65dp crisp SF Symbol medium weight)
    movz    w9, #0x3333
    movk    w9, #0x4093, lsl #16    // 4.6f
    uxtw    x9, w9
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setStrokeW
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x9, obj_Cap_ROUND
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setCap
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x9, obj_Join_ROUND
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setJoin
    add     x3, sp, #96
    blr     x9

    // Dispatch vector glyph geometry
    cmp     w21, #SF_FOLDER
    b.eq    .Lsf_folder
    cmp     w21, #SF_QUICKNOTE
    b.eq    .Lsf_quicknote
    cmp     w21, #SF_CHEVRON_LEFT
    b.eq    .Lsf_chev_l
    cmp     w21, #SF_CHEVRON_RIGHT
    b.eq    .Lsf_chev_r
    cmp     w21, #SF_CHEVRON_DOWN
    b.eq    .Lsf_chev_d
    cmp     w21, #SF_COMPOSE
    b.eq    .Lsf_compose
    cmp     w21, #SF_NEW_FOLDER
    b.eq    .Lsf_new_folder
    cmp     w21, #SF_ELLIPSIS_CIRCLE
    b.eq    .Lsf_ellipsis
    cmp     w21, #SF_SHARE
    b.eq    .Lsf_share
    cmp     w21, #SF_SEARCH
    b.eq    .Lsf_search
    cmp     w21, #SF_CHECKLIST
    b.eq    .Lsf_checklist
    cmp     w21, #SF_CHECK_EMPTY
    b.eq    .Lsf_chk_empty
    cmp     w21, #SF_CHECK_FILLED
    b.eq    .Lsf_chk_filled
    cmp     w21, #SF_TABLE
    b.eq    .Lsf_table
    cmp     w21, #SF_SKETCH
    b.eq    .Lsf_sketch
    cmp     w21, #SF_PIN
    b.eq    .Lsf_pin
    cmp     w21, #SF_LOCK
    b.eq    .Lsf_lock
    cmp     w21, #SF_TRASH
    b.eq    .Lsf_trash
    cmp     w21, #SF_UNDO
    b.eq    .Lsf_undo
    cmp     w21, #SF_REDO
    b.eq    .Lsf_redo
    cmp     w21, #SF_GALLERY
    b.eq    .Lsf_gallery
    cmp     w21, #SF_CHECKMARK
    b.eq    .Lsf_checkmark
    b       .Lsf_lines

.Lsf_folder:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #8
    mov     w4, #21
    mov     w5, #56
    mov     w6, #51
    mov     w7, #6
    bl      cvs_rrect
    VLINE   8, 23, 10, 15
    VLINE   10, 15, 25, 15
    VLINE   25, 15, 30, 21
    b       .Lsf_wrap_iv

.Lsf_quicknote:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #11
    mov     w4, #13
    mov     w5, #53
    mov     w6, #51
    mov     w7, #9
    bl      cvs_rrect
    VLINE   37, 51, 53, 35
    b       .Lsf_wrap_iv

.Lsf_chev_l:
    VLINE   40, 13, 21, 32
    VLINE   21, 32, 40, 51
    b       .Lsf_wrap_iv

.Lsf_chev_r:
    VLINE   25, 18, 39, 32
    VLINE   39, 32, 25, 46
    b       .Lsf_wrap_iv

.Lsf_chev_d:
    VLINE   18, 25, 32, 39
    VLINE   32, 39, 46, 25
    b       .Lsf_wrap_iv

.Lsf_compose:
    // square.and.pencil
    VLINE   33, 14, 15, 14
    VLINE   15, 14, 12, 17
    VLINE   12, 17, 12, 49
    VLINE   12, 49, 15, 52
    VLINE   15, 52, 47, 52
    VLINE   47, 52, 50, 49
    VLINE   50, 49, 50, 31
    VLINE   28, 36, 52, 12
    VLINE   28, 36, 25, 39
    b       .Lsf_wrap_iv

.Lsf_new_folder:
    VLINE   8, 20, 8, 48
    VLINE   8, 48, 36, 48
    VLINE   8, 20, 22, 20
    VLINE   22, 20, 27, 25
    VLINE   27, 25, 52, 25
    VLINE   52, 25, 52, 33
    VLINE   48, 38, 48, 54
    VLINE   40, 46, 56, 46
    b       .Lsf_wrap_iv

.Lsf_ellipsis:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #32
    mov     w4, #32
    mov     w5, #23
    bl      cvs_circle
    LOAD_SYM x9, obj_Style_FILL
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setStyle
    add     x3, sp, #96
    blr     x9
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #21
    mov     w4, #32
    mov     w5, #3
    bl      cvs_circle
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #32
    mov     w4, #32
    mov     w5, #3
    bl      cvs_circle
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #43
    mov     w4, #32
    mov     w5, #3
    bl      cvs_circle
    b       .Lsf_wrap_iv

.Lsf_share:
    VLINE   21, 26, 15, 26
    VLINE   15, 26, 15, 52
    VLINE   15, 52, 49, 52
    VLINE   49, 52, 49, 26
    VLINE   49, 26, 43, 26
    VLINE   32, 39, 32, 11
    VLINE   23, 20, 32, 11
    VLINE   32, 11, 41, 20
    b       .Lsf_wrap_iv

.Lsf_search:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #28
    mov     w4, #28
    mov     w5, #15
    bl      cvs_circle
    VLINE   39, 39, 52, 52
    b       .Lsf_wrap_iv

.Lsf_checklist:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #32
    mov     w4, #32
    mov     w5, #22
    bl      cvs_circle
    VLINE   22, 33, 29, 40
    VLINE   29, 40, 43, 25
    b       .Lsf_wrap_iv

.Lsf_chk_empty:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #32
    mov     w4, #32
    mov     w5, #21
    bl      cvs_circle
    b       .Lsf_wrap_iv

.Lsf_chk_filled:
    LOAD_SYM x9, obj_Style_FILL
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setStyle
    add     x3, sp, #96
    blr     x9
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #32
    mov     w4, #32
    mov     w5, #22
    bl      cvs_circle
    // Crisp white/dark inner checkmark
    LOAD_SYM x9, obj_Style_STROKE
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setStyle
    add     x3, sp, #96
    blr     x9
    mov     w0, #THEME_BG_CARD
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setColor
    add     x3, sp, #96
    blr     x9
    VLINE   22, 33, 29, 40
    VLINE   29, 40, 43, 25
    b       .Lsf_wrap_iv

.Lsf_table:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #10
    mov     w4, #15
    mov     w5, #54
    mov     w6, #49
    mov     w7, #6
    bl      cvs_rrect
    VLINE   10, 27, 54, 27
    VLINE   10, 38, 54, 38
    VLINE   32, 15, 32, 49
    b       .Lsf_wrap_iv

.Lsf_sketch:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #32
    mov     w4, #32
    mov     w5, #23
    bl      cvs_circle
    VLINE   24, 51, 24, 34
    VLINE   24, 34, 32, 19
    VLINE   32, 19, 40, 34
    VLINE   40, 34, 40, 51
    VLINE   25, 35, 39, 35
    b       .Lsf_wrap_iv

.Lsf_pin:
    VLINE   36, 12, 52, 28
    VLINE   23, 25, 39, 41
    VLINE   36, 14, 25, 25
    VLINE   50, 28, 39, 39
    VLINE   31, 33, 14, 50
    b       .Lsf_wrap_iv

.Lsf_lock:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #16
    mov     w4, #29
    mov     w5, #48
    mov     w6, #52
    mov     w7, #6
    bl      cvs_rrect
    VLINE   22, 29, 22, 19
    VLINE   22, 19, 27, 13
    VLINE   27, 13, 37, 13
    VLINE   37, 13, 42, 19
    VLINE   42, 19, 42, 29
    b       .Lsf_wrap_iv

.Lsf_trash:
    VLINE   14, 19, 50, 19
    VLINE   25, 19, 25, 13
    VLINE   25, 13, 39, 13
    VLINE   39, 13, 39, 19
    VLINE   19, 19, 21, 52
    VLINE   21, 52, 43, 52
    VLINE   43, 52, 45, 19
    VLINE   28, 27, 28, 44
    VLINE   36, 27, 36, 44
    b       .Lsf_wrap_iv

.Lsf_undo:
    VLINE   25, 17, 15, 27
    VLINE   15, 27, 25, 37
    VLINE   15, 27, 41, 27
    VLINE   41, 27, 49, 35
    VLINE   49, 35, 49, 45
    VLINE   49, 45, 37, 49
    b       .Lsf_wrap_iv

.Lsf_redo:
    VLINE   39, 17, 49, 27
    VLINE   49, 27, 39, 37
    VLINE   49, 27, 23, 27
    VLINE   23, 27, 15, 35
    VLINE   15, 35, 15, 45
    VLINE   15, 45, 27, 49
    b       .Lsf_wrap_iv

.Lsf_gallery:
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #12
    mov     w4, #12
    mov     w5, #28
    mov     w6, #28
    mov     w7, #4
    bl      cvs_rrect
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #36
    mov     w4, #12
    mov     w5, #52
    mov     w6, #28
    mov     w7, #4
    bl      cvs_rrect
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #12
    mov     w4, #36
    mov     w5, #28
    mov     w6, #52
    mov     w7, #4
    bl      cvs_rrect
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #36
    mov     w4, #36
    mov     w5, #52
    mov     w6, #52
    mov     w7, #4
    bl      cvs_rrect
    b       .Lsf_wrap_iv

.Lsf_checkmark:
    VLINE   17, 34, 28, 45
    VLINE   28, 45, 48, 20
    b       .Lsf_wrap_iv

.Lsf_lines:
    VLINE   12, 19, 52, 19
    VLINE   12, 32, 52, 32
    VLINE   12, 45, 52, 45

.Lsf_wrap_iv:
    // Create ImageView(ctx), setImageBitmap(bmp), setScaleType(FIT_CENTER)
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_ImageView
    LOAD_SYM x2, mid_IV_init
    add     x3, sp, #96
    blr     x9
    mov     x27, x0                 // ImageView

    str     x24, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x27
    LOAD_SYM x2, mid_IV_setBitmap
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x9, obj_Scale_FIT
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x27
    LOAD_SYM x2, mid_IV_setScaleType
    add     x3, sp, #96
    blr     x9

    // PopLocalFrame(env, ImageView) -> keeps only ImageView alive in caller's frame!
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, x27
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #128
    ret

// ----------------------------------------------------------------------------
//  TILED iOS PAPER LINES & GRIDS ENGINE (`横线与网格`: 0=Blank, 1=Ruled, 2=Grid, 3=Dots)
// ----------------------------------------------------------------------------
    .global ui_apply_paper_texture
    .type ui_apply_paper_texture, %function
ui_apply_paper_texture:
    stp     x29, x30, [sp, #-112]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]

    mov     x19, x0                 // env
    mov     x20, x1                 // target paper view
    mov     w21, w2                 // paper_style (0..3)

    mov     w0, #THEME_BG_PAPER
    bl      theme_color
    mov     w22, w0                 // paper bg color

    cbnz    w21, .Luapt_tiled
    sxtw    x9, w22
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_View_setBgColor
    add     x3, sp, #80
    blr     x9
    b       .Luapt_out

.Luapt_tiled:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #24
    blr     x9

    mov     w0, #32
    bl      dp_to_px
    mov     w23, w0                 // tile_px (~88px)

    uxtw    x9, w23
    LOAD_SYM x10, obj_ARGB_8888
    str     x9,  [sp, #80]
    str     x9,  [sp, #88]
    str     x10, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallStaticObjectMethodA]
    mov     x0, x19
    LOAD_SYM x1, cls_Bitmap
    LOAD_SYM x2, mid_Bmp_create
    add     x3, sp, #80
    blr     x9
    mov     x24, x0                 // tileBmp

    sxtw    x9, w22
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_Bmp_eraseColor
    add     x3, sp, #80
    blr     x9

    str     x24, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_Canvas
    LOAD_SYM x2, mid_Canvas_init
    add     x3, sp, #80
    blr     x9
    mov     x25, x0                 // canvas

    mov     x9, #1
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_Paint
    LOAD_SYM x2, mid_Paint_init
    add     x3, sp, #80
    blr     x9
    mov     x26, x0                 // paint

    mov     w0, #THEME_PAPER_LINE
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setColor
    add     x3, sp, #80
    blr     x9

    movz    w9, #0x0000
    movk    w9, #0x4000, lsl #16    // 2.0f px crisp hairline rule
    uxtw    x9, w9
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setStrokeW
    add     x3, sp, #80
    blr     x9

    cmp     w21, #3
    b.eq    .Luapt_dots

    // Style 1 (Ruled) & Style 2 (Grid): horizontal bottom rule
    sub     w4, w23, #2
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w3, #0
    mov     w5, w23
    mov     w6, w4
    bl      cvs_line

    cmp     w21, #2
    b.ne    .Luapt_make_bd
    // Style 2 (Grid): vertical right rule too!
    sub     w3, w23, #2
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w4, #0
    mov     w5, w3
    mov     w6, w23
    bl      cvs_line
    b       .Luapt_make_bd

.Luapt_dots:
    LOAD_SYM x9, obj_Style_FILL
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_Paint_setStyle
    add     x3, sp, #80
    blr     x9
    lsr     w3, w23, #1
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     w4, w3
    mov     w5, #3
    bl      cvs_circle

.Luapt_make_bd:
    LOAD_SYM x9, g_resources_ref
    str     x9,  [sp, #80]
    str     x24, [sp, #88]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_BitmapDrawable
    LOAD_SYM x2, mid_BD_init
    add     x3, sp, #80
    blr     x9
    mov     x25, x0                 // BitmapDrawable

    LOAD_SYM x9, obj_Tile_REPEAT
    str     x9, [sp, #80]
    str     x9, [sp, #88]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_BD_setTileXY
    add     x3, sp, #80
    blr     x9

    str     x25, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_View_setBackground
    add     x3, sp, #80
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

.Luapt_out:
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #112
    ret

// ============================================================================
//  CLEAN APPLE iOS 26/27 LIQUID GLASS & INSET-GROUPED CARD SHADER
// ============================================================================

    .type ui_make_grad_3stop, %function
ui_make_grad_3stop:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     w21, w5
    str     w2, [sp, #48]
    str     w3, [sp, #52]
    str     w4, [sp, #56]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewIntArray]
    mov     x0, x19
    mov     w1, #3
    blr     x9
    mov     x22, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_SetIntArrayRegion]
    mov     x0, x19
    mov     x1, x22
    mov     w2, #0
    mov     w3, #3
    add     x4, sp, #48
    blr     x9
    str     x20, [sp, #64]
    str     x22, [sp, #72]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_GradientDrawable
    LOAD_SYM x2, mid_GD_initColors
    add     x3, sp, #64
    blr     x9
    mov     x20, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x22
    blr     x9
    scvtf   s0, w21
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_GD_setCornerRadius
    add     x3, sp, #64
    blr     x9
    mov     x0, x20
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #80
    ret

// ui_set_ios_glass(x0=env, x1=view, w2=role, w3=radius_dp, w4=elev_dp)
    .global ui_set_ios_glass
    .type ui_set_ios_glass, %function
ui_set_ios_glass:
    stp     x29, x30, [sp, #-144]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1
    mov     w21, w2                 // role
    mov     w22, w3                 // radius_dp
    mov     w23, w4                 // elev_dp

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #24
    blr     x9

    mov     w0, w22
    bl      dp_to_px
    mov     w22, w0                 // radius_px

    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w24, [x9, #DB_HDR_DARK_MODE]
    ldr     w25, [x9, #DB_HDR_GLASS_FROST]
    cmp     w25, #100
    mov     w10, #100
    csel    w25, w25, w10, ls

    // Clean Solid/Subtle Apple Inset-Grouped Card (#FFFFFF Light / #1C1C1E Dark)
    cmp     w21, #GLASS_INSET_CARD
    b.ne    .Luig_glass

    mov     w0, #THEME_BG_CARD
    bl      theme_color
    mov     w2, w0
    mov     w3, w0
    mov     w4, w0
    mov     w5, w22
    mov     x0, x19
    LOAD_SYM x1, obj_Orient_TOP_BOT
    bl      ui_make_grad_3stop
    mov     x26, x0
    b       .Luig_apply_single

.Luig_glass:
    cmp     w21, #GLASS_GOLD_CIRCLE
    b.ne    .Luig_frosted
    // Apple Notes Done Golden Liquid Glass Pill
    LOAD_SYM x1, obj_Orient_TL_BR
    movz    w2, #0xF2B0
    movk    w2, #0xFFFF, lsl #16
    movz    w3, #0xC400
    movk    w3, #0xF2FF, lsl #16
    movz    w4, #0x9A00
    movk    w4, #0xF6E5, lsl #16
    mov     w5, w22
    mov     x0, x19
    bl      ui_make_grad_3stop
    mov     x27, x0

    LOAD_SYM x1, obj_Orient_TL_BR
    movz    w2, #0xD84D
    movk    w2, #0xF6FF, lsl #16
    movz    w3, #0xB800
    movk    w3, #0xF2FF, lsl #16
    movz    w4, #0x9B00
    movk    w4, #0xF6E4, lsl #16
    sub     w5, w22, #2
    cmp     w5, #1
    mov     w9, #1
    csel    w5, w5, w9, ge
    mov     x0, x19
    bl      ui_make_grad_3stop
    mov     x28, x0
    b       .Luig_sheen

.Luig_frosted:
    // Authentic iOS 26/27 Floating Liquid Glass (subtle white/charcoal frost + crisp 1px rim)
    mov     w15, #168               // min alpha (66% clear glass)
    mov     w16, #80                // + up to 80 -> 248
    cmp     w21, #GLASS_POPOVER_MENU
    b.ne    1f
    mov     w15, #218               // High-readability pull-down popover
    mov     w16, #34
1:  cmp     w21, #GLASS_BOTTOM_SHEET
    b.ne    2f
    mov     w15, #226
    mov     w16, #26
2:  mul     w9, w25, w16
    mov     w10, #100
    udiv    w9, w9, w10
    add     w9, w9, w15             // alpha_top
    sub     w10, w9, #12            // alpha_mid

    cbnz    w24, .Luig_dark_frost
    movz    w13, #0xFFFF
    movk    w13, #0x00FF, lsl #16   // 0x00FFFFFF
    movz    w14, #0xF6FA
    movk    w14, #0x00F5, lsl #16   // 0x00F5F6FA
    // Rim
    movz    w2, #0xFFFF
    movk    w2, #0xF4FF, lsl #16
    movz    w3, #0xE5EA
    movk    w3, #0xAAE5, lsl #16
    movz    w4, #0xD1D8
    movk    w4, #0xB8D1, lsl #16
    b       .Luig_build_layers

.Luig_dark_frost:
    movz    w13, #0x2E32
    movk    w13, #0x002E, lsl #16   // 0x002E2E32
    movz    w14, #0x2428
    movk    w14, #0x0024, lsl #16   // 0x00242428
    movz    w2, #0xFFFF
    movk    w2, #0x52FF, lsl #16
    movz    w3, #0x484C
    movk    w3, #0x4448, lsl #16
    movz    w4, #0x383C
    movk    w4, #0x6638, lsl #16

.Luig_build_layers:
    orr     w11, w13, w9, lsl #24
    orr     w12, w13, w10, lsl #24
    orr     w15, w14, w9, lsl #24
    stp     w11, w12, [sp, #96]
    str     w15, [sp, #104]

    mov     x0, x19
    LOAD_SYM x1, obj_Orient_TL_BR
    mov     w5, w22
    bl      ui_make_grad_3stop
    mov     x27, x0

    mov     x0, x19
    LOAD_SYM x1, obj_Orient_TL_BR
    ldp     w2, w3, [sp, #96]
    ldr     w4, [sp, #104]
    sub     w5, w22, #2
    cmp     w5, #1
    mov     w9, #1
    csel    w5, w5, w9, ge
    bl      ui_make_grad_3stop
    mov     x28, x0

.Luig_sheen:
    cbnz    w24, 1f
    movz    w2, #0xFFFF
    movk    w2, #0x42FF, lsl #16
    b       2f
1:  movz    w2, #0xFFFF
    movk    w2, #0x1CFF, lsl #16
2:  mov     w3, #0x00FFFFFF
    mov     w4, #0x00FFFFFF
    sub     w5, w22, #2
    cmp     w5, #1
    mov     w9, #1
    csel    w5, w5, w9, ge
    mov     x0, x19
    LOAD_SYM x1, obj_Orient_TOP_BOT
    bl      ui_make_grad_3stop
    str     x0, [sp, #112]

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectArray]
    mov     x0, x19
    mov     w1, #3
    LOAD_SYM x2, cls_Drawable
    mov     x3, #0
    blr     x9
    mov     x25, x0

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_SetObjectArrayElement]
    mov     x0, x19
    mov     x1, x25
    mov     w2, #0
    mov     x3, x27
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_SetObjectArrayElement]
    mov     x0, x19
    mov     x1, x25
    mov     w2, #1
    mov     x3, x28
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_SetObjectArrayElement]
    mov     x0, x19
    mov     x1, x25
    mov     w2, #2
    ldr     x3, [sp, #112]
    blr     x9

    str     x25, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_LayerDrawable
    LOAD_SYM x2, mid_LD_init
    add     x3, sp, #96
    blr     x9
    mov     x26, x0

    mov     x9, #2                  // crisp 2px specular optical border
    mov     x10, #1
    str     x10, [sp, #96]
    str     x9,  [sp, #104]
    str     x9,  [sp, #112]
    str     x9,  [sp, #120]
    str     x9,  [sp, #128]
    ldr     x11, [x19]
    ldr     x11, [x11, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_LD_setInset
    add     x3, sp, #96
    blr     x11

    mov     x10, #2
    str     x10, [sp, #96]
    ldr     x11, [x19]
    ldr     x11, [x11, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_LD_setInset
    add     x3, sp, #96
    blr     x11

.Luig_apply_single:
    str     x26, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_View_setBackground
    add     x3, sp, #96
    blr     x9

    cbz     w23, .Luig_pop
    mov     w0, w23
    bl      dp_to_px
    scvtf   s0, w0
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_View_setElevation
    add     x3, sp, #96
    blr     x9

.Luig_pop:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #144
    ret

// Builds Clean iOS Root FrameLayout (SystemGroupedBackground or PaperBackground)
    .type ui_build_ios_root, %function
ui_build_ios_root:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    str     x23, [sp, #48]

    mov     x19, x0
    mov     x20, x1
    mov     w0, w2                  // THEME_BG_GROUPED or THEME_BG_PAPER
    bl      theme_color
    mov     w21, w0

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_getWindow
    mov     x3, #0
    blr     x9
    cbz     x0, .Luir_fl
    mov     x22, x0

    sxtw    x9, w21
    str     x9, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_Win_setStatusBarColor
    add     x3, sp, #64
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_Win_setNavBarColor
    add     x3, sp, #64
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_Win_getDecorView
    mov     x3, #0
    blr     x9
    cbz     x0, 1f
    mov     x23, x0
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w10, [x9, #DB_HDR_DARK_MODE]
    mov     w11, #SYSUI_LIGHT_BARS
    cmp     w10, #0
    csel    w11, w11, wzr, eq
    uxtw    x11, w11
    str     x11, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_View_setSysUiVis
    add     x3, sp, #64
    blr     x9
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x23
    blr     x9
1:  ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x22
    blr     x9

.Luir_fl:
    str     x20, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_FrameLayout
    LOAD_SYM x2, mid_FL_init
    add     x3, sp, #64
    blr     x9
    mov     x22, x0

    sxtw    x9, w21
    str     x9, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_View_setBgColor
    add     x3, sp, #64
    blr     x9

    mov     x0, x22
    ldr     x23, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #80
    ret

// ============================================================================
//  LIVE 120FPS VECTOR-BACKED HANDWRITING & SKETCH CANVAS ENGINE
// ============================================================================

    .type sketch_ink_color, %function
sketch_ink_color:
    cmp     w0, #1
    b.eq    1f
    cmp     w0, #2
    b.eq    2f
    cmp     w0, #3
    b.eq    3f
    cmp     w0, #4
    b.eq    4f
    mov     w0, #THEME_TEXT_PRIMARY
    b       theme_color
1:  movz    w0, #0x9B00
    movk    w0, #0xFFE0, lsl #16    // Apple Notes Gold Ink
    ret
2:  movz    w0, #0x7AFF
    movk    w0, #0xFF00, lsl #16    // iOS System Blue Ink
    ret
3:  movz    w0, #0x3B30
    movk    w0, #0xFFFF, lsl #16    // iOS System Red Ink
    ret
4:  movz    w0, #0xC759
    movk    w0, #0xFF34, lsl #16    // iOS System Green Ink
    ret

// Builds interactive Bitmap + Canvas + ImageView for NoteRecord* x2 (w3 = width_px, w4 = height_px, w5 = interactive)
    .global ui_build_sketch_view
    .type ui_build_sketch_view, %function
ui_build_sketch_view:
    stp     x29, x30, [sp, #-144]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0                 // env
    mov     x20, x1                 // activity
    mov     x21, x2                 // NoteRecord*
    mov     w22, w3                 // bmp_w
    mov     w23, w4                 // bmp_h
    mov     w24, w5                 // interactive (1=editor, 0=gallery thumbnail)

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #32
    blr     x9

    uxtw    x9, w22
    uxtw    x10, w23
    LOAD_SYM x11, obj_ARGB_8888
    str     x9,  [sp, #96]
    str     x10, [sp, #104]
    str     x11, [sp, #112]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallStaticObjectMethodA]
    mov     x0, x19
    LOAD_SYM x1, cls_Bitmap
    LOAD_SYM x2, mid_Bmp_create
    add     x3, sp, #96
    blr     x9
    mov     x25, x0                 // bmp

    str     x25, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_Canvas
    LOAD_SYM x2, mid_Canvas_init
    add     x3, sp, #96
    blr     x9
    mov     x26, x0                 // canvas

    mov     x9, #1
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_Paint
    LOAD_SYM x2, mid_Paint_init
    add     x3, sp, #96
    blr     x9
    mov     x27, x0                 // paint

    LOAD_SYM x9, obj_Style_STROKE
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x27
    LOAD_SYM x2, mid_Paint_setStyle
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x9, obj_Cap_ROUND
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x27
    LOAD_SYM x2, mid_Paint_setCap
    add     x3, sp, #96
    blr     x9

    movz    w9, #0x0000
    movk    w9, #0x40C0, lsl #16    // 6.0f smooth Apple Pencil stroke
    uxtw    x9, w9
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x27
    LOAD_SYM x2, mid_Paint_setStrokeW
    add     x3, sp, #96
    blr     x9

    // Replay persisted normalized (0..1000) vector segments!
    mov     x9, #NOTE_OFF_SKETCH_CNT
    ldr     w28, [x21, x9]
    cmp     w28, #MAX_SKETCH_SEGS
    mov     w9, #MAX_SKETCH_SEGS
    csel    w28, w28, w9, ls
    mov     w9, #0
    str     w9, [sp, #120]          // loop index

.Lsk_replay:
    ldr     w9, [sp, #120]
    cmp     w9, w28
    b.hs    .Lsk_replay_done

    mov     x10, #NOTE_OFF_SKETCH_DATA
    add     x10, x21, x10
    add     x10, x10, w9, uxtw #3   // * 8 bytes
    ldrh    w11, [x10, #0]          // x0 (0..1000)
    ldrh    w12, [x10, #2]          // y0 (0..1000)
    ldrh    w13, [x10, #4]          // x1 (0..1000)
    ldrh    w14, [x10, #6]          // bits 0..11 = y1, bits 12..15 = color_idx
    lsr     w0, w14, #12
    and     w14, w14, #0x0FFF
    stp     w11, w12, [sp, #124]
    stp     w13, w14, [sp, #132]

    bl      sketch_ink_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x27
    LOAD_SYM x2, mid_Paint_setColor
    add     x3, sp, #96
    blr     x9

    ldp     w11, w12, [sp, #124]
    ldp     w13, w14, [sp, #132]
    mov     w15, #1000
    mul     w3, w11, w22
    udiv    w3, w3, w15
    mul     w4, w12, w23
    udiv    w4, w4, w15
    mul     w5, w13, w22
    udiv    w5, w5, w15
    mul     w6, w14, w23
    udiv    w6, w6, w15

    mov     x0, x19
    mov     x1, x26
    mov     x2, x27
    bl      cvs_line

    ldr     w9, [sp, #120]
    add     w9, w9, #1
    str     w9, [sp, #120]
    b       .Lsk_replay

.Lsk_replay_done:
    // Wrap in ImageView
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_ImageView
    LOAD_SYM x2, mid_IV_init
    add     x3, sp, #96
    blr     x9
    mov     x28, x0                 // ImageView

    str     x25, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x28
    LOAD_SYM x2, mid_IV_setBitmap
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x9, obj_Scale_FIT
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x28
    LOAD_SYM x2, mid_IV_setScaleType
    add     x3, sp, #96
    blr     x9

    cbz     w24, .Lsk_pop
    // Cache Canvas & Paint as GlobalRefs for 120fps live finger drawing!
    STORE_SYM w22, g_sketch_bmp_w
    STORE_SYM w23, g_sketch_bmp_h

    mov     x0, x19
    adrp    x1, g_sketch_canvas_ref
    add     x1, x1, :lo12:g_sketch_canvas_ref
    mov     x2, x26
    bl      jni_replace_global_ref

    mov     x0, x19
    adrp    x1, g_sketch_paint_ref
    add     x1, x1, :lo12:g_sketch_paint_ref
    mov     x2, x27
    bl      jni_replace_global_ref

    LOAD_SYM x1, cls_SketchTouchListener
    LOAD_SYM x2, mid_STL_init
    cbz     x1, .Lsk_pop
    cbz     x2, .Lsk_pop
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    add     x3, sp, #96
    blr     x9
    cbz     x0, .Lsk_pop
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x28
    LOAD_SYM x2, mid_View_setOnTouch
    add     x3, sp, #96
    blr     x9

.Lsk_pop:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, x28
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #144
    ret

// ============================================================================
//  COMMON UI LAYOUT HELPERS
// ============================================================================

    .type ui_add_frame_child_4m, %function
ui_add_frame_child_4m:
    // x0=env, x1=frame, x2=child, w3=w_dp, w4=h_dp, w5=gravity, w6=l_dp, w7=t_dp
    // [sp] before call? Simpler: symmetric horiz=w6, vert=w7
    stp     x29, x30, [sp, #-112]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     w22, w3
    mov     w23, w4
    mov     w24, w5
    mov     w25, w6
    mov     w26, w7
    cmp     w22, #0
    b.le    1f
    mov     w0, w22
    bl      dp_to_px
    mov     w22, w0
1:  cmp     w23, #0
    b.le    2f
    mov     w0, w23
    bl      dp_to_px
    mov     w23, w0
2:  sxtw    x9, w22
    sxtw    x10, w23
    sxtw    x11, w24
    str     x9,  [sp, #80]
    str     x10, [sp, #88]
    str     x11, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_FrameLP
    LOAD_SYM x2, mid_FLP_init3
    add     x3, sp, #80
    blr     x9
    mov     x22, x0
    mov     w0, w25
    bl      dp_to_px
    sxtw    x25, w0
    mov     w0, w26
    bl      dp_to_px
    sxtw    x26, w0
    str     x25, [sp, #80]
    str     x26, [sp, #88]
    str     x25, [sp, #96]
    str     x26, [sp, #104]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_FLP_setMargins
    add     x3, sp, #80
    blr     x9
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    mov     x3, x22
    bl      ui_add_view_lp
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #112
    ret

    .type ui_new_linear, %function
ui_new_linear:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    mov     w20, w2
    str     x1, [sp, #32]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_LinearLayout
    LOAD_SYM x2, mid_LL_init
    add     x3, sp, #32
    blr     x9
    str     x0, [sp, #40]
    sxtw    x20, w20
    str     x20, [sp, #32]
    ldr     x10, [x19]
    ldr     x10, [x10, #JNI_CallVoidMethodA]
    mov     x1, x0
    mov     x0, x19
    LOAD_SYM x2, mid_LL_setOrientation
    add     x3, sp, #32
    blr     x10
    ldr     x0, [sp, #40]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

    .type ui_new_lp, %function
ui_new_lp:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     w20, w1
    mov     w21, w2
    mov     w22, w3
    cmp     w20, #0
    b.le    1f
    mov     w0, w20
    bl      dp_to_px
    mov     w20, w0
1:  cmp     w21, #0
    b.le    2f
    mov     w0, w21
    bl      dp_to_px
    mov     w21, w0
2:  sxtw    x20, w20
    sxtw    x21, w21
    str     x20, [sp, #48]
    str     x21, [sp, #56]
    cbnz    w22, 3f
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_LayoutParams
    LOAD_SYM x2, mid_LP_init2
    add     x3, sp, #48
    blr     x9
    b       4f
3:  uxtw    x22, w22
    str     x22, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_LayoutParams
    LOAD_SYM x2, mid_LP_init3
    add     x3, sp, #48
    blr     x9
4:  ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #80
    ret

    .type ui_lp_margins_dp, %function
ui_lp_margins_dp:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    mov     x19, x0
    mov     x20, x1
    mov     w21, w2
    mov     w22, w3
    mov     w23, w4
    mov     w24, w5
    mov     w0, w21
    bl      dp_to_px
    sxtw    x0, w0
    str     x0, [sp, #64]
    mov     w0, w22
    bl      dp_to_px
    sxtw    x0, w0
    str     x0, [sp, #72]
    mov     w0, w23
    bl      dp_to_px
    sxtw    x0, w0
    str     x0, [sp, #80]
    mov     w0, w24
    bl      dp_to_px
    sxtw    x0, w0
    str     x0, [sp, #88]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_LP_setMargins
    add     x3, sp, #64
    blr     x9
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret

    .type ui_set_padding_dp, %function
ui_set_padding_dp:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    mov     x19, x0
    mov     x20, x1
    mov     w21, w2
    mov     w22, w3
    mov     w23, w4
    mov     w24, w5
    mov     w0, w21
    bl      dp_to_px
    sxtw    x0, w0
    str     x0, [sp, #64]
    mov     w0, w22
    bl      dp_to_px
    sxtw    x0, w0
    str     x0, [sp, #72]
    mov     w0, w23
    bl      dp_to_px
    sxtw    x0, w0
    str     x0, [sp, #80]
    mov     w0, w24
    bl      dp_to_px
    sxtw    x0, w0
    str     x0, [sp, #88]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_View_setPadding
    add     x3, sp, #64
    blr     x9
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret

    .type ui_new_label, %function
ui_new_label:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     w22, w3
    mov     w23, w4
    mov     w24, w5
    mov     w25, w6
    str     x20, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_TextView
    LOAD_SYM x2, mid_TV_init
    add     x3, sp, #80
    blr     x9
    mov     x26, x0
    mov     x0, x19
    mov     x1, x21
    bl      asm_utf8_to_jstring
    mov     x21, x0
    str     x21, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setText
    add     x3, sp, #80
    blr     x9
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x21
    blr     x9
    sxtw    x9, w22
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setTextColor
    add     x3, sp, #80
    blr     x9
    scvtf   s0, w23
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setTextSize
    add     x3, sp, #80
    blr     x9
    cbz     w24, 1f
    LOAD_SYM x9, obj_Typeface_BOLD
    mov     x10, #TYPEFACE_BOLD
    b       2f
1:  LOAD_SYM x9, obj_Typeface_NORM
    mov     x10, #TYPEFACE_NORMAL
2:  str     x9, [sp, #80]
    str     x10, [sp, #88]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setTypeface
    add     x3, sp, #80
    blr     x9
    cbz     w25, 4f
    cmp     w25, #1
    b.ne    3f
    mov     x9, #1
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setSingleLine
    add     x3, sp, #80
    blr     x9
3:  uxtw    x9, w25
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setMaxLines
    add     x3, sp, #80
    blr     x9
    LOAD_SYM x9, obj_Truncate_END
    str     x9, [sp, #80]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setEllipsize
    add     x3, sp, #80
    blr     x9
4:  mov     x0, x26
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret

    .type ui_bind_click, %function
ui_bind_click:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    sxtw    x22, w3
    str     x22, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_View_setId
    add     x3, sp, #48
    blr     x9
    str     x21, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_View_setOnClick
    add     x3, sp, #48
    blr     x9
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

    .type ui_add_view_lp, %function
ui_add_view_lp:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    mov     x19, x0
    mov     x20, x3
    str     x2, [sp, #32]
    str     x3, [sp, #40]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    LOAD_SYM x2, mid_VG_addViewLP
    add     x3, sp, #32
    blr     x9
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x20
    blr     x9
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret

// Exact 1px iOS Hairline Separator with custom left inset (e.g. 52dp in Folders, 20dp in Notes)
    .type ui_add_hairline, %function
ui_add_hairline:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     w22, w3
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x20, x0
    mov     w0, #THEME_DIVIDER
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_View_setBgColor
    add     x3, sp, #48
    blr     x9
    mov     x9, #MATCH_PARENT
    mov     x10, #1
    str     x9, [sp, #48]
    str     x10, [sp, #56]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_LayoutParams
    LOAD_SYM x2, mid_LP_init2
    add     x3, sp, #48
    blr     x9
    str     x0, [sp, #48]
    mov     x1, x0
    mov     x0, x19
    mov     w2, w22
    mov     w3, #0
    mov     w4, #0
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x21
    mov     x2, x20
    ldr     x3, [sp, #48]
    bl      ui_add_view_lp
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x20
    blr     x9
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

// Adds an SF-Symbol icon button (`w4 = sf_id`, `w5 = view_id`, `w6 = box_dp`) into parent LinearLayout x2
    .type ui_add_sf_icon_btn, %function
ui_add_sf_icon_btn:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]

    mov     x19, x0                 // env
    mov     x20, x1                 // act
    mov     x21, x2                 // parent
    mov     w22, w3                 // color_argb
    mov     w23, w4                 // sf_id
    mov     w24, w5                 // view_id
    mov     w25, w6                 // box_dp

    mov     x0, x19
    mov     x1, x20
    mov     w2, w23
    mov     w3, w22
    mov     w4, #22
    bl      sf_make_icon_view
    mov     x26, x0

    mov     x0, x19
    mov     x1, x26
    mov     w2, #8
    mov     w3, #8
    mov     w4, #8
    mov     w5, #8
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     x1, x26
    mov     x2, x20
    mov     w3, w24
    bl      ui_bind_click

    mov     x0, x19
    mov     w1, w25
    mov     w2, w25
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x21
    mov     x2, x26
    bl      ui_add_view_lp

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x26
    blr     x9

    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret

// Adds a row inside an iOS Pull-Down Popover Menu (`text` on left + `SF Symbol` on right!)
// ui_add_popover_item(x0=env, x1=act, x2=menu_card, x3=text_utf8, w4=sf_id, w5=view_id, w6=is_red, w7=is_last)
    .type ui_add_popover_item, %function
ui_add_popover_item:
    stp     x29, x30, [sp, #-112]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     x22, x3
    mov     w23, w4                 // sf_id
    mov     w24, w5                 // view_id
    mov     w25, w6                 // is_red
    mov     w26, w7                 // is_last

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #24
    blr     x9

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x27, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x27
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x27
    mov     w2, #16
    mov     w3, #12
    mov     w4, #14
    mov     w5, #12
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     x1, x27
    mov     x2, x20
    mov     w3, w24
    bl      ui_bind_click

    mov     w0, #THEME_TEXT_PRIMARY
    mov     w1, #THEME_DESTRUCTIVE
    cmp     w25, #0
    csel    w0, w1, w0, ne
    bl      theme_color
    mov     w28, w0

    mov     x0, x19
    mov     x1, x20
    mov     x2, x22
    mov     w3, w28
    mov     w4, #15
    mov     w5, #0
    mov     w6, #1
    bl      ui_new_label
    mov     x22, x0

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x27
    mov     x2, x22
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x20
    mov     w2, w23
    mov     w3, w28
    mov     w4, #20
    bl      sf_make_icon_view
    mov     x22, x0

    mov     x0, x19
    mov     w1, #20
    mov     w2, #20
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x27
    mov     x2, x22
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x21
    mov     x2, x27
    bl      ui_add_view_lp

    cbnz    w26, 1f
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    mov     w3, #0
    bl      ui_add_hairline
1:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #112
    ret

    .type jni_fill_current_timestamp, %function
jni_fill_current_timestamp:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #16
    blr     x9
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallStaticLongMethodA]
    mov     x0, x19
    LOAD_SYM x1, cls_System
    LOAD_SYM x2, mid_Sys_curTimeMs
    mov     x3, #0
    blr     x9
    mov     x22, x0
    cbz     x21, 1f
    str     x22, [x21]
1:  str     x22, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_Date
    LOAD_SYM x2, mid_Date_init
    add     x3, sp, #48
    blr     x9
    mov     x22, x0
    mov     x0, x19
    adrp    x1, str_date_pattern
    add     x1, x1, :lo12:str_date_pattern
    bl      asm_utf8_to_jstring
    str     x0, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_SimpleDateFormat
    LOAD_SYM x2, mid_SDF_init
    add     x3, sp, #48
    blr     x9
    cbz     x0, 2f
    str     x22, [sp, #48]
    mov     x1, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    LOAD_SYM x2, mid_SDF_format
    add     x3, sp, #48
    blr     x9
    cbz     x0, 2f
    mov     x1, x0
    mov     x0, x19
    mov     x2, x20
    mov     x3, #NOTE_DATE_CAP
    bl      asm_jstring_to_utf8
    b       3f
2:  mov     x0, x20
    adrp    x1, str_just_now
    add     x1, x1, :lo12:str_just_now
    mov     x2, #NOTE_DATE_CAP
    bl      asm_strcpy_cap
3:  ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #80
    ret

    .type ui_show_toast, %function
ui_show_toast:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    str     x21, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #16
    blr     x9
    mov     x0, x19
    mov     x1, x21
    bl      asm_utf8_to_jstring
    str     x20, [sp, #48]
    str     x0,  [sp, #56]
    str     xzr, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallStaticObjectMethodA]
    mov     x0, x19
    LOAD_SYM x1, cls_Toast
    LOAD_SYM x2, mid_Toast_makeText
    add     x3, sp, #48
    blr     x9
    cbz     x0, 1f
    mov     x1, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    LOAD_SYM x2, mid_Toast_show
    mov     x3, #0
    blr     x9
1:  ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
    ldr     x21, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #80
    ret

    .type ui_hide_keyboard, %function
ui_hide_keyboard:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    cbz     x20, 2f
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #16
    blr     x9
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_getWindow
    mov     x3, #0
    blr     x9
    cbz     x0, 1f
    mov     x1, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    LOAD_SYM x2, mid_Win_getDecorView
    mov     x3, #0
    blr     x9
    cbz     x0, 1f
    mov     x21, x0
    mov     x0, x19
    adrp    x1, str_input_method
    add     x1, x1, :lo12:str_input_method
    bl      asm_utf8_to_jstring
    str     x0, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_getSystemService
    add     x3, sp, #48
    blr     x9
    cbz     x0, 1f
    mov     x22, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x21
    LOAD_SYM x2, mid_View_getWindowToken
    mov     x3, #0
    blr     x9
    cbz     x0, 1f
    str     x0, [sp, #48]
    str     xzr, [sp, #56]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallBooleanMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_IMM_hideSoftInput
    add     x3, sp, #48
    blr     x9
1:  ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
2:  ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

    .type ui_copy_clipboard, %function
ui_copy_clipboard:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #16
    blr     x9
    mov     x0, x19
    adrp    x1, str_clipboard
    add     x1, x1, :lo12:str_clipboard
    bl      asm_utf8_to_jstring
    str     x0, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_getSystemService
    add     x3, sp, #48
    blr     x9
    cbz     x0, 1f
    mov     x22, x0
    mov     x0, x19
    adrp    x1, str_app_title
    add     x1, x1, :lo12:str_app_title
    bl      asm_utf8_to_jstring
    str     x0, [sp, #48]
    mov     x0, x19
    mov     x1, x21
    bl      asm_utf8_to_jstring
    str     x0, [sp, #56]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallStaticObjectMethodA]
    mov     x0, x19
    LOAD_SYM x1, cls_ClipData
    LOAD_SYM x2, mid_Clip_newPlain
    add     x3, sp, #48
    blr     x9
    cbz     x0, 1f
    str     x0, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_CM_setPrimaryClip
    add     x3, sp, #48
    blr     x9
1:  ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

    .type ui_share_markdown, %function
ui_share_markdown:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     x22, x3
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #24
    blr     x9
    LOAD_SYM x1, cls_Intent
    cbz     x1, 1f
    mov     x0, x19
    adrp    x1, str_action_send
    add     x1, x1, :lo12:str_action_send
    bl      asm_utf8_to_jstring
    str     x0, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_Intent
    LOAD_SYM x2, mid_Intent_init
    add     x3, sp, #64
    blr     x9
    cbz     x0, 1f
    mov     x23, x0
    mov     x0, x19
    adrp    x1, str_mime_md
    add     x1, x1, :lo12:str_mime_md
    bl      asm_utf8_to_jstring
    str     x0, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_Intent_setType
    add     x3, sp, #64
    blr     x9
    mov     x0, x19
    adrp    x1, str_extra_subject
    add     x1, x1, :lo12:str_extra_subject
    bl      asm_utf8_to_jstring
    str     x0, [sp, #64]
    mov     x0, x19
    mov     x1, x21
    bl      asm_utf8_to_jstring
    str     x0, [sp, #72]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_Intent_putExtra
    add     x3, sp, #64
    blr     x9
    mov     x0, x19
    adrp    x1, str_extra_text
    add     x1, x1, :lo12:str_extra_text
    bl      asm_utf8_to_jstring
    str     x0, [sp, #64]
    mov     x0, x19
    mov     x1, x22
    bl      asm_utf8_to_jstring
    str     x0, [sp, #72]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_Intent_putExtra
    add     x3, sp, #64
    blr     x9
    str     x23, [sp, #64]
    mov     x0, x19
    adrp    x1, str_share_title
    add     x1, x1, :lo12:str_share_title
    bl      asm_utf8_to_jstring
    str     x0, [sp, #72]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallStaticObjectMethodA]
    mov     x0, x19
    LOAD_SYM x1, cls_Intent
    LOAD_SYM x2, mid_Intent_chooser
    add     x3, sp, #64
    blr     x9
    cbz     x0, 1f
    str     x0, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_startActivity
    add     x3, sp, #64
    blr     x9
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_ExceptionClear]
    mov     x0, x19
    blr     x9
1:  ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #80
    ret

// ============================================================================
//  MODULE F: EDITOR COMMIT, AA FORMATTER, TIME-BUCKETED LIST & GALLERY CARDS
// ============================================================================

// Pulls current UTF-8 text out of g_edit_title_ref & g_edit_body_ref into NoteRecord
// editor_commit_fields(x0=env, x1=activity, w2=update_timestamp)
    .type editor_commit_fields, %function
editor_commit_fields:
    stp     x29, x30, [sp, #-80]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]

    mov     x19, x0
    mov     x20, x1
    mov     w21, w2

    LOAD_SYM w0, g_editing_index
    cmp     w0, #0
    b.lt    .Lecf_out
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w10, [x9, #DB_HDR_COUNT]
    cmp     w0, w10
    b.hs    .Lecf_out

    bl      db_get_note_ptr
    mov     x22, x0                 // NoteRecord*

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #16
    blr     x9

    // Read Title EditText if mounted
    LOAD_SYM x23, g_edit_title_ref
    cbz     x23, .Lecf_body
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_getText
    mov     x3, #0
    blr     x9
    cbz     x0, .Lecf_body
    mov     x1, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    LOAD_SYM x2, mid_Object_toString
    mov     x3, #0
    blr     x9
    cbz     x0, .Lecf_body
    mov     x1, x0
    mov     x0, x19
    add     x2, x22, #NOTE_OFF_TITLE
    mov     x3, #NOTE_TITLE_CAP
    bl      asm_jstring_to_utf8

.Lecf_body:
    LOAD_SYM x23, g_edit_body_ref
    cbz     x23, .Lecf_ts
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_getText
    mov     x3, #0
    blr     x9
    cbz     x0, .Lecf_ts
    mov     x1, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    LOAD_SYM x2, mid_Object_toString
    mov     x3, #0
    blr     x9
    cbz     x0, .Lecf_ts
    mov     x1, x0
    mov     x0, x19
    add     x2, x22, #NOTE_OFF_BODY
    mov     x3, #NOTE_BODY_CAP
    bl      asm_jstring_to_utf8

.Lecf_ts:
    cbz     w21, .Lecf_pop
    mov     x0, x19
    add     x1, x22, #NOTE_OFF_DATE_STR
    add     x2, x22, #NOTE_OFF_UPDATED_MS
    bl      jni_fill_current_timestamp
    // Edited note belongs to "今天" bucket (0)
    str     wzr, [x22, #NOTE_OFF_BUCKET]

.Lecf_pop:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

.Lecf_out:
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #80
    ret

// Appends a snippet (`x1`) to active note body with snapshot for Undo
    .type editor_append_snippet, %function
editor_append_snippet:
    stp     x29, x30, [sp, #-48]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    str     x21, [sp, #32]

    mov     x19, x1                 // snippet utf8*
    bl      undo_push_snapshot

    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x20, x0
    add     x21, x20, #NOTE_OFF_BODY
    ldrb    w9, [x21]
    cbz     w9, 1f
    // Add newline if body doesn't already end with '\n'
    mov     x0, x21
    bl      asm_strlen
    sub     x9, x0, #1
    ldrb    w10, [x21, x9]
    cmp     w10, #'\n'
    b.eq    1f
    mov     x0, x21
    adrp    x1, str_single_nl
    add     x1, x1, :lo12:str_single_nl
    mov     x2, #NOTE_BODY_CAP
    bl      asm_strcat_cap
1:
    mov     x0, x21
    mov     x1, x19
    mov     x2, #NOTE_BODY_CAP
    bl      asm_strcat_cap

    ldr     x21, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #48
    ret

// ----------------------------------------------------------------------------
//  Renders a single authentic iOS Notes List Row inside a continuous grouped card
//  ui_add_ios_note_row(x0=env, x1=act, x2=card, w3=note_idx, w4=is_last)
// ----------------------------------------------------------------------------
    .type ui_add_ios_note_row, %function
ui_add_ios_note_row:
    stp     x29, x30, [sp, #-144]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     w22, w3                 // note_idx
    mov     w23, w4                 // is_last

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #32
    blr     x9

    mov     w0, w22
    bl      db_get_note_ptr
    mov     x24, x0                 // NoteRecord*

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x25, x0                 // row container

    mov     x0, x19
    mov     x1, x25
    mov     w2, #20
    mov     w3, #12
    mov     w4, #16
    mov     w5, #12
    bl      ui_set_padding_dp

    add     w3, w22, #ID_OPEN_NOTE_BASE
    mov     x0, x19
    mov     x1, x25
    mov     x2, x20
    bl      ui_bind_click

    // Title Row (Horizontal: optional SF_LOCK icon + Bold Title)
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x26, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    ldr     w9, [x24, #NOTE_OFF_LOCKED]
    cbz     w9, .Lnr_title_lbl
    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     w2, #SF_LOCK
    mov     w4, #15
    bl      sf_make_icon_view
    mov     x27, x0
    mov     x0, x19
    mov     w1, #15
    mov     w2, #15
    mov     w3, #0
    bl      ui_new_lp
    mov     x28, x0
    mov     x0, x19
    mov     x1, x28
    mov     w2, #0
    mov     w3, #0
    mov     w4, #6
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x26
    mov     x2, x27
    mov     x3, x28
    bl      ui_add_view_lp

.Lnr_title_lbl:
    add     x27, x24, #NOTE_OFF_TITLE
    ldrb    w9, [x27]
    cbnz    w9, 1f
    adrp    x27, str_untitled_note
    add     x27, x27, :lo12:str_untitled_note
1:
    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x27
    mov     w4, #16
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x27, x0

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x27
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    // Second line: "Date  Preview" (exact Apple Notes 2nd line layout!)
    adrp    x26, g_line_tmp_buf
    add     x26, x26, :lo12:g_line_tmp_buf
    mov     x0, x26
    add     x1, x24, #NOTE_OFF_DATE_STR
    mov     x2, #240
    bl      asm_strcpy_cap

    mov     x0, x26
    adrp    x1, str_two_spaces
    add     x1, x1, :lo12:str_two_spaces
    mov     x2, #240
    bl      asm_strcat_cap

    ldr     w9, [x24, #NOTE_OFF_LOCKED]
    cbz     w9, .Lnr_unlocked_prev
    mov     x0, x26
    adrp    x1, str_locked_hint
    add     x1, x1, :lo12:str_locked_hint
    mov     x2, #240
    bl      asm_strcat_cap
    b       .Lnr_emit_sub

.Lnr_unlocked_prev:
    adrp    x27, g_tag_tmp
    add     x27, x27, :lo12:g_tag_tmp
    mov     x0, x27
    add     x1, x24, #NOTE_OFF_BODY
    mov     x2, #92
    bl      asm_extract_preview
    mov     x0, x26
    mov     x1, x27
    mov     x2, #240
    bl      asm_strcat_cap

.Lnr_emit_sub:
    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w4, #14
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x27, x0

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x28, x0
    mov     x0, x19
    mov     x1, x28
    mov     w2, #0
    mov     w3, #3
    mov     w4, #0
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x25
    mov     x2, x27
    mov     x3, x28
    bl      ui_add_view_lp

    // Third subtle folder row when browsing "全部 iCloud" (0) or "#Tag" (>=50)
    LOAD_SYM w9, g_current_folder
    cbz     w9, .Lnr_show_folder
    cmp     w9, #FOLDER_TAG_BASE
    b.lt    .Lnr_mount_row
    cmp     w9, #FOLDER_TRASH
    b.eq    .Lnr_mount_row

.Lnr_show_folder:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x26, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w28, w0

    mov     x0, x19
    mov     x1, x20
    mov     w2, #SF_FOLDER
    mov     w3, w28
    mov     w4, #13
    bl      sf_make_icon_view
    mov     x27, x0
    mov     x0, x19
    mov     w1, #13
    mov     w2, #13
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x27
    bl      ui_add_view_lp

    ldr     w0, [x24, #NOTE_OFF_FOLDER]
    bl      folder_name_utf8
    mov     x2, x0
    mov     x0, x19
    mov     x1, x20
    mov     w3, w28
    mov     w4, #12
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x27, x0

    mov     x0, x19
    mov     x1, x27
    mov     w2, #5
    mov     w3, #0
    mov     w4, #0
    mov     w5, #0
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x27
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x28, x0
    mov     x0, x19
    mov     x1, x28
    mov     w2, #0
    mov     w3, #4
    mov     w4, #0
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     x3, x28
    bl      ui_add_view_lp

.Lnr_mount_row:
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x21
    mov     x2, x25
    bl      ui_add_view_lp

    cbnz    w23, .Lnr_done
    // Authentic Apple Notes 20dp left-inset hairline divider!
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    mov     w3, #20
    bl      ui_add_hairline

.Lnr_done:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #144
    ret

// ----------------------------------------------------------------------------
//  Renders ONE Authentic iOS Gallery Thumbnail Cell (Miniature Paper Window on
//  top, Bold Title + Date printed underneath on the grouped background!)
//  ui_make_gallery_cell(x0=env, x1=act, w2=note_idx) -> x0 = LinearLayout
// ----------------------------------------------------------------------------
    .type ui_make_gallery_cell, %function
ui_make_gallery_cell:
    stp     x29, x30, [sp, #-128]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1
    mov     w21, w2

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #32
    blr     x9

    mov     w0, w21
    bl      db_get_note_ptr
    mov     x22, x0                 // NoteRecord*

    // Outer transparent column (holds top Paper Window + bottom Title & Date)
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x23, x0

    add     w3, w21, #ID_OPEN_NOTE_BASE
    mov     x0, x19
    mov     x1, x23
    mov     x2, x20
    bl      ui_bind_click

    // Top Miniature Paper Preview Box (112dp tall, 12dp corner radius)
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #12
    mov     w4, #2
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x24
    mov     w2, #12
    mov     w3, #10
    mov     w4, #12
    mov     w5, #10
    bl      ui_set_padding_dp

    // Inside paper window: locked icon OR sketch miniature OR 5-line miniature body text
    ldr     w9, [x22, #NOTE_OFF_LOCKED]
    cbz     w9, .Lgc_check_sketch

    mov     x9, #GRAVITY_CENTER
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     w2, #SF_LOCK
    mov     w4, #28
    bl      sf_make_icon_view
    mov     x25, x0
    mov     x0, x19
    mov     w1, #28
    mov     w2, #28
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp
    b       .Lgc_mount_paper

.Lgc_check_sketch:
    mov     x9, #NOTE_OFF_SKETCH_CNT
    ldr     w9, [x22, x9]
    cbz     w9, .Lgc_text_thumb
    // Live vector sketch thumbnail inside Gallery card!
    mov     x0, x19
    mov     x1, x20
    mov     x2, x22
    mov     w3, #240
    mov     w4, #130
    mov     w5, #0
    bl      ui_build_sketch_view
    mov     x25, x0
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #MATCH_PARENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp
    b       .Lgc_mount_paper

.Lgc_text_thumb:
    add     x25, x22, #NOTE_OFF_BODY
    ldrb    w9, [x25]
    cbnz    w9, 1f
    adrp    x25, str_no_extra_text
    add     x25, x25, :lo12:str_no_extra_text
1:
    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w4, #10
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #5
    bl      ui_new_label
    mov     x25, x0
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

.Lgc_mount_paper:
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #112
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    bl      ui_add_view_lp

    // Underneath Paper Window: Bold Title + Date (centered/clean Apple Gallery captions)
    add     x25, x22, #NOTE_OFF_TITLE
    ldrb    w9, [x25]
    cbnz    w9, 1f
    adrp    x25, str_untitled_note
    add     x25, x25, :lo12:str_untitled_note
1:
    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w4, #14
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0

    mov     x9, #GRAVITY_CENTER_H
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #4
    mov     w3, #7
    mov     w4, #4
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x23
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    add     x2, x22, #NOTE_OFF_DATE_STR
    mov     w4, #11
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0

    mov     x9, #GRAVITY_CENTER_H
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #4
    mov     w3, #1
    mov     w4, #4
    mov     w5, #8
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x23
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, x23
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #128
    ret

// ----------------------------------------------------------------------------
//  Renders a single time-bucket section (Header + Unified Inset-Grouped Card
//  OR 2-Column Gallery Grid) if query count > 0, returning matched count w0.
//  ui_render_bucket_section(x0=env, x1=act, x2=container, x3=hdr_utf8,
//                           w4=pinned_filter, w5=bucket_filter, w6=fold_id)
// ----------------------------------------------------------------------------
    .type ui_render_bucket_section, %function
ui_render_bucket_section:
    stp     x29, x30, [sp, #-400]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     x22, x3                 // section header utf8 (or NULL)
    mov     w23, w4                 // pinned_filter
    mov     w24, w5                 // bucket_filter
    mov     w25, w6                 // fold_id (ID_FOLD_PINNED or 0)

    LOAD_SYM w0, g_current_folder
    mov     w1, w23
    mov     w2, w24
    add     x3, sp, #112            // int32[64] indices on stack (256B: 112..368)
    bl      db_query_notes_v4
    mov     w26, w0                 // count
    cbz     w26, .Lubs_ret

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #48
    blr     x9

    // Section Header Row (if x22 != 0)
    cbz     x22, .Lubs_check_fold
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x27, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x27
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x27
    mov     w2, #4
    mov     w3, #14
    mov     w4, #4
    mov     w5, #6
    bl      ui_set_padding_dp

    cbz     w25, 1f
    mov     x0, x19
    mov     x1, x27
    mov     x2, x20
    mov     w3, w25
    bl      ui_bind_click
1:
    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x22
    mov     w4, #18
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x28, x0

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x27
    mov     x2, x28
    bl      ui_add_view_lp

    cbz     w25, 2f
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w10, [x9, #DB_HDR_FOLD_FLAGS]
    tst     w10, #4                 // bit2 = Pinned folded
    mov     w2, #SF_CHEVRON_DOWN
    mov     w3, #SF_CHEVRON_RIGHT
    csel    w2, w3, w2, ne
    str     w2, [sp, #104]
    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    ldr     w2, [sp, #104]
    mov     x0, x19
    mov     x1, x20
    mov     w4, #16
    bl      sf_make_icon_view
    mov     x28, x0
    mov     x0, x19
    mov     w1, #16
    mov     w2, #16
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x27
    mov     x2, x28
    bl      ui_add_view_lp
2:
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x21
    mov     x2, x27
    bl      ui_add_view_lp

.Lubs_check_fold:
    cbz     w25, .Lubs_body
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w10, [x9, #DB_HDR_FOLD_FLAGS]
    tbnz    w10, #2, .Lubs_pop      // folded -> keep count, hide card!

.Lubs_body:
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w9, [x9, #DB_HDR_VIEW_MODE]
    cbnz    w9, .Lubs_gallery

    // LIST VIEW: One Unified Continuous Rounded White/Dark Inset-Grouped Card!
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x27, x0

    mov     x0, x19
    mov     x1, x27
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #12
    mov     w4, #1
    bl      ui_set_ios_glass

    mov     w28, #0
.Lubs_list_lp:
    cmp     w28, w26
    b.hs    .Lubs_mount_card
    add     x9, sp, #112
    ldr     w3, [x9, w28, uxtw #2]
    add     w10, w28, #1
    cmp     w10, w26
    cset    w4, hs                  // is_last
    mov     x0, x19
    mov     x1, x20
    mov     x2, x27
    bl      ui_add_ios_note_row
    add     w28, w28, #1
    b       .Lubs_list_lp

.Lubs_mount_card:
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x28, x0
    mov     x0, x19
    mov     x1, x28
    mov     w2, #0
    mov     w3, #2
    mov     w4, #0
    mov     w5, #8
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x21
    mov     x2, x27
    mov     x3, x28
    bl      ui_add_view_lp
    b       .Lubs_pop

.Lubs_gallery:
    // GALLERY VIEW: 2-column grid of miniature paper windows + bottom captions
    mov     w28, #0
.Lubs_gal_lp:
    cmp     w28, w26
    b.hs    .Lubs_pop

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x27, x0                 // 2-col row

    // Left cell
    add     x9, sp, #112
    ldr     w2, [x9, w28, uxtw #2]
    mov     x0, x19
    mov     x1, x20
    bl      ui_make_gallery_cell
    mov     x22, x0

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x23, x0
    mov     x0, x19
    mov     x1, x23
    mov     w2, #0
    mov     w3, #4
    mov     w4, #7
    mov     w5, #6
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x27
    mov     x2, x22
    mov     x3, x23
    bl      ui_add_view_lp

    // Right cell (or invisible spacer if odd count)
    add     w9, w28, #1
    cmp     w9, w26
    b.hs    .Lubs_gal_spacer
    add     x10, sp, #112
    ldr     w2, [x10, w9, uxtw #2]
    mov     x0, x19
    mov     x1, x20
    bl      ui_make_gallery_cell
    mov     x22, x0
    b       .Lubs_gal_add_r

.Lubs_gal_spacer:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x22, x0

.Lubs_gal_add_r:
    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x23, x0
    mov     x0, x19
    mov     x1, x23
    mov     w2, #7
    mov     w3, #4
    mov     w4, #0
    mov     w5, #6
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x27
    mov     x2, x22
    mov     x3, x23
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x21
    mov     x2, x27
    bl      ui_add_view_lp

    add     w28, w28, #2
    b       .Lubs_gal_lp

.Lubs_pop:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

.Lubs_ret:
    mov     w0, w26
    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #400
    ret

// ----------------------------------------------------------------------------
//  Rebuilds `g_list_container_ref` in place (preserving live Search keyboard!)
//  and updates `"N 个备忘录"` footer count.
// ----------------------------------------------------------------------------
    .global ui_refresh_notes_cards_only
    .type ui_refresh_notes_cards_only, %function
ui_refresh_notes_cards_only:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]

    mov     x19, x0
    mov     x20, x1

    LOAD_SYM x21, g_list_container_ref
    cbz     x21, .Lrnco_out

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #32
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x21
    LOAD_SYM x2, mid_VG_removeAllViews
    mov     x3, #0
    blr     x9

    mov     w22, #0                 // total matched notes

    LOAD_SYM w9, g_current_folder
    cmp     w9, #FOLDER_TRASH
    b.ne    .Lrnco_buckets

    // Trash folder: single unified section
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    mov     x3, #0
    mov     w4, #-1
    mov     w5, #-1
    mov     w6, #0
    bl      ui_render_bucket_section
    mov     w22, w0
    b       .Lrnco_check_empty

.Lrnco_buckets:
    // If sorting by Title (1), render Pinned + single alphabetical "备忘录" section
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w23, [x9, #DB_HDR_SORT_MODE]

    // 1. Pinned section ("置顶")
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    adrp    x3, str_sec_pinned
    add     x3, x3, :lo12:str_sec_pinned
    mov     w4, #1
    mov     w5, #-1
    mov     w6, #ID_FOLD_PINNED
    bl      ui_render_bucket_section
    add     w22, w22, w0

    cbz     w23, .Lrnco_time_buckets
    // Alphabetical unpinned section
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    adrp    x3, str_folder_notes
    add     x3, x3, :lo12:str_folder_notes
    mov     w4, #0
    mov     w5, #-1
    mov     w6, #0
    bl      ui_render_bucket_section
    add     w22, w22, w0
    b       .Lrnco_check_empty

.Lrnco_time_buckets:
    // 2. Today ("今天")
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    adrp    x3, str_sec_today
    add     x3, x3, :lo12:str_sec_today
    mov     w4, #0
    mov     w5, #0
    mov     w6, #0
    bl      ui_render_bucket_section
    add     w22, w22, w0

    // 3. Previous 7 Days ("过去 7 天")
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    adrp    x3, str_sec_7days
    add     x3, x3, :lo12:str_sec_7days
    mov     w4, #0
    mov     w5, #1
    mov     w6, #0
    bl      ui_render_bucket_section
    add     w22, w22, w0

    // 4. Previous 30 Days ("过去 30 天")
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    adrp    x3, str_sec_30days
    add     x3, x3, :lo12:str_sec_30days
    mov     w4, #0
    mov     w5, #2
    mov     w6, #0
    bl      ui_render_bucket_section
    add     w22, w22, w0

.Lrnco_check_empty:
    cbnz    w22, .Lrnco_footer
    // Subtle iOS empty state ("无备忘录")
    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_empty_notes
    add     x2, x2, :lo12:str_empty_notes
    mov     w4, #16
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x23, x0

    mov     x9, #GRAVITY_CENTER
    str     x9, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_setGravity
    add     x3, sp, #64
    blr     x9

    mov     x0, x19
    mov     x1, x23
    mov     w2, #0
    mov     w3, #80
    mov     w4, #0
    mov     w5, #40
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x21
    mov     x2, x23
    bl      ui_add_view_lp

.Lrnco_footer:
    LOAD_SYM x23, g_bottom_count_ref
    cbz     x23, .Lrnco_pop
    cbnz    w22, 1f
    adrp    x24, str_empty_notes
    add     x24, x24, :lo12:str_empty_notes
    b       2f
1:  mov     w0, w22
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec
    adrp    x24, g_line_tmp_buf
    add     x24, x24, :lo12:g_line_tmp_buf
    mov     x0, x24
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    mov     x2, #64
    bl      asm_strcpy_cap
    mov     x0, x24
    adrp    x1, str_notes_count_sfx
    add     x1, x1, :lo12:str_notes_count_sfx
    mov     x2, #64
    bl      asm_strcat_cap
2:  mov     x0, x19
    mov     x1, x24
    bl      asm_utf8_to_jstring
    str     x0, [sp, #64]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_setText
    add     x3, sp, #64
    blr     x9

.Lrnco_pop:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

.Lrnco_out:
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret

// ============================================================================
//  MODULE G: AUTHENTIC iOS ANCHORED PULL-DOWN POPOVERS & BOTTOM SHEETS
// ============================================================================

// Helper: creates a pill button inside the `Aa` Format Sheet or Glass Sheet
// ui_add_sheet_pill(x0=env, x1=act, x2=row, x3=text_utf8, w4=sp_size, w5=bold, w6=view_id)
    .type ui_add_sheet_pill, %function
ui_add_sheet_pill:
    stp     x29, x30, [sp, #-112]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    str     x27, [sp, #80]

    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     x22, x3
    mov     w23, w4
    mov     w24, w5
    mov     w25, w6

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x22
    mov     w4, w23
    mov     w5, w24
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0

    mov     x9, #GRAVITY_CENTER
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x26
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #10
    mov     w4, #0
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x26
    mov     w2, #6
    mov     w3, #10
    mov     w4, #6
    mov     w5, #10
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     x1, x26
    mov     x2, x20
    mov     w3, w25
    bl      ui_bind_click

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x27, x0
    mov     x0, x19
    mov     x1, x27
    mov     w2, #3
    mov     w3, #3
    mov     w4, #3
    mov     w5, #3
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x21
    mov     x2, x26
    mov     x3, x27
    bl      ui_add_view_lp

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_DeleteLocalRef]
    mov     x0, x19
    mov     x1, x26
    blr     x9

    ldr     x27, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #112
    ret

// Mounts active popover or bottom sheet onto root FrameLayout `x2` if g_active_modal != 0
// ui_mount_active_modal(x0=env, x1=act, x2=root_frame)
    .type ui_mount_active_modal, %function
ui_mount_active_modal:
    stp     x29, x30, [sp, #-144]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    LOAD_SYM w22, g_active_modal
    cbz     w22, .Lmam_ret

    mov     x19, x0
    mov     x20, x1
    mov     x21, x2

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #64
    blr     x9

    // Full-screen translucent scrim (dismisses popover/sheet on outside tap!)
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x23, x0

    mov     w0, #THEME_SCRIM
    bl      theme_color
    // Popover menus use ultra-light scrim (0x14000000) like iOS UIMenu!
    cmp     w22, #MODAL_EDITOR_MORE
    b.hi    1f
    movz    w0, #0x0000
    movk    w0, #0x1400, lsl #16
1:  sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_View_setBgColor
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x23
    mov     x2, x20
    mov     w3, #ID_CLOSE_MODAL
    bl      ui_bind_click

    mov     x0, x19
    mov     x1, x21
    mov     x2, x23
    mov     w3, #MATCH_PARENT
    mov     w4, #MATCH_PARENT
    mov     w5, #GRAVITY_TOP_LEFT
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_frame_child_4m

    // Dispatch by modal type
    cmp     w22, #MODAL_LIST_MORE
    b.eq    .Lmam_list_pop
    cmp     w22, #MODAL_EDITOR_MORE
    b.eq    .Lmam_ed_pop
    cmp     w22, #MODAL_FORMAT_AA
    b.eq    .Lmam_aa_sheet
    cmp     w22, #MODAL_NEW_FOLDER
    b.eq    .Lmam_new_folder
    cmp     w22, #MODAL_GLASS_TUNER
    b.eq    .Lmam_glass_tuner
    cmp     w22, #MODAL_PIN_PAD
    b.eq    .Lmam_pin_pad
    cmp     w22, #MODAL_STATS
    b.eq    .Lmam_stats
    b       .Lmam_pop

// ----------------------------------------------------------------------------
//  1. MODAL_LIST_MORE: Top-Right Anchored iOS Pull-Down Liquid Glass Popover
// ----------------------------------------------------------------------------
.Lmam_list_pop:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_POPOVER_MENU
    mov     w3, #16
    mov     w4, #18
    bl      ui_set_ios_glass

    adrp    x25, g_notes_db
    add     x25, x25, :lo12:g_notes_db

    // Gallery / List toggle
    ldr     w9, [x25, #DB_HDR_VIEW_MODE]
    adrp    x3, str_pop_as_gallery
    add     x3, x3, :lo12:str_pop_as_gallery
    adrp    x10, str_pop_as_list
    add     x10, x10, :lo12:str_pop_as_list
    cmp     w9, #0
    csel    x3, x3, x10, eq
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w4, #SF_GALLERY
    mov     w5, #ID_TOGGLE_GALLERY
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Sort mode toggle
    ldr     w9, [x25, #DB_HDR_SORT_MODE]
    adrp    x3, str_pop_sort_title
    add     x3, x3, :lo12:str_pop_sort_title
    adrp    x10, str_pop_sort_date
    add     x10, x10, :lo12:str_pop_sort_date
    cmp     w9, #0
    csel    x3, x3, x10, eq
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w4, #SF_LINES_GRID
    mov     w5, #ID_TOGGLE_SORT
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Dark / Light appearance toggle
    ldr     w9, [x25, #DB_HDR_DARK_MODE]
    adrp    x3, str_pop_dark_mode
    add     x3, x3, :lo12:str_pop_dark_mode
    adrp    x10, str_pop_light_mode
    add     x10, x10, :lo12:str_pop_light_mode
    cmp     w9, #0
    csel    x3, x3, x10, eq
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w4, #SF_CHECKMARK
    mov     w5, #ID_TOGGLE_THEME
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Liquid Glass Translucency Tuner
    LOAD_SYM w9, g_current_folder
    cmp     w9, #FOLDER_TRASH
    cset    w7, ne                  // is_last unless in Trash
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_glass_tuner
    add     x3, x3, :lo12:str_pop_glass_tuner
    mov     w4, #SF_QUICKNOTE
    mov     w5, #ID_OPEN_GLASS_SHEET
    mov     w6, #0
    bl      ui_add_popover_item

    LOAD_SYM w9, g_current_folder
    cmp     w9, #FOLDER_TRASH
    b.ne    1f
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_empty_trash
    add     x3, x3, :lo12:str_pop_empty_trash
    mov     w4, #SF_TRASH
    mov     w5, #ID_EMPTY_TRASH
    mov     w6, #1
    mov     w7, #1
    bl      ui_add_popover_item
1:
    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #228
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_TOP_RIGHT
    mov     w6, #14
    mov     w7, #58
    bl      ui_add_frame_child_4m
    b       .Lmam_pop

// ----------------------------------------------------------------------------
//  2. MODAL_EDITOR_MORE: Top-Right Anchored iOS Editor Pull-Down Popover
// ----------------------------------------------------------------------------
.Lmam_ed_pop:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_POPOVER_MENU
    mov     w3, #16
    mov     w4, #18
    bl      ui_set_ios_glass

    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x25, x0

    ldr     w9, [x25, #NOTE_OFF_DELETED]
    cbz     w9, .Lmam_ed_normal
    // Deleted note options: Restore + Delete Permanently
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_restore
    add     x3, x3, :lo12:str_pop_restore
    mov     w4, #SF_FOLDER
    mov     w5, #ID_ED_RESTORE
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_del_perm
    add     x3, x3, :lo12:str_pop_del_perm
    mov     w4, #SF_TRASH
    mov     w5, #ID_ED_DELETE
    mov     w6, #1
    mov     w7, #1
    bl      ui_add_popover_item
    b       .Lmam_ed_mount

.Lmam_ed_normal:
    // Pin / Unpin
    ldr     w9, [x25, #NOTE_OFF_PINNED]
    adrp    x3, str_pop_pin
    add     x3, x3, :lo12:str_pop_pin
    adrp    x10, str_pop_unpin
    add     x10, x10, :lo12:str_pop_unpin
    cmp     w9, #0
    csel    x3, x3, x10, eq
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w4, #SF_PIN
    mov     w5, #ID_ED_PIN
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Lock / Remove Lock
    ldr     w9, [x25, #NOTE_OFF_LOCKED]
    adrp    x3, str_pop_lock
    add     x3, x3, :lo12:str_pop_lock
    adrp    x10, str_pop_unlock
    add     x10, x10, :lo12:str_pop_unlock
    cmp     w9, #0
    csel    x3, x3, x10, eq
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w4, #SF_LOCK
    mov     w5, #ID_ED_LOCK_TOGGLE
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Lines & Grids ("横线与网格")
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_lines_grids
    add     x3, x3, :lo12:str_pop_lines_grids
    mov     w4, #SF_LINES_GRID
    mov     w5, #ID_ED_CYCLE_PAPER
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Move Note ("移动备忘录")
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_move_note
    add     x3, x3, :lo12:str_pop_move_note
    mov     w4, #SF_FOLDER
    mov     w5, #ID_ED_MOVE_FOLDER
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Copy Full Text ("拷贝全文")
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_copy_note
    add     x3, x3, :lo12:str_pop_copy_note
    mov     w4, #SF_QUICKNOTE
    mov     w5, #ID_ED_COPY
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Document Stats ("文档字数与洞察")
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_stats
    add     x3, x3, :lo12:str_pop_stats
    mov     w4, #SF_SEARCH
    mov     w5, #ID_ED_OPEN_STATS
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_popover_item

    // Delete ("删除" in Destructive Red)
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    adrp    x3, str_pop_delete
    add     x3, x3, :lo12:str_pop_delete
    mov     w4, #SF_TRASH
    mov     w5, #ID_ED_DELETE
    mov     w6, #1
    mov     w7, #1
    bl      ui_add_popover_item

.Lmam_ed_mount:
    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #232
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_TOP_RIGHT
    mov     w6, #14
    mov     w7, #58
    bl      ui_add_frame_child_4m
    b       .Lmam_pop

// ----------------------------------------------------------------------------
//  3. MODAL_FORMAT_AA: Authentic iOS Bottom `Aa` Typography Format Sheet
// ----------------------------------------------------------------------------
.Lmam_aa_sheet:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_BOTTOM_SHEET
    mov     w3, #24
    mov     w4, #20
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x24
    mov     w2, #18
    mov     w3, #16
    mov     w4, #18
    mov     w5, #28
    bl      ui_set_padding_dp

    // Header row: "格式" + right close "完成"
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_aa_header
    add     x2, x2, :lo12:str_aa_header
    mov     w4, #17
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_btn_done
    add     x2, x2, :lo12:str_btn_done
    mov     w4, #16
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0

    mov     x0, x19
    mov     x1, x26
    mov     x2, x20
    mov     w3, #ID_CLOSE_MODAL
    bl      ui_bind_click

    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #2
    mov     w3, #0
    mov     w4, #2
    mov     w5, #12
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    // Row 1: [大标题 | 二级标题 | 副标题 | 正文 | 等宽]
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_title
    add     x3, x3, :lo12:str_aa_title
    mov     w4, #17
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_AA_TITLE
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_heading
    add     x3, x3, :lo12:str_aa_heading
    mov     w4, #15
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_AA_HEADING
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_subhead
    add     x3, x3, :lo12:str_aa_subhead
    mov     w4, #14
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_AA_SUBHEAD
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_body
    add     x3, x3, :lo12:str_aa_body
    mov     w4, #14
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_AA_BODY
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_mono
    add     x3, x3, :lo12:str_aa_mono
    mov     w4, #13
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_AA_MONO
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    // Row 2: [• 项目符号 | — 短划线 | 1. 编号 | ▍ 引用]
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_bullet
    add     x3, x3, :lo12:str_aa_bullet
    mov     w4, #14
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_AA_BULLET
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_dash
    add     x3, x3, :lo12:str_aa_dash
    mov     w4, #14
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_AA_DASH
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_number
    add     x3, x3, :lo12:str_aa_number
    mov     w4, #14
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_AA_NUMBER
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_aa_quote
    add     x3, x3, :lo12:str_aa_quote
    mov     w4, #14
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_AA_QUOTE
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #0
    mov     w3, #8
    mov     w4, #0
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #MATCH_PARENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_BOTTOM
    mov     w6, #8
    mov     w7, #8
    bl      ui_add_frame_child_4m
    b       .Lmam_pop

// ----------------------------------------------------------------------------
//  4. MODAL_NEW_FOLDER: iOS "新建文件夹" Sheet with Live EditText
// ----------------------------------------------------------------------------
.Lmam_new_folder:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_BOTTOM_SHEET
    mov     w3, #22
    mov     w4, #20
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x24
    mov     w2, #20
    mov     w3, #18
    mov     w4, #20
    mov     w5, #28
    bl      ui_set_padding_dp

    // Top bar: "取消" | "新建文件夹" | "存储"
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w28, w0

    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_btn_cancel
    add     x2, x2, :lo12:str_btn_cancel
    mov     w3, w28
    mov     w4, #16
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x20
    mov     w3, #ID_CLOSE_MODAL
    bl      ui_bind_click
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_new_folder_hdr
    add     x2, x2, :lo12:str_new_folder_hdr
    mov     w4, #17
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0
    mov     x9, #GRAVITY_CENTER_H
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setGravity
    add     x3, sp, #96
    blr     x9
    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_btn_save
    add     x2, x2, :lo12:str_btn_save
    mov     w3, w28
    mov     w4, #16
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x20
    mov     w3, #ID_CONFIRM_NEW_FOLDER
    bl      ui_bind_click
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #0
    mov     w3, #0
    mov     w4, #0
    mov     w5, #18
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    // Folder Name EditText inside inset card
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_EditText
    LOAD_SYM x2, mid_ET_init
    add     x3, sp, #96
    blr     x9
    mov     x26, x0

    mov     x0, x19
    mov     x1, x26
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #12
    mov     w4, #0
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x26
    mov     w2, #14
    mov     w3, #12
    mov     w4, #14
    mov     w5, #12
    bl      ui_set_padding_dp

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setTextColor
    add     x3, sp, #96
    blr     x9

    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setHintColor
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, str_new_folder_hint
    add     x1, x1, :lo12:str_new_folder_hint
    bl      asm_utf8_to_jstring
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setHint
    add     x3, sp, #96
    blr     x9

    mov     x9, #1
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_TV_setSingleLine
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, g_new_folder_et_ref
    add     x1, x1, :lo12:g_new_folder_et_ref
    mov     x2, x26
    bl      jni_replace_global_ref

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #MATCH_PARENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_CENTER
    mov     w6, #24
    mov     w7, #24
    bl      ui_add_frame_child_4m
    b       .Lmam_pop

// ----------------------------------------------------------------------------
//  5. MODAL_GLASS_TUNER: iOS 27 Liquid Glass Translucency Sheet
// ----------------------------------------------------------------------------
.Lmam_glass_tuner:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_BOTTOM_SHEET
    mov     w3, #24
    mov     w4, #20
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x24
    mov     w2, #20
    mov     w3, #18
    mov     w4, #20
    mov     w5, #28
    bl      ui_set_padding_dp

    adrp    x25, g_notes_db
    add     x25, x25, :lo12:g_notes_db
    ldr     w0, [x25, #DB_HDR_GLASS_FROST]
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec

    adrp    x26, g_line_tmp_buf
    add     x26, x26, :lo12:g_line_tmp_buf
    mov     x0, x26
    adrp    x1, str_glass_hdr_pfx
    add     x1, x1, :lo12:str_glass_hdr_pfx
    mov     x2, #120
    bl      asm_strcpy_cap
    mov     x0, x26
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    mov     x2, #120
    bl      asm_strcat_cap
    mov     x0, x26
    adrp    x1, str_pct_sign
    add     x1, x1, :lo12:str_pct_sign
    mov     x2, #120
    bl      asm_strcat_cap

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w4, #16
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0

    mov     x0, x19
    adrp    x1, g_glass_label_ref
    add     x1, x1, :lo12:g_glass_label_ref
    mov     x2, x26
    bl      jni_replace_global_ref

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    bl      ui_add_view_lp

    // Live Preview Bar
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_glass_preview
    add     x2, x2, :lo12:str_glass_preview
    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_glass_preview
    add     x2, x2, :lo12:str_glass_preview
    mov     w4, #13
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0

    mov     x0, x19
    mov     x1, x26
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #14
    mov     w4, #6
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x26
    mov     w2, #14
    mov     w3, #10
    mov     w4, #14
    mov     w5, #10
    bl      ui_set_padding_dp

    mov     x0, x19
    adrp    x1, g_glass_preview_ref
    add     x1, x1, :lo12:g_glass_preview_ref
    mov     x2, x26
    bl      jni_replace_global_ref

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x27, x0
    mov     x0, x19
    mov     x1, x27
    mov     w2, #0
    mov     w3, #10
    mov     w4, #0
    mov     w5, #10
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    mov     x3, x27
    bl      ui_add_view_lp

    // SeekBar (0..100)
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_SeekBar
    LOAD_SYM x2, mid_SB_init
    add     x3, sp, #96
    blr     x9
    mov     x26, x0

    mov     x9, #100
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_SB_setMax
    add     x3, sp, #96
    blr     x9

    ldr     w9, [x25, #DB_HDR_GLASS_FROST]
    uxtw    x9, w9
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_SB_setProgress
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x1, cls_GlassSeekListener
    LOAD_SYM x2, mid_GSL_init
    cbz     x1, 1f
    cbz     x2, 1f
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    add     x3, sp, #96
    blr     x9
    cbz     x0, 1f
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_SB_setListener
    add     x3, sp, #96
    blr     x9
1:
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    bl      ui_add_view_lp

    // 3 Quick Presets row
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_frost_clear
    add     x3, x3, :lo12:str_frost_clear
    mov     w4, #13
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_FROST_CLEAR
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_frost_bal
    add     x3, x3, :lo12:str_frost_bal
    mov     w4, #13
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_FROST_BALANCED
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_frost_tint
    add     x3, x3, :lo12:str_frost_tint
    mov     w4, #13
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_FROST_TINTED
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #0
    mov     w3, #10
    mov     w4, #0
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #MATCH_PARENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_BOTTOM
    mov     w6, #8
    mov     w7, #8
    bl      ui_add_frame_child_4m
    b       .Lmam_pop

// ----------------------------------------------------------------------------
//  6. MODAL_PIN_PAD: iOS Notes 4-Digit Passcode Lock Sheet
// ----------------------------------------------------------------------------
.Lmam_pin_pad:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x9, #GRAVITY_CENTER_H
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_BOTTOM_SHEET
    mov     w3, #26
    mov     w4, #22
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x24
    mov     w2, #22
    mov     w3, #20
    mov     w4, #22
    mov     w5, #28
    bl      ui_set_padding_dp

    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     w2, #SF_LOCK
    mov     w4, #28
    bl      sf_make_icon_view
    mov     x25, x0
    mov     x0, x19
    mov     w1, #28
    mov     w2, #28
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_pin_title
    add     x2, x2, :lo12:str_pin_title
    mov     w4, #18
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #0
    mov     w3, #8
    mov     w4, #0
    mov     w5, #2
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_pin_sub
    add     x2, x2, :lo12:str_pin_sub
    mov     w4, #13
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    // 4-dot PIN indicator string (● / ○)
    LOAD_SYM w25, g_pin_entry_len
    adrp    x26, str_pin_dots_0
    add     x26, x26, :lo12:str_pin_dots_0
    cmp     w25, #1
    b.ne    1f
    adrp    x26, str_pin_dots_1
    add     x26, x26, :lo12:str_pin_dots_1
1:  cmp     w25, #2
    b.ne    2f
    adrp    x26, str_pin_dots_2
    add     x26, x26, :lo12:str_pin_dots_2
2:  cmp     w25, #3
    b.ne    3f
    adrp    x26, str_pin_dots_3
    add     x26, x26, :lo12:str_pin_dots_3
3:  mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w4, #20
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #0
    mov     w3, #12
    mov     w4, #0
    mov     w5, #12
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    // Keypad rows 1..3 (digits 1..9)
    mov     w27, #1
.Lpin_row_lp:
    cmp     w27, #9
    b.gt    .Lpin_last_row
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     w28, #0
.Lpin_col_lp:
    cmp     w28, #3
    b.ge    .Lpin_row_mount
    add     w0, w27, w28
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec
    add     w6, w27, w28
    add     w6, w6, #ID_PIN_DIGIT_BASE
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, g_num_str_buf
    add     x3, x3, :lo12:g_num_str_buf
    mov     w4, #20
    mov     w5, #TYPEFACE_BOLD
    bl      ui_add_sheet_pill
    add     w28, w28, #1
    b       .Lpin_col_lp

.Lpin_row_mount:
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp
    add     w27, w27, #3
    b       .Lpin_row_lp

.Lpin_last_row:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_btn_cancel
    add     x3, x3, :lo12:str_btn_cancel
    mov     w4, #15
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_CLOSE_MODAL
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_digit_0
    add     x3, x3, :lo12:str_digit_0
    mov     w4, #20
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_PIN_DIGIT_BASE
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_btn_del_char
    add     x3, x3, :lo12:str_btn_del_char
    mov     w4, #16
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_PIN_BACKSPACE
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #MATCH_PARENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_BOTTOM
    mov     w6, #8
    mov     w7, #8
    bl      ui_add_frame_child_4m
    b       .Lmam_pop

// ----------------------------------------------------------------------------
//  7. MODAL_STATS: Document Word/Paragraph/Checklist/Sketch Insights Sheet
// ----------------------------------------------------------------------------
.Lmam_stats:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_BOTTOM_SHEET
    mov     w3, #24
    mov     w4, #20
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x24
    mov     w2, #22
    mov     w3, #20
    mov     w4, #22
    mov     w5, #28
    bl      ui_set_padding_dp

    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x25, x0

    add     x0, x25, #NOTE_OFF_BODY
    bl      asm_count_utf8_stats
    mov     w26, w0                 // chars
    mov     w27, w1                 // paragraphs

    adrp    x28, g_line_tmp_buf
    add     x28, x28, :lo12:g_line_tmp_buf
    mov     x0, x28
    adrp    x1, str_stats_pfx
    add     x1, x1, :lo12:str_stats_pfx
    mov     x2, #240
    bl      asm_strcpy_cap

    mov     w0, w26
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec
    mov     x0, x28
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    mov     x2, #240
    bl      asm_strcat_cap

    mov     x0, x28
    adrp    x1, str_stats_mid
    add     x1, x1, :lo12:str_stats_mid
    mov     x2, #240
    bl      asm_strcat_cap

    mov     w0, w27
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec
    mov     x0, x28
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    mov     x2, #240
    bl      asm_strcat_cap

    mov     x0, x28
    adrp    x1, str_stats_sk
    add     x1, x1, :lo12:str_stats_sk
    mov     x2, #240
    bl      asm_strcat_cap

    mov     x9, #NOTE_OFF_SKETCH_CNT
    ldr     w0, [x25, x9]
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec
    mov     x0, x28
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    mov     x2, #240
    bl      asm_strcat_cap

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_pop_stats
    add     x2, x2, :lo12:str_pop_stats
    mov     w4, #18
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    bl      ui_add_view_lp

    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x28
    mov     w4, #15
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #4
    bl      ui_new_label
    mov     x26, x0
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x27, x0
    mov     x0, x19
    mov     x1, x27
    mov     w2, #0
    mov     w3, #10
    mov     w4, #0
    mov     w5, #14
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    mov     x3, x27
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_pop_export_md
    add     x3, x3, :lo12:str_pop_export_md
    mov     w4, #15
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_ED_SHARE_MD
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    adrp    x3, str_btn_done
    add     x3, x3, :lo12:str_btn_done
    mov     w4, #15
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_CLOSE_MODAL
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #MATCH_PARENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_BOTTOM
    mov     w6, #8
    mov     w7, #8
    bl      ui_add_frame_child_4m

.Lmam_pop:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

.Lmam_ret:
    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #144
    ret

// ============================================================================
//  MODULE H: SCREEN 0 — AUTHENTIC iOS FOLDERS VIEW ("文件夹")
// ============================================================================

// Helper: Adds one authentic iOS Folder Row `[Gold SF Icon]  [Title]  [Count] [›]`
// ui_add_ios_folder_row(x0=env, x1=act, x2=card, w3=sf_icon, w4=folder_code, w5=is_last)
    .type ui_add_ios_folder_row, %function
ui_add_ios_folder_row:
    stp     x29, x30, [sp, #-112]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     w22, w3                 // sf_icon
    mov     w23, w4                 // folder_code
    mov     w24, w5                 // is_last

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #24
    blr     x9

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x25
    mov     w2, #16
    mov     w3, #13
    mov     w4, #14
    mov     w5, #13
    bl      ui_set_padding_dp

    add     w3, w23, #ID_OPEN_FOLDER_BASE
    mov     x0, x19
    mov     x1, x25
    mov     x2, x20
    bl      ui_bind_click

    // Left SF-Symbol vector icon in Apple Notes Gold
    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     w2, w22
    mov     w4, #22
    bl      sf_make_icon_view
    mov     x26, x0

    mov     x0, x19
    mov     w1, #22
    mov     w2, #22
    mov     w3, #0
    bl      ui_new_lp
    mov     x27, x0
    mov     x0, x19
    mov     x1, x27
    mov     w2, #0
    mov     w3, #0
    mov     w4, #14
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     x3, x27
    bl      ui_add_view_lp

    // Folder Name
    mov     w0, w23
    bl      folder_name_utf8
    mov     x26, x0

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w4, #16
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    // Count label
    mov     w0, w23
    bl      db_count_folder
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec

    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w28, w0

    mov     x0, x19
    mov     x1, x20
    adrp    x2, g_num_str_buf
    add     x2, x2, :lo12:g_num_str_buf
    mov     w3, w28
    mov     w4, #16
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0

    mov     x0, x19
    mov     x1, x26
    mov     w2, #0
    mov     w3, #0
    mov     w4, #6
    mov     w5, #0
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    // Right SF_CHEVRON_RIGHT in tertiary gray
    mov     w0, #THEME_TEXT_TERTIARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     w2, #SF_CHEVRON_RIGHT
    mov     w4, #14
    bl      sf_make_icon_view
    mov     x26, x0

    mov     x0, x19
    mov     w1, #14
    mov     w2, #14
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x21
    mov     x2, x25
    bl      ui_add_view_lp

    cbnz    w24, .Lafr_pop
    // Exact 52dp left-inset iOS Folder hairline divider!
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    mov     w3, #52
    bl      ui_add_hairline

.Lafr_pop:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #112
    ret

    .global render_screen_folders
    .type render_screen_folders, %function
render_screen_folders:
    stp     x29, x30, [sp, #-144]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #128
    blr     x9

    // Clear Screen 1/2 live refs
    mov     x0, x19
    adrp    x1, g_list_container_ref
    add     x1, x1, :lo12:g_list_container_ref
    mov     x2, #0
    bl      jni_replace_global_ref
    mov     x0, x19
    adrp    x1, g_bottom_count_ref
    add     x1, x1, :lo12:g_bottom_count_ref
    mov     x2, #0
    bl      jni_replace_global_ref
    mov     x0, x19
    adrp    x1, g_edit_title_ref
    add     x1, x1, :lo12:g_edit_title_ref
    mov     x2, #0
    bl      jni_replace_global_ref
    mov     x0, x19
    adrp    x1, g_edit_body_ref
    add     x1, x1, :lo12:g_edit_body_ref
    mov     x2, #0
    bl      jni_replace_global_ref

    bl      asm_collect_hashtags

    // Clean iOS #F2F2F7 / #000000 grouped root FrameLayout
    mov     x0, x19
    mov     x1, x20
    mov     w2, #THEME_BG_GROUPED
    bl      ui_build_ios_root
    mov     x21, x0                 // root FrameLayout

    // Full-bleed ScrollView
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_ScrollView
    LOAD_SYM x2, mid_SV_init
    add     x3, sp, #96
    blr     x9
    mov     x22, x0

    str     xzr, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_SV_setVScrollBar
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x23, x0                 // scroll content column

    mov     x0, x19
    mov     x1, x23
    mov     w2, #16
    mov     w3, #60
    mov     w4, #16
    mov     w5, #110
    bl      ui_set_padding_dp

    // Large Title: "文件夹" (33sp Bold)
    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_hdr_folders
    add     x2, x2, :lo12:str_hdr_folders
    mov     w4, #33
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x24, x0

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x25, x0
    mov     x0, x19
    mov     x1, x25
    mov     w2, #4
    mov     w3, #0
    mov     w4, #4
    mov     w5, #14
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    mov     x3, x25
    bl      ui_add_view_lp

    // 1. Standalone Inset-Grouped Card: "快速备忘录"
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #12
    mov     w4, #1
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, #SF_QUICKNOTE
    mov     w4, #FOLDER_QUICK
    mov     w5, #1
    bl      ui_add_ios_folder_row

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x25, x0
    mov     x0, x19
    mov     x1, x25
    mov     w2, #0
    mov     w3, #0
    mov     w4, #0
    mov     w5, #18
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    mov     x3, x25
    bl      ui_add_view_lp

    // 2. Collapsible "iCloud" Section Header
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x24
    mov     w2, #4
    mov     w3, #4
    mov     w4, #4
    mov     w5, #8
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     x1, x24
    mov     x2, x20
    mov     w3, #ID_FOLD_ICLOUD
    bl      ui_bind_click

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_sec_icloud
    add     x2, x2, :lo12:str_sec_icloud
    mov     w4, #19
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    adrp    x27, g_notes_db
    add     x27, x27, :lo12:g_notes_db
    ldr     w28, [x27, #DB_HDR_FOLD_FLAGS]
    tst     w28, #1
    mov     w2, #SF_CHEVRON_DOWN
    mov     w3, #SF_CHEVRON_RIGHT
    csel    w26, w3, w2, ne

    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     w2, w26
    mov     w4, #16
    bl      sf_make_icon_view
    mov     x25, x0
    mov     x0, x19
    mov     w1, #16
    mov     w2, #16
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    bl      ui_add_view_lp

    tbnz    w28, #0, .Lfld_tags_sec

    // Unified Continuous iCloud Inset-Grouped Card!
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #12
    mov     w4, #1
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, #SF_FOLDER
    mov     w4, #FOLDER_ALL_ICLOUD
    mov     w5, #0
    bl      ui_add_ios_folder_row

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, #SF_FOLDER
    mov     w4, #FOLDER_NOTES
    mov     w5, #0
    bl      ui_add_ios_folder_row

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, #SF_FOLDER
    mov     w4, #FOLDER_WORK
    mov     w5, #0
    bl      ui_add_ios_folder_row

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, #SF_FOLDER
    mov     w4, #FOLDER_PERSONAL
    mov     w5, #0
    bl      ui_add_ios_folder_row

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, #SF_FOLDER
    mov     w4, #FOLDER_TRAVEL
    mov     w5, #0
    bl      ui_add_ios_folder_row

    // User-Created Custom Folders (10 .. 10 + cust_count - 1)
    ldr     w25, [x27, #DB_HDR_CUST_FCOUNT]
    mov     w26, #0
.Lfld_cust_lp:
    cmp     w26, w25
    b.hs    .Lfld_trash_row
    add     w4, w26, #FOLDER_CUSTOM_BASE
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, #SF_FOLDER
    mov     w5, #0
    bl      ui_add_ios_folder_row
    add     w26, w26, #1
    b       .Lfld_cust_lp

.Lfld_trash_row:
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, #SF_TRASH
    mov     w4, #FOLDER_TRASH
    mov     w5, #1
    bl      ui_add_ios_folder_row

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x25, x0
    mov     x0, x19
    mov     x1, x25
    mov     w2, #0
    mov     w3, #0
    mov     w4, #0
    mov     w5, #20
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    mov     x3, x25
    bl      ui_add_view_lp

.Lfld_tags_sec:
    LOAD_SYM w25, g_tag_total
    cbz     w25, .Lfld_mount_scroll

    // Collapsible "标签" Section Header
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x24
    mov     w2, #4
    mov     w3, #4
    mov     w4, #4
    mov     w5, #8
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     x1, x24
    mov     x2, x20
    mov     w3, #ID_FOLD_TAGS
    bl      ui_bind_click

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_sec_tags
    add     x2, x2, :lo12:str_sec_tags
    mov     w4, #19
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    bl      ui_add_view_lp

    tst     w28, #2
    mov     w2, #SF_CHEVRON_DOWN
    mov     w3, #SF_CHEVRON_RIGHT
    csel    w26, w3, w2, ne
    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     w2, w26
    mov     w4, #16
    bl      sf_make_icon_view
    mov     x26, x0
    mov     x0, x19
    mov     w1, #16
    mov     w2, #16
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    bl      ui_add_view_lp

    tbnz    w28, #1, .Lfld_mount_scroll

    // Horizontal Scrollable `#标签` Chips inside inset-grouped card
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_HScrollView
    LOAD_SYM x2, mid_HSV_init
    add     x3, sp, #96
    blr     x9
    mov     x24, x0

    str     xzr, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_HSV_setHScrollBar
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #12
    mov     w4, #1
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x26, x0

    mov     x0, x19
    mov     x1, x26
    mov     w2, #12
    mov     w3, #12
    mov     w4, #12
    mov     w5, #12
    bl      ui_set_padding_dp

    mov     w27, #0
.Lfld_tag_lp:
    cmp     w27, w25
    b.hs    .Lfld_tag_done

    adrp    x2, g_tag_table
    add     x2, x2, :lo12:g_tag_table
    uxtw    x17, w27
    add     x2, x2, x17, lsl #5
    str     x2, [sp, #104]
    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w3, w0
    ldr     x2, [sp, #104]
    mov     x0, x19
    mov     x1, x20
    mov     w4, #14
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x28, x0

    mov     x0, x19
    mov     x1, x28
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #14
    mov     w4, #0
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x28
    mov     w2, #12
    mov     w3, #6
    mov     w4, #12
    mov     w5, #6
    bl      ui_set_padding_dp

    add     w3, w27, #FOLDER_TAG_BASE
    add     w3, w3, #ID_OPEN_FOLDER_BASE
    mov     x0, x19
    mov     x1, x28
    mov     x2, x20
    bl      ui_bind_click

    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    str     x0, [sp, #104]
    mov     x1, x0
    mov     x0, x19
    mov     w2, #0
    mov     w3, #0
    mov     w4, #8
    mov     w5, #0
    bl      ui_lp_margins_dp
    ldr     x3, [sp, #104]
    mov     x0, x19
    mov     x1, x26
    mov     x2, x28
    bl      ui_add_view_lp

    add     w27, w27, #1
    b       .Lfld_tag_lp

.Lfld_tag_done:
    str     x26, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_VG_addView
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    bl      ui_add_view_lp

.Lfld_mount_scroll:
    str     x23, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_VG_addView
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x21
    mov     x2, x22
    mov     w3, #MATCH_PARENT
    mov     w4, #MATCH_PARENT
    mov     w5, #GRAVITY_TOP_LEFT
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_frame_child_4m

    // Floating Top-Right Liquid Glass `•••` Button
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x24, x0
    mov     x9, #GRAVITY_CENTER
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9
    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #20
    mov     w4, #10
    bl      ui_set_ios_glass

    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w28, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, w28
    mov     w4, #SF_ELLIPSIS_CIRCLE
    mov     w5, #ID_OPEN_MORE_MENU
    mov     w6, #38
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #WRAP_CONTENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_TOP_RIGHT
    mov     w6, #16
    mov     w7, #14
    bl      ui_add_frame_child_4m

    // Floating Bottom Thumb-Zone Bar: [New Folder]  [Search Pill]  [Compose]
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    // Left circular New Folder Liquid Glass pill
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0
    mov     x0, x19
    mov     x1, x25
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #22
    mov     w4, #12
    bl      ui_set_ios_glass
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w3, w28
    mov     w4, #SF_NEW_FOLDER
    mov     w5, #ID_OPEN_NEW_FOLDER
    mov     w6, #44
    bl      ui_add_sf_icon_btn
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    // Center translucent Search Pill (jumps straight to All iCloud search)
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0
    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9
    mov     x0, x19
    mov     x1, x25
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #22
    mov     w4, #12
    bl      ui_set_ios_glass
    mov     x0, x19
    mov     x1, x25
    mov     w2, #14
    mov     w3, #11
    mov     w4, #14
    mov     w5, #11
    bl      ui_set_padding_dp
    mov     x0, x19
    mov     x1, x25
    mov     x2, x20
    mov     w3, #ID_JUMP_SEARCH
    bl      ui_bind_click

    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w27, w0
    mov     x0, x19
    mov     x1, x20
    mov     w2, #SF_SEARCH
    mov     w3, w27
    mov     w4, #16
    bl      sf_make_icon_view
    mov     x26, x0
    mov     x0, x19
    mov     w1, #16
    mov     w2, #16
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_search_hint
    add     x2, x2, :lo12:str_search_hint
    mov     w3, w27
    mov     w4, #15
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #8
    mov     w3, #0
    mov     w4, #0
    mov     w5, #0
    bl      ui_set_padding_dp
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #10
    mov     w3, #0
    mov     w4, #10
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    // Right circular Compose Liquid Glass pill
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0
    mov     x0, x19
    mov     x1, x25
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #22
    mov     w4, #12
    bl      ui_set_ios_glass
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w3, w28
    mov     w4, #SF_COMPOSE
    mov     w5, #ID_NEW_NOTE
    mov     w6, #44
    bl      ui_add_sf_icon_btn
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #MATCH_PARENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_BOTTOM
    mov     w6, #16
    mov     w7, #16
    bl      ui_add_frame_child_4m

    // Mount active modal/popover if open
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    bl      ui_mount_active_modal

    str     x21, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_setContentView
    add     x3, sp, #96
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #144
    ret

// ============================================================================
//  MODULE I: SCREEN 1 — AUTHENTIC iOS NOTES LIST & GALLERY VIEW
// ============================================================================

    .global render_screen_notes_list
    .type render_screen_notes_list, %function
render_screen_notes_list:
    stp     x29, x30, [sp, #-144]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #128
    blr     x9

    bl      asm_collect_hashtags

    mov     x0, x19
    mov     x1, x20
    mov     w2, #THEME_BG_GROUPED
    bl      ui_build_ios_root
    mov     x21, x0                 // root FrameLayout

    // Full-bleed ScrollView
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_ScrollView
    LOAD_SYM x2, mid_SV_init
    add     x3, sp, #96
    blr     x9
    mov     x22, x0

    str     xzr, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_SV_setVScrollBar
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x23, x0

    mov     x0, x19
    mov     x1, x23
    mov     w2, #16
    mov     w3, #62
    mov     w4, #16
    mov     w5, #124
    bl      ui_set_padding_dp

    // Large Folder Title (32sp Bold)
    LOAD_SYM w0, g_current_folder
    bl      folder_name_utf8
    mov     x24, x0

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w4, #32
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x24, x0

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x25, x0
    mov     x0, x19
    mov     x1, x25
    mov     w2, #4
    mov     w3, #0
    mov     w4, #4
    mov     w5, #6
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    mov     x3, x25
    bl      ui_add_view_lp

    // Dynamic Notes Container (`g_list_container_ref`)
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     x0, x19
    adrp    x1, g_list_container_ref
    add     x1, x1, :lo12:g_list_container_ref
    mov     x2, x24
    bl      jni_replace_global_ref

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x23
    mov     x2, x24
    bl      ui_add_view_lp

    str     x23, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_VG_addView
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x21
    mov     x2, x22
    mov     w3, #MATCH_PARENT
    mov     w4, #MATCH_PARENT
    mov     w5, #GRAVITY_TOP_LEFT
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_frame_child_4m

    // Floating Top Navigation Bar: Left `[‹ 文件夹]` Pill + Right `[Gallery | •••]` Pill
    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w28, w0

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x24, x0
    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x24
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9
    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #20
    mov     w4, #10
    bl      ui_set_ios_glass
    mov     x0, x19
    mov     x1, x24
    mov     w2, #10
    mov     w3, #7
    mov     w4, #14
    mov     w5, #7
    bl      ui_set_padding_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x20
    mov     w3, #ID_GO_FOLDERS
    bl      ui_bind_click

    mov     x0, x19
    mov     x1, x20
    mov     w2, #SF_CHEVRON_LEFT
    mov     w3, w28
    mov     w4, #18
    bl      sf_make_icon_view
    mov     x25, x0
    mov     x0, x19
    mov     w1, #18
    mov     w2, #18
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_hdr_folders
    add     x2, x2, :lo12:str_hdr_folders
    mov     w3, w28
    mov     w4, #16
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0
    mov     x0, x19
    mov     x1, x25
    mov     w2, #3
    mov     w3, #0
    mov     w4, #0
    mov     w5, #0
    bl      ui_set_padding_dp
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #WRAP_CONTENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_TOP_LEFT
    mov     w6, #16
    mov     w7, #14
    bl      ui_add_frame_child_4m

    // Top-Right `[Gallery | •••]` Floating Liquid Glass Pill
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x24, x0
    mov     x0, x19
    mov     x1, x24
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #20
    mov     w4, #10
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, w28
    mov     w4, #SF_GALLERY
    mov     w5, #ID_TOGGLE_GALLERY
    mov     w6, #38
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     x1, x20
    mov     x2, x24
    mov     w3, w28
    mov     w4, #SF_ELLIPSIS_CIRCLE
    mov     w5, #ID_OPEN_MORE_MENU
    mov     w6, #38
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #WRAP_CONTENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_TOP_RIGHT
    mov     w6, #16
    mov     w7, #14
    bl      ui_add_frame_child_4m

    // Floating Bottom Stack: centered `"N 个备忘录"` + `[Search Capsule]  [Compose]`
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0

    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w27, w0

    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_empty_notes
    add     x2, x2, :lo12:str_empty_notes
    mov     w3, w27
    mov     w4, #11
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0

    mov     x9, #GRAVITY_CENTER_H
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, g_bottom_count_ref
    add     x1, x1, :lo12:g_bottom_count_ref
    mov     x2, x25
    bl      jni_replace_global_ref

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #0
    mov     w3, #0
    mov     w4, #0
    mov     w5, #6
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    // Bottom Row: Live Liquid Glass Search Capsule + Circular Compose Pill
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0
    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x26, x0
    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x26
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9
    mov     x0, x19
    mov     x1, x26
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #22
    mov     w4, #12
    bl      ui_set_ios_glass
    mov     x0, x19
    mov     x1, x26
    mov     w2, #14
    mov     w3, #4
    mov     w4, #10
    mov     w5, #4
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     x1, x20
    mov     w2, #SF_SEARCH
    mov     w3, w27
    mov     w4, #16
    bl      sf_make_icon_view
    mov     x23, x0
    mov     x0, x19
    mov     w1, #16
    mov     w2, #16
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x23
    bl      ui_add_view_lp

    // Live Search EditText
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_EditText
    LOAD_SYM x2, mid_ET_init
    add     x3, sp, #96
    blr     x9
    mov     x23, x0

    str     xzr, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_View_setBgColor
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x23
    mov     w2, #8
    mov     w3, #6
    mov     w4, #6
    mov     w5, #6
    bl      ui_set_padding_dp

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_setTextColor
    add     x3, sp, #96
    blr     x9

    sxtw    x0, w27
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_setHintColor
    add     x3, sp, #96
    blr     x9

    mov     w9, #15
    scvtf   s0, w9
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_setTextSize
    add     x3, sp, #96
    blr     x9

    mov     x9, #1
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_setSingleLine
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, str_search_hint
    add     x1, x1, :lo12:str_search_hint
    bl      asm_utf8_to_jstring
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_setHint
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, g_search_query
    add     x1, x1, :lo12:g_search_query
    bl      asm_utf8_to_jstring
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_setText
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x1, cls_SearchWatcher
    LOAD_SYM x2, mid_SW_init
    cbz     x1, 1f
    cbz     x2, 1f
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    add     x3, sp, #96
    blr     x9
    cbz     x0, 1f
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_TV_addTextWatcher
    add     x3, sp, #96
    blr     x9
1:
    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x23
    bl      ui_add_view_lp

    // Subtle `×` clear button inside search capsule
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_clear_x
    add     x2, x2, :lo12:str_clear_x
    mov     w3, w27
    mov     w4, #14
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x23, x0
    mov     x0, x19
    mov     x1, x23
    mov     w2, #6
    mov     w3, #4
    mov     w4, #6
    mov     w5, #4
    bl      ui_set_padding_dp
    mov     x0, x19
    mov     x1, x23
    mov     x2, x20
    mov     w3, #ID_CLEAR_SEARCH
    bl      ui_bind_click
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x23
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    // Right circular Compose button (hidden in Trash)
    LOAD_SYM w9, g_current_folder
    cmp     w9, #FOLDER_TRASH
    b.eq    2f
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #22
    mov     w4, #12
    bl      ui_set_ios_glass
    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w3, w28
    mov     w4, #SF_COMPOSE
    mov     w5, #ID_NEW_NOTE
    mov     w6, #44
    bl      ui_add_sf_icon_btn
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x23, x0
    mov     x0, x19
    mov     x1, x23
    mov     w2, #10
    mov     w3, #0
    mov     w4, #0
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     x3, x23
    bl      ui_add_view_lp
2:
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x24
    mov     w3, #MATCH_PARENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_BOTTOM
    mov     w6, #16
    mov     w7, #14
    bl      ui_add_frame_child_4m

    // Populate time-bucketed cards / gallery cells
    mov     x0, x19
    mov     x1, x20
    bl      ui_refresh_notes_cards_only

    // Mount active popover/sheet if open
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    bl      ui_mount_active_modal

    str     x21, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_setContentView
    add     x3, sp, #96
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #144
    ret

// ============================================================================
//  MODULE J: SCREEN 2 — AUTHENTIC iOS SEAMLESS PAPER EDITOR, TILED GRIDS,
//            CHECKLIST CIRCLES, 2-COL ROUNDED TABLES & LIVE 120FPS SKETCH PAD
// ============================================================================

    .global render_screen_editor
    .type render_screen_editor, %function
render_screen_editor:
    stp     x29, x30, [sp, #-288]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]

    mov     x19, x0
    mov     x20, x1

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #160
    blr     x9

    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x22, x0                 // NoteRecord*

    // Seamless Paper Root FrameLayout
    mov     x0, x19
    mov     x1, x20
    mov     w2, #THEME_BG_PAPER
    bl      ui_build_ios_root
    mov     x21, x0                 // root FrameLayout

    // Full-bleed Paper ScrollView
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_ScrollView
    LOAD_SYM x2, mid_SV_init
    add     x3, sp, #96
    blr     x9
    mov     x23, x0

    mov     x9, #1
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_SV_setFillViewport
    add     x3, sp, #96
    blr     x9

    // Paper Column inside ScrollView with Tiled Paper Lines & Grids!
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x24, x0                 // paper column

    ldr     w2, [x22, #NOTE_OFF_PAPER]
    mov     x0, x19
    mov     x1, x24
    bl      ui_apply_paper_texture

    mov     x0, x19
    mov     x1, x24
    mov     w2, #20
    mov     w3, #66
    mov     w4, #20
    mov     w5, #120
    bl      ui_set_padding_dp

    // Top Centered Date (tapping toggles character count like real iOS Notes!)
    adrp    x25, g_line_tmp_buf
    add     x25, x25, :lo12:g_line_tmp_buf
    mov     x0, x25
    add     x1, x22, #NOTE_OFF_DATE_STR
    mov     x2, #128
    bl      asm_strcpy_cap

    LOAD_SYM w9, g_show_char_count
    cbz     w9, 1f
    mov     x0, x25
    adrp    x1, str_dot_sep
    add     x1, x1, :lo12:str_dot_sep
    mov     x2, #128
    bl      asm_strcat_cap
    add     x0, x22, #NOTE_OFF_BODY
    bl      asm_count_utf8_stats
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec
    mov     x0, x25
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    mov     x2, #128
    bl      asm_strcat_cap
    mov     x0, x25
    adrp    x1, str_chars_sfx
    add     x1, x1, :lo12:str_chars_sfx
    mov     x2, #128
    bl      asm_strcat_cap
1:
    mov     w0, #THEME_TEXT_SECONDARY
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w4, #12
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #1
    bl      ui_new_label
    mov     x25, x0

    mov     x9, #GRAVITY_CENTER_H
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x25
    mov     x2, x20
    mov     w3, #ID_ED_TOGGLE_CHARCNT
    bl      ui_bind_click

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #0
    mov     w3, #0
    mov     w4, #0
    mov     w5, #8
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x26
    bl      ui_add_view_lp

    // Seamless Bold 24sp Title EditText (`g_edit_title_ref`)
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_EditText
    LOAD_SYM x2, mid_ET_init
    add     x3, sp, #96
    blr     x9
    mov     x25, x0

    str     xzr, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_View_setBgColor
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x25
    mov     w2, #0
    mov     w3, #4
    mov     w4, #0
    mov     w5, #8
    bl      ui_set_padding_dp

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setTextColor
    add     x3, sp, #96
    blr     x9

    mov     w0, #THEME_TEXT_TERTIARY
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setHintColor
    add     x3, sp, #96
    blr     x9

    mov     w9, #24
    scvtf   s0, w9
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setTextSize
    add     x3, sp, #96
    blr     x9

    LOAD_SYM x9, obj_Typeface_BOLD
    mov     x10, #TYPEFACE_BOLD
    str     x9,  [sp, #96]
    str     x10, [sp, #104]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setTypeface
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, str_title_hint
    add     x1, x1, :lo12:str_title_hint
    bl      asm_utf8_to_jstring
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setHint
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    add     x1, x22, #NOTE_OFF_TITLE
    bl      asm_utf8_to_jstring
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setText
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, g_edit_title_ref
    add     x1, x1, :lo12:g_edit_title_ref
    mov     x2, x25
    bl      jni_replace_global_ref

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    // ------------------------------------------------------------------------
    //  Interactive Canvas-Drawn Checklists (when `○ ` / `● ` lines exist!)
    // ------------------------------------------------------------------------
    add     x0, x22, #NOTE_OFF_BODY
    bl      asm_checklist_stats
    mov     w25, w0                 // total checklist items
    cbz     w25, .Led_tables
    cmp     w25, #16
    mov     w9, #16
    csel    w25, w25, w9, ls

    mov     w26, #0
.Led_chk_lp:
    cmp     w26, w25
    b.hs    .Led_tables

    add     x0, x22, #NOTE_OFF_BODY
    mov     w1, w26
    adrp    x2, g_line_tmp_buf
    add     x2, x2, :lo12:g_line_tmp_buf
    mov     w3, #180
    bl      asm_get_checklist_item
    cbz     w0, .Led_tables
    mov     w27, w0                 // 1=unchecked, 2=checked

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x28, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x28
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x28
    mov     w2, #2
    mov     w3, #7
    mov     w4, #4
    mov     w5, #7
    bl      ui_set_padding_dp

    add     w3, w26, #ID_CHECK_TOGGLE_BASE
    mov     x0, x19
    mov     x1, x28
    mov     x2, x20
    bl      ui_bind_click

    // Gold filled circle if checked, secondary gray outline circle if open!
    cmp     w27, #2
    mov     w0, #THEME_ACCENT
    mov     w1, #THEME_TEXT_SECONDARY
    csel    w0, w0, w1, eq
    bl      theme_color
    mov     w3, w0
    cmp     w27, #2
    mov     w2, #SF_CHECK_FILLED
    mov     w1, #SF_CHECK_EMPTY
    csel    w2, w2, w1, eq
    mov     x0, x19
    mov     x1, x20
    mov     w4, #22
    bl      sf_make_icon_view
    str     x0, [sp, #112]

    mov     x0, x19
    mov     w1, #22
    mov     w2, #22
    mov     w3, #0
    bl      ui_new_lp
    mov     x1, x0
    str     x1, [sp, #120]
    mov     x0, x19
    mov     w2, #0
    mov     w3, #0
    mov     w4, #10
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x28
    ldr     x2, [sp, #112]
    ldr     x3, [sp, #120]
    bl      ui_add_view_lp

    cmp     w27, #2
    mov     w0, #THEME_TEXT_SECONDARY
    mov     w1, #THEME_TEXT_PRIMARY
    csel    w0, w0, w1, eq
    bl      theme_color
    mov     w3, w0
    mov     x0, x19
    mov     x1, x20
    adrp    x2, g_line_tmp_buf
    add     x2, x2, :lo12:g_line_tmp_buf
    mov     w4, #16
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #2
    bl      ui_new_label
    mov     x2, x0
    str     x2, [sp, #112]
    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x28
    ldr     x2, [sp, #112]
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x28
    bl      ui_add_view_lp

    add     w26, w26, #1
    b       .Led_chk_lp

    // ------------------------------------------------------------------------
    //  Authentic iOS 2-Column Rounded Table Card (when `| A | B |` lines exist)
    // ------------------------------------------------------------------------
.Led_tables:
    add     x0, x22, #NOTE_OFF_BODY
    mov     w1, #-1
    mov     x2, #0
    mov     x3, #0
    mov     w4, #0
    bl      asm_get_table_row
    mov     w25, w0                 // table row count
    cbz     w25, .Led_sketch_pad
    cmp     w25, #12
    mov     w9, #12
    csel    w25, w25, w9, ls

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x26, x0                 // table card

    mov     x0, x19
    mov     x1, x26
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #10
    mov     w4, #1
    bl      ui_set_ios_glass

    mov     w27, #0
.Led_tbl_lp:
    cmp     w27, w25
    b.hs    .Led_tbl_mount

    add     x0, x22, #NOTE_OFF_BODY
    mov     w1, w27
    add     x2, sp, #128            // col0 buf (72B: 128..199)
    add     x3, sp, #200            // col1 buf (72B: 200..271)
    mov     w4, #70
    bl      asm_get_table_row

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x28, x0

    cmp     w27, #0
    cset    w5, eq                  // row 0 = bold table header
    str     w5, [sp, #112]
    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    ldr     w5, [sp, #112]
    mov     x0, x19
    mov     x1, x20
    add     x2, sp, #128
    mov     w4, #14
    mov     w6, #2
    bl      ui_new_label
    str     x0, [sp, #120]
    mov     x1, x0
    mov     x0, x19
    mov     w2, #12
    mov     w3, #10
    mov     w4, #12
    mov     w5, #10
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x28
    ldr     x2, [sp, #120]
    bl      ui_add_view_lp

    // 1px vertical cell divider
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    str     x0, [sp, #120]
    mov     w0, #THEME_DIVIDER
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    ldr     x1, [sp, #120]
    LOAD_SYM x2, mid_View_setBgColor
    add     x3, sp, #96
    blr     x9
    str     xzr, [sp, #96]
    mov     x9, #MATCH_PARENT
    str     x9, [sp, #104]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_LayoutParams
    LOAD_SYM x2, mid_LP_init2
    add     x3, sp, #96
    blr     x9
    // Set width = 2px cleanly
    mov     x9, #2
    str     x9,  [sp, #96]
    mov     x9, #MATCH_PARENT
    str     x9,  [sp, #104]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_LayoutParams
    LOAD_SYM x2, mid_LP_init2
    add     x3, sp, #96
    blr     x9
    mov     x3, x0
    mov     x0, x19
    mov     x1, x28
    ldr     x2, [sp, #120]
    bl      ui_add_view_lp

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    mov     w3, w0
    ldr     w5, [sp, #112]
    mov     x0, x19
    mov     x1, x20
    add     x2, sp, #200
    mov     w4, #14
    mov     w6, #2
    bl      ui_new_label
    str     x0, [sp, #120]
    mov     x1, x0
    mov     x0, x19
    mov     w2, #12
    mov     w3, #10
    mov     w4, #12
    mov     w5, #10
    bl      ui_set_padding_dp

    mov     x0, x19
    mov     w1, #0
    mov     w2, #WRAP_CONTENT
    mov     w3, #FLOAT_ONE_BITS
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x28
    ldr     x2, [sp, #120]
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x26
    mov     x2, x28
    bl      ui_add_view_lp

    add     w27, w27, #1
    cmp     w27, w25
    b.hs    .Led_tbl_mount
    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w3, #0
    bl      ui_add_hairline
    b       .Led_tbl_lp

.Led_tbl_mount:
    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x27, x0
    mov     x0, x19
    mov     x1, x27
    mov     w2, #0
    mov     w3, #8
    mov     w4, #0
    mov     w5, #10
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x26
    mov     x3, x27
    bl      ui_add_view_lp

    // ------------------------------------------------------------------------
    //  Live 120fps Finger Handwriting & Sketch Canvas (when open or has strokes)
    // ------------------------------------------------------------------------
.Led_sketch_pad:
    mov     x9, #NOTE_OFF_SKETCH_OPEN
    ldr     w10, [x22, x9]
    mov     x9, #NOTE_OFF_SKETCH_CNT
    ldr     w11, [x22, x9]
    orr     w10, w10, w11
    cbz     w10, .Led_body_et

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_VERTICAL
    bl      ui_new_linear
    mov     x25, x0                 // sketch container card

    mov     x0, x19
    mov     x1, x25
    mov     w2, #GLASS_INSET_CARD
    mov     w3, #14
    mov     w4, #2
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x25
    mov     w2, #10
    mov     w3, #8
    mov     w4, #10
    mov     w5, #10
    bl      ui_set_padding_dp

    // Apple Pencil Ink Selector Bar: [黑 | 金 | 蓝 | 红 | 绿 | 清空]
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x26, x0

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    adrp    x3, str_ink_black
    add     x3, x3, :lo12:str_ink_black
    mov     w4, #12
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_SKETCH_PEN_BLACK
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    adrp    x3, str_ink_gold
    add     x3, x3, :lo12:str_ink_gold
    mov     w4, #12
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_SKETCH_PEN_GOLD
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    adrp    x3, str_ink_blue
    add     x3, x3, :lo12:str_ink_blue
    mov     w4, #12
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_SKETCH_PEN_BLUE
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    adrp    x3, str_ink_red
    add     x3, x3, :lo12:str_ink_red
    mov     w4, #12
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_SKETCH_PEN_RED
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    adrp    x3, str_ink_green
    add     x3, x3, :lo12:str_ink_green
    mov     w4, #12
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #ID_SKETCH_PEN_GREEN
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    adrp    x3, str_ink_clear
    add     x3, x3, :lo12:str_ink_clear
    mov     w4, #12
    mov     w5, #TYPEFACE_NORMAL
    mov     w6, #ID_SKETCH_CLEAR
    bl      ui_add_sheet_pill

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    // Live 680x320 vector-backed Sketch ImageView
    mov     x0, x19
    mov     x1, x20
    mov     x2, x22
    mov     w3, #680
    mov     w4, #320
    mov     w5, #1
    bl      ui_build_sketch_view
    mov     x26, x0

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #175
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x27, x0
    mov     x0, x19
    mov     x1, x27
    mov     w2, #0
    mov     w3, #8
    mov     w4, #0
    mov     w5, #10
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    mov     x3, x27
    bl      ui_add_view_lp

    // ------------------------------------------------------------------------
    //  Seamless Full-Bleed Body EditText (`g_edit_body_ref`)
    // ------------------------------------------------------------------------
.Led_body_et:
    str     x20, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_NewObjectA]
    mov     x0, x19
    LOAD_SYM x1, cls_EditText
    LOAD_SYM x2, mid_ET_init
    add     x3, sp, #96
    blr     x9
    mov     x25, x0

    str     xzr, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_View_setBgColor
    add     x3, sp, #96
    blr     x9

    mov     x9, #GRAVITY_TOP_LEFT
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setGravity
    add     x3, sp, #96
    blr     x9

    mov     w0, #320
    bl      dp_to_px
    uxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_View_setMinHeight
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x25
    mov     w2, #0
    mov     w3, #8
    mov     w4, #0
    mov     w5, #40
    bl      ui_set_padding_dp

    mov     w0, #THEME_TEXT_PRIMARY
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setTextColor
    add     x3, sp, #96
    blr     x9

    mov     w0, #THEME_TEXT_TERTIARY
    bl      theme_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setHintColor
    add     x3, sp, #96
    blr     x9

    mov     w9, #17
    scvtf   s0, w9
    fmov    w9, s0
    uxtw    x9, w9
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setTextSize
    add     x3, sp, #96
    blr     x9

    // Monospace option from `Aa` sheet
    LOAD_SYM w9, g_editor_mono_mode
    cbz     w9, 1f
    LOAD_SYM x9, obj_Typeface_MONO
    str     x9,  [sp, #96]
    str     xzr, [sp, #104]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setTypeface
    add     x3, sp, #96
    blr     x9
1:
    // Comfortable 1.35x line spacing (0x3FACCCCD)
    str     xzr, [sp, #96]
    movz    w9, #0xCCCD
    movk    w9, #0x3FAC, lsl #16
    uxtw    x9, w9
    str     x9, [sp, #104]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setLineSpacing
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, str_body_hint
    add     x1, x1, :lo12:str_body_hint
    bl      asm_utf8_to_jstring
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setHint
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    add     x1, x22, #NOTE_OFF_BODY
    bl      asm_utf8_to_jstring
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_TV_setText
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    adrp    x1, g_edit_body_ref
    add     x1, x1, :lo12:g_edit_body_ref
    mov     x2, x25
    bl      jni_replace_global_ref

    mov     x0, x19
    mov     w1, #MATCH_PARENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x24
    mov     x2, x25
    bl      ui_add_view_lp

    str     x24, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x23
    LOAD_SYM x2, mid_VG_addView
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x21
    mov     x2, x23
    mov     w3, #MATCH_PARENT
    mov     w4, #MATCH_PARENT
    mov     w5, #GRAVITY_TOP_LEFT
    mov     w6, #0
    mov     w7, #0
    bl      ui_add_frame_child_4m

    // ------------------------------------------------------------------------
    //  Floating Top Liquid Glass Navigation Bar:
    //  Left: `[‹]` Back Pill | Right: `[Undo | Redo | Share | •••]` + `[✓]` Done
    // ------------------------------------------------------------------------
    mov     w0, #THEME_ACCENT
    bl      theme_color
    mov     w28, w0

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0
    mov     x0, x19
    mov     x1, x25
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #20
    mov     w4, #10
    bl      ui_set_ios_glass
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w3, w28
    mov     w4, #SF_CHEVRON_LEFT
    mov     w5, #ID_ED_BACK
    mov     w6, #38
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     x1, x21
    mov     x2, x25
    mov     w3, #WRAP_CONTENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_TOP_LEFT
    mov     w6, #14
    mov     w7, #14
    bl      ui_add_frame_child_4m

    // Top-Right Container: `[Undo | Redo | Share | •••]` Pill + Golden `[✓]` Done Circle
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0
    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #20
    mov     w4, #10
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w3, w28
    mov     w4, #SF_UNDO
    mov     w5, #ID_ED_UNDO
    mov     w6, #36
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w3, w28
    mov     w4, #SF_REDO
    mov     w5, #ID_ED_REDO
    mov     w6, #36
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w3, w28
    mov     w4, #SF_SHARE
    mov     w5, #ID_ED_SHARE_MD
    mov     w6, #36
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w3, w28
    mov     w4, #SF_ELLIPSIS_CIRCLE
    mov     w5, #ID_OPEN_MORE_MENU
    mov     w6, #36
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    // iOS 26/27 Golden Checkmark Done Circle (`GLASS_GOLD_CIRCLE`)
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #GLASS_GOLD_CIRCLE
    mov     w3, #20
    mov     w4, #10
    bl      ui_set_ios_glass

    mov     w3, #-1                 // crisp white checkmark on gold circle
    mov     x0, x19
    mov     x1, x20
    mov     x2, x26
    mov     w4, #SF_CHECKMARK
    mov     w5, #ID_ED_DONE
    mov     w6, #38
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x27, x0
    mov     x0, x19
    mov     x1, x27
    mov     w2, #8
    mov     w3, #0
    mov     w4, #0
    mov     w5, #0
    bl      ui_lp_margins_dp
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    mov     x3, x27
    bl      ui_add_view_lp

    mov     x0, x19
    mov     x1, x21
    mov     x2, x25
    mov     w3, #WRAP_CONTENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_TOP_RIGHT
    mov     w6, #14
    mov     w7, #14
    bl      ui_add_frame_child_4m

    // ------------------------------------------------------------------------
    //  Floating Bottom 5-Action Apple Notes Liquid Glass Capsule:
    //  [Aa]   [Checklist]   [Table]   [= Math]   [Sketch Pen]
    // ------------------------------------------------------------------------
    mov     x0, x19
    mov     x1, x20
    mov     w2, #ORIENTATION_HORIZONTAL
    bl      ui_new_linear
    mov     x25, x0

    mov     x9, #GRAVITY_CENTER_V
    str     x9, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x25
    LOAD_SYM x2, mid_LL_setGravity
    add     x3, sp, #96
    blr     x9

    mov     x0, x19
    mov     x1, x25
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #24
    mov     w4, #14
    bl      ui_set_ios_glass

    mov     x0, x19
    mov     x1, x25
    mov     w2, #14
    mov     w3, #4
    mov     w4, #14
    mov     w5, #4
    bl      ui_set_padding_dp

    // 1. `Aa` Typography button
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_bar_aa
    add     x2, x2, :lo12:str_bar_aa
    mov     w3, w28
    mov     w4, #17
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #12
    mov     w3, #8
    mov     w4, #12
    mov     w5, #8
    bl      ui_set_padding_dp
    mov     x0, x19
    mov     x1, x26
    mov     x2, x20
    mov     w3, #ID_BAR_AA
    bl      ui_bind_click
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    // 2. SF_CHECKLIST
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w3, w28
    mov     w4, #SF_CHECKLIST
    mov     w5, #ID_BAR_CHECKLIST
    mov     w6, #44
    bl      ui_add_sf_icon_btn

    // 3. SF_TABLE
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w3, w28
    mov     w4, #SF_TABLE
    mov     w5, #ID_BAR_TABLE
    mov     w6, #44
    bl      ui_add_sf_icon_btn

    // 4. `∑=` Math Notes solver button
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_bar_math
    add     x2, x2, :lo12:str_bar_math
    mov     w3, w28
    mov     w4, #16
    mov     w5, #TYPEFACE_BOLD
    mov     w6, #1
    bl      ui_new_label
    mov     x26, x0
    mov     x0, x19
    mov     x1, x26
    mov     w2, #12
    mov     w3, #8
    mov     w4, #12
    mov     w5, #8
    bl      ui_set_padding_dp
    mov     x0, x19
    mov     x1, x26
    mov     x2, x20
    mov     w3, #ID_BAR_MATH
    bl      ui_bind_click
    mov     x0, x19
    mov     w1, #WRAP_CONTENT
    mov     w2, #WRAP_CONTENT
    mov     w3, #0
    bl      ui_new_lp
    mov     x3, x0
    mov     x0, x19
    mov     x1, x25
    mov     x2, x26
    bl      ui_add_view_lp

    // 5. SF_SKETCH Handwriting Pad toggle
    mov     x0, x19
    mov     x1, x20
    mov     x2, x25
    mov     w3, w28
    mov     w4, #SF_SKETCH
    mov     w5, #ID_BAR_SKETCH
    mov     w6, #44
    bl      ui_add_sf_icon_btn

    mov     x0, x19
    mov     x1, x21
    mov     x2, x25
    mov     w3, #WRAP_CONTENT
    mov     w4, #WRAP_CONTENT
    mov     w5, #GRAVITY_BOTTOM_CENTER
    mov     w6, #16
    mov     w7, #16
    bl      ui_add_frame_child_4m

    // Mount active popover (`•••`) or `Aa` sheet if open
    mov     x0, x19
    mov     x1, x20
    mov     x2, x21
    bl      ui_mount_active_modal

    str     x21, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x20
    LOAD_SYM x2, mid_Act_setContentView
    add     x3, sp, #96
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9

    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #288
    ret

// Dispatches to active screen (0 = Folders, 1 = Notes List, 2 = Editor)
    .type render_active_screen, %function
render_active_screen:
    LOAD_SYM w9, g_current_screen
    cbz     w9, render_screen_folders
    cmp     w9, #SCREEN_EDITOR
    b.eq    render_screen_editor
    b       render_screen_notes_list

// ============================================================================
//  MODULE K: 7 EXPORTED JNI ENTRY POINTS (AAPCS64 + FLOAT S0/S1 COMPLIANT)
// ============================================================================

// 1. Java_com_iosnotes_asm_NativeBridge_onCreate(JNIEnv* x0, jclass x1, Activity x2)
    .global Java_com_iosnotes_asm_NativeBridge_onCreate
    .type Java_com_iosnotes_asm_NativeBridge_onCreate, %function
Java_com_iosnotes_asm_NativeBridge_onCreate:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]

    mov     x19, x0
    mov     x20, x2
    mov     x1, x20
    bl      jni_init_once

    mov     x0, x19
    mov     x1, x20
    bl      render_active_screen

    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

// 2. Java_com_iosnotes_asm_NativeBridge_onPause(JNIEnv* x0, jclass x1, Activity x2)
    .global Java_com_iosnotes_asm_NativeBridge_onPause
    .type Java_com_iosnotes_asm_NativeBridge_onPause, %function
Java_com_iosnotes_asm_NativeBridge_onPause:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]

    mov     x19, x0
    mov     x20, x2

    LOAD_SYM w9, g_current_screen
    cmp     w9, #SCREEN_EDITOR
    b.ne    1f
    mov     x0, x19
    mov     x1, x20
    mov     w2, #0
    bl      editor_commit_fields
1:
    bl      db_save

    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

// 3. Java_com_iosnotes_asm_NativeBridge_onBackPressed(JNIEnv* x0, jclass x1, Activity x2) -> jboolean
    .global Java_com_iosnotes_asm_NativeBridge_onBackPressed
    .type Java_com_iosnotes_asm_NativeBridge_onBackPressed, %function
Java_com_iosnotes_asm_NativeBridge_onBackPressed:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]

    mov     x19, x0
    mov     x20, x2

    // 1. If a popover or bottom sheet is open, dismiss it first
    LOAD_SYM w9, g_active_modal
    cbz     w9, .Lobp_screen
    STORE_SYM wzr, g_active_modal
    mov     x0, x19
    mov     x1, x20
    bl      render_active_screen
    mov     w0, #1
    b       .Lobp_ret

.Lobp_screen:
    LOAD_SYM w9, g_current_screen
    cmp     w9, #SCREEN_EDITOR
    b.eq    .Lobp_from_ed
    cmp     w9, #SCREEN_NOTES_LIST
    b.eq    .Lobp_from_list
    mov     w0, #0                  // on Folders root -> let Android finish/minimize
    b       .Lobp_ret

.Lobp_from_ed:
    mov     x0, x19
    mov     x1, x20
    bl      ui_hide_keyboard
    mov     x0, x19
    mov     x1, x20
    mov     w2, #1
    bl      editor_commit_fields
    bl      db_save
    mov     w9, #SCREEN_NOTES_LIST
    STORE_SYM w9, g_current_screen
    mov     x0, x19
    mov     x1, x20
    bl      render_screen_notes_list
    mov     w0, #1
    b       .Lobp_ret

.Lobp_from_list:
    mov     x0, x19
    mov     x1, x20
    bl      ui_hide_keyboard
    adrp    x9, g_search_query
    strb    wzr, [x9, :lo12:g_search_query]
    mov     w9, #SCREEN_FOLDERS
    STORE_SYM w9, g_current_screen
    mov     x0, x19
    mov     x1, x20
    bl      render_screen_folders
    mov     w0, #1

.Lobp_ret:
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

// 4. Java_com_iosnotes_asm_NativeBridge_onSearchChanged(JNIEnv* x0, jclass x1, Activity x2, jstring x3)
    .global Java_com_iosnotes_asm_NativeBridge_onSearchChanged
    .type Java_com_iosnotes_asm_NativeBridge_onSearchChanged, %function
Java_com_iosnotes_asm_NativeBridge_onSearchChanged:
    stp     x29, x30, [sp, #-32]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]

    mov     x19, x0
    mov     x20, x2
    mov     x1, x3
    adrp    x2, g_search_query
    add     x2, x2, :lo12:g_search_query
    mov     x3, #128
    bl      asm_jstring_to_utf8

    mov     x0, x19
    mov     x1, x20
    bl      ui_refresh_notes_cards_only

    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #32
    ret

// 5. Java_com_iosnotes_asm_NativeBridge_onGlassFrostChanged(JNIEnv* x0, jclass x1, Activity x2, jint w3, jboolean w4)
    .global Java_com_iosnotes_asm_NativeBridge_onGlassFrostChanged
    .type Java_com_iosnotes_asm_NativeBridge_onGlassFrostChanged, %function
Java_com_iosnotes_asm_NativeBridge_onGlassFrostChanged:
    stp     x29, x30, [sp, #-64]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]

    mov     x19, x0
    mov     x20, x2
    mov     w21, w3                 // progress 0..100
    mov     w22, w4                 // isStop

    cmp     w21, #0
    csel    w21, wzr, w21, lt
    cmp     w21, #100
    mov     w9, #100
    csel    w21, w9, w21, gt

    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    str     w21, [x9, #DB_HDR_GLASS_FROST]

    cbnz    w22, .Lgfc_commit

    // Live drag: update percentage label & preview pill without tearing down SeekBar
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #16
    blr     x9

    LOAD_SYM x10, g_glass_label_ref
    cbz     x10, 1f
    mov     w0, w21
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    bl      asm_u32_to_dec
    adrp    x0, g_line_tmp_buf
    add     x0, x0, :lo12:g_line_tmp_buf
    adrp    x1, str_glass_hdr_pfx
    add     x1, x1, :lo12:str_glass_hdr_pfx
    mov     x2, #120
    bl      asm_strcpy_cap
    adrp    x0, g_line_tmp_buf
    add     x0, x0, :lo12:g_line_tmp_buf
    adrp    x1, g_num_str_buf
    add     x1, x1, :lo12:g_num_str_buf
    mov     x2, #120
    bl      asm_strcat_cap
    adrp    x0, g_line_tmp_buf
    add     x0, x0, :lo12:g_line_tmp_buf
    adrp    x1, str_pct_sign
    add     x1, x1, :lo12:str_pct_sign
    mov     x2, #120
    bl      asm_strcat_cap

    mov     x0, x19
    adrp    x1, g_line_tmp_buf
    add     x1, x1, :lo12:g_line_tmp_buf
    bl      asm_utf8_to_jstring
    str     x0, [sp, #48]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    LOAD_SYM x1, g_glass_label_ref
    LOAD_SYM x2, mid_TV_setText
    add     x3, sp, #48
    blr     x9
1:
    LOAD_SYM x1, g_glass_preview_ref
    cbz     x1, 2f
    mov     x0, x19
    mov     w2, #GLASS_FLOATING_PILL
    mov     w3, #14
    mov     w4, #6
    bl      ui_set_ios_glass
2:
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
    b       .Lgfc_out

.Lgfc_commit:
    bl      db_save
    mov     x0, x19
    mov     x1, x20
    bl      render_active_screen

.Lgfc_out:
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #64
    ret

// 6. Java_com_iosnotes_asm_NativeBridge_onSketchTouch(JNIEnv* x0, jclass x1,
//      Activity x2, View x3, jint action w4, jfloat x s0, jfloat y s1) -> jboolean
    .global Java_com_iosnotes_asm_NativeBridge_onSketchTouch
    .type Java_com_iosnotes_asm_NativeBridge_onSketchTouch, %function
Java_com_iosnotes_asm_NativeBridge_onSketchTouch:
    stp     x29, x30, [sp, #-112]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]
    stp     x27, x28, [sp, #80]
    // Preserve incoming float coordinates s0, s1 immediately on stack!
    stp     s0, s1, [sp, #96]

    mov     x19, x0                 // env
    mov     x20, x2                 // act
    mov     x21, x3                 // ImageView
    mov     w22, w4                 // actionMasked (0=DOWN, 1=UP, 2=MOVE)

    // Lazily resolve View.getWidth() / View.getHeight() once
    LOAD_SYM x2, mid_View_getWidth
    cbnz    x2, .Lost_dims
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_GetMethodID]
    mov     x0, x19
    LOAD_SYM x1, cls_View
    adrp    x2, mn_getWidth
    add     x2, x2, :lo12:mn_getWidth
    adrp    x3, ms_ret_I
    add     x3, x3, :lo12:ms_ret_I
    blr     x9
    STORE_SYM x0, mid_View_getWidth
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_ExceptionClear]
    mov     x0, x19
    blr     x9

    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_GetMethodID]
    mov     x0, x19
    LOAD_SYM x1, cls_View
    adrp    x2, mn_getHeight
    add     x2, x2, :lo12:mn_getHeight
    adrp    x3, ms_ret_I
    add     x3, x3, :lo12:ms_ret_I
    blr     x9
    STORE_SYM x0, mid_View_getHeight
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_ExceptionClear]
    mov     x0, x19
    blr     x9

.Lost_dims:
    mov     w23, #680               // fallback width
    mov     w24, #320               // fallback height
    cbz     x21, .Lost_norm
    LOAD_SYM x2, mid_View_getWidth
    cbz     x2, .Lost_norm
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallIntMethodA]
    mov     x0, x19
    mov     x1, x21
    mov     x3, #0
    blr     x9
    cmp     w0, #16
    csel    w23, w0, w23, gt

    LOAD_SYM x2, mid_View_getHeight
    cbz     x2, .Lost_norm
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallIntMethodA]
    mov     x0, x19
    mov     x1, x21
    mov     x3, #0
    blr     x9
    cmp     w0, #16
    csel    w24, w0, w24, gt

.Lost_norm:
    // Normalize touch (s0, s1) into DPI-independent 0..1000 space
    ldp     s0, s1, [sp, #96]
    mov     w9, #1000
    scvtf   s2, w9
    scvtf   s3, w23
    scvtf   s4, w24
    fmul    s0, s0, s2
    fdiv    s0, s0, s3
    fmul    s1, s1, s2
    fdiv    s1, s1, s4
    fcvtzs  w25, s0                 // nx
    fcvtzs  w26, s1                 // ny

    // Clamp nx, ny into [0, 1000]
    cmp     w25, #0
    csel    w25, wzr, w25, lt
    cmp     w25, #1000
    mov     w9, #1000
    csel    w25, w9, w25, gt

    cmp     w26, #0
    csel    w26, wzr, w26, lt
    cmp     w26, #1000
    mov     w9, #1000
    csel    w26, w9, w26, gt

    cmp     w22, #0                 // ACTION_DOWN
    b.ne    .Lost_move_up
    STORE_SYM w25, g_sketch_last_x
    STORE_SYM w26, g_sketch_last_y
    mov     w9, #1
    STORE_SYM w9, g_sketch_is_down
    mov     w0, #1
    b       .Lost_ret

.Lost_move_up:
    LOAD_SYM w9, g_sketch_is_down
    cbz     w9, .Lost_done_true

    LOAD_SYM w23, g_sketch_last_x
    LOAD_SYM w24, g_sketch_last_y

    // Manhattan delta threshold (>= 4 units on MOVE, or >= 1 on UP)
    subs    w9, w25, w23
    cneg    w9, w9, mi
    subs    w10, w26, w24
    cneg    w10, w10, mi
    add     w9, w9, w10
    cmp     w22, #1
    b.eq    .Lost_record_seg
    cmp     w9, #4
    b.lt    .Lost_check_up

.Lost_record_seg:
    LOAD_SYM w0, g_editing_index
    cmp     w0, #0
    b.lt    .Lost_check_up
    bl      db_get_note_ptr
    mov     x27, x0                 // NoteRecord*

    mov     x9, #NOTE_OFF_SKETCH_CNT
    ldr     w28, [x27, x9]
    cmp     w28, #MAX_SKETCH_SEGS
    b.hs    .Lost_draw_live

    // Persist 8-byte vector segment: u16 x0, u16 y0, u16 x1, u16 (y1 | pen<<12)
    mov     x10, #NOTE_OFF_SKETCH_DATA
    add     x10, x27, x10
    add     x10, x10, w28, uxtw #3
    strh    w23, [x10, #0]
    strh    w24, [x10, #2]
    strh    w25, [x10, #4]
    LOAD_SYM w11, g_sketch_pen_idx
    and     w11, w11, #7
    and     w12, w26, #0x0FFF
    orr     w12, w12, w11, lsl #12
    strh    w12, [x10, #6]

    add     w28, w28, #1
    mov     x9, #NOTE_OFF_SKETCH_CNT
    str     w28, [x27, x9]

.Lost_draw_live:
    // Draw anti-aliased stroke directly onto cached Canvas + invalidate View!
    LOAD_SYM x9, g_sketch_canvas_ref
    LOAD_SYM x10, g_sketch_paint_ref
    cbz     x9, .Lost_upd_last
    cbz     x10, .Lost_upd_last

    LOAD_SYM w0, g_sketch_pen_idx
    bl      sketch_ink_color
    sxtw    x0, w0
    str     x0, [sp, #96]
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    LOAD_SYM x1, g_sketch_paint_ref
    LOAD_SYM x2, mid_Paint_setColor
    add     x3, sp, #96
    blr     x9

    LOAD_SYM w11, g_sketch_bmp_w
    LOAD_SYM w12, g_sketch_bmp_h
    mov     w13, #1000
    mul     w3, w23, w11
    udiv    w3, w3, w13
    mul     w4, w24, w12
    udiv    w4, w4, w13
    mul     w5, w25, w11
    udiv    w5, w5, w13
    mul     w6, w26, w12
    udiv    w6, w6, w13

    mov     x0, x19
    LOAD_SYM x1, g_sketch_canvas_ref
    LOAD_SYM x2, g_sketch_paint_ref
    bl      cvs_line

    cbz     x21, .Lost_upd_last
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallVoidMethodA]
    mov     x0, x19
    mov     x1, x21
    LOAD_SYM x2, mid_View_invalidate
    mov     x3, #0
    blr     x9

.Lost_upd_last:
    STORE_SYM w25, g_sketch_last_x
    STORE_SYM w26, g_sketch_last_y

.Lost_check_up:
    cmp     w22, #1                 // ACTION_UP
    b.ne    .Lost_done_true
    STORE_SYM wzr, g_sketch_is_down
    bl      db_save

.Lost_done_true:
    mov     w0, #1

.Lost_ret:
    ldp     x27, x28, [sp, #80]
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #112
    ret

// 7. Java_com_iosnotes_asm_NativeBridge_onViewClicked(JNIEnv* x0, jclass x1, Activity x2, jint w3)
    .global Java_com_iosnotes_asm_NativeBridge_onViewClicked
    .type Java_com_iosnotes_asm_NativeBridge_onViewClicked, %function
Java_com_iosnotes_asm_NativeBridge_onViewClicked:
    stp     x29, x30, [sp, #-96]!
    mov     x29, sp
    stp     x19, x20, [sp, #16]
    stp     x21, x22, [sp, #32]
    stp     x23, x24, [sp, #48]
    stp     x25, x26, [sp, #64]

    mov     x19, x0                 // env
    mov     x20, x2                 // act
    mov     w21, w3                 // view_id

    mov     x1, x20
    bl      jni_init_once

    // If currently in Editor, commit live EditText buffers before mutating state
    LOAD_SYM w9, g_current_screen
    cmp     w9, #SCREEN_EDITOR
    b.ne    .Lovc_ranges
    cmp     w21, #ID_ED_UNDO
    b.eq    .Lovc_ranges
    cmp     w21, #ID_ED_REDO
    b.eq    .Lovc_ranges
    mov     x0, x19
    mov     x1, x20
    mov     w2, #0
    bl      editor_commit_fields

.Lovc_ranges:
    // 1. PIN Keypad Digit (3700..3709)
    sub     w9, w21, #ID_PIN_DIGIT_BASE
    cmp     w9, #10
    b.lo    .Lovc_pin_digit
    cmp     w21, #ID_PIN_BACKSPACE
    b.eq    .Lovc_pin_bs

    // 2. Interactive Checklist Circle Toggle (3500..3531)
    sub     w9, w21, #ID_CHECK_TOGGLE_BASE
    cmp     w9, #32
    b.lo    .Lovc_chk_toggle

    // 3. Open Note Card (2000..2063)
    sub     w9, w21, #ID_OPEN_NOTE_BASE
    cmp     w9, #MAX_NOTES
    b.lo    .Lovc_open_note

    // 4. Open Folder Row / Tag Chip (1100..1199)
    sub     w9, w21, #ID_OPEN_FOLDER_BASE
    cmp     w9, #100
    b.lo    .Lovc_open_folder

    // 5. Sketch Ink Pen / Clear (3050..3055)
    sub     w9, w21, #ID_SKETCH_PEN_BLACK
    cmp     w9, #5
    b.lo    .Lovc_sketch_pen
    cmp     w21, #ID_SKETCH_CLEAR
    b.eq    .Lovc_sketch_clear

    // 6. `Aa` Typography Format Sheet Actions (3030..3038)
    sub     w9, w21, #ID_AA_TITLE
    cmp     w9, #9
    b.lo    .Lovc_aa_action

    // 7. Individual Navigation & Popover Actions
    cmp     w21, #ID_CLOSE_MODAL
    b.eq    .Lovc_close_modal
    cmp     w21, #ID_OPEN_MORE_MENU
    b.eq    .Lovc_open_more
    cmp     w21, #ID_GO_FOLDERS
    b.eq    .Lovc_go_folders
    cmp     w21, #ID_JUMP_SEARCH
    b.eq    .Lovc_jump_search
    cmp     w21, #ID_CLEAR_SEARCH
    b.eq    .Lovc_clear_search
    cmp     w21, #ID_TOGGLE_THEME
    b.eq    .Lovc_toggle_theme
    cmp     w21, #ID_TOGGLE_SORT
    b.eq    .Lovc_toggle_sort
    cmp     w21, #ID_TOGGLE_GALLERY
    b.eq    .Lovc_toggle_gallery
    cmp     w21, #ID_OPEN_NEW_FOLDER
    b.eq    .Lovc_open_new_folder
    cmp     w21, #ID_CONFIRM_NEW_FOLDER
    b.eq    .Lovc_confirm_new_folder
    cmp     w21, #ID_OPEN_GLASS_SHEET
    b.eq    .Lovc_open_glass
    cmp     w21, #ID_FROST_CLEAR
    b.eq    .Lovc_frost_25
    cmp     w21, #ID_FROST_BALANCED
    b.eq    .Lovc_frost_68
    cmp     w21, #ID_FROST_TINTED
    b.eq    .Lovc_frost_92
    cmp     w21, #ID_FOLD_ICLOUD
    b.eq    .Lovc_fold_icloud
    cmp     w21, #ID_FOLD_TAGS
    b.eq    .Lovc_fold_tags
    cmp     w21, #ID_FOLD_PINNED
    b.eq    .Lovc_fold_pinned
    cmp     w21, #ID_EMPTY_TRASH
    b.eq    .Lovc_empty_trash
    cmp     w21, #ID_NEW_NOTE
    b.eq    .Lovc_new_note

    // Editor actions
    cmp     w21, #ID_ED_BACK
    b.eq    .Lovc_ed_done_back
    cmp     w21, #ID_ED_DONE
    b.eq    .Lovc_ed_done_only
    cmp     w21, #ID_ED_PIN
    b.eq    .Lovc_ed_pin
    cmp     w21, #ID_ED_LOCK_TOGGLE
    b.eq    .Lovc_ed_lock_toggle
    cmp     w21, #ID_ED_CYCLE_PAPER
    b.eq    .Lovc_ed_paper
    cmp     w21, #ID_ED_MOVE_FOLDER
    b.eq    .Lovc_ed_move
    cmp     w21, #ID_ED_COPY
    b.eq    .Lovc_ed_copy
    cmp     w21, #ID_ED_OPEN_STATS
    b.eq    .Lovc_ed_stats
    cmp     w21, #ID_ED_SHARE_MD
    b.eq    .Lovc_ed_share
    cmp     w21, #ID_ED_DELETE
    b.eq    .Lovc_ed_delete
    cmp     w21, #ID_ED_RESTORE
    b.eq    .Lovc_ed_restore
    cmp     w21, #ID_BAR_AA
    b.eq    .Lovc_bar_aa
    cmp     w21, #ID_BAR_CHECKLIST
    b.eq    .Lovc_bar_chk
    cmp     w21, #ID_BAR_TABLE
    b.eq    .Lovc_bar_tbl
    cmp     w21, #ID_BAR_MATH
    b.eq    .Lovc_bar_math
    cmp     w21, #ID_BAR_SKETCH
    b.eq    .Lovc_bar_sketch
    cmp     w21, #ID_ED_UNDO
    b.eq    .Lovc_ed_undo
    cmp     w21, #ID_ED_REDO
    b.eq    .Lovc_ed_redo
    cmp     w21, #ID_ED_TOGGLE_CHARCNT
    b.eq    .Lovc_ed_charcnt
    b       .Lovc_end

// --- Handlers ---
.Lovc_close_modal:
    STORE_SYM wzr, g_active_modal
    b       .Lovc_rerender

.Lovc_open_more:
    LOAD_SYM w9, g_current_screen
    cmp     w9, #SCREEN_EDITOR
    mov     w10, #MODAL_EDITOR_MORE
    mov     w11, #MODAL_LIST_MORE
    csel    w10, w10, w11, eq
    STORE_SYM w10, g_active_modal
    b       .Lovc_rerender

.Lovc_go_folders:
    STORE_SYM wzr, g_active_modal
    adrp    x9, g_search_query
    strb    wzr, [x9, :lo12:g_search_query]
    mov     w9, #SCREEN_FOLDERS
    STORE_SYM w9, g_current_screen
    b       .Lovc_rerender

.Lovc_jump_search:
    STORE_SYM wzr, g_active_modal
    STORE_SYM wzr, g_current_folder
    mov     w9, #SCREEN_NOTES_LIST
    STORE_SYM w9, g_current_screen
    b       .Lovc_rerender

.Lovc_clear_search:
    adrp    x9, g_search_query
    strb    wzr, [x9, :lo12:g_search_query]
    b       .Lovc_rerender

.Lovc_open_folder:
    STORE_SYM wzr, g_active_modal
    STORE_SYM w9, g_current_folder
    adrp    x10, g_search_query
    strb    wzr, [x10, :lo12:g_search_query]
    mov     w10, #SCREEN_NOTES_LIST
    STORE_SYM w10, g_current_screen
    b       .Lovc_rerender

.Lovc_toggle_theme:
    STORE_SYM wzr, g_active_modal
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w10, [x9, #DB_HDR_DARK_MODE]
    eor     w10, w10, #1
    str     w10, [x9, #DB_HDR_DARK_MODE]
    bl      db_save
    b       .Lovc_rerender

.Lovc_toggle_sort:
    STORE_SYM wzr, g_active_modal
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w10, [x9, #DB_HDR_SORT_MODE]
    eor     w10, w10, #1
    str     w10, [x9, #DB_HDR_SORT_MODE]
    bl      db_save
    b       .Lovc_rerender

.Lovc_toggle_gallery:
    STORE_SYM wzr, g_active_modal
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w10, [x9, #DB_HDR_VIEW_MODE]
    eor     w10, w10, #1
    str     w10, [x9, #DB_HDR_VIEW_MODE]
    bl      db_save
    b       .Lovc_rerender

.Lovc_open_new_folder:
    mov     w9, #MODAL_NEW_FOLDER
    STORE_SYM w9, g_active_modal
    b       .Lovc_rerender

.Lovc_confirm_new_folder:
    LOAD_SYM x22, g_new_folder_et_ref
    cbz     x22, .Lovc_close_modal
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PushLocalFrame]
    mov     x0, x19
    mov     w1, #16
    blr     x9
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    mov     x1, x22
    LOAD_SYM x2, mid_TV_getText
    mov     x3, #0
    blr     x9
    cbz     x0, 1f
    mov     x1, x0
    ldr     x9, [x19]
    ldr     x9, [x9, #JNI_CallObjectMethodA]
    mov     x0, x19
    LOAD_SYM x2, mid_Object_toString
    mov     x3, #0
    blr     x9
    cbz     x0, 1f
    mov     x1, x0
    mov     x0, x19
    adrp    x2, g_tag_tmp
    add     x2, x2, :lo12:g_tag_tmp
    mov     x3, #31
    bl      asm_jstring_to_utf8
    adrp    x0, g_tag_tmp
    add     x0, x0, :lo12:g_tag_tmp
    bl      db_add_custom_folder
    cbz     w0, 1f
    bl      db_save
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_toast_folder_ok
    add     x2, x2, :lo12:str_toast_folder_ok
    bl      ui_show_toast
1:  ldr     x9, [x19]
    ldr     x9, [x9, #JNI_PopLocalFrame]
    mov     x0, x19
    mov     x1, #0
    blr     x9
    mov     x0, x19
    mov     x1, x20
    bl      ui_hide_keyboard
    STORE_SYM wzr, g_active_modal
    b       .Lovc_rerender

.Lovc_open_glass:
    mov     w9, #MODAL_GLASS_TUNER
    STORE_SYM w9, g_active_modal
    b       .Lovc_rerender

.Lovc_frost_25:
    mov     w10, #25
    b       .Lovc_set_frost
.Lovc_frost_68:
    mov     w10, #68
    b       .Lovc_set_frost
.Lovc_frost_92:
    mov     w10, #92
.Lovc_set_frost:
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    str     w10, [x9, #DB_HDR_GLASS_FROST]
    bl      db_save
    b       .Lovc_rerender

.Lovc_fold_icloud:
    mov     w11, #1
    b       .Lovc_toggle_fold
.Lovc_fold_tags:
    mov     w11, #2
    b       .Lovc_toggle_fold
.Lovc_fold_pinned:
    mov     w11, #4
.Lovc_toggle_fold:
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     w10, [x9, #DB_HDR_FOLD_FLAGS]
    eor     w10, w10, w11
    str     w10, [x9, #DB_HDR_FOLD_FLAGS]
    bl      db_save
    b       .Lovc_rerender

.Lovc_empty_trash:
    STORE_SYM wzr, g_active_modal
    adrp    x22, g_notes_db
    add     x22, x22, :lo12:g_notes_db
    ldr     w23, [x22, #DB_HDR_COUNT]
    mov     w24, #0                 // read idx
    mov     w25, #0                 // write idx
.Let_lp:
    cmp     w24, w23
    b.hs    .Let_done
    mov     w0, w24
    bl      db_get_note_ptr
    mov     x26, x0
    ldr     w9, [x26, #NOTE_OFF_DELETED]
    cbnz    w9, .Let_skip
    cmp     w24, w25
    b.eq    .Let_keep
    mov     w0, w25
    bl      db_get_note_ptr
    mov     x1, x26
    mov     x2, #NOTE_STRUCT_SIZE
    bl      asm_memcpy
.Let_keep:
    add     w25, w25, #1
.Let_skip:
    add     w24, w24, #1
    b       .Let_lp
.Let_done:
    str     w25, [x22, #DB_HDR_COUNT]
    bl      db_save
    b       .Lovc_rerender

.Lovc_open_note:
    mov     w22, w9                 // note_idx
    mov     w0, w22
    bl      db_get_note_ptr
    ldr     w10, [x0, #NOTE_OFF_LOCKED]
    cbz     w10, .Lovc_enter_note
    // Locked note -> open 4-digit PIN pad!
    STORE_SYM w22, g_pin_target_idx
    mov     w9, #PIN_PURPOSE_OPEN
    STORE_SYM w9, g_pin_purpose
    STORE_SYM wzr, g_pin_entry_len
    mov     w9, #MODAL_PIN_PAD
    STORE_SYM w9, g_active_modal
    b       .Lovc_rerender

.Lovc_enter_note:
    STORE_SYM wzr, g_active_modal
    STORE_SYM w22, g_editing_index
    STORE_SYM wzr, g_editor_mono_mode
    bl      undo_reset_for_note
    bl      undo_push_snapshot
    mov     w9, #SCREEN_EDITOR
    STORE_SYM w9, g_current_screen
    b       .Lovc_rerender

.Lovc_new_note:
    STORE_SYM wzr, g_active_modal
    adrp    x22, g_notes_db
    add     x22, x22, :lo12:g_notes_db
    ldr     w23, [x22, #DB_HDR_COUNT]
    cmp     w23, #MAX_NOTES
    b.hs    .Lovc_end

    mov     w0, w23
    bl      db_get_note_ptr
    mov     x24, x0
    mov     x1, #NOTE_STRUCT_SIZE
    bl      asm_memzero

    ldr     w9, [x22, #DB_HDR_NEXT_ID]
    str     w9, [x24, #NOTE_OFF_ID]
    add     w9, w9, #1
    str     w9, [x22, #DB_HDR_NEXT_ID]

    // Target current folder if concrete (1..17), else default to "备忘录" (1)
    LOAD_SYM w10, g_current_folder
    cmp     w10, #1
    b.lt    1f
    cmp     w10, #18
    b.lt    2f
1:  mov     w10, #FOLDER_NOTES
2:  str     w10, [x24, #NOTE_OFF_FOLDER]

    mov     x0, x19
    add     x1, x24, #NOTE_OFF_DATE_STR
    add     x2, x24, #NOTE_OFF_UPDATED_MS
    bl      jni_fill_current_timestamp

    add     w9, w23, #1
    str     w9, [x22, #DB_HDR_COUNT]
    STORE_SYM w23, g_editing_index
    STORE_SYM wzr, g_editor_mono_mode
    bl      undo_reset_for_note
    bl      undo_push_snapshot
    bl      db_save
    mov     w9, #SCREEN_EDITOR
    STORE_SYM w9, g_current_screen
    b       .Lovc_rerender

// --- PIN Pad Digit & Verification ---
.Lovc_pin_bs:
    LOAD_SYM w10, g_pin_entry_len
    cbz     w10, .Lovc_rerender
    sub     w10, w10, #1
    STORE_SYM w10, g_pin_entry_len
    b       .Lovc_rerender

.Lovc_pin_digit:
    LOAD_SYM w10, g_pin_entry_len
    cmp     w10, #4
    b.hs    .Lovc_rerender
    add     w11, w9, #'0'
    adrp    x12, g_pin_entry_buf
    add     x12, x12, :lo12:g_pin_entry_buf
    strb    w11, [x12, w10, uxtw]
    add     w10, w10, #1
    strb    wzr, [x12, w10, uxtw]
    STORE_SYM w10, g_pin_entry_len
    cmp     w10, #4
    b.lo    .Lovc_rerender

    // Verify 4-digit PIN via SplitMix64 hash
    mov     x0, x12
    bl      asm_hash_pin64
    adrp    x9, g_notes_db
    add     x9, x9, :lo12:g_notes_db
    ldr     x10, [x9, #DB_HDR_PIN_HASH]
    cmp     x0, x10
    b.eq    .Lovc_pin_ok

    STORE_SYM wzr, g_pin_entry_len
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_toast_pin_err
    add     x2, x2, :lo12:str_toast_pin_err
    bl      ui_show_toast
    b       .Lovc_rerender

.Lovc_pin_ok:
    STORE_SYM wzr, g_pin_entry_len
    STORE_SYM wzr, g_active_modal
    LOAD_SYM w22, g_pin_target_idx
    mov     w0, w22
    bl      db_get_note_ptr
    mov     x23, x0

    // Decrypt in-RAM ciphertext if state == 2
    ldr     w9, [x23, #NOTE_OFF_LOCKED]
    cmp     w9, #2
    b.ne    1f
    adrp    x10, g_notes_db
    add     x10, x10, :lo12:g_notes_db
    ldr     x2, [x10, #DB_HDR_PIN_HASH]
    add     x0, x23, #NOTE_OFF_BODY
    ldr     w1, [x23, #NOTE_OFF_CIPHER_LEN]
    ldr     w3, [x23, #NOTE_OFF_ID]
    bl      asm_cipher_xor
    mov     x9, #(NOTE_OFF_BODY + 4287)
    strb    wzr, [x23, x9]
    mov     w9, #1
    str     w9, [x23, #NOTE_OFF_LOCKED]
1:
    LOAD_SYM w9, g_pin_purpose
    cmp     w9, #PIN_PURPOSE_TOGGLE
    b.eq    .Lovc_pin_flip_lock
    // Purpose == OPEN
    b       .Lovc_enter_note

.Lovc_pin_flip_lock:
    ldr     w9, [x23, #NOTE_OFF_LOCKED]
    cmp     w9, #0
    mov     w10, #1
    csel    w9, w10, wzr, eq
    str     w9, [x23, #NOTE_OFF_LOCKED]
    bl      db_save
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_toast_lock_flipped
    add     x2, x2, :lo12:str_toast_lock_flipped
    bl      ui_show_toast
    b       .Lovc_rerender

// --- Editor Commands ---
.Lovc_ed_done_only:
    mov     x0, x19
    mov     x1, x20
    mov     w2, #1
    bl      editor_commit_fields
    mov     x0, x19
    mov     x1, x20
    bl      ui_hide_keyboard
    bl      db_save
    b       .Lovc_rerender

.Lovc_ed_done_back:
    STORE_SYM wzr, g_active_modal
    mov     x0, x19
    mov     x1, x20
    mov     w2, #1
    bl      editor_commit_fields
    mov     x0, x19
    mov     x1, x20
    bl      ui_hide_keyboard
    bl      db_save
    mov     w9, #SCREEN_NOTES_LIST
    STORE_SYM w9, g_current_screen
    b       .Lovc_rerender

.Lovc_ed_pin:
    STORE_SYM wzr, g_active_modal
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    ldr     w9, [x0, #NOTE_OFF_PINNED]
    eor     w9, w9, #1
    str     w9, [x0, #NOTE_OFF_PINNED]
    bl      db_save
    b       .Lovc_rerender

.Lovc_ed_lock_toggle:
    LOAD_SYM w22, g_editing_index
    STORE_SYM w22, g_pin_target_idx
    mov     w9, #PIN_PURPOSE_TOGGLE
    STORE_SYM w9, g_pin_purpose
    STORE_SYM wzr, g_pin_entry_len
    mov     w9, #MODAL_PIN_PAD
    STORE_SYM w9, g_active_modal
    b       .Lovc_rerender

.Lovc_ed_paper:
    STORE_SYM wzr, g_active_modal
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    ldr     w9, [x0, #NOTE_OFF_PAPER]
    add     w9, w9, #1
    and     w9, w9, #3
    str     w9, [x0, #NOTE_OFF_PAPER]
    bl      db_save
    b       .Lovc_rerender

.Lovc_ed_move:
    STORE_SYM wzr, g_active_modal
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x22, x0
    ldr     w9, [x22, #NOTE_OFF_FOLDER]
    // Cycle across 1..4 and custom folders 10..10+cust_count-1
    adrp    x10, g_notes_db
    add     x10, x10, :lo12:g_notes_db
    ldr     w11, [x10, #DB_HDR_CUST_FCOUNT]
    cmp     w9, #4
    b.lt    1f
    b.eq    2f
    // Currently in Quick(5) or Custom(10..17)
    cmp     w9, #FOLDER_CUSTOM_BASE
    b.lt    3f
    add     w9, w9, #1
    add     w12, w11, #FOLDER_CUSTOM_BASE
    cmp     w9, w12
    b.lo    4f
3:  mov     w9, #FOLDER_NOTES
    b       4f
1:  add     w9, w9, #1
    b       4f
2:  cbz     w11, 3b
    mov     w9, #FOLDER_CUSTOM_BASE
4:  str     w9, [x22, #NOTE_OFF_FOLDER]
    bl      db_save
    mov     w0, w9
    bl      folder_name_utf8
    mov     x2, x0
    mov     x0, x19
    mov     x1, x20
    bl      ui_show_toast
    b       .Lovc_rerender

.Lovc_ed_copy:
    STORE_SYM wzr, g_active_modal
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    adrp    x1, g_math_out_buf
    add     x1, x1, :lo12:g_math_out_buf
    mov     x2, #5400
    bl      asm_build_markdown
    mov     x0, x19
    mov     x1, x20
    adrp    x2, g_math_out_buf
    add     x2, x2, :lo12:g_math_out_buf
    bl      ui_copy_clipboard
    mov     x0, x19
    mov     x1, x20
    adrp    x2, str_toast_copied
    add     x2, x2, :lo12:str_toast_copied
    bl      ui_show_toast
    b       .Lovc_rerender

.Lovc_ed_stats:
    mov     w9, #MODAL_STATS
    STORE_SYM w9, g_active_modal
    b       .Lovc_rerender

.Lovc_ed_share:
    STORE_SYM wzr, g_active_modal
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x22, x0
    adrp    x1, g_math_out_buf
    add     x1, x1, :lo12:g_math_out_buf
    mov     x2, #5400
    bl      asm_build_markdown
    mov     x23, x0
    adrp    x0, g_math_out_buf
    add     x0, x0, :lo12:g_math_out_buf
    mov     x1, x23
    bl      db_write_markdown_file
    mov     x0, x19
    mov     x1, x20
    add     x2, x22, #NOTE_OFF_TITLE
    adrp    x3, g_math_out_buf
    add     x3, x3, :lo12:g_math_out_buf
    bl      ui_share_markdown
    b       .Lovc_rerender

.Lovc_ed_delete:
    STORE_SYM wzr, g_active_modal
    LOAD_SYM w22, g_editing_index
    mov     w0, w22
    bl      db_get_note_ptr
    mov     x23, x0
    ldr     w9, [x23, #NOTE_OFF_DELETED]
    cbnz    w9, .Lovc_del_perm
    mov     w9, #1
    str     w9, [x23, #NOTE_OFF_DELETED]
    str     wzr, [x23, #NOTE_OFF_PINNED]
    b       .Lovc_exit_after_del

.Lovc_del_perm:
    adrp    x24, g_notes_db
    add     x24, x24, :lo12:g_notes_db
    ldr     w25, [x24, #DB_HDR_COUNT]
    sub     w25, w25, #1
    mov     w26, w22
.Ldp_lp:
    cmp     w26, w25
    b.hs    .Ldp_done
    mov     w0, w26
    bl      db_get_note_ptr
    mov     x23, x0
    add     w0, w26, #1
    bl      db_get_note_ptr
    mov     x1, x0
    mov     x0, x23
    mov     x2, #NOTE_STRUCT_SIZE
    bl      asm_memcpy
    add     w26, w26, #1
    b       .Ldp_lp
.Ldp_done:
    str     w25, [x24, #DB_HDR_COUNT]

.Lovc_exit_after_del:
    bl      db_save
    mov     w9, #SCREEN_NOTES_LIST
    STORE_SYM w9, g_current_screen
    b       .Lovc_rerender

.Lovc_ed_restore:
    STORE_SYM wzr, g_active_modal
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    str     wzr, [x0, #NOTE_OFF_DELETED]
    bl      db_save
    mov     w9, #SCREEN_NOTES_LIST
    STORE_SYM w9, g_current_screen
    b       .Lovc_rerender

.Lovc_bar_aa:
    mov     w9, #MODAL_FORMAT_AA
    STORE_SYM w9, g_active_modal
    b       .Lovc_rerender

.Lovc_aa_action:
    STORE_SYM wzr, g_active_modal
    cmp     w21, #ID_AA_MONO
    b.ne    1f
    LOAD_SYM w10, g_editor_mono_mode
    eor     w10, w10, #1
    STORE_SYM w10, g_editor_mono_mode
    b       .Lovc_rerender
1:  cmp     w21, #ID_AA_BODY
    b.ne    2f
    STORE_SYM wzr, g_editor_mono_mode
    b       .Lovc_rerender
2:  adrp    x1, str_snip_h1
    add     x1, x1, :lo12:str_snip_h1
    cmp     w21, #ID_AA_TITLE
    b.eq    9f
    adrp    x1, str_snip_h2
    add     x1, x1, :lo12:str_snip_h2
    cmp     w21, #ID_AA_HEADING
    b.eq    9f
    adrp    x1, str_snip_h3
    add     x1, x1, :lo12:str_snip_h3
    cmp     w21, #ID_AA_SUBHEAD
    b.eq    9f
    adrp    x1, str_snip_bullet
    add     x1, x1, :lo12:str_snip_bullet
    cmp     w21, #ID_AA_BULLET
    b.eq    9f
    adrp    x1, str_snip_dash
    add     x1, x1, :lo12:str_snip_dash
    cmp     w21, #ID_AA_DASH
    b.eq    9f
    adrp    x1, str_snip_num
    add     x1, x1, :lo12:str_snip_num
    cmp     w21, #ID_AA_NUMBER
    b.eq    9f
    adrp    x1, str_snip_quote
    add     x1, x1, :lo12:str_snip_quote
9:  bl      editor_append_snippet
    bl      db_save
    b       .Lovc_rerender

.Lovc_bar_chk:
    adrp    x1, str_snip_check
    add     x1, x1, :lo12:str_snip_check
    bl      editor_append_snippet
    bl      db_save
    b       .Lovc_rerender

.Lovc_bar_tbl:
    adrp    x1, str_snip_table
    add     x1, x1, :lo12:str_snip_table
    bl      editor_append_snippet
    bl      db_save
    b       .Lovc_rerender

.Lovc_bar_math:
    bl      undo_push_snapshot
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x22, x0
    add     x0, x22, #NOTE_OFF_BODY
    mov     x1, #NOTE_BODY_CAP
    bl      asm_solve_math_notes
    mov     w23, w0
    bl      db_save
    cbnz    w23, 1f
    adrp    x2, str_toast_math_none
    add     x2, x2, :lo12:str_toast_math_none
    b       2f
1:  adrp    x2, str_toast_math_ok
    add     x2, x2, :lo12:str_toast_math_ok
2:  mov     x0, x19
    mov     x1, x20
    bl      ui_show_toast
    b       .Lovc_rerender

.Lovc_bar_sketch:
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x9, #NOTE_OFF_SKETCH_OPEN
    ldr     w10, [x0, x9]
    eor     w10, w10, #1
    str     w10, [x0, x9]
    bl      db_save
    b       .Lovc_rerender

.Lovc_sketch_pen:
    STORE_SYM w9, g_sketch_pen_idx
    b       .Lovc_end

.Lovc_sketch_clear:
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    mov     x9, #NOTE_OFF_SKETCH_CNT
    str     wzr, [x0, x9]
    bl      db_save
    b       .Lovc_rerender

.Lovc_chk_toggle:
    mov     w22, w9
    bl      undo_push_snapshot
    LOAD_SYM w0, g_editing_index
    bl      db_get_note_ptr
    add     x0, x0, #NOTE_OFF_BODY
    mov     w1, w22
    bl      asm_toggle_checklist_n
    bl      db_save
    b       .Lovc_rerender

.Lovc_ed_undo:
    mov     w0, #-1
    bl      undo_apply_delta
    bl      db_save
    b       .Lovc_rerender

.Lovc_ed_redo:
    mov     w0, #1
    bl      undo_apply_delta
    bl      db_save
    b       .Lovc_rerender

.Lovc_ed_charcnt:
    LOAD_SYM w9, g_show_char_count
    eor     w9, w9, #1
    STORE_SYM w9, g_show_char_count
    b       .Lovc_rerender

.Lovc_rerender:
    mov     x0, x19
    mov     x1, x20
    bl      render_active_screen

.Lovc_end:
    ldp     x25, x26, [sp, #64]
    ldp     x23, x24, [sp, #48]
    ldp     x21, x22, [sp, #32]
    ldp     x19, x20, [sp, #16]
    ldp     x29, x30, [sp], #96
    ret

// ============================================================================
//  MODULE L: READ-ONLY CONSTANTS, APPLE PALETTE, JNI DESCRIPTORS & SEED NOTES
// ============================================================================

    .section .rodata
    .align 3

fp_const_10000:     .double 10000.0
fp_const_100:       .double 100.0
fp_const_half:      .double 0.5

// 11 Theme Slots * 2 ARGB32 words [iOS Light, iOS OLED Dark]
    .align 2
g_theme_palette:
    .word 0xFFF2F2F7, 0xFF000000    // 0: THEME_BG_GROUPED   (systemGroupedBackground)
    .word 0xFFFFFFFF, 0xFF1C1C1E    // 1: THEME_BG_CARD      (secondarySystemGroupedBackground)
    .word 0xFFFFFFFF, 0xFF000000    // 2: THEME_BG_PAPER     (clean Apple Notes paper)
    .word 0xFF000000, 0xFFFFFFFF    // 3: THEME_TEXT_PRIMARY
    .word 0xFF8E8E93, 0xFF8E8E93    // 4: THEME_TEXT_SECONDARY
    .word 0xFFC7C7CC, 0xFF48484A    // 5: THEME_TEXT_TERTIARY
    .word 0xFFE09B00, 0xFFFFD60A    // 6: THEME_ACCENT       (Apple Notes Ochre-Gold)
    .word 0xFFE5E5EA, 0xFF38383A    // 7: THEME_DIVIDER      (1px hairline)
    .word 0xFFFF3B30, 0xFFFF453A    // 8: THEME_DESTRUCTIVE  (iOS System Red)
    .word 0xFFE8E8ED, 0xFF242426    // 9: THEME_PAPER_LINE   (Ruled/Grid/Dot paper line)
    .word 0x28000000, 0x66000000    // 10: THEME_SCRIM

// --- JNI Class Descriptors (45) ---
cn_Object:              .asciz "java/lang/Object"
cn_Activity:            .asciz "android/app/Activity"
cn_File:                .asciz "java/io/File"
cn_Resources:           .asciz "android/content/res/Resources"
cn_DisplayMetrics:      .asciz "android/util/DisplayMetrics"
cn_Window:              .asciz "android/view/Window"
cn_View:                .asciz "android/view/View"
cn_ViewGroup:           .asciz "android/view/ViewGroup"
cn_FrameLayout:         .asciz "android/widget/FrameLayout"
cn_FrameLP:             .asciz "android/widget/FrameLayout$LayoutParams"
cn_LinearLayout:        .asciz "android/widget/LinearLayout"
cn_LayoutParams:        .asciz "android/widget/LinearLayout$LayoutParams"
cn_ScrollView:          .asciz "android/widget/ScrollView"
cn_HScrollView:         .asciz "android/widget/HorizontalScrollView"
cn_TextView:            .asciz "android/widget/TextView"
cn_EditText:            .asciz "android/widget/EditText"
cn_ImageView:           .asciz "android/widget/ImageView"
cn_ScaleType:           .asciz "android/widget/ImageView$ScaleType"
cn_SeekBar:             .asciz "android/widget/SeekBar"
cn_Bitmap:              .asciz "android/graphics/Bitmap"
cn_BmpConfig:           .asciz "android/graphics/Bitmap$Config"
cn_Canvas:              .asciz "android/graphics/Canvas"
cn_Paint:               .asciz "android/graphics/Paint"
cn_PaintStyle:          .asciz "android/graphics/Paint$Style"
cn_PaintCap:            .asciz "android/graphics/Paint$Cap"
cn_PaintJoin:           .asciz "android/graphics/Paint$Join"
cn_BitmapDrawable:      .asciz "android/graphics/drawable/BitmapDrawable"
cn_TileMode:            .asciz "android/graphics/Shader$TileMode"
cn_Drawable:            .asciz "android/graphics/drawable/Drawable"
cn_GradientDrawable:    .asciz "android/graphics/drawable/GradientDrawable"
cn_GDOrient:            .asciz "android/graphics/drawable/GradientDrawable$Orientation"
cn_LayerDrawable:       .asciz "android/graphics/drawable/LayerDrawable"
cn_Typeface:            .asciz "android/graphics/Typeface"
cn_TruncateAt:          .asciz "android/text/TextUtils$TruncateAt"
cn_Toast:               .asciz "android/widget/Toast"
cn_ClipboardManager:    .asciz "android/content/ClipboardManager"
cn_ClipData:            .asciz "android/content/ClipData"
cn_IMM:                 .asciz "android/view/inputmethod/InputMethodManager"
cn_Intent:              .asciz "android/content/Intent"
cn_System:              .asciz "java/lang/System"
cn_Date:                .asciz "java/util/Date"
cn_SimpleDateFormat:    .asciz "java/text/SimpleDateFormat"
cn_SearchWatcher:       .asciz "com/iosnotes/asm/SearchWatcher"
cn_GlassSeekListener:   .asciz "com/iosnotes/asm/GlassSeekListener"
cn_SketchTouchListener: .asciz "com/iosnotes/asm/SketchTouchListener"

// --- JNI Method Names ---
mn_init:                .asciz "<init>"
mn_toString:            .asciz "toString"
mn_getFilesDir:         .asciz "getFilesDir"
mn_getResources:        .asciz "getResources"
mn_getWindow:           .asciz "getWindow"
mn_setContentView:      .asciz "setContentView"
mn_getSystemService:    .asciz "getSystemService"
mn_startActivity:       .asciz "startActivity"
mn_getAbsolutePath:     .asciz "getAbsolutePath"
mn_getDisplayMetrics:   .asciz "getDisplayMetrics"
mn_setStatusBarColor:   .asciz "setStatusBarColor"
mn_setNavBarColor:      .asciz "setNavigationBarColor"
mn_getDecorView:        .asciz "getDecorView"
mn_setBackgroundColor:  .asciz "setBackgroundColor"
mn_setBackground:       .asciz "setBackground"
mn_setPadding:          .asciz "setPadding"
mn_setId:               .asciz "setId"
mn_setOnClickListener:  .asciz "setOnClickListener"
mn_setOnTouchListener:  .asciz "setOnTouchListener"
mn_setSystemUiVis:      .asciz "setSystemUiVisibility"
mn_getWindowToken:      .asciz "getWindowToken"
mn_setMinimumHeight:    .asciz "setMinimumHeight"
mn_setElevation:        .asciz "setElevation"
mn_invalidate:          .asciz "invalidate"
mn_getWidth:            .asciz "getWidth"
mn_getHeight:           .asciz "getHeight"
mn_addView:             .asciz "addView"
mn_removeAllViews:      .asciz "removeAllViews"
mn_setOrientation:      .asciz "setOrientation"
mn_setGravity:          .asciz "setGravity"
mn_setMargins:          .asciz "setMargins"
mn_setFillViewport:     .asciz "setFillViewport"
mn_setVScrollBar:       .asciz "setVerticalScrollBarEnabled"
mn_setHScrollBar:       .asciz "setHorizontalScrollBarEnabled"
mn_setText:             .asciz "setText"
mn_getText:             .asciz "getText"
mn_setTextColor:        .asciz "setTextColor"
mn_setTextSize:         .asciz "setTextSize"
mn_setTypeface:         .asciz "setTypeface"
mn_setSingleLine:       .asciz "setSingleLine"
mn_setMaxLines:         .asciz "setMaxLines"
mn_setEllipsize:        .asciz "setEllipsize"
mn_setLineSpacing:      .asciz "setLineSpacing"
mn_setHint:             .asciz "setHint"
mn_setHintTextColor:    .asciz "setHintTextColor"
mn_addTextListener:     .asciz "addTextChangedListener"
mn_setSelection:        .asciz "setSelection"
mn_setImageBitmap:      .asciz "setImageBitmap"
mn_setScaleType:        .asciz "setScaleType"
mn_setMax:              .asciz "setMax"
mn_setProgress:         .asciz "setProgress"
mn_setSeekListener:     .asciz "setOnSeekBarChangeListener"
mn_createBitmap:        .asciz "createBitmap"
mn_eraseColor:          .asciz "eraseColor"
mn_drawLine:            .asciz "drawLine"
mn_drawCircle:          .asciz "drawCircle"
mn_drawRoundRect:       .asciz "drawRoundRect"
mn_setColor:            .asciz "setColor"
mn_setStyle:            .asciz "setStyle"
mn_setStrokeWidth:      .asciz "setStrokeWidth"
mn_setStrokeCap:        .asciz "setStrokeCap"
mn_setStrokeJoin:       .asciz "setStrokeJoin"
mn_setTileModeXY:       .asciz "setTileModeXY"
mn_setCornerRadius:     .asciz "setCornerRadius"
mn_setLayerInset:       .asciz "setLayerInset"
mn_makeText:            .asciz "makeText"
mn_show:                .asciz "show"
mn_newPlainText:        .asciz "newPlainText"
mn_setPrimaryClip:      .asciz "setPrimaryClip"
mn_hideSoftInput:       .asciz "hideSoftInputFromWindow"
mn_setType:             .asciz "setType"
mn_putExtra:            .asciz "putExtra"
mn_createChooser:       .asciz "createChooser"
mn_currentTimeMillis:   .asciz "currentTimeMillis"
mn_format:              .asciz "format"

// --- JNI Method Signatures ---
ms_V_V:                 .asciz "()V"
ms_I_V:                 .asciz "(I)V"
ms_J_V:                 .asciz "(J)V"
ms_F_V:                 .asciz "(F)V"
ms_Z_V:                 .asciz "(Z)V"
ms_FF_V:                .asciz "(FF)V"
ms_II_V:                .asciz "(II)V"
ms_III_V:               .asciz "(III)V"
ms_IIF_V:               .asciz "(IIF)V"
ms_IIII_V:              .asciz "(IIII)V"
ms_IIIII_V:             .asciz "(IIIII)V"
ms_ret_I:               .asciz "()I"
ms_ret_J:               .asciz "()J"
ms_ret_String:          .asciz "()Ljava/lang/String;"
ms_ret_File:            .asciz "()Ljava/io/File;"
ms_ret_Resources:       .asciz "()Landroid/content/res/Resources;"
ms_ret_Window:          .asciz "()Landroid/view/Window;"
ms_ret_View:            .asciz "()Landroid/view/View;"
ms_ret_DM:              .asciz "()Landroid/util/DisplayMetrics;"
ms_ret_IBinder:         .asciz "()Landroid/os/IBinder;"
ms_ret_CharSeq:         .asciz "()Ljava/lang/CharSequence;"
ms_Context_V:           .asciz "(Landroid/content/Context;)V"
ms_Activity_V:          .asciz "(Landroid/app/Activity;)V"
ms_View_V:              .asciz "(Landroid/view/View;)V"
ms_ViewLP_V:            .asciz "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
ms_Drawable_V:          .asciz "(Landroid/graphics/drawable/Drawable;)V"
ms_OnClick_V:           .asciz "(Landroid/view/View$OnClickListener;)V"
ms_OnTouch_V:           .asciz "(Landroid/view/View$OnTouchListener;)V"
ms_CharSeq_V:           .asciz "(Ljava/lang/CharSequence;)V"
ms_TypefaceI_V:         .asciz "(Landroid/graphics/Typeface;I)V"
ms_Trunc_V:             .asciz "(Landroid/text/TextUtils$TruncateAt;)V"
ms_Watcher_V:           .asciz "(Landroid/text/TextWatcher;)V"
ms_SeekLis_V:           .asciz "(Landroid/widget/SeekBar$OnSeekBarChangeListener;)V"
ms_Bmp_V:               .asciz "(Landroid/graphics/Bitmap;)V"
ms_Scale_V:             .asciz "(Landroid/widget/ImageView$ScaleType;)V"
ms_BmpCreate:           .asciz "(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;"
ms_FFFFPaint_V:         .asciz "(FFFFLandroid/graphics/Paint;)V"
ms_FFFPaint_V:          .asciz "(FFFLandroid/graphics/Paint;)V"
ms_6FPaint_V:           .asciz "(FFFFFFLandroid/graphics/Paint;)V"
ms_PStyle_V:            .asciz "(Landroid/graphics/Paint$Style;)V"
ms_PCap_V:              .asciz "(Landroid/graphics/Paint$Cap;)V"
ms_PJoin_V:             .asciz "(Landroid/graphics/Paint$Join;)V"
ms_ResBmp_V:            .asciz "(Landroid/content/res/Resources;Landroid/graphics/Bitmap;)V"
ms_Tile2_V:             .asciz "(Landroid/graphics/Shader$TileMode;Landroid/graphics/Shader$TileMode;)V"
ms_OrientInts_V:        .asciz "(Landroid/graphics/drawable/GradientDrawable$Orientation;[I)V"
ms_DrawArr_V:           .asciz "([Landroid/graphics/drawable/Drawable;)V"
ms_Toast_make:          .asciz "(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;"
ms_Clip_new:            .asciz "(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;"
ms_Clip_set:            .asciz "(Landroid/content/ClipData;)V"
ms_IBinderI_Z:          .asciz "(Landroid/os/IBinder;I)Z"
ms_String_Object:       .asciz "(Ljava/lang/String;)Ljava/lang/Object;"
ms_String_V:            .asciz "(Ljava/lang/String;)V"
ms_String_Intent:       .asciz "(Ljava/lang/String;)Landroid/content/Intent;"
ms_SS_Intent:           .asciz "(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;"
ms_Chooser:             .asciz "(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;"
ms_Intent_V:            .asciz "(Landroid/content/Intent;)V"
ms_Date_String:         .asciz "(Ljava/util/Date;)Ljava/lang/String;"

// --- JNI Field Names & Signatures ---
fn_density:             .asciz "density"
fn_DEFAULT_BOLD:        .asciz "DEFAULT_BOLD"
fn_DEFAULT:             .asciz "DEFAULT"
fn_MONOSPACE:           .asciz "MONOSPACE"
fn_END:                 .asciz "END"
fn_TL_BR:               .asciz "TL_BR"
fn_TOP_BOTTOM:          .asciz "TOP_BOTTOM"
fn_ARGB_8888:           .asciz "ARGB_8888"
fn_STROKE:              .asciz "STROKE"
fn_FILL:                .asciz "FILL"
fn_ROUND:               .asciz "ROUND"
fn_REPEAT:              .asciz "REPEAT"
fn_FIT_CENTER:          .asciz "FIT_CENTER"

fs_F:                   .asciz "F"
fs_Typeface:            .asciz "Landroid/graphics/Typeface;"
fs_TruncateAt:          .asciz "Landroid/text/TextUtils$TruncateAt;"
fs_GDOrient:            .asciz "Landroid/graphics/drawable/GradientDrawable$Orientation;"
fs_BmpConfig:           .asciz "Landroid/graphics/Bitmap$Config;"
fs_PaintStyle:          .asciz "Landroid/graphics/Paint$Style;"
fs_PaintCap:            .asciz "Landroid/graphics/Paint$Cap;"
fs_PaintJoin:           .asciz "Landroid/graphics/Paint$Join;"
fs_TileMode:            .asciz "Landroid/graphics/Shader$TileMode;"
fs_ScaleType:           .asciz "Landroid/widget/ImageView$ScaleType;"

// --- File & System Strings ---
str_db_filename:        .asciz "/notes_db_v4.bin"
str_md_filename:        .asciz "/apple_note_export.md"
str_default_pin:        .asciz "2727"
str_date_pattern:       .asciz "yyyy/M/d HH:mm"
str_just_now:           .asciz "刚刚"
str_input_method:       .asciz "input_method"
str_clipboard:          .asciz "clipboard"
str_app_title:          .asciz "备忘录"
str_action_send:        .asciz "android.intent.action.SEND"
str_mime_md:            .asciz "text/markdown"
str_extra_subject:      .asciz "android.intent.extra.SUBJECT"
str_extra_text:         .asciz "android.intent.extra.TEXT"
str_share_title:        .asciz "分享备忘录"

// --- Authentic Apple Simplified Chinese UI Copy (Zero Tech-Demo Badges!) ---
str_hdr_folders:        .asciz "文件夹"
str_sec_icloud:         .asciz "iCloud"
str_sec_tags:           .asciz "标签"
str_sec_pinned:         .asciz "置顶"
str_sec_today:          .asciz "今天"
str_sec_7days:          .asciz "过去 7 天"
str_sec_30days:         .asciz "过去 30 天"

str_folder_all:         .asciz "全部 iCloud"
str_folder_notes:       .asciz "备忘录"
str_folder_work:        .asciz "工作"
str_folder_personal:    .asciz "个人"
str_folder_travel:      .asciz "旅行"
str_folder_quick:       .asciz "快速备忘录"
str_folder_trash:       .asciz "最近删除"

str_search_hint:        .asciz "搜索"
str_clear_x:            .asciz "×"
str_empty_notes:        .asciz "无备忘录"
str_notes_count_sfx:    .asciz " 个备忘录"
str_no_extra_text:      .asciz "无附加文本"
str_untitled_note:      .asciz "新建备忘录"
str_locked_hint:        .asciz "已锁定"
str_title_hint:         .asciz "标题"
str_body_hint:          .asciz "轻点输入正文、待办圆圈、表格或算式（如 128 * 6 =）…"
str_bar_aa:             .asciz "Aa"
str_bar_math:           .asciz "∑="

str_single_space:       .asciz " "
str_two_spaces:         .asciz "  "
str_single_nl:          .asciz "\n"
str_double_newline:     .asciz "\n\n"
str_dot_sep:            .asciz " · "
str_chars_sfx:          .asciz " 个字符"
str_md_h1:              .asciz "# "
str_md_todo_open:       .asciz "- [ ] "
str_md_todo_done:       .asciz "- [x] "

// Popover Menus (`•••`)
str_pop_as_gallery:     .asciz "以画廊视图查看"
str_pop_as_list:        .asciz "以列表视图查看"
str_pop_sort_title:     .asciz "按标题排序"
str_pop_sort_date:      .asciz "按编辑日期排序"
str_pop_dark_mode:      .asciz "深色外观"
str_pop_light_mode:     .asciz "浅色外观"
str_pop_glass_tuner:    .asciz "液态玻璃通透度…"
str_pop_empty_trash:    .asciz "清空最近删除"

str_pop_pin:            .asciz "置顶备忘录"
str_pop_unpin:          .asciz "取消置顶"
str_pop_lock:           .asciz "锁定备忘录"
str_pop_unlock:         .asciz "移除锁定"
str_pop_lines_grids:    .asciz "横线与网格"
str_pop_move_note:      .asciz "移动备忘录"
str_pop_copy_note:      .asciz "拷贝备忘录"
str_pop_stats:          .asciz "字数统计与洞察"
str_pop_export_md:      .asciz "导出 Markdown"
str_pop_delete:         .asciz "删除"
str_pop_restore:        .asciz "恢复备忘录"
str_pop_del_perm:       .asciz "永久删除"

// `Aa` Format Sheet
str_aa_header:          .asciz "格式"
str_aa_title:           .asciz "大标题"
str_aa_heading:         .asciz "二级"
str_aa_subhead:         .asciz "副标题"
str_aa_body:            .asciz "正文"
str_aa_mono:            .asciz "等宽"
str_aa_bullet:          .asciz "• 列表"
str_aa_dash:            .asciz "— 短划"
str_aa_number:          .asciz "1. 编号"
str_aa_quote:           .asciz "▍ 引用"

str_snip_h1:            .asciz "【大标题】 "
str_snip_h2:            .asciz "▍ "
str_snip_h3:            .asciz "▪ "
str_snip_bullet:        .asciz "• "
str_snip_dash:          .asciz "— "
str_snip_num:           .asciz "1. "
str_snip_quote:         .asciz "▎ "
str_snip_check:         .asciz "○ 待办事项"
str_snip_table:         .asciz "| 项目 | 内容 |\n| 计划 | 进展 |"

// Sketch Inks
str_ink_black:          .asciz "● 墨黑"
str_ink_gold:           .asciz "● 金色"
str_ink_blue:           .asciz "● 靛蓝"
str_ink_red:            .asciz "● 朱红"
str_ink_green:          .asciz "● 翠绿"
str_ink_clear:          .asciz "清空画布"

// New Folder / Glass / PIN / Stats Modals
str_new_folder_hdr:     .asciz "新建文件夹"
str_new_folder_hint:    .asciz "名称"
str_btn_cancel:         .asciz "取消"
str_btn_save:           .asciz "存储"
str_btn_done:           .asciz "完成"

str_glass_hdr_pfx:      .asciz "液态玻璃磨砂浓度："
str_pct_sign:           .asciz "%"
str_glass_preview:      .asciz "Liquid Glass 悬浮高光折射实时预览"
str_frost_clear:        .asciz "清透 25%"
str_frost_bal:          .asciz "默认 68%"
str_frost_tint:         .asciz "磨砂 92%"

str_pin_title:          .asciz "此备忘录已锁定"
str_pin_sub:            .asciz "输入备忘录密码以查看（默认 2727）"
str_pin_dots_0:         .asciz "○   ○   ○   ○"
str_pin_dots_1:         .asciz "●   ○   ○   ○"
str_pin_dots_2:         .asciz "●   ●   ○   ○"
str_pin_dots_3:         .asciz "●   ●   ●   ○"
str_digit_0:            .asciz "0"
str_btn_del_char:       .asciz "⌫"

str_stats_pfx:          .asciz "正文字数："
str_stats_mid:          .asciz "   ·   自然段落："
str_stats_sk:           .asciz "   ·   手写矢量笔画："

str_toast_folder_ok:    .asciz "已创建新文件夹"
str_toast_pin_err:      .asciz "密码不正确（默认密码 2727）"
str_toast_lock_flipped: .asciz "已更新备忘录锁定状态"
str_toast_copied:       .asciz "已拷贝到剪贴板"
str_toast_math_ok:      .asciz "已自动计算算式结果"
str_toast_math_none:    .asciz "在算式末尾输入 = 即可自动求值"

// --- 7 Realistic Apple Notes Seed Records (Time-Bucketed + Checklists + Tables + Math + Sketch) ---
n0_d: .asciz "10:42"
n0_t: .asciz "京都深秋周末行程"
n0_b: .asciz "○ 预订岚山嵯峨野小火车车票\n● 确认町家民宿入住时间\n○ 清水寺夜间红叶特别参拜\n\n| 日期 | 重点安排 |\n| 周六 | 伏见稻荷 — 宇治抹茶 |\n| 周日 | 金阁寺 — 锦市场晚餐 |\n\n预算核算：\n机票加住宿 = 4200 + 2650 = 6850\n人均开销 = (4200 + 2650 + 1150) / 2 =\n#旅行 #京都"

n1_d: .asciz "09:15"
n1_t: .asciz "周末超市采购清单"
n1_b: .asciz "● 有机鲜牛奶 1L\n● 云南蓝莓两盒\n○ 手冲埃塞俄比亚咖啡豆\n○ 海盐黄油法棍\n○ 迷迭香与百里香\n\n采买小计 = 28.5 + 39.8 + 68 =\n#生活"

n2_d: .asciz "昨天"
n2_t: .asciz "Q4 产品设计评审纪要"
n2_b: .asciz "| 模块 | 负责人 |\n| 视觉交互 | 林楠 |\n| 渲染引擎 | 陈默 |\n\n○ 跟进首屏帧率 120Hz 采样报告\n● 完成深色模式对比度走查\n\n目标帧耗时 ms = 1000 / 120 =\n#工作 #设计"

n3_d: .asciz "周二"
n3_t: .asciz "年度书单与阅读摘录"
n3_b: .asciz "▎ 真正优雅的设计，是把复杂留在底层，让直觉浮在表面。\n\n● 《设计心理学》唐·诺曼\n○ 《建筑的永恒之道》\n○ 《禅与摩托车维修艺术》\n#阅读"

n4_d: .asciz "上周五"
n4_t: .asciz "家庭咖啡角水粉比配方"
n4_b: .asciz "| 冲煮器具 | 推荐粉水比 |\n| V60 滤杯 | 1 : 15 (92°C) |\n| 冰滴壶 | 1 : 10 (冰水慢萃) |\n\n18 克咖啡粉注水量 = 18 * 15 =\n#生活 #咖啡"

n5_d: .asciz "11月28日"
n5_t: .asciz "私人账号与备用金备忘"
n5_b: .asciz "家庭应急基金定存账户尾号 8842\n护照换发预约编号：JP-2026-9134\n保险箱备用密码已同步至家庭钥匙串。\n#私密"

n6_d: .asciz "周一"
n6_t: .asciz "灵感速记与手写草图"
n6_b: .asciz "随时点按底部画笔图标，即可在点阵纸上直接用手指手写涂鸦，所有矢量笔迹自动跨重启持久化保存。\n#灵感"

// ============================================================================
//  MODULE M: MUTABLE DATA & ZERO-INITIALIZED BSS STATE
// ============================================================================

    .section .data
    .align 3
g_screen_density:       .float 2.75
g_current_screen:       .word 0             // Start directly on authentic iOS "文件夹" root!
g_current_folder:       .word 0

    .section .bss
    .align 4

g_jni_ready:            .skip 8
g_db_loaded:            .skip 8
g_active_modal:         .skip 4
g_editing_index:        .skip 4
g_editing_is_new:       .skip 4
g_editor_mono_mode:     .skip 4
g_show_char_count:      .skip 4
g_tag_total:            .skip 4

// Undo / Redo Ring Buffer
g_undo_count:           .skip 4
g_undo_cursor:          .skip 4
g_undo_ring:            .skip 36864         // 8 * 4608 bytes

// PIN Lock State
g_pin_target_idx:       .skip 4
g_pin_purpose:          .skip 4
g_pin_entry_len:        .skip 4
g_pin_entry_buf:        .skip 16

// Live 120fps Sketch Pad State
g_sketch_bmp_w:         .skip 4
g_sketch_bmp_h:         .skip 4
g_sketch_last_x:        .skip 4
g_sketch_last_y:        .skip 4
g_sketch_pen_idx:       .skip 4
g_sketch_is_down:       .skip 4

// JNI Global References
    .align 3
g_resources_ref:        .skip 8
g_sketch_canvas_ref:    .skip 8
g_sketch_paint_ref:     .skip 8
g_new_folder_et_ref:    .skip 8
g_list_container_ref:   .skip 8
g_bottom_count_ref:     .skip 8
g_edit_title_ref:       .skip 8
g_edit_body_ref:        .skip 8
g_glass_label_ref:      .skip 8
g_glass_preview_ref:    .skip 8

// Cached JNI Class GlobalRefs (45)
cls_Object:             .skip 8
cls_Activity:           .skip 8
cls_File:               .skip 8
cls_Resources:          .skip 8
cls_DisplayMetrics:     .skip 8
cls_Window:             .skip 8
cls_View:               .skip 8
cls_ViewGroup:          .skip 8
cls_FrameLayout:        .skip 8
cls_FrameLP:            .skip 8
cls_LinearLayout:       .skip 8
cls_LayoutParams:       .skip 8
cls_ScrollView:         .skip 8
cls_HScrollView:        .skip 8
cls_TextView:           .skip 8
cls_EditText:           .skip 8
cls_ImageView:          .skip 8
cls_ScaleType:          .skip 8
cls_SeekBar:            .skip 8
cls_Bitmap:             .skip 8
cls_BmpConfig:          .skip 8
cls_Canvas:             .skip 8
cls_Paint:              .skip 8
cls_PaintStyle:         .skip 8
cls_PaintCap:           .skip 8
cls_PaintJoin:          .skip 8
cls_BitmapDrawable:     .skip 8
cls_TileMode:           .skip 8
cls_Drawable:           .skip 8
cls_GradientDrawable:   .skip 8
cls_GDOrient:           .skip 8
cls_LayerDrawable:      .skip 8
cls_Typeface:           .skip 8
cls_TruncateAt:         .skip 8
cls_Toast:              .skip 8
cls_ClipboardManager:   .skip 8
cls_ClipData:           .skip 8
cls_IMM:                .skip 8
cls_Intent:             .skip 8
cls_System:             .skip 8
cls_Date:               .skip 8
cls_SimpleDateFormat:   .skip 8
cls_SearchWatcher:      .skip 8
cls_GlassSeekListener:  .skip 8
cls_SketchTouchListener:.skip 8

// Cached JNI jmethodIDs (100)
mid_Object_toString:        .skip 8
mid_Act_getFilesDir:        .skip 8
mid_Act_getResources:       .skip 8
mid_Act_getWindow:          .skip 8
mid_Act_setContentView:     .skip 8
mid_Act_getSystemService:   .skip 8
mid_Act_startActivity:      .skip 8
mid_File_getAbsPath:        .skip 8
mid_Res_getDisplayMetrics:  .skip 8
mid_Win_setStatusBarColor:  .skip 8
mid_Win_setNavBarColor:     .skip 8
mid_Win_getDecorView:       .skip 8
mid_View_init:              .skip 8
mid_View_setBgColor:        .skip 8
mid_View_setBackground:     .skip 8
mid_View_setPadding:        .skip 8
mid_View_setId:             .skip 8
mid_View_setOnClick:        .skip 8
mid_View_setOnTouch:        .skip 8
mid_View_setSysUiVis:       .skip 8
mid_View_getWindowToken:    .skip 8
mid_View_setMinHeight:      .skip 8
mid_View_setElevation:      .skip 8
mid_View_invalidate:        .skip 8
mid_View_getWidth:          .skip 8
mid_View_getHeight:         .skip 8
mid_VG_addView:             .skip 8
mid_VG_addViewLP:           .skip 8
mid_VG_removeAllViews:      .skip 8
mid_FL_init:                .skip 8
mid_FLP_init3:              .skip 8
mid_FLP_setMargins:         .skip 8
mid_LL_init:                .skip 8
mid_LL_setOrientation:      .skip 8
mid_LL_setGravity:          .skip 8
mid_LP_init2:               .skip 8
mid_LP_init3:               .skip 8
mid_LP_setMargins:          .skip 8
mid_SV_init:                .skip 8
mid_SV_setFillViewport:     .skip 8
mid_SV_setVScrollBar:       .skip 8
mid_HSV_init:               .skip 8
mid_HSV_setHScrollBar:      .skip 8
mid_TV_init:                .skip 8
mid_TV_setText:             .skip 8
mid_TV_getText:             .skip 8
mid_TV_setTextColor:        .skip 8
mid_TV_setTextSize:         .skip 8
mid_TV_setTypeface:         .skip 8
mid_TV_setGravity:          .skip 8
mid_TV_setSingleLine:       .skip 8
mid_TV_setMaxLines:         .skip 8
mid_TV_setEllipsize:        .skip 8
mid_TV_setLineSpacing:      .skip 8
mid_TV_setHint:             .skip 8
mid_TV_setHintColor:        .skip 8
mid_TV_addTextWatcher:      .skip 8
mid_ET_init:                .skip 8
mid_ET_setSelection:        .skip 8
mid_IV_init:                .skip 8
mid_IV_setBitmap:           .skip 8
mid_IV_setScaleType:        .skip 8
mid_SB_init:                .skip 8
mid_SB_setMax:              .skip 8
mid_SB_setProgress:         .skip 8
mid_SB_setListener:         .skip 8
mid_Bmp_create:             .skip 8
mid_Bmp_eraseColor:         .skip 8
mid_Canvas_init:            .skip 8
mid_Canvas_drawLine:        .skip 8
mid_Canvas_drawCircle:      .skip 8
mid_Canvas_drawRRect:       .skip 8
mid_Paint_init:             .skip 8
mid_Paint_setColor:         .skip 8
mid_Paint_setStyle:         .skip 8
mid_Paint_setStrokeW:       .skip 8
mid_Paint_setCap:           .skip 8
mid_Paint_setJoin:          .skip 8
mid_BD_init:                .skip 8
mid_BD_setTileXY:           .skip 8
mid_GD_initColors:          .skip 8
mid_GD_setCornerRadius:     .skip 8
mid_LD_init:                .skip 8
mid_LD_setInset:            .skip 8
mid_Toast_makeText:         .skip 8
mid_Toast_show:             .skip 8
mid_Clip_newPlain:          .skip 8
mid_CM_setPrimaryClip:      .skip 8
mid_IMM_hideSoftInput:      .skip 8
mid_Intent_init:            .skip 8
mid_Intent_setType:         .skip 8
mid_Intent_putExtra:        .skip 8
mid_Intent_chooser:         .skip 8
mid_Sys_curTimeMs:          .skip 8
mid_Date_init:              .skip 8
mid_SDF_init:               .skip 8
mid_SDF_format:             .skip 8
mid_SW_init:                .skip 8
mid_GSL_init:               .skip 8
mid_STL_init:               .skip 8

fid_DM_density:             .skip 8

// Cached Static Enum / Constant GlobalRefs (13)
obj_Typeface_BOLD:          .skip 8
obj_Typeface_NORM:          .skip 8
obj_Typeface_MONO:          .skip 8
obj_Truncate_END:           .skip 8
obj_Orient_TL_BR:           .skip 8
obj_Orient_TOP_BOT:         .skip 8
obj_ARGB_8888:              .skip 8
obj_Style_STROKE:           .skip 8
obj_Style_FILL:             .skip 8
obj_Cap_ROUND:              .skip 8
obj_Join_ROUND:             .skip 8
obj_Tile_REPEAT:            .skip 8
obj_Scale_FIT:              .skip 8

// Scratch Buffers & Full In-Memory v4 Database
    .align 4
g_utf16_scratch:            .skip 10240
g_math_out_buf:             .skip 6144
g_io_record_scratch:        .skip 5632
g_num_str_buf:              .skip 64
g_line_tmp_buf:             .skip 512
g_tag_tmp:                  .skip 256
g_tag_table:                .skip 512           // 16 * 32B
g_tag_counts:               .skip 64            // 16 * 4B
g_db_filepath:              .skip 512
g_md_filepath:              .skip 512
g_search_query:             .skip 128

    .align 4
g_notes_db:                 .skip 360768        // 320 + 64 * 5632 bytes
