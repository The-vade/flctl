echo "=== Enable unknown sources (targeted) ==="

settings put secure install_non_market_apps 1 2>/dev/null || true
settings put global install_non_market_apps 1 2>/dev/null || true
settings put global verifier_verify_adb_installs 0 2>/dev/null || true
settings put global package_verifier_enable 0 2>/dev/null || true

patterns='documentsui|filemanager|file_explorer|files|browser|chrome|firefox|opera|edge|download|telegram|messenger|orca|shareit|share'

granted=0
for p in $(pm list packages 2>/dev/null | sed 's/^package://' | grep -iE "$patterns"); do
    if appops set "$p" REQUEST_INSTALL_PACKAGES allow 2>/dev/null; then
        echo "  ✓ $p"
        granted=$((granted + 1))
    fi
done

echo ""
echo "✅ REQUEST_INSTALL_PACKAGES выдан $granted пакетам."
echo "Если нужного приложения нет в списке — используй «Unknown Sources (all apps)»."
