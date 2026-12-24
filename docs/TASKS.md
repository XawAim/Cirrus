# Доска задач

Одна доска на двоих. Её читают и люди, и ИИ-агенты **перед каждой задачей**, чтобы не делать работу другого.

## Как пользоваться (коротко)

1. `git pull` → прочитать этот файл, `docs/PROGRESS.md` и `git log --oneline -10`.
2. Брать можно только задачу со статусом **свободно** (или уже свою).
3. Взял задачу → в `docs/TASKS.md` поставить статус **в работе**, вписать себя и ветку → коммит → **пуш**. Только потом код. Кто запушил первым, тот и взял.
4. Готово → статус **готово**, коротко что сделано и каким коммитом → коммит → пуш.
5. Задачу со статусом **в работе** у другого не трогать. Файлы из её колонки «Какие файлы» — тоже не трогать без согласования.
6. Ветка — своя: `feat/<имя>-<короткое название>`, например `feat/siph-movement-prototype`.

Статусы: `свободно` → `в работе` → `на проверке` → `готово`; `пропущено` — задача снята решением тимлида.

## Задачи

| № | Задача | Какие файлы | Кто | Ветка | Статус |
|---|---|---|---|---|---|
| 0.1 | Проверить синхронизацию Rojo: `rojo serve` → Rojo → Connect → Play → две строки в Output. **Проверено 2026-12-23:** структура синхронизирована (`Shared`, `Server.Bootstrap`, `Client.Bootstrap`), в Output обе строки `[Cirrus] Сервер запущен` и `[Cirrus] Клиент запущен` | — | Siph | — | готово |
| 0.4 | Добавить `.gitattributes` (`* text=auto eol=lf`), чтобы на Windows `stylua --check src/` проходил. **Сделано 2026-12-23 (Drew1lovee, Windows):** `.gitattributes` добавлен, файлы переведены на LF, `stylua --check src/` — успешно, `selene src/` — 0 ошибок | `.gitattributes` | Drew1lovee | `feat/drew-line-endings` | готово |
| 0.2 | Удалить тестовый репозиторий `XawAim/collab-test-tmp` на GitHub (Settings → General → Danger Zone) | — | Siph | — | свободно |
| 0.3 | Повторить запуск из Git у себя: склонировать репозиторий, в папке проекта `rojo serve`, в Studio Rojo → Connect, Play → две строки в Output. Без этого этап 0 не закрыт. **Проверено 2026-12-23 (Drew1lovee, Windows):** репозиторий склонирован, `rojo build` собрал `build/Cirrus.rbxl`, `rojo serve` слушает `localhost:34872`, Studio подключена (Rojo 7.7.1 → Cirrus), Play запущен через Studio MCP. В Output: `[Cirrus] Сервер запущен` и `[Cirrus] Клиент запущен`. В Play: `ReplicatedStorage.Shared` (Folder), `ServerScriptService.Server` → `Bootstrap` (Script), `PlayerScripts.Client` → `Bootstrap` (LocalScript). Этап 0 закрыт | — | Drew1lovee | `feat/drew-stage0-check` | готово |
| 1.1 | CI на GitHub Actions: на каждый пуш запускать `stylua --check`, `selene`, `rojo build`. **Сделано 2026-12-23 (Siph):** `.github/workflows/ci.yml` — job `stylua + selene + rojo build` на `ubuntu-latest`, инструменты ставятся из релизов (StyLua 2.6.0, selene 0.33.0, Rojo 7.7.1), `actions/checkout@v7`. Прогон на `feat/siph-ci` и на `main` — зелёный (~14 с) | `.github/workflows/` | Siph | `feat/siph-ci` | готово |
| 1.2 | Базовый забег без Server Authority: 2 клиента, задержка 100 мс, записать ощущения (после 0.1). **Пропущено 2026-12-23 по решению тимлида:** сравнительный базовый забег не делаем | — | Siph | — | пропущено |
| 1.3 | Включить `Workspace.AuthorityMode = Server` в Studio, забег со стандартным персонажем (1.2 пропущена, сравнение не делаем) | `src/server/CharacterSetup.server.luau` | Codex | `feat/codex-r15-block-character` | готово |
| 1.4 | Прототип общего модуля `Simulation`: бег, спринт, присед; ввод через `InputAction`, состояние через атрибуты. **Сделано 2026-12-23 (Siph):** `Simulation.luau` (общий модуль, `BindToSimulation`), `InputSetup.luau`, конфиги `InputConfig` и `MovementConfig`, серверный и клиентский запуск. Тестовый бейсплейт и `AuthorityMode = Server` — в `default.project.json`. **Проверено в Studio (соло, Play):** ошибок в консоли нет; Shift → `MovementStance=Sprint`, скорость 24 на клиенте и сервере; C → `Crouch`, 8; оба зажаты → `Crouch`; отпустил → `Walk`, 16. Два клиента и задержка — в задаче 1.5 | `src/shared/`, `src/server/`, `src/client/`, `default.project.json` | Siph | `feat/siph-simulation-prototype` | готово |
| 1.5 | Замеры под задержкой 100 и 200 мс, визуализатор Server Authority (после 1.3 и 1.4) | `docs/STAGE1_PLAN.md` (заметки) | — | — | свободно |
| 1.6 | Записать решение по Server Authority (да/нет) в `DECISIONS.md` (после 1.5) | `docs/DECISIONS.md` | — | — | свободно |
| 1.7 | Принудительный вид от первого лица (FPP): `StarterPlayer.CameraMode = LockFirstPerson` в проекте и клиентский контроллер камеры, который не даёт переключиться в третий вид. **Сделано 2026-12-24 (Siph):** в `default.project.json` добавлен `StarterPlayer.CameraMode = LockFirstPerson`; `CameraController.client.luau` при смене `CameraMode` возвращает `LockFirstPerson`. **Проверено в Studio (соло, Play):** при старте `CameraMode = LockFirstPerson`, попытка выставить `Classic` через 0,2 с откатывается на `LockFirstPerson`; камера `Custom` с целью `Humanoid`, голова скрыта, на скриншоте персонажа нет. Коммит `d66a8e9` | `default.project.json`, `src/client/CameraController.client.luau` | Siph | `feat/siph-forced-fpp` | готово |
| 2.0 | Импортировать 15 моделей оружия из `.blend` в основной плейс «Циррус» (`ReplicatedStorage.Assets.Weapons`). **В работе (Drew1lovee), заблокировано 2026-12-25:** все 15 экспортированы в GLB (PNG-текстуры) в `C:/Users/drew/Documents/OpTic_Roblox_Work/export/weapons_import/`; загружены и `Approved` 6 моделей (X16 `102335411724921` + дубль `139789202978606`, 50GS `85195213695603`, AMP63 `126634890744133`, Diamatti `130123067389815`, M19 `137617971492698`, AK47 `125319100479442`); в плейсе созданы `ReplicatedStorage.Assets.Weapons` и вставлен/починен X16, но `save_place` не вызывался. Затем Roblox выдал аккаунту предупреждение (12:22 AM, спорное изображение `98077215655178`) и деактивировал аккаунт до согласия с Terms of Use; плейс не открывается (`Failed to fetch place info`). Подробности — в `docs/PROGRESS.md`. Осталось: 9 GLB загрузить, вставить и починить; открыть плейс после разблокировки аккаунта | облачный плейс `114617403043355` (не Git) | Drew1lovee | `feat/drew-weapons-import` | в работе |

## Правила, чтобы не столкнуться

- Один пункт = один исполнитель. Хочешь помочь — возьми другой пункт.
- Если два пункта трогают одни и те же файлы, бери их по очереди, а не одновременно.
- Заметки к тестам (что почувствовал, какие цифры визуализатора) пиши прямо в свою задачу или в `docs/PROGRESS.md`, чтобы второй видел результат.
