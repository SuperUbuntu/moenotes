.class public final Lcom/iosnotes/asm/SearchWatcher;
.super Ljava/lang/Object;
.source "SearchWatcher.smali"

.implements Landroid/text/TextWatcher;

.field private final activity:Landroid/app/Activity;

.method public constructor <init>(Landroid/app/Activity;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/iosnotes/asm/SearchWatcher;->activity:Landroid/app/Activity;
    return-void
.end method

.method public beforeTextChanged(Ljava/lang/CharSequence;III)V
    .registers 5

    return-void
.end method

.method public onTextChanged(Ljava/lang/CharSequence;III)V
    .registers 5

    return-void
.end method

.method public afterTextChanged(Landroid/text/Editable;)V
    .registers 4

    if-eqz p1, :done
    iget-object v0, p0, Lcom/iosnotes/asm/SearchWatcher;->activity:Landroid/app/Activity;
    invoke-virtual {p1}, Ljava/lang/Object;->toString()Ljava/lang/String;
    move-result-object v1
    invoke-static {v0, v1}, Lcom/iosnotes/asm/NativeBridge;->onSearchChanged(Landroid/app/Activity;Ljava/lang/String;)V

    :done
    return-void
.end method
