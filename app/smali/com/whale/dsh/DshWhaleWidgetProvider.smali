.class public Lcom/whale/dsh/DshWhaleWidgetProvider;
.super Landroid/appwidget/AppWidgetProvider;
.source "DshWhaleWidgetProvider.java"

# static fields
.field private static final BUTTONS:[I
.field private static final SCRIPTS:[Ljava/lang/String;
.field private static final TOKEN:Ljava/lang/String;

# direct methods
.method static constructor <clinit>()V
    .locals 6

    const-string v0, "0708eab2ae3f77f6d50db972d08999bc"

    sput-object v0, Lcom/whale/dsh/DshWhaleWidgetProvider;->TOKEN:Ljava/lang/String;

    const/4 v0, 0x5

    new-array v0, v0, [Ljava/lang/String;

    const/4 v1, 0x0

    const-string v2, "\u542f\u52a8dsh.sh"

    aput-object v2, v0, v1

    const/4 v1, 0x1

    const-string v2, "\u91cd\u542fdsh.sh"

    aput-object v2, v0, v1

    const/4 v1, 0x2

    const-string v2, "\u5b88\u62a4dsh.sh"

    aput-object v2, v0, v1

    const/4 v1, 0x3

    const-string v2, "\u5907\u4efddsh.sh"

    aput-object v2, v0, v1

    const/4 v1, 0x4

    const-string v2, "\u505c\u6b62dsh.sh"

    aput-object v2, v0, v1

    sput-object v0, Lcom/whale/dsh/DshWhaleWidgetProvider;->SCRIPTS:[Ljava/lang/String;

    const/4 v0, 0x5

    new-array v0, v0, [I

    const/4 v1, 0x0

    sget v2, Lcom/whale/dsh/R$id;->btn_start:I

    aput v2, v0, v1

    const/4 v1, 0x1

    sget v2, Lcom/whale/dsh/R$id;->btn_restart:I

    aput v2, v0, v1

    const/4 v1, 0x2

    sget v2, Lcom/whale/dsh/R$id;->btn_guard:I

    aput v2, v0, v1

    const/4 v1, 0x3

    sget v2, Lcom/whale/dsh/R$id;->btn_backup:I

    aput v2, v0, v1

    const/4 v1, 0x4

    sget v2, Lcom/whale/dsh/R$id;->btn_stop:I

    aput v2, v0, v1

    sput-object v0, Lcom/whale/dsh/DshWhaleWidgetProvider;->BUTTONS:[I

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Landroid/appwidget/AppWidgetProvider;-><init>()V

    return-void
.end method

# virtual methods
.method public onUpdate(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;[I)V
    .locals 4

    const-string v0, "WhaleWidget"

    const-string v1, "onUpdate called"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    array-length v0, p3

    const/4 v1, 0x0

    :loop
    if-ge v1, v0, :done

    aget v2, p3, v1

    invoke-direct {p0, p1, p2, v2}, Lcom/whale/dsh/DshWhaleWidgetProvider;->updateWidget(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;I)V

    add-int/lit8 v1, v1, 0x1

    goto :loop

    :done
    return-void
.end method

.method private updateWidget(Landroid/content/Context;Landroid/appwidget/AppWidgetManager;I)V
    .locals 8

    new-instance v0, Landroid/widget/RemoteViews;

    invoke-virtual {p1}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v1

    sget v2, Lcom/whale/dsh/R$layout;->whale_widget:I

    invoke-direct {v0, v1, v2}, Landroid/widget/RemoteViews;-><init>(Ljava/lang/String;I)V

    sget v2, Lcom/whale/dsh/R$id;->status_text:I

    const-string v1, "\u2713 v9"

    invoke-virtual {v0, v2, v1}, Landroid/widget/RemoteViews;->setTextViewText(ILjava/lang/CharSequence;)V

    sget-object v1, Lcom/whale/dsh/DshWhaleWidgetProvider;->SCRIPTS:[Ljava/lang/String;

    sget-object v7, Lcom/whale/dsh/DshWhaleWidgetProvider;->BUTTONS:[I

    const/4 v2, 0x0

    :loop
    array-length v3, v1

    if-ge v2, v3, :done

    new-instance v3, Landroid/content/Intent;

    invoke-direct {v3}, Landroid/content/Intent;-><init>()V

    const-string v4, "com.whale.dsh"

    const-string v5, "com.whale.dsh.DshWhaleReceiver"

    invoke-virtual {v3, v4, v5}, Landroid/content/Intent;->setClassName(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v4, "script"

    aget-object v5, v1, v2

    invoke-virtual {v3, v4, v5}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    sget v4, Landroid/app/PendingIntent;->FLAG_UPDATE_CURRENT:I

    sget v5, Landroid/app/PendingIntent;->FLAG_IMMUTABLE:I

    or-int/2addr v4, v5

    invoke-static {p1, v2, v3, v4}, Landroid/app/PendingIntent;->getBroadcast(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object v3

    const-string v4, "WhaleWidget"

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "PI created rc="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {v2}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v4, v5}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    aget v6, v7, v2

    invoke-virtual {v0, v6, v3}, Landroid/widget/RemoteViews;->setOnClickPendingIntent(ILandroid/app/PendingIntent;)V

    add-int/lit8 v2, v2, 0x1

    goto :loop

    :done
    invoke-virtual {p2, p3, v0}, Landroid/appwidget/AppWidgetManager;->updateAppWidget(ILandroid/widget/RemoteViews;)V

    return-void
.end method
