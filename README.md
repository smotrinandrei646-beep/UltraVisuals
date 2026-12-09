# UltraVisuals

**Dark Purple Aesthetic** — косметическая и визуальная система для Roblox-игр, в которых владелец опыта установил серверную и клиентскую части проекта.

Это проект для **Roblox Studio**, а не Solara/executor-инжектор. Отображение косметики другим игрокам работает только в опытах, где установлены обе части UltraVisuals.

## Реализовано в 0.1.0

- Dark Purple GUI с Dashboard, Visuals, Cosmetics, Optimizer и Settings.
- Поиск функций и скрытие/показ панели через RightShift.
- У каждой функции есть переключатель, индивидуальный биндинг и окно настроек с ползунком интенсивности.
- Режимы биндов Toggle и Hold.
- Локальные эффекты: Motion Blur, Bloom, Fullbright, Night Mode, Crosshair и FPS Counter.
- Серверная косметика: Purple Aura, Purple Pet, Angel Wings и Rainbow Trail.
- Сетевые подписи для пользователей UltraVisuals.
- Титул OWNER для Roblox username `nnnnjsxcnkjwdc`; отображаемое имя владельца — `Pizza_loveer`.

## Установка в Roblox Studio

1. Откройте свой Roblox-опыт в Roblox Studio.
2. Создайте обычный **Script** в `ServerScriptService` и вставьте содержимое `src/server/UltraVisuals.server.lua`.
3. Создайте **LocalScript** в `StarterPlayer > StarterPlayerScripts` и вставьте содержимое `src/client/UltraVisuals.client.lua`.
4. Запустите **Test > Start** с двумя игроками, чтобы проверить сетевые подписи и косметику.

Можно также использовать Rojo с `default.project.json`.

## Ограничения

- Один клиентский скрипт не может показывать косметику всем игрокам в произвольных чужих играх. Серверная часть должна быть установлена владельцем конкретного опыта.
- Косметика в этой версии состоит из встроенных 3D-объектов и не использует сторонние ассеты.
- Optimizer пока предоставляет мониторинг FPS и ping. Он не меняет скрытые настройки рендеринга Roblox и не обещает универсальный прирост FPS.
- Титул OWNER проверяется сервером по Roblox username, а не по тексту, который клиент может подделать.
- Это первая рабочая основа, а не реализация всех 260 запланированных функций.

## Структура

- `src/server/UltraVisuals.server.lua` — проверка владельца, теги и репликация косметики.
- `src/client/UltraVisuals.client.lua` — GUI, локальные визуальные эффекты и бинды.
- `default.project.json` — конфигурация Rojo.
