echo "=== Восстановление как было ==="

BACKUP_DIR=/data/local/tmp/flctl_backup

if [ -f "$BACKUP_DIR/created" ]; then
  echo "[*] Бэкап от $(cat "$BACKUP_DIR/created")"
  HAVE_BACKUP=1
else
  echo "[!] Бэкап не найден — восстановление в системные значения"
  HAVE_BACKUP=0
fi

echo ""
echo "[1/5] Откат settings"

if [ "$HAVE_BACKUP" = "1" ]; then
  for spec in "secure install_non_market_apps" "global install_non_market_apps" \
              "global verifier_verify_adb_installs" "global package_verifier_enable"; do
    sc=$(echo "$spec" | cut -d' ' -f1)
    ky=$(echo "$spec" | cut -d' ' -f2)
    file="$BACKUP_DIR/${sc}_${ky}"
    if [ -f "$file" ]; then
      val=$(tr -d '\n ' < "$file")
      if [ "$val" = "null" ] || [ -z "$val" ]; then
        settings delete "$sc" "$ky" 2>/dev/null && echo "  очищено $sc/$ky"
      else
        settings put "$sc" "$ky" "$val" 2>/dev/null && echo "  возвращено $sc/$ky = $val"
      fi
    fi
  done
  if [ -s "$BACKUP_DIR/secure_fl" ]; then
    while IFS='=' read -r k v; do
      [ -z "$k" ] && continue
      settings put secure "$k" "$v" 2>/dev/null
    done < "$BACKUP_DIR/secure_fl"
    echo "  настройки Family Link (secure) возвращены"
  fi
  if [ -s "$BACKUP_DIR/global_fl" ]; then
    while IFS='=' read -r k v; do
      [ -z "$k" ] && continue
      settings put global "$k" "$v" 2>/dev/null
    done < "$BACKUP_DIR/global_fl"
    echo "  настройки Family Link (global) возвращены"
  fi
else
  settings delete secure install_non_market_apps 2>/dev/null
  settings delete global install_non_market_apps 2>/dev/null
  settings delete global verifier_verify_adb_installs 2>/dev/null
  settings delete global package_verifier_enable 2>/dev/null
  echo "  legacy-флаги очищены"
fi

echo ""
echo "[2/5] Восстановление appops REQUEST_INSTALL_PACKAGES"

if [ "$HAVE_BACKUP" = "1" ] && [ -f "$BACKUP_DIR/appops" ]; then
  while IFS='|' read -r pkg state; do
    [ -z "$pkg" ] && continue
    case "$state" in
      allow)   appops set "$pkg" REQUEST_INSTALL_PACKAGES allow 2>/dev/null; echo "  $pkg = allow" ;;
      deny)    appops set "$pkg" REQUEST_INSTALL_PACKAGES deny 2>/dev/null;  echo "  $pkg = deny" ;;
      ignore)  appops set "$pkg" REQUEST_INSTALL_PACKAGES ignore 2>/dev/null; echo "  $pkg = ignore" ;;
      *)       appops reset "$pkg" REQUEST_INSTALL_PACKAGES 2>/dev/null; echo "  $pkg = сброс" ;;
    esac
  done < "$BACKUP_DIR/appops"
else
  total=0
  for p in $(pm list packages 2>/dev/null | sed 's/^package://'); do
    appops reset "$p" REQUEST_INSTALL_PACKAGES 2>/dev/null
    total=$((total + 1))
  done
  echo "  сброшено для $total пакетов"
fi

echo ""
echo "[3/5] Включение пакетов и компонентов Family Link"

for comp in \
    "com.google.android.gms/com.google.android.gms.kids.parentalcontrols.KidsDeviceAdminReceiver" \
    "com.google.android.gms/com.google.android.gms.kids.parentalcontrols.KidsScreenTimeDeviceAdminReceiver"; do
  pm enable "$comp" 2>/dev/null && echo "  включён $comp"
done

for p in $(pm list packages 2>/dev/null | sed 's/^package://' | grep -iE 'kids|familylink|parental'); do
  pm enable --user 0 "$p" 2>/dev/null && echo "  включён $p"
  am force-stop "$p" 2>/dev/null
done

echo ""
echo "[4/5] Перезапуск GMS для повторной синхронизации"
am force-stop com.google.android.gms 2>/dev/null
am force-stop com.google.android.gsf 2>/dev/null

echo ""
echo "[5/5] Сброс бэкапа"
rm -f "$BACKUP_DIR/created"

echo ""
echo "Восстановление завершено."
echo "  - Пакеты Family Link и admin-приёмники включены"
echo "  - GMS перезапущен — admin вернётся при следующей синхронизации"
echo "  - Перезагрузка рекомендуется"
