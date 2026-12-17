echo "=== Active device admins ==="
dpm list-active-admin 2>/dev/null || true

echo ""
echo "=== FL packages (installed) ==="
pm list packages 2>/dev/null | sed 's/^package://' | grep -iE 'kids|familylink|parental' || true

echo ""
echo "=== FL packages (disabled) ==="
pm list packages -d 2>/dev/null | sed 's/^package://' | grep -iE 'kids|familylink|parental' || true

echo ""
echo "=== Unknown sources flags ==="
echo "secure.install_non_market_apps = $(settings get secure install_non_market_apps 2>/dev/null)"
echo "global.install_non_market_apps = $(settings get global install_non_market_apps 2>/dev/null)"

echo ""
echo "=== Sample appops ==="
for p in com.android.documentsui com.google.android.documentsui \
         com.android.packageinstaller com.google.android.packageinstaller \
         com.android.chrome; do
    echo "--- $p ---"
    appops get "$p" REQUEST_INSTALL_PACKAGES 2>/dev/null || true
done

echo ""
echo "=== FL-related secure settings ==="
settings list secure 2>/dev/null | grep -iE 'family|parental|kids|daily_limit|bedtime' || true

echo ""
echo "=== Backup ==="
if [ -f /data/local/tmp/flctl_backup/created ]; then
    echo "created: $(cat /data/local/tmp/flctl_backup/created)"
    echo "appops entries: $(wc -l < /data/local/tmp/flctl_backup/appops 2>/dev/null || echo 0)"
else
    echo "no backup (restore will use system defaults)"
fi
