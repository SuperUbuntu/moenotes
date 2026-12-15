.class public final Lcom/iosnotes/asm/GlassSeekListener;
.super Ljava/lang/Object;
.source "GlassSeekListener.smali"

.implements Landroid/widget/SeekBar$OnSeekBarChangeListener;

.field private final activity:Landroid/app/Activity;

.method public constructor <init>(Landroid/app/Activity;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/iosnotes/asm/GlassSeekListener;->activity:Landroid/app/Activity;
    return-void
.end method

.method public onProgressChanged(Landroid/widget/SeekBar;IZ)V
    .registers 6

    if-eqz p3, :done
    iget-object v0, p0, Lcom/iosnotes/asm/GlassSeekListener;->activity:Landroid/app/Activity;
    const/4 v1, 0x0
    invoke-static {v0, p2, v1}, Lcom/iosnotes/asm/NativeBridge;->onGlassFrostChanged(Landroid/app/Activity;IZ)V

    :done
    return-void
.end method

.method public onStartTrackingTouch(Landroid/widget/SeekBar;)V
    .registers 2

    return-void
.end method

.method public onStopTrackingTouch(Landroid/widget/SeekBar;)V
    .registers 5

    if-eqz p1, :done
    iget-object v0, p0, Lcom/iosnotes/asm/GlassSeekListener;->activity:Landroid/app/Activity;
    invoke-virtual {p1}, Landroid/widget/ProgressBar;->getProgress()I
    move-result v1
    const/4 v2, 0x1
    invoke-static {v0, v1, v2}, Lcom/iosnotes/asm/NativeBridge;->onGlassFrostChanged(Landroid/app/Activity;IZ)V

    :done
    return-void
.end method
