[ ! -f "$WORK_DIR/kernel/boot.img" ] && ABORT "File not found: ${WORK_DIR//$SRC_DIR/}/kernel/boot.img"

LOG "- Extracting boot.img"

[ -d "$TMP_DIR" ] && EVAL "rm -rf \"$TMP_DIR\""
EVAL "mkdir -p \"$TMP_DIR\""
EVAL "cp -a \"$WORK_DIR/kernel/boot.img\" \"$TMP_DIR/boot.img\""

MKBOOTIMG_ARGS="$(unpack_bootimg --boot_img "$TMP_DIR/boot.img" --out "$TMP_DIR/out" --format=mkbootimg)"

[ ! -f "$TMP_DIR/out/kernel" ] && ABORT "Failed to extract boot.img\n\n$MKBOOTIMG_ARGS"

PATCHED=false
API_SUB="api"
API_DOM="github.com"
TARGET_ASSET="Daydream-kernel-KSU-Permissive-build*"
RESOLVED="$(curl -fsSL -H "Accept: application/vnd.github+json" ${GH_TOKEN:+-H "Authorization: Bearer ${GH_TOKEN}"} \
    "https://${API_SUB}.${API_DOM}/repos/D3nb4gu5/Daydream_kernel_a52xq/releases" \
    | python3 -c '
import re, sys, json
rels = json.load(sys.stdin)
hits = [
    a for r in rels for a in r.get("assets", [])
    if re.fullmatch(r"Daydream-kernel-KSU-Permissive-build\d+-\d+\.zip", a["name"])
]
hits.sort(key=lambda a: a.get("updated_at") or a.get("created_at") or "", reverse=True)
if hits:
    print(hits[0]["name"] + "|" + hits[0]["browser_download_url"])
')"
TARGET_ASSET="${RESOLVED%%|*}"
KERNEL_ZIP="${RESOLVED#*|}"

[ -z "$KERNEL_ZIP" ] && ABORT "Failed to resolve ${TARGET_ASSET}"

if [ -f "$TMP_DIR/out/kernel" ]; then
    LOG "- Replacing kernel with ${TARGET_ASSET} ($KERNEL_ZIP)"
    curl -fL --retry 3 -o "$TMP_DIR/kernel.zip" "$KERNEL_ZIP"
    unzip -q -o "$TMP_DIR/kernel.zip" -d "$TMP_DIR/ak3"
    [ ! -f "$TMP_DIR/ak3/Image.gz" ] && ABORT "Image.gz not found inside ${TARGET_ASSET}"
    cp -f "$TMP_DIR/ak3/Image.gz" "$TMP_DIR/out/kernel"
    PATCHED=true
fi

if ! $PATCHED; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    EVAL "rm -rf \"$TMP_DIR\""
    unset MKBOOTIMG_ARGS PATCHED API_SUB API_DOM TARGET_ASSET KERNEL_ZIP
    return 0
fi

if [ -f "$TMP_DIR/out/ramdisk" ]; then
    LOG "- Patching ramdisk fstab.default for EROFS"
    EVAL "mkdir -p \"$TMP_DIR/ramdisk\""
    gzip -dc "$TMP_DIR/out/ramdisk" | (cd "$TMP_DIR/ramdisk" && cpio -idm --quiet)
    if [ -f "$TMP_DIR/ramdisk/fstab.default" ]; then
        sed -i -E '/^(system|product|vendor|odm)[[:space:]]/s/ext4/erofs/' "$TMP_DIR/ramdisk/fstab.default"
        (cd "$TMP_DIR/ramdisk" && find . | cpio -o -H newc --quiet) | gzip -9 > "$TMP_DIR/out/ramdisk"
    fi
fi

LOG "- Repacking boot.img"

EVAL "mkbootimg $MKBOOTIMG_ARGS -o \"$TMP_DIR/new-boot.img\""
echo -n "SEANDROIDENFORCE" >> "$TMP_DIR/new-boot.img"
LOG "- Repacking boot.img"

EVAL "mkbootimg $MKBOOTIMG_ARGS -o \"$TMP_DIR/new-boot.img\""
echo -n "SEANDROIDENFORCE" >> "$TMP_DIR/new-boot.img"
EVAL "python3 /opt/avb/avbtool.py add_hash_footer --image \"$TMP_DIR/new-boot.img\" --partition_name boot --partition_size 100663296"
EVAL "mv -f \"$TMP_DIR/new-boot.img\" \"$WORK_DIR/kernel/boot.img\""

EVAL "mv -f \"$TMP_DIR/new-boot.img\" \"$WORK_DIR/kernel/boot.img\""

EVAL "rm -rf \"$TMP_DIR\""

unset MKBOOTIMG_ARGS PATCHED API_SUB API_DOM TARGET_ASSET KERNEL_ZIP
[ -f "$WORK_DIR/vendor/etc/fstab.default" ] && sed -i -E '/^(system|product|vendor|odm)[[:space:]]/s/ext4/erofs/' "$WORK_DIR/vendor/etc/fstab.default"
