#!/data/data/com.termux/files/usr/bin/bash
# =============================================================================
# 构建流水线（Termux）：构建 → 对齐 → 签名 → 类验证 → 版本核对
# 用法: bash scripts/build.sh
# 依赖: apktool aapt2 java keytool + uber-apk-signer.jar (见 README)
# 注意: 先运行 scripts/setup-token.sh 完成配对（token 不能进仓库）
# =============================================================================
set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
APP="$HERE/app"
KEYSTORE="${KEYSTORE:-$HOME/apkwork/whale.keystore}"
SIGNER="${UBER_SIGNER:-$HOME/apkwork/uber-apk-signer.jar}"
KS_PASS="${KS_PASS:-whale123}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

grep -q "CHANGE_ME_TOKEN" "$APP/smali/com/whale/dsh/DshWhaleReceiver.smali" \
  && { echo "❌ 未配对！请先运行 bash scripts/setup-token.sh"; exit 1; }

echo "== [1/6] apktool 构建 =="
apktool b "$APP" -o "$WORK/widget-unsigned.apk"

echo "== [2/6] 对齐 (arsc STORED + 4字节) =="
python3 - "$WORK/widget-unsigned.apk" "$WORK/widget-aligned.apk" <<'PY'
import sys, zipfile, zlib, struct
src = zipfile.ZipFile(sys.argv[1])
out = open(sys.argv[2], 'wb')
central, offset = [], 0
for info in src.infolist():
    data = src.read(info.filename)
    if info.compress_type == zipfile.ZIP_STORED:
        comp, ctype = data, 0
    else:
        co = zlib.compressobj(9, zlib.DEFLATED, -15)
        comp = co.compress(data) + co.flush()
        ctype = 8
    if ctype == 0 and offset % 4 != 0:
        pad = 4 - (offset % 4)
        out.write(b'\0' * pad); offset += pad
    crc = zlib.crc32(data) & 0xffffffff
    fname = info.filename.encode('utf-8')
    lh = struct.pack('<IHHHHHIIIHH', 0x04034b50, 20, 0, ctype, 0, 0, crc, len(comp), len(data), len(fname), 0)
    lo = offset
    out.write(lh); out.write(fname); out.write(comp)
    offset += 30 + len(fname) + len(comp)
    central.append((info, lo, ctype, crc, len(comp)))
cd_start = offset
for info, lo, ctype, crc, csize in central:
    fname = info.filename.encode('utf-8')
    ch = struct.pack('<IHHHHHHIIIHHHHHII', 0x02014b50, 0x0314, 20, 0, ctype, 0, 0, crc, csize, info.file_size, len(fname), 0, 0, 0, 0, 0, lo)
    out.write(ch); out.write(fname)
    offset += 46 + len(fname)
out.write(struct.pack('<IHHHHIIH', 0x06054b50, 0, 0, len(central), len(central), offset - cd_start, cd_start, 0))
out.close()
PY

echo "== [3/6] 对齐检查 =="
python3 -c "
import zipfile
z = zipfile.ZipFile('$WORK/widget-aligned.apk')
for i in z.infolist():
    if i.filename == 'resources.arsc':
        assert i.compress_type == 0 and i.header_offset % 4 == 0
        print('  resources.arsc: STORED + 对齐 ✓')
"

echo "== [4/6] 签名 =="
[ -f "$KEYSTORE" ] || keytool -genkeypair -keystore "$KEYSTORE" -alias whale \
  -keyalg RSA -keysize 2048 -validity 10000 -storepass "$KS_PASS" -keypass "$KS_PASS" \
  -dname "CN=whale widget, O=dsh, C=CN"
java -jar "$SIGNER" -a "$WORK/widget-aligned.apk" --allowResign --skipZipAlign \
  --ks "$KEYSTORE" --ksAlias whale --ksPass "$KS_PASS" --ksKeyPass "$KS_PASS" | grep -E "sign success|verified" || true

echo "== [5/6] dalvikvm 类验证 =="
DEX="$WORK/verify"; mkdir -p "$DEX"
unzip -o -q "$WORK/widget-aligned-signed.apk" classes.dex -d "$DEX" && chmod 644 "$DEX/classes.dex"
for cls in $(strings "$DEX/classes.dex" | grep -oE 'Lcom/whale/dsh/[A-Za-z$]+;' | sed 's/^L//;s/;$//;s/\//./g' | sort -u); do
  R=$(dalvikvm -cp "$DEX/classes.dex" "$cls" 2>&1 | grep -cE "VerifyError|NoClassDefFound" || true)
  [ "$R" != "0" ] && echo "  ✗ $cls 验证失败!" && exit 1
done
echo "  全部类验证通过 ✓"

echo "== [6/6] 输出 =="
cp "$WORK/widget-aligned-signed.apk" "$HERE/dsh-whale-widget.apk"
aapt2 dump badging "$HERE/dsh-whale-widget.apk" | grep -E "^package|launchable"
echo "✅ 完成: $HERE/dsh-whale-widget.apk"
