.class public final Lcom/iosnotes/asm/NativeBridge;
.super Ljava/lang/Object;
.source "NativeBridge.smali"

.method static constructor <clinit>()V
    .registers 1

    const-string v0, "iosnotes_arm64"
    invoke-static {v0}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V
    return-void
.end method

.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

# 100% implemented in asm/arm64/ios_notes_arm64.s
.method public static native onCreate(Landroid/app/Activity;)V
.end method

.method public static native onPause(Landroid/app/Activity;)V
.end method

.method public static native onBackPressed(Landroid/app/Activity;)Z
.end method

.method public static native onViewClicked(Landroid/app/Activity;I)V
.end method

.method public static native onSearchChanged(Landroid/app/Activity;Ljava/lang/String;)V
.end method

.method public static native onGlassFrostChanged(Landroid/app/Activity;IZ)V
.end method

.method public static native onSketchTouch(Landroid/app/Activity;Landroid/view/View;IFF)Z
.end method
