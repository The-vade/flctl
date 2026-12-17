echo "=== Enable unknown sources (ALL apps) ==="
echo "Это может занять 10–30 секунд..."

settings put secure install_non_market_apps 1 2>/dev/null || true
settings put global install_non_market_apps 1 2>/dev/null || true
settings put global verifier_verify_adb_installs 0 2>/dev/null || true
settings put global package_verifier_enable 0 2>/dev/null || true

total=0
granted=0
for p in $(pm list packages 2>/dev/null | sed 's/^package://'); do
    total=$((total + 1))
    if appops set "$p" REQUEST_INSTALL_PACKAGES allow 2>/dev/null; then
        granted=$((granted + 1))
    fi
done

echo ""
echo "✅ REQUEST_INSTALL_PACKAGES: $granted / $total пакетов."
