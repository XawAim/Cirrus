Текущий этап: 0 — Настройка (репозиторий, Rojo, MCP, структура). Критерий готовности: оба тимлида запускают проект из Git.

В работе (задача, кто взял, ветка):
- Этап 0: каркас проекта, конфиги линтеров, opencode.json — ИИ-агент, ветка `feat/setup`.

Сделано (дата, что):
- 2026-12-22: создан репозиторий Git (ветка `main`), рабочая ветка `feat/setup`.
- 2026-12-22: сохранён `AGENTS.md`, созданы `docs/PROGRESS.md`, `docs/DECISIONS.md`, `docs/ANIMATIONS.md`.
- 2026-12-22: созданы `default.project.json`, структура `src/shared`, `src/server`, `src/client`, `assets/`.
- 2026-12-22: созданы `stylua.toml`, `selene.toml`, `.luaurc`, `.gitignore`, `opencode.json`.
- 2026-12-22: добавлены заглушки `src/server/Bootstrap.server.luau` и `src/client/Bootstrap.client.luau` — печатают приветствие в консоль, чтобы проверить синхронизацию Rojo.
- 2026-12-22: проверено локально: `stylua --check src/` — без замечаний, `selene src/` — 0 ошибок, `rojo build -o build/Cirrus.rbxl` — успешно; состав сборки: `ReplicatedStorage.Shared` (Folder), `ServerScriptService.Server` (Folder) → `Bootstrap` (Script), `StarterPlayer.StarterPlayerScripts.Client` (Folder) → `Bootstrap` (LocalScript).

Известные баги:
- нет.

Ждём от людей (ассеты, решения):
- Имя группы Roblox и место (Game), куда будет публиковаться проект.
- Подключение Studio MCP: включить в Studio Assistant → «…» → Manage MCP Servers → Enable Studio as MCP server, затем перезапустить OpenCode. Плейтест в Studio через MCP ИИ-агент пока не проверял — MCP в текущей сессии не подключён.
- Решение: использовать ли Rokit и luau-lsp (сейчас не установлены; для проверки хватает установленных Rojo 7.7.1, StyLua 2.6.0, selene 0.33.0).
- Решение по Server Authority (этап 1): записать в `docs/DECISIONS.md` до основного кода движения.
- Ассеты: моделей оружия и анимаций пока нет, в `docs/ANIMATIONS.md` — статус «нужно».
- Ветку `feat/setup` нужно влить в `main` (например, `git checkout main && git merge --ff-only feat/setup`) и создать удалённый репозиторий, чтобы второй тимлид мог клонировать проект.
