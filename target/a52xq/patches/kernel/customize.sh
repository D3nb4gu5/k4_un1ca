[ ! -f "$WORK_DIR/kernel/boot.img" ] && ABORT "File not found: ${WORK_DIR//$SRC_DIR/}/kernel/boot.img"

LOG "- Extracting boot.img"

[ -d "$TMP_DIR" ] && EVAL "rm -rf \"$TMP_DIR\""
EVAL "mkdir -p \"$TMP_DIR\""
EVAL "cp -a \"$WORK_DIR/kernel/boot.img\" \"$TMP_DIR/boot.img\""

MKBOOTIMG_ARGS="$(unpack_bootimg --boot_img "$TMP_DIR/boot.img" --out "$TMP_DIR/out")"

[ ! -f "$TMP_DIR/out/kernel" ] && ABORT "Failed to extract boot.img\n\n$MKBOOTIMG_ARGS"

PATCHED=false
API_SUB="api"
API_DOM="github.com"
KERNEL_ZIP="$(curl -fsSL -H "Accept: application/vnd.github+json" ${GH_TOKEN:+-H "Authorization: Bearer ${GH_TOKEN}"} \
    "https://${API_SUB}.${API_DOM}/repos/D3nb4gu5/Daydream_kernel_a52xq/releases" \
    | python3 -c "import sys,re,json; rels=json.load(sys.stdin); assets=[a for r in rels for a in r.get('assets',[]) if a['name'].endswith('.zip') and 'Permissive' in a['name']]; key=lambda a: int(re.search(r'build-(\d+)', a['name']).group(1)) if re.search(r'build-(\d+)', a['name']) else 0; print(max(assets, key=key)['browser_download_url'] if assets else '')")"

[ -z "$KERNEL_ZIP" ] && ABORT "Failed to resolve Daydream Permissive kernel URL"

if [ -f "$TMP_DIR/out/kernel" ]; then
    LOG "- Replacing kernel with Daydream Permissive ($KERNEL_ZIP)"
    curl -fL --retry 3 -o "$TMP_DIR/kernel.zip" "$KERNEL_ZIP"
    unzip -q -o "$TMP_DIR/kernel.zip" -d "$TMP_DIR/ak3"
    K_IMG="$(find "$TMP_DIR/ak3" -maxdepth 2 -type f \( -name "Image.gz" -o -name "Image" -o -name "zImage*" \) | head -n 1)"
    [ -z "$K_IMG" ] && ABORT "Kernel image not found inside Daydream zip"
    cp -f "$K_IMG" "$TMP_DIR/out/kernel"
    PATCHED=true
fi

if ! $PATCHED; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    EVAL "rm -rf \"$TMP_DIR\""
    unset MKBOOTING_ARGS PATCHED API_SUB API_DOM KERNEL_ZIP K_IMG
    return 0
fi

LOG "- Repacking boot.img"

EVAL "mkbooting $MKBOOTIMG_ARGS -o \"$TMP_DIR/new-boot.img\""
echo -n "SEANDROIDENFORCE" >> "$TMP_DIR/new-boot.img"
EVAL "mv -f \"$TMP_DIR/new-boot.img\" \"$WORK_DIR/kernel/boot.img\""

EVAL "rm -rf \"$TMP_DIR\""

unset MKBOOTING_ARGS PATCHED API_SUB API_DOM KERNEL_ZIP K_IMG
