Текущий этап: 0 — Настройка (репозиторий, Rojo, MCP, структура). Критерий готовности: оба тимлида запускают проект из Git.
Статус: Siph проверил запуск 2026-12-23 (Rojo Connect → Play → в Output обе строки). Осталось: `Drew1lovee` повторяет запуск у себя (задача 0.3 в `docs/TASKS.md`). После этого этап 0 закрыт и начинается этап 1.

В работе (задача, кто взял, ветка):
- 0.3 — Drew1lovee, ветка `feat/drew-stage0-check` (повторный запуск из Git у Drew). Остальные задачи свободны, список — в `docs/TASKS.md`.

Сделано (дата, что):
- 2026-12-22: создан локальный репозиторий Git (ветка `main`), рабочая ветка `feat/setup`.
- 2026-12-22: сохранён `AGENTS.md`, созданы `docs/PROGRESS.md`, `docs/DECISIONS.md`, `docs/ANIMATIONS.md`.
- 2026-12-22: созданы `default.project.json`, структура `src/shared`, `src/server`, `src/client`, `assets/`.
- 2026-12-22: созданы `stylua.toml`, `selene.toml`, `.luaurc`, `.gitignore`, `opencode.json`.
- 2026-12-22: добавлены заглушки `src/server/Bootstrap.server.luau` и `src/client/Bootstrap.client.luau` — печатают приветствие в консоль, чтобы проверить синхронизацию Rojo.
- 2026-12-22: проверено локально: `stylua --check src/` — без замечаний, `selene src/` — 0 ошибок, `rojo build -o build/Cirrus.rbxl` — успешно; состав сборки: `ReplicatedStorage.Shared` (Folder), `ServerScriptService.Server` (Folder) → `Bootstrap` (Script), `StarterPlayer.StarterPlayerScripts.Client` (Folder) → `Bootstrap` (LocalScript).
- 2026-12-23: создан репозиторий GitHub https://github.com/XawAim/Cirrus (публичный). `Drew1lovee` — соавтор с правом записи (write); приглашение принял. Проверено: после возврата репозитория в приватный соавтора выкидывает, поэтому репозиторий оставлен публичным. Настройка «запретить форки» для публичного личного репозитория недоступна.
- 2026-12-23: добавлены `LICENSE` (все права защищены, лицензия на использование не выдаётся) и `README.md` с предупреждением об авторских правах.
- 2026-12-23: Studio MCP подключён (Studio запущена, но место не открыто: `Place is not open`).
- 2026-12-23: создан `docs/STAGE1_PLAN.md` — план этапа 1 и варианты Server Authority простыми словами.
- 2026-12-23: добавлена общая доска задач `docs/TASKS.md` и правила для двух ИИ-агентов в `AGENTS.md` (раздел «Если ты ИИ-агент одного из тимлидов: как не делать работу другого»).
- 2026-12-23: проверен запуск в Studio через Rojo (Siph): `rojo serve`, открыта сборка `build/Cirrus.rbxl`, Rojo → Connect, Play через Studio MCP. Структура синхронизировалась, в Output: `[Cirrus] Сервер запущен` и `[Cirrus] Клиент запущен`. Задача 0.1 закрыта.
- 2026-12-23: на GitHub включено правило для ветки `main` — её нельзя удалить и нельзя перезаписать историю (force push); обычные пуши разрешены.

Известные баги:
- В Output при плейтесте три предупреждения `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type`. Наши скрипты только печатают строки и этот ассет не грузят; причина не выяснена, на запуск не влияет. Проверить позже.

Ждём от людей (ассеты, решения):
- `Drew1lovee` — соавтор с правом записи; если доступ пропал, пусть откроет https://github.com/XawAim/Cirrus (репозиторий публичный) и проверит, что вошёл в свой аккаунт `Drew1lovee`.
- Удалить тестовый репозиторий `XawAim/collab-test-tmp` (создавался для проверки приглашений): у токена `gh` нет прав на удаление, нужно удалить вручную на GitHub: Settings → General → Danger Zone → Delete this repository.
- Имя группы Roblox и место (Game), куда будет публиковаться проект (пока группы нет — тесты только локальные в Studio).
- Решение по варианту движения (A/B/C) — после прототипа Server Authority; в `docs/DECISIONS.md` пока не записано.
- Решение: использовать ли Rokit и luau-lsp (сейчас не установлены; для проверки хватает Rojo 7.7.1, StyLua 2.6.0, selene 0.33.0).
- Ассеты: моделей оружия и анимаций пока нет, в `docs/ANIMATIONS.md` — статус «нужно».
- Плейтест в Studio через MCP ещё не делали: место в Studio не открыто.
