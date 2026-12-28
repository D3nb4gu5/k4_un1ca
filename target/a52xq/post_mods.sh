# Runs after unica/mods (see unica/mods/zz_target). Undo miracle floating features the A52xq can't back.

# k4: MMFW_SUPPORT_PHOTOHDR (set by miracle) is kept. The camera reads it as SUPPORT_JPEGR_PICTURE_FORMAT and then saves
# Ultra HDR photos (JPEG + gain map) instead of plain SDR JPEGs; testers saw their photos "end up SDR". The panel has no
# HDR headroom, so on the phone they look the same (Gallery/Google Photos request desiredHdrSdrRatio 1, measured
# 2026-11-13, no brightness change); the HDR rendition shows on HDR screens the photo is shared to.
# TalkBack AI image descriptions run on AICore/Gemini Nano, which has no SM7225 model
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_ACCESSIBILITY_SUPPORT_AI_CORE_IMAGE_DESCRIPTION" --delete
# Game Booster "Touch response speed": secinputdev sends the TSP command set_fast_response, which the A52xq stm_ts.ko
# doesn't implement (it has set_game_mode/glove_mode/set_sip_mode only, same module as stock); stock had no such option
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_TOUCH_FAST_RESPONSE" --delete
# Gallery natural-language search / "My favorite contents": their apps (MediaSearch, MFContents) are debloated (CPU-only
# indexers of the whole gallery, see debloat.sh); without the keys Gallery and Smart Suggestions don't offer them
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_MSCH_SUPPORT_NLSEARCH" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_VISION_SUPPORT_AI_MY_FAVORITE_CONTENTS" --delete
# On-device Gauss LLM ("Samsung Language Core", com.samsung.android.offline.languagemodel): no model ships (unica
# debloats the S26 store stub) and SamsungAiCore's supported_config.json only lists LLM/LVM runtimes for
# sm8850/sm8750/s5e9965/s5e9955 (QNN HTP V79+/ENN). With the keys set Keyboard "Style and grammar" (on-device), Smart
# Suggestions suggested replies and Call Assistant's on-device call summary are offered with no backend, and they send
# the user to the Store for an SM8850 Language Core. Cloud Writing/Chat assist and call summaries don't use these keys.
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GENAI_SUPPORT_OFFLINE_LANGUAGEMODEL" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GENAI_CONFIG_FOUNDATION_MODEL" --delete
# GENAI_CONFIG_LLM_VERSION (miracle sets 2.81, S26U stock 0.81) is the on-device Gauss generation, read only by
# on-device paths (feature audit 2026-10-16 F1): Launcher Finder "Recall" (decimal >= 70), My Files "Show file
# summaries"/summary notice (dots stripped, > 70, so "2.69" would still be 269: delete, don't lower), Keyboard
# on-device contextual/suggested replies (>= 50 / >= 70), InCallUI live suggestions + TelephonyUI call brief/call
# suggestion (>= 81, also need PERSONALIZED_DATA_CORE), Smart Suggestions suggested replies, Moments AI summary and
# services.jar NmRune AI notification priority/summary/nudge. Every reader treats a missing key as unsupported.
# Keyboard Writing assist (cloud), Interpreter and Finder semantic search (SSCO + SEMANTIC_SEARCH_VERSION) don't read
# it; TelephonyUI's call screening badge helper does (isSupportCallScreeningLlm) but nothing calls it.
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GENAI_CONFIG_LLM_VERSION" --delete
# Time/weather AI wallpaper (SpriteWallpaper "magician", any value but V1/None): generated through SamsungAiCore's
# LVM (LVMInterface.RunWallpaperMix* on QNN HTP V81), on-device only. "None" is the __floating_feature fallback.
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GENAI_SUPPORT_TIME_WEATHER_WALLPAPER" "None"

# Game Booster: the ROM reports itself as SM-S948B, so server-side game policies (resolution/fps/perf targets per
# model) would be the S26 Ultra's for a far weaker SoC. Stock A52s has no policy queries and no default game frame
# rate (games start at 60); the __floating_feature fallback derives 120 from the panel's default refresh rate.
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_GAME_SERVER_POLICY_QUERIES" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GRAPHICS_CONFIG_GAME_DEFAULT_FRAMERATE" "60"
# Game Booster "Allow more heat" / manual performance routine (S26U only, stock A52xq has neither): GameTools then sends
# SSRM per-mode SIOP levels (setSIOPMode / each_siop_mode) that siop_a52xq_sm7225.xml does not define, so the toggle is
# either a no-op or lifts the skin-temperature caps on a phone with no vapour chamber.
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GRAPHICS_CONFIG_GAMEBOOSTER_MORE_HEAT" --delete
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_GRAPHICS_SUPPORT_GAMEBOOSTER_MANUAL_ROUTINE" --delete

# Game Booster "Pause USB Power Delivery" (pass-through charging): BatteryService writes /sys/class/power_supply/
# battery/pass_through, which only the bone-machine kernel provides (k4 patch 0008 holds the charger in
# CHARGING_OFF while set). The stock A52xq kernel has no such node, so only offer it with our kernel.
# Glasses (XR projected) support from the S26U Miracle features: no glasses app on this port (feature audit 2026-10-16 F7)
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_SUPPORT_WEARABLE_GLASSES" --delete

# Guard: one line per key. SET_FLOATING_FEATURE_CONFIG replaces by line number, so a key that ever ends up twice
# (e.g. EU_BATTERY_REGULATORY, reported twice on the phone) breaks later replaces. Keep the first occurrence.
FF_XML="$WORK_DIR/system/system/etc/floating_feature.xml"
if [ -f "$FF_XML" ]; then
    FF_DUPES="$(grep -o -P '(?<=<)SEC_FLOATING_FEATURE_[A-Z0-9_]+(?=>)' "$FF_XML" | sort | uniq -d | tr '\n' ' ')"
    if [ "$FF_DUPES" ]; then
        LOG "- Removing duplicate floating features: $FF_DUPES"
        awk 'match($0, /<SEC_FLOATING_FEATURE_[A-Z0-9_]+>/) { k = substr($0, RSTART, RLENGTH); if (seen[k]++) next } { print }' \
            "$FF_XML" > "$FF_XML.tmp" && mv -f "$FF_XML.tmp" "$FF_XML"
    fi
    unset FF_DUPES
fi
unset FF_XML




# Google APEXes byte-identical to the source firmware (target/a52xq/patches/play_system_updates): checked here, after
# every other patch and mod, so nothing that runs later can re-sign or rebuild one unnoticed

# Default font size: the A52xq floating feature value 3 was an index into the stock A52s 7-step table; One UI 9's
# 9-step table makes it 1.08x (the S26U ships 2 = 1.0x). Keep the normal size as the default.
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_SETTINGS_CONFIG_DEFAULT_FONT_SIZE" "2"

# Guard: every SELinux type named in plat_property_contexts must be a member of the property_type attribute, or init
# cannot create that property's file ("Failed to initialize property area", init abort, bootloop - 9.3.94 shipped
# k4_tethering_prop without it). Catches any patch that declares a *_prop type and forgets the attribute.
PPC="$WORK_DIR/system/system/etc/selinux/plat_property_contexts"
PCIL="$WORK_DIR/system/system/etc/selinux/plat_sepolicy.cil"
if [ -f "$PPC" ] && [ -f "$PCIL" ]; then
    PT_LINE="$(grep "^(typeattributeset property_type (" "$PCIL")"
    [ -n "$PT_LINE" ] || ABORT "post_mods: no property_type attribute set in plat_sepolicy.cil"
    while read -r t; do
        case " ${PT_LINE#*(typeattributeset property_type (} " in
            *" $t "*) ;;
            *) ABORT "post_mods: property type $t (plat_property_contexts) is not in property_type - init would abort at boot" ;;
        esac
    done < <(sed -n 's/^[^#][^ ]* *u:object_r:\([a-z0-9_]*\):s0.*/\1/p' "$PPC" | sort -u)
    LOG "- Property contexts: every type is a property_type member"
fi
unset PPC PCIL PT_LINE t

# floating_feature.xml sanity (last step of the build): 9.3.108 shipped a 7-line file after SET_FLOATING_FEATURE_CONFIG
# matched a key as a prefix of another and `sed c\` rewrote every line; SystemUI's BasicRune.<clinit> then threw
# NumberFormatException on an empty value at every start (no status bar, no navbar, USB blocked as "locked").
FFX="$WORK_DIR/system/system/etc/floating_feature.xml"
[ -f "$FFX" ] || ABORT "post_mods: floating_feature.xml missing"
FFN="$(grep -c '^    <SEC_FLOATING_FEATURE_[A-Z0-9_]*>.*</SEC_FLOATING_FEATURE_[A-Z0-9_]*>$' "$FFX")"
[ "$FFN" -ge 200 ] || ABORT "post_mods: floating_feature.xml has only $FFN feature lines (expected 200+), the file was damaged"
grep -q '^</SecFloatingFeatureSet>$' "$FFX" || ABORT "post_mods: floating_feature.xml has no closing SecFloatingFeatureSet"
if command -v xmllint > /dev/null 2>&1; then
    xmllint --noout "$FFX" 2> /dev/null || ABORT "post_mods: floating_feature.xml is not well-formed XML"
fi
for k in SEC_FLOATING_FEATURE_LCD_CONFIG_HFR_MODE SEC_FLOATING_FEATURE_SETTINGS_ENABLE_EU_BATTERY_REGULATORY_WITHOUT_IC; do
    grep -q "^    <$k>" "$FFX" || ABORT "post_mods: floating_feature.xml lost $k"
done
LOG "- floating_feature.xml: $FFN features, well-formed"
unset FFX FFN k

# About phone device picture: the phone's own product code instead of unica/mods/device_image's S26 Ultra one
source "$SRC_DIR/target/$TARGET_CODENAME/post_mods.d/device_image_a52xq.sh"
# Override kernel BPF version for Android 17 compatibility on 4.19
SET_PROP "product" "ro.bpf.kver_override" "5.10.239"
rm -f "$WORK_DIR/system/system/apex/com.android.virt.apex" "$WORK_DIR/system/apex/com.android.virt.apex"
find "$WORK_DIR" \( -iname "*virt*.apex" -o -iname "*virt*.capex" \) -print -delete

for f in "$WORK_DIR/vendor/etc/fstab.default" "$WORK_DIR/vendor/etc/fstab.emmc"; do
  [ -f "$f" ] || continue
  awk '
    /^(system|system_ext|product|vendor|odm)[[:space:]]/ {
      key = $1 "|" $2
      if (seen[key]++) next
      line_erofs = $0
      sub(/[[:space:]](ext4|erofs)[[:space:]]/, "\terofs\t", line_erofs)
      line_ext4 = $0
      sub(/[[:space:]](ext4|erofs)[[:space:]]/, "\text4\t", line_ext4)
      print line_erofs
      print line_ext4
      next
    }
    { print }
  ' "$f" > "${f}.new" && mv -f "${f}.new" "$f"
done
# Shim mandiri untuk 7 simbol sk_* lama yang dibutuhkan /vendor/lib64/libkeymaster_helper.so
KM_HELPER="$WORK_DIR/vendor/lib64/libkeymaster_helper.so"
if [ -f "$KM_HELPER" ]; then
    LOG "- Patching libkeymaster_helper.so with standalone libcrypto_sk_shim.so"
    cat << 'EOF' > /tmp/sk_shim.c
#include <stddef.h>

extern void *malloc(size_t size);
extern void *realloc(void *ptr, size_t size);
extern void free(void *ptr);

typedef struct {
    size_t num;
    void **data;
    int sorted;
    size_t num_alloc;
    void *comp;
} KM_STACK;

void *sk_new_null(void) {
    KM_STACK *st = (KM_STACK *)malloc(sizeof(KM_STACK));
    if (!st) return NULL;
    st->num = 0;
    st->data = NULL;
    st->sorted = 0;
    st->num_alloc = 0;
    st->comp = NULL;
    return st;
}

size_t sk_num(const void *p) {
    const KM_STACK *st = (const KM_STACK *)p;
    return st ? st->num : 0;
}

void *sk_value(const void *p, size_t i) {
    const KM_STACK *st = (const KM_STACK *)p;
    if (!st || i >= st->num) return NULL;
    return st->data[i];
}

size_t sk_push(void *p, void *data) {
    KM_STACK *st = (KM_STACK *)p;
    if (!st) return 0;
    if (st->num == st->num_alloc) {
        size_t next = st->num_alloc ? st->num_alloc * 2 : 4;
        void **buf = (void **)realloc(st->data, next * sizeof(void *));
        if (!buf) return 0;
        st->data = buf;
        st->num_alloc = next;
    }
    st->data[st->num++] = data;
    st->sorted = 0;
    return st->num;
}

void *sk_delete(void *p, size_t where) {
    KM_STACK *st = (KM_STACK *)p;
    if (!st || where >= st->num) return NULL;
    void *ret = st->data[where];
    for (size_t i = where + 1; i < st->num; i++) {
        st->data[i - 1] = st->data[i];
    }
    st->num--;
    return ret;
}

void sk_pop_free_ex(void *p, void (*call_free_func)(void (*)(void *), void *), void (*free_func)(void *)) {
    KM_STACK *st = (KM_STACK *)p;
    if (!st) return;
    for (size_t i = 0; i < st->num; i++) {
        if (st->data[i] && call_free_func && free_func) {
            call_free_func(free_func, st->data[i]);
        }
    }
    free(st->data);
    free(st);
}

void sk_pop_free(void *p, void (*func)(void *)) {
    KM_STACK *st = (KM_STACK *)p;
    if (!st) return;
    for (size_t i = 0; i < st->num; i++) {
        if (st->data[i] && func) {
            func(st->data[i]);
        }
    }
    free(st->data);
    free(st);
}
EOF

    aarch64-linux-gnu-gcc -shared -fPIC -O2 -nostdlib \
        -Wl,-soname,libcrypto_sk_shim.so \
        -Wl,--unresolved-symbols=ignore-all \
        /tmp/sk_shim.c -o "$WORK_DIR/vendor/lib64/libcrypto_sk_shim.so" \
        || ABORT "post_mods: gagal kompilasi libcrypto_sk_shim.so"


chmod 0644 "$WORK_DIR/vendor/lib64/libcrypto_sk_shim.so"
patchelf --add-needed libc.so "$WORK_DIR/vendor/lib64/libcrypto_sk_shim.so" \
    || ABORT "post_mods: gagal tambah libc.so ke libcrypto_sk_shim.so"
patchelf --add-needed libcrypto_sk_shim.so "$KM_HELPER" \
    || ABORT "post_mods: gagal patch DT_NEEDED libkeymaster_helper.so"
    rm -f /tmp/sk_shim.c
fi

V_FC="$WORK_DIR/vendor/etc/selinux/vendor_file_contexts"
V_FS_CFG="$WORK_DIR/configs/fs_config-vendor"
V_FC_CFG="$WORK_DIR/configs/file_context-vendor"

add_vendor_lib_meta() {
    local lib="$1"
    local esc="${lib//./\\.}"
    if [ -f "$V_FC" ] && ! grep -q "$esc" "$V_FC"; then
        printf '/vendor/lib64/%s u:object_r:vendor_file:s0\n' "$esc" >> "$V_FC"
    fi
    if [ -f "$V_FS_CFG" ] && ! grep -q "vendor/lib64/$esc" "$V_FS_CFG"; then
        printf 'vendor/lib64/%s 0 0 644 capabilities=0x0\n' "$lib" >> "$V_FS_CFG"
    fi
    if [ -f "$V_FC_CFG" ] && ! grep -q "$esc" "$V_FC_CFG"; then
        printf '/vendor/lib64/%s u:object_r:vendor_file:s0\n' "$esc" >> "$V_FC_CFG"
    fi
}

[ -f "$WORK_DIR/vendor/lib64/libcrypto_sk_shim.so" ] && add_vendor_lib_meta "libcrypto_sk_shim.so"

# 1. Pastikan libion.so wajib ikut masuk ke vendor/lib64
if [ ! -f "$WORK_DIR/vendor/lib64/libion.so" ]; then
    for src_dir in \
        "$WORK_DIR/system/system/lib64" \
        "$WORK_DIR/system/lib64" \
        "$WORK_DIR/system_ext/lib64" \
        "$WORK_DIR/system/system/system_ext/lib64"; do
        if [ -f "$src_dir/libion.so" ]; then
            cp -f "$src_dir/libion.so" "$WORK_DIR/vendor/lib64/libion.so"
            chmod 644 "$WORK_DIR/vendor/lib64/libion.so"
            add_vendor_lib_meta "libion.so"
            LOG "- Copied explicit vendor lib: libion.so"
            break
        fi
    done
fi

# 2. Resolusi DT_NEEDED 64-bit dari WORK_DIR dan firmware stock SM-A526B (out/fw/SM-A526B_KSP)
FW_A52XQ=""
for _fw_cand in "${FW_DIR:-$OUT_DIR/fw}"/SM-A526B_* "$SRC_DIR"/out/fw/SM-A526B_*; do
    if [ -d "$_fw_cand" ]; then
        FW_A52XQ="$_fw_cand"
        break
    fi
done
LOG "- Stock target FW dir: ${FW_A52XQ:-MISSING}"

for _pass in 1 2 3 4 5 6 7 8; do
    ADDED=0
    for lib in $(readelf -h -d "$WORK_DIR"/vendor/bin/hw/* "$WORK_DIR"/vendor/lib64/*.so "$WORK_DIR"/vendor/lib64/hw/*.so 2>/dev/null \
        | awk '/Class:/{is64=($2=="ELF64")} is64 && /NEEDED/{match($0,/\[([^\]]+)\]/,m); if(m[1]!="" && m[1] !~ /^(libc|libdl|libm)\.so$/) print m[1]}' \
        | sort -u); do
        [ -e "$WORK_DIR/vendor/lib64/$lib" ] && continue
        for src_dir in \
            ${FW_A52XQ:+"$FW_A52XQ/vendor/lib64"} \
            ${FW_A52XQ:+"$FW_A52XQ/odm/lib64"} \
            ${FW_A52XQ:+"$FW_A52XQ/system/system/lib64"} \
            ${FW_A52XQ:+"$FW_A52XQ/system/lib64"} \
            "$WORK_DIR/system/system/lib64" \
            "$WORK_DIR/system/lib64" \
            "$WORK_DIR/system_ext/lib64" \
            "$WORK_DIR/system/system/system_ext/lib64" \
            "$WORK_DIR/product/lib64" \
            "$WORK_DIR/odm/lib64" \
            ${FW_A52XQ:+"$FW_A52XQ/system_ext/lib64"} \
            ${FW_A52XQ:+"$FW_A52XQ/system/system/system_ext/lib64"} \
            ${FW_A52XQ:+"$FW_A52XQ/product/lib64"}; do
            if [ -f "$src_dir/$lib" ]; then
                cp -f "$src_dir/$lib" "$WORK_DIR/vendor/lib64/$lib"
                chmod 644 "$WORK_DIR/vendor/lib64/$lib"
                add_vendor_lib_meta "$lib"
                LOG "- Copied missing 64-bit lib: $lib"
                ADDED=1
                break
            fi
        done
    done
    [ "$ADDED" -eq 0 ] && break
done

for np in common light power vibrator; do
    dst="$WORK_DIR/vendor/lib64/android.hardware.${np}-V1-ndk_platform.so"
    [ -e "$dst" ] && continue
    cand="$(find "$WORK_DIR/system" "$WORK_DIR/system_ext" "$WORK_DIR/vendor" ${FW_A52XQ:+"$FW_A52XQ"} -name "android.hardware.${np}-V*-ndk*.so" 2>/dev/null | head -n 1)"
    if [ -n "$cand" ]; then
        cp -f "$cand" "$dst"
        chmod 644 "$dst"
        add_vendor_lib_meta "$(basename "$dst")"
        LOG "- Aliased $(basename "$dst") <- $(basename "$cand")"
    fi
done
unset FW_A52XQ _fw_cand np dst cand

# Shim untuk _ZNSt3__122__libcpp_verbose_abortEPKcz yang diminta android.hardware.keymaster@4.0.so
KM40_LIB="$WORK_DIR/vendor/lib64/android.hardware.keymaster@4.0.so"
if [ -f "$KM40_LIB" ]; then
    LOG "- Patching android.hardware.keymaster@4.0.so dengan libcpp_abort_shim.so"
    cat << 'EOF' > /tmp/cpp_abort_shim.c
void _ZNSt3__122__libcpp_verbose_abortEPKcz(const char *fmt, ...) {
    (void)fmt;
    __asm__ volatile(
        "mov x0, #1\n"
        "mov x8, #94\n"
        "svc #0\n"
    );
    __builtin_unreachable();
}
EOF

    aarch64-linux-gnu-gcc -shared -fPIC -O2 -nostdlib \
        -Wl,-soname,libcpp_abort_shim.so \
        -Wl,--unresolved-symbols=ignore-all \
        /tmp/cpp_abort_shim.c -o "$WORK_DIR/vendor/lib64/libcpp_abort_shim.so" \
        || ABORT "post_mods: gagal kompilasi libcpp_abort_shim.so"
    chmod 0644 "$WORK_DIR/vendor/lib64/libcpp_abort_shim.so"
    add_vendor_lib_meta "libcpp_abort_shim.so"
    patchelf --add-needed libcpp_abort_shim.so "$KM40_LIB" \
        || ABORT "post_mods: gagal patch DT_NEEDED android.hardware.keymaster@4.0.so"
    rm -f /tmp/cpp_abort_shim.c
    unset KM40_LIB
fi
VENDOR_DEF_SYMS="$(mktemp)"
nm -D --defined-only \
    "$WORK_DIR/vendor/lib64/libcrypto.so" \
    "$WORK_DIR/vendor/lib64/libcrypto_sk_shim.so" \
    "$WORK_DIR/vendor/lib64/libcpp_abort_shim.so" 2>/dev/null \
    | awk '{print $NF}' | sort -u > "$VENDOR_DEF_SYMS"
for km_target in \
    "$WORK_DIR"/vendor/bin/hw/*keymaster* \
    "$WORK_DIR"/vendor/lib64/*keymaster*.so \
    "$WORK_DIR"/vendor/lib64/hw/*keymaster*.so; do
    [ -f "$km_target" ] || continue
    if nm -Du "$km_target" 2>/dev/null | grep -q '_ZNSt3__122__libcpp_verbose_abortEPKcz'; then
        if ! readelf -d "$km_target" 2>/dev/null | grep -q 'libcpp_abort_shim.so'; then
            patchelf --add-needed libcpp_abort_shim.so "$km_target" \
                || ABORT "post_mods: gagal patch DT_NEEDED $(basename "$km_target")"
            LOG "- Added libcpp_abort_shim.so to $(basename "$km_target")"
        fi
    fi
    if nm -Du "$km_target" 2>/dev/null | grep -qE 'U sk_(num|value|push|pop_free|new_null|delete)'; then
        if ! readelf -d "$km_target" 2>/dev/null | grep -q 'libcrypto_sk_shim.so'; then
            patchelf --add-needed libcrypto_sk_shim.so "$km_target" \
                || ABORT "post_mods: gagal patch libcrypto_sk_shim.so $(basename "$km_target")"
            LOG "- Added libcrypto_sk_shim.so to $(basename "$km_target")"
        fi
    fi
    LOG "  Undefined C++/crypto symbols in $(basename "$km_target"):"
    km_missing="$(nm -Du "$km_target" 2>/dev/null \
        | grep -E '__libcpp|OPENSSL_|EVP_|sk_' \
        | awk '{print $NF}' | sort -u \
        | comm -23 - "$VENDOR_DEF_SYMS")"
    LOG "  Truly missing C++/crypto symbols in $(basename "$km_target"):"
    if [ -n "$km_missing" ]; then
        printf '%s\n' "$km_missing" | while IFS= read -r line; do LOG "    $line"; done
        rm -f "$VENDOR_DEF_SYMS"
unset VENDOR_DEF_SYMS km_target km_missing
    else
        LOG "    (bersih)"
    fi

cat > "$WORK_DIR/vendor/etc/init/km_diag.rc" << 'EOF'
on fs
    mkdir /cache 0770 system cache
    exec u:r:su:s0 root root -- /system/bin/sh -c '/system/bin/dmesg > /cache/boot_dmesg.txt 2>&1'
    exec u:r:su:s0 root root -- /system/bin/sh -c '/system/bin/logcat -b all -d -f /cache/boot_logcat.txt'
EOF

  chmod 644 "$WORK_DIR/vendor/etc/init/km_diag.rc"
  if [ -f "$V_FC" ] && ! grep -q '^/vendor/etc/init/km_diag\\\.rc[[:space:]]' "$V_FC"; then
      printf '/vendor/etc/init/km_diag\\.rc u:object_r:vendor_configs_file:s0\n' >> "$V_FC"
  fi
  if [ -f "$V_FS_CFG" ] && ! grep -q '^vendor/etc/init/km_diag\.rc[[:space:]]' "$V_FS_CFG"; then
      printf 'vendor/etc/init/km_diag.rc 0 0 644 capabilities=0x0\n' >> "$V_FS_CFG"
  fi
  if [ -f "$V_FC_CFG" ] && ! grep -q '^/vendor/etc/init/km_diag\\\.rc[[:space:]]' "$V_FC_CFG"; then
      printf '/vendor/etc/init/km_diag\\.rc u:object_r:vendor_configs_file:s0\n' >> "$V_FC_CFG"
  fi

  # 3. Validasi wajib: hwservicemanager & file .rc harus ada sebelum repack
  HWSM_BIN="$(find "$WORK_DIR/system" "$WORK_DIR/system_ext" -type f -name "hwservicemanager" 2>/dev/null | head -n 1)"
  HWSM_RC="$(find "$WORK_DIR/system" "$WORK_DIR/system_ext" -type f -name "hwservicemanager.rc" 2>/dev/null | head -n 1)"
  LOG "  hwservicemanager bin: ${HWSM_BIN:-MISSING}"
  LOG "  hwservicemanager rc : ${HWSM_RC:-MISSING}"
  LOG "  keymaster bin       : $(find "$WORK_DIR/vendor/bin" -iname "*keymaster*" 2>/dev/null | tr '\n' ' ')"
  LOG "  keymaster rc        : $(find "$WORK_DIR/vendor/etc/init" -iname "*keymaster*" -o -iname "*strongbox*" 2>/dev/null | tr '\n' ' ')"
  LOG "  keymaster vintf     : $(grep -rn "IKeymasterDevice" "$WORK_DIR/vendor/etc/vintf" 2>/dev/null | tr '\n' ' ')"
  LOG "=== KEYMASTER RC ==="
  cat "$WORK_DIR/vendor/etc/init/android.hardware.keymaster@4.0-service.rc" 2>/dev/null | while IFS= read -r l; do LOG "  $l"; done
  LOG "  keymaster bin NEEDED: $(readelf -d "$WORK_DIR/vendor/bin/hw/android.hardware.keymaster@4.0-service" 2>/dev/null | sed -n 's/.*NEEDED.*\[\(.*\)\].*/\1/p' | tr '\n' ' ')"
  LOG "  km40 so NEEDED      : $(readelf -d "$WORK_DIR/vendor/lib64/android.hardware.keymaster@4.0.so" 2>/dev/null | sed -n 's/.*NEEDED.*\[\(.*\)\].*/\1/p' | tr '\n' ' ')"
  [ -n "$HWSM_BIN" ] || ABORT "post_mods: binary hwservicemanager tidak ditemukan"
  [ -n "$HWSM_RC" ] || ABORT "post_mods: file hwservicemanager.rc tidak ditemukan"
  # 4. Audit cepat sebelum repack EROFS (hanya baca + cetak log)
  LOG "=== PRE-REPACK AUDIT (a52xq) ==="
  LOG "  libion.so vendor  : $([ -f "$WORK_DIR/vendor/lib64/libion.so" ] && echo OK || echo MISSING)"
  LOG "  vndservicemanager : $(find "$WORK_DIR/vendor" "$WORK_DIR/system_ext" "$WORK_DIR/system" -name "vndservicemanager*" 2>/dev/null | tr '\n' ' ')"
  LOG "  vendor manifest   : $([ -f "$WORK_DIR/vendor/etc/vintf/manifest.xml" ] && echo OK || echo MISSING)"
  LOG "  secilc binary     : $(command -v secilc || echo MISSING)"
  LOG "  vendor vintf xml  : $(find "$WORK_DIR/vendor/etc/vintf" -name "*.xml" 2>/dev/null | wc -l) files"
  LOG "  vendor target-lvl : $(grep -oE 'target-level="[0-9]+"' "$WORK_DIR/vendor/etc/vintf/manifest.xml" 2>/dev/null | head -n 1 || echo NONE)"
  LOG "  sys_ext vintf xml : $(find "$WORK_DIR/system_ext/etc/vintf" "$WORK_DIR/system/system_ext/etc/vintf" -name "*.xml" 2>/dev/null | wc -l) files"
  LOG "  surfaceflinger    : $(find "$WORK_DIR/system" "$WORK_DIR/system_ext" -type f \( -name "surfaceflinger" -o -name "surfaceflinger.rc" \) 2>/dev/null | tr '\n' ' ')"
  LOG "  zygote bin        : $(find "$WORK_DIR/system" "$WORK_DIR/system_ext" -type f -name "app_process*" 2>/dev/null | tr '\n' ' ')"
  LOG "  zygote rc         : $(find "$WORK_DIR/system" "$WORK_DIR/system_ext" -type f -name "init.zygote*.rc" 2>/dev/null | tr '\n' ' ')"
  LOG "  gralloc/composer  : $(find "$WORK_DIR/vendor/lib64/hw" -name "*gralloc*.so" -o -name "*composer*.so" 2>/dev/null | xargs -r -n1 basename | tr '\n' ' ')"
  LOG "  framework/srv jar : $(find "$WORK_DIR/system/system/framework" "$WORK_DIR/system/framework" -maxdepth 1 \( -name "framework.jar" -o -name "services.jar" \) 2>/dev/null | head -n 3 | xargs -r -n1 basename | tr '\n' ' ')"
  LOG "  bootanimation     : $(find "$WORK_DIR/system" "$WORK_DIR/product" -type f \( -name "bootanimation" -o -name "*.qmg" \) 2>/dev/null | head -n 3 | xargs -r -n1 basename | tr '\n' ' ')"
  LOG "  apex packages     : $(find "$WORK_DIR/system" "$WORK_DIR/system_ext" "$WORK_DIR/product" "$WORK_DIR/vendor" -name "*.apex" -o -name "*.capex" 2>/dev/null | wc -l) files"
  LOG "  SystemUI apk      : $(find "$WORK_DIR/system/system_ext" "$WORK_DIR/system" "$WORK_DIR/product" -type f -name "SystemUI*.apk" 2>/dev/null | head -n 2 | tr '\n' ' ')"
  for core_bin in \
    "$WORK_DIR/system/system/bin/surfaceflinger" \
    "$WORK_DIR/system/system/bin/app_process64" \
    "$WORK_DIR/vendor/bin/vndservicemanager" \
    "$WORK_DIR/system/system/ext/bin/hwservicemanager" \
    "$WORK_DIR/system_ext/bin/hwservicemanager"; do
    [ -f "$core_bin" ] || continue
    LOG "  Core bin NEEDED ($(basename "$core_bin")): $(readelf -d "$core_bin" 2>/dev/null | sed -n 's/.*NEEDED.*\[\(.*\)\].*/\1/p' | tr '\n' ' ')"
    nm -Du "$core_bin" 2>/dev/null | grep -E '__libcpp|sk_' | head -n 15 || true
  done


# Cek apakah masih ada DT_NEEDED 64-bit yang belum ada di vendor/lib64 maupun system/lib64
MISSING_LIBS="$(readelf -h -d "$WORK_DIR"/vendor/bin/hw/* "$WORK_DIR"/vendor/lib64/*.so "$WORK_DIR"/vendor/lib64/hw/*.so 2>/dev/null \
    | awk '/Class:/{is64=($2=="ELF64")} is64 && /NEEDED/{match($0,/\[([^\]]+)\]/,m); if(m[1]!="") print m[1]}' \
    | sort -u \
    | while read -r l; do
        [ -e "$WORK_DIR/vendor/lib64/$l" ] && continue
        [ -e "$WORK_DIR/system/system/lib64/$l" ] && continue
        [ -e "$WORK_DIR/system/lib64/$l" ] && continue
        [ -e "$WORK_DIR/system_ext/lib64/$l" ] && continue
        [ -e "$WORK_DIR/system/system/system_ext/lib64/$l" ] && continue
        echo "$l"
    done)"
LOG "- Unresolved 64-bit DT_NEEDED: ${MISSING_LIBS:-NONE}"

# Cek duplikat di fs_config-vendor & file_context-vendor
for cfg in "$WORK_DIR/configs/fs_config-vendor" "$WORK_DIR/configs/file_context-vendor"; do
    if [ -f "$cfg" ]; then
        DUP_CNT="$(awk '{print $1}' "$cfg" | sort | uniq -d | wc -l)"
        LOG "- Duplicate entries in $(basename "$cfg"): $DUP_CNT"
    fi
done

unset -f add_vendor_lib_meta
unset KM_HELPER V_FC V_FS_CFG V_FC_CFG _pass ADDED lib src_dir HWSM_BIN HWSM_RC MISSING_LIBS cfg DUP_CNT

