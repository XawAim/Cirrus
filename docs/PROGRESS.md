Текущий этап: 1 — Персонаж, камера, базовое движение, тест Server Authority. Этап 0 закрыт 2026-12-23: оба тимлида запустили проект из Git (Siph — задача 0.1, Drew1lovee — задача 0.3).
Статус: можно брать задачи этапа 1 из `docs/TASKS.md` (1.1–1.6). Рекомендуемый порядок: 1.1 (CI) параллельно с 1.2 → 1.3 → 1.4 → 1.5 → 1.6. Перед стартом этапа 1 прочитать `docs/STAGE1_PLAN.md`.

В работе (задача, кто взял, ветка):
- Активных задач нет. Задача 1.3 готова в `feat/codex-r15-block-character`.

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
- 2026-12-23: Drew1lovee (Windows) повторил запуск из Git, задача 0.3 закрыта. Установлены Rojo 7.7.1, StyLua 2.6.0, selene 0.33.0 в `%LOCALAPPDATA%\Programs\` (добавлены в PATH пользователя). `selene src/` — 0 ошибок, `rojo build -o build/Cirrus.rbxl` — успешно, `rojo serve` — `localhost:34872`. В Studio (Rojo 7.7.1 → Connect → Play через Studio MCP) в Output обе строки: `[Cirrus] Сервер запущен`, `[Cirrus] Клиент запущен`; структура в Play: `ReplicatedStorage.Shared` (Folder), `ServerScriptService.Server` → `Bootstrap` (Script), `PlayerScripts.Client` → `Bootstrap` (LocalScript). Те же 5 предупреждений `rbxassetid://203785492`, что и у Siph. Этап 0 закрыт.
- 2026-12-23: добавлен `.gitattributes` (`* text=auto eol=lf`, бинарные расширения помечены `binary`) — переводы строк в репозитории и на диске всегда LF. Причина: на Windows после клона `stylua --check src/` падал из-за CRLF. После правки `stylua --check src/` — без замечаний, `selene src/` — 0 ошибок.
- 2026-12-23: тестовый бейсплейт добавлен в `default.project.json` (Rojo): `Workspace.Baseplate` (512×20×512, верх на высоте 0), `SpawnLocation` в центре, `Workspace.AuthorityMode = Server`. Проверено: после `rojo build -o build/Cirrus.rbxl` и открытия файла в Studio `AuthorityMode = Server`, `StreamingEnabled = true`, бейсплейт и точка спавна на месте.
- 2026-12-23: задача 1.4 закрыта — прототип `Simulation`: `src/shared/Simulation.luau`, `src/shared/InputSetup.luau`, `src/shared/Config/InputConfig.luau`, `src/shared/Config/MovementConfig.luau`, `src/server/SimulationBootstrap.server.luau`, `src/client/SimulationBootstrap.client.luau`. Ввод — `InputAction` (`Sprint`: LeftShift/ButtonL3, `Crouch`: C/ButtonB), состояние — атрибут `MovementStance` на персонаже, скорость — `Humanoid.WalkSpeed` внутри `RunService:BindToSimulation()`. Проверено в Studio (соло, Play, Server Authority): консоль без ошибок; Shift → `Sprint`/24 на клиенте и сервере; C → `Crouch`/8; оба зажаты → `Crouch`; после отпускания → `Walk`/16. `stylua`, `selene`, `rojo build` и CI — чисто. Два клиента и задержка не проверялись — это задача 1.5.
- 2026-12-23: задача 1.1 закрыта — CI на GitHub Actions (`.github/workflows/ci.yml`): на каждый пуш запускаются `stylua --check src/`, `selene src/`, `rojo build`. Прогон на `feat/siph-ci` и на `main` прошёл успешно (около 14 с). Для публичного репозитория минуты Actions бесплатны.
- 2026-12-23: в `AGENTS.md` (раздел 3) добавлено правило вызова Roblox Studio MCP: сначала `Roblox_Studio_list_roblox_studios()`, затем все инструменты с обязательным `studio_id`. Причина: ИИ-агенты постоянно вызывали `list_roblox_skills` без `studio_id` и получали `Invalid arguments / Missing key studio_id`.
- 2026-12-23: добавлен `src/server/CharacterSetup.server.luau`: после загрузки внешности игрока сервер применяет классические блочные пропорции к R15 через `HumanoidDescription`.
- 2026-12-23: задача 1.3 проверена в Studio Play: `Humanoid.RigType = R15`, `BodyTypeScale = 0`, `ProportionScale = 0`, `HeightScale = 1`; ошибок скрипта нет.
- 2026-12-24: задача 1.7 закрыта — принудительный FPP: в `default.project.json` добавлено `StarterPlayer.CameraMode = LockFirstPerson`, создан `src/client/CameraController.client.luau` (возвращает `LockFirstPerson`, если `LocalPlayer.CameraMode` попытались сменить). Проверено в Studio (соло, Play): `CameraMode = LockFirstPerson`, после попытки выставить `Classic` и ожидания 0,2 с снова `LockFirstPerson`; камера `Custom` с целью `Humanoid`, голова скрыта, на скриншоте персонажа нет. `stylua --check src/`, `selene src/`, `rojo build` — чисто. Коммит `d66a8e9`.

Известные баги:
- В Output при плейтесте предупреждения `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type` (у Siph — три, у Drew1lovee — пять). Наши скрипты только печатают строки и этот ассет не грузят; причина не выяснена, на запуск не влияет. Проверить позже.
- `opencode.json` в репозитории прописывает путь к Studio MCP для macOS, поэтому на Windows Opencode не запускает StudioMCP (`opencode mcp list` → ошибка). На Windows MCP работает, если запускать `%LOCALAPPDATA%\Roblox\mcp.bat` напрямую; общий файл для двух ОС ещё не придуман (варианты: убрать `opencode.json` из Git и держать локально, или прописать путь под свою ОС).

Ждём от людей (ассеты, решения):
- Удалить тестовый репозиторий `XawAim/collab-test-tmp` (создавался для проверки приглашений): у токена `gh` нет прав на удаление, нужно удалить вручную на GitHub: Settings → General → Danger Zone → Delete this repository.
- Имя группы Roblox и место (Game), куда будет публиковаться проект (пока группы нет — тесты только локальные в Studio).
- Решение по варианту движения (A/B/C) — после прототипа Server Authority; в `docs/DECISIONS.md` пока не записано.
- Решение: использовать ли Rokit и luau-lsp (сейчас не установлены; для проверки хватает Rojo 7.7.1, StyLua 2.6.0, selene 0.33.0).
- Ассеты: моделей оружия и анимаций пока нет, в `docs/ANIMATIONS.md` — статус «нужно».
- Решить, как хранить настройку Studio MCP для двух ОС (см. «Известные баги» про `opencode.json`).
