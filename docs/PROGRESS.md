Текущий этап: 0 — Настройка (репозиторий, Rojo, MCP, структура). Критерий готовности: оба тимлида запускают проект из Git.

В работе (задача, кто взял, ветка):
- Этап 0: настройка репозитория и плана этапа 1 — ИИ-агент, ветка `feat/setup`.

Сделано (дата, что):
- 2026-12-22: создан локальный репозиторий Git (ветка `main`), рабочая ветка `feat/setup`.
- 2026-12-22: сохранён `AGENTS.md`, созданы `docs/PROGRESS.md`, `docs/DECISIONS.md`, `docs/ANIMATIONS.md`.
- 2026-12-22: созданы `default.project.json`, структура `src/shared`, `src/server`, `src/client`, `assets/`.
- 2026-12-22: созданы `stylua.toml`, `selene.toml`, `.luaurc`, `.gitignore`, `opencode.json`.
- 2026-12-22: добавлены заглушки `src/server/Bootstrap.server.luau` и `src/client/Bootstrap.client.luau` — печатают приветствие в консоль, чтобы проверить синхронизацию Rojo.
- 2026-12-22: проверено локально: `stylua --check src/` — без замечаний, `selene src/` — 0 ошибок, `rojo build -o build/Cirrus.rbxl` — успешно; состав сборки: `ReplicatedStorage.Shared` (Folder), `ServerScriptService.Server` (Folder) → `Bootstrap` (Script), `StarterPlayer.StarterPlayerScripts.Client` (Folder) → `Bootstrap` (LocalScript).
- 2026-12-23: создан репозиторий GitHub https://github.com/XawAim/Cirrus: сначала приватный, затем по просьбе тимлида переведён в публичный (приватный на бесплатном GitHub не принимал приглашение соавтора — ошибка 422).
- 2026-12-23: отправлено приглашение в соавторы пользователю `Drew1lovee` с правом записи (write); приглашение в силе, ждёт принятия.
- 2026-12-23: добавлены `LICENSE` (все права защищены, лицензия на использование не выдаётся) и `README.md` с предупреждением об авторских правах.
- 2026-12-23: Studio MCP подключён (Studio запущена, но место не открыто: `Place is not open`).
- 2026-12-23: создан `docs/STAGE1_PLAN.md` — план этапа 1 и варианты Server Authority простыми словами.

Известные баги:
- нет.

Ждём от людей (ассеты, решения):
- `Drew1lovee` должен принять приглашение в соавторы в GitHub (письмо или раздел Notifications).
- Удалить тестовый репозиторий `XawAim/collab-test-tmp` (создавался для проверки приглашений): у токена `gh` нет прав на удаление, нужно удалить вручную на GitHub: Settings → General → Danger Zone → Delete this repository.
- Имя группы Roblox и место (Game), куда будет публиковаться проект (пока группы нет — тесты только локальные в Studio).
- Решение по варианту движения (A/B/C) — после прототипа Server Authority; в `docs/DECISIONS.md` пока не записано.
- Решение: использовать ли Rokit и luau-lsp (сейчас не установлены; для проверки хватает Rojo 7.7.1, StyLua 2.6.0, selene 0.33.0).
- Ассеты: моделей оружия и анимаций пока нет, в `docs/ANIMATIONS.md` — статус «нужно».
- Плейтест в Studio через MCP ещё не делали: место в Studio не открыто.
