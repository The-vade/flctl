# FLCTL

Android-приложение для управления Google Family Link и снятия ограничений
установки из неизвестных источников. Работает только при наличии root.

## Возможности

- Снятие активных device-admin от Family Link (`dpm remove-active-admin`)
- Отключение admin-receiver'ов внутри GMS (`pm disable`)
- Отключение helper-пакетов Family Link (`pm disable-user`)
- Зачистка FL-настроек (лимиты, bedtime) через `settings delete`
- Выдача `REQUEST_INSTALL_PACKAGES` всем пакетам или по списку
- Установка legacy-флагов `install_non_market_apps`
- Перезагрузка устройства

## Сборка

Автоматическая: push в `main` или ручной запуск workflow `Build APK`
во вкладке Actions. Готовый APK появится в артефактах сборки (`flctl-debug`).

## Использование

1. Установить APK на устройство с root (Magisk / KernelSU / APatch).
2. Дать приложению права суперпользователя.
3. Нажать нужную кнопку — результат появится в поле вывода.
4. После операций с Family Link рекомендуется перезагрузка.

## Важно

- Эффект от `disable` держится до следующей синхронизации GMS с сервером.
  Для устойчивости нужно дополнительно блокировать синк GMS (iptables по uid)
  или отвязать устройство от родительского аккаунта.
- `dpm remove-active-admin` на части прошивок возвращает SecurityException —
  тогда срабатывает резервная ветка с `pm disable` компонента.
