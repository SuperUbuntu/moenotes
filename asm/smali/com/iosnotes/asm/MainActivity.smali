.class public Lcom/iosnotes/asm/MainActivity;
.super Landroid/app/Activity;
.source "MainActivity.smali"

# Implements View.OnClickListener directly so zero per-button listener objects are needed
.implements Landroid/view/View$OnClickListener;

.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Landroid/app/Activity;-><init>()V
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .registers 2

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V
    invoke-static {p0}, Lcom/iosnotes/asm/NativeBridge;->onCreate(Landroid/app/Activity;)V
    return-void
.end method

.method protected onPause()V
    .registers 1

    invoke-static {p0}, Lcom/iosnotes/asm/NativeBridge;->onPause(Landroid/app/Activity;)V
    invoke-super {p0}, Landroid/app/Activity;->onPause()V
    return-void
.end method

.method public onBackPressed()V
    .registers 2

    invoke-static {p0}, Lcom/iosnotes/asm/NativeBridge;->onBackPressed(Landroid/app/Activity;)Z
    move-result v0
    if-nez v0, :handled
    invoke-super {p0}, Landroid/app/Activity;->onBackPressed()V

    :handled
    return-void
.end method

.method public onClick(Landroid/view/View;)V
    .registers 3

    if-eqz p1, :done
    invoke-virtual {p1}, Landroid/view/View;->getId()I
    move-result v0
    invoke-static {p0, v0}, Lcom/iosnotes/asm/NativeBridge;->onViewClicked(Landroid/app/Activity;I)V

    :done
    return-void
.end method
