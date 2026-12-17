echo "=== Enable unknown sources (targeted) ==="

# === Backup originals (once) ===
BACKUP_DIR=/data/local/tmp/flctl_backup
if [ ! -f "$BACKUP_DIR/created" ]; then
  mkdir -p "$BACKUP_DIR"
  date > "$BACKUP_DIR/created"
  for spec in "secure install_non_market_apps" "global install_non_market_apps" \
              "global verifier_verify_adb_installs" "global package_verifier_enable"; do
    sc=$(echo "$spec" | cut -d' ' -f1)
    ky=$(echo "$spec" | cut -d' ' -f2)
    settings get "$sc" "$ky" 2>/dev/null > "$BACKUP_DIR/${sc}_${ky}"
  done
  settings list secure 2>/dev/null | grep -iE 'family|parental|kids|daily_limit|bedtime' > "$BACKUP_DIR/secure_fl"
  settings list global 2>/dev/null | grep -iE 'family|parental|kids|daily_limit|bedtime' > "$BACKUP_DIR/global_fl"
  echo "[*] Оригинальные настройки забэкаплены"
fi

settings put secure install_non_market_apps 1 2>/dev/null || true
settings put global install_non_market_apps 1 2>/dev/null || true
settings put global verifier_verify_adb_installs 0 2>/dev/null || true
settings put global package_verifier_enable 0 2>/dev/null || true

patterns='documentsui|filemanager|file_explorer|files|browser|chrome|firefox|opera|edge|download|telegram|messenger|orca|shareit|share'

granted=0
for p in $(pm list packages 2>/dev/null | sed 's/^package://' | grep -iE "$patterns"); do
    if [ -d "$BACKUP_DIR" ] && ! grep -q "^$p|" "$BACKUP_DIR/appops" 2>/dev/null; then
        state=$(appops get "$p" REQUEST_INSTALL_PACKAGES 2>/dev/null | head -1 | sed -n 's/.*: \([a-z]*\).*/\1/p')
        case "$state" in allow|deny|default|ignore) ;; *) state="default" ;; esac
        echo "$p|$state" >> "$BACKUP_DIR/appops"
    fi
    if appops set "$p" REQUEST_INSTALL_PACKAGES allow 2>/dev/null; then
        echo "  ✓ $p"
        granted=$((granted + 1))
    fi
done

echo ""
echo "✅ REQUEST_INSTALL_PACKAGES выдан $granted пакетам."
echo "   Исходные значения сохранены — Restore вернёт их обратно."
