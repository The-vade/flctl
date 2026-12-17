echo "=== Removing Family Link ==="

echo ""
echo "[*] Active admins before:"
dpm list-active-admin 2>/dev/null || true

admins=$(dpm list-active-admin 2>/dev/null \
    | grep -iE 'kids|familylink|parental|supervision' \
    | sed -E 's/.*ComponentInfo\{([^}]*)\}.*/\1/')
for admin in $admins; do
    echo "[*] Removing admin: $admin"
    dpm remove-active-admin "$admin" 2>&1 || true
done

for comp in \
    "com.google.android.gms/com.google.android.gms.kids.parentalcontrols.KidsDeviceAdminReceiver" \
    "com.google.android.gms/com.google.android.gms.kids.parentalcontrols.KidsScreenTimeDeviceAdminReceiver"; do
    pm disable "$comp" 2>/dev/null || true
done

for p in $(pm list packages 2>/dev/null | sed 's/^package://' | grep -iE 'kids|familylink|parental'); do
    echo "[*] Disabling: $p"
    am force-stop "$p" 2>/dev/null || true
    pm disable-user --user 0 "$p" 2>/dev/null || true
done

for key in $(settings list secure 2>/dev/null | grep -iE 'family|parental|kids|daily_limit|bedtime' | cut -d= -f1); do
    echo "[*] Clear secure/$key"
    settings delete secure "$key" 2>/dev/null || true
done
for key in $(settings list global 2>/dev/null | grep -iE 'family|parental|kids|daily_limit|bedtime' | cut -d= -f1); do
    echo "[*] Clear global/$key"
    settings delete global "$key" 2>/dev/null || true
done

am force-stop com.google.android.gms 2>/dev/null || true
am force-stop com.google.android.gsf 2>/dev/null || true

echo ""
echo "[*] Active admins after:"
dpm list-active-admin 2>/dev/null || true

echo ""
echo "✅ Family Link отключён. Перезагрузка настоятельно рекомендуется."
