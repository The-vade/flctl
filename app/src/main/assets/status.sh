echo "=== Активные device-admin ==="
dpm list-active-admin 2>/dev/null || true

echo ""
echo "=== Пакеты Family Link (установленные) ==="
pm list packages 2>/dev/null | sed 's/^package://' | grep -iE 'kids|familylink|parental' || true

echo ""
echo "=== Пакеты Family Link (отключённые) ==="
pm list packages -d 2>/dev/null | sed 's/^package://' | grep -iE 'kids|familylink|parental' || true

echo ""
echo "=== Флаги неизвестных источников ==="
echo "secure.install_non_market_apps = $(settings get secure install_non_market_apps 2>/dev/null)"
echo "global.install_non_market_apps = $(settings get global install_non_market_apps 2>/dev/null)"

echo ""
echo "=== Пример appops ==="
for p in com.android.documentsui com.google.android.documentsui \
         com.android.packageinstaller com.google.android.packageinstaller \
         com.android.chrome; do
    echo "--- $p ---"
    appops get "$p" REQUEST_INSTALL_PACKAGES 2>/dev/null || true
done

echo ""
echo "=== Настройки Family Link в secure ==="
settings list secure 2>/dev/null | grep -iE 'family|parental|kids|daily_limit|bedtime' || true

echo ""
echo "=== Бэкап ==="
if [ -f /data/local/tmp/flctl_backup/created ]; then
    echo "создан: $(cat /data/local/tmp/flctl_backup/created)"
    echo "записей appops: $(wc -l < /data/local/tmp/flctl_backup/appops 2>/dev/null || echo 0)"
else
    echo "бэкапа нет (восстановление вернёт системные значения)"
fi
