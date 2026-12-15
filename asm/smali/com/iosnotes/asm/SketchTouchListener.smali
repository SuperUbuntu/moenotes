.class public final Lcom/iosnotes/asm/SketchTouchListener;
.super Ljava/lang/Object;
.source "SketchTouchListener.smali"

.implements Landroid/view/View$OnTouchListener;

.field private final activity:Landroid/app/Activity;

.method public constructor <init>(Landroid/app/Activity;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/iosnotes/asm/SketchTouchListener;->activity:Landroid/app/Activity;
    return-void
.end method

.method public onTouch(Landroid/view/View;Landroid/view/MotionEvent;)Z
    .registers 7

    if-eqz p1, :ret_false
    if-eqz p2, :ret_false

    # Prevent outer ScrollView from intercepting finger drawing strokes
    invoke-virtual {p1}, Landroid/view/View;->getParent()Landroid/view/ViewParent;
    move-result-object v0
    if-eqz v0, :no_parent
    const/4 v1, 0x1
    invoke-interface {v0, v1}, Landroid/view/ViewParent;->requestDisallowInterceptTouchEvent(Z)V

    :no_parent
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getActionMasked()I
    move-result v1
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getX()F
    move-result v2
    invoke-virtual {p2}, Landroid/view/MotionEvent;->getY()F
    move-result v3

    iget-object v0, p0, Lcom/iosnotes/asm/SketchTouchListener;->activity:Landroid/app/Activity;
    invoke-static {v0, p1, v1, v2, v3}, Lcom/iosnotes/asm/NativeBridge;->onSketchTouch(Landroid/app/Activity;Landroid/view/View;IFF)Z
    move-result v0
    return v0

    :ret_false
    const/4 v0, 0x0
    return v0
.end method
