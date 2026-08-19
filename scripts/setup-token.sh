#!/data/data/com.termux/files/usr/bin/bash
# =============================================================================
# 配对脚本：生成设备 token 并完成配对
# 1. 生成随机 token
# 2. 写入原版 Termux:Widget 的 prefs（需要 Termux 与 widget 共享 UID，即同签名安装）
# 3. 注入到 widget 工程的 smali 占位符
# 用法: bash scripts/setup-token.sh [app目录]
# =============================================================================
set -euo pipefail
APP_DIR="${1:-$PWD/app}"
PREFS="/data/data/com.termux.widget/shared_prefs/com.termux.widget_preferences.xml"

[ -d "$APP_DIR/smali" ] || { echo "错误: 找不到 $APP_DIR/smali"; exit 1; }
[ -f "$PREFS" ] || { echo "错误: 原版 Termux:Widget 未安装或未运行过"; exit 1; }

TOKEN="$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')"
echo "生成 token: $TOKEN"

# 写入原版 App prefs
python3 - "$PREFS" "$TOKEN" <<'PY'
import re, sys
p, tok = sys.argv[1], sys.argv[2]
s = open(p, encoding='utf-8').read()
if 'name="token"' in s:
    s = re.sub(r'<string name="token">[^<]*</string>', f'<string name="token">{tok}</string>', s)
else:
    s = s.replace('</map>', f'    <string name="token">{tok}</string>\n</map>')
open(p, 'w', encoding='utf-8').write(s)
print('已写入', p)
PY

# 注入到 smali（保证只替换占位符，幂等）
RECEIVER="$APP_DIR/smali/com/whale/dsh/DshWhaleReceiver.smali"
[ -f "$RECEIVER" ] || { echo "错误: 找不到 $RECEIVER"; exit 1; }
sed -i "s/\"CHANGE_ME_TOKEN\"/\"$TOKEN\"/" "$RECEIVER"
echo "已注入 $RECEIVER"

echo ""
echo "✅ 配对完成！下一步: bash scripts/build.sh 构建 APK"
echo "⚠️  注意: 原版 Termux:Widget 必须保留安装（执行后端），其 prefs 里的 token 与此一致才能执行"
