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
| 2.1 | Подготовить среду анимаций: риги `R15_FPP` и `R15_TPP` в `Workspace.AnimationStudio` облачного плейса «Циррус», скелет `AnimationConfig`, бесплатный Apex Animator и инструкция по экспорту анимаций. **Сделано 2026-12-27 (Siph):** в облачном плейсе сохранены (версия 16) `Stage`, `R15_TPP`, `R15_FPP` (оба на `Motor6D`, оружие-заглушка с суставами `Weapon`/`Magazine` и 6 точками крепления; FPP без `Humanoid`, с `AnimationController` и позой рук); генератор `tools/create_animation_studio.luau`; `src/shared/Config/AnimationConfig.luau`; `docs/ANIMATIONS.md` переписан под Apex Animator. **Apex Animator установлен:** бесплатный Creator Store asset `122196150020773` (v1.8.14) сохранён как локальный плагин `~/Documents/Roblox/Plugins/ApexAnimator.rbxmx` через Studio API; после `DiscardPluginAsync` перезагружается из файла и пишет в Output `[ApexAnimator] v1.8.14 ...`, ошибок нет. В `AGENTS.md` и `docs/DECISIONS.md` записано правило: работаем только в облачном плейсе «Циррус» (`placeId 114617403043355`, `universeId 10793311410`), новые плейсы не создаём. Проверено: `stylua`/`selene`/`rojo build` — чисто. **Ждёт проверки:** открыть Apex Animator, загрузить `R15_FPP` и `R15_TPP` (Load Rig) и проверить экспорт анимации. Коммит `2bfbc6c` | `docs/ANIMATIONS.md`, `docs/DECISIONS.md`, `AGENTS.md`, `src/shared/Config/AnimationConfig.luau`, `tools/` | Siph | `feat/siph-animation-setup` | на проверке |
| 2.2 | Базовый набор анимаций одного ствола (`equip`, `idle`, `fire`, `ads`, `reload`, `reload_empty`, `sprint`, `tac_sprint`, `inspect`) для FPP и TPP в Apex Animator; ID анимаций вписать в `AnimationConfig` и `docs/ANIMATIONS.md` | `docs/ANIMATIONS.md`, `src/shared/Config/AnimationConfig.luau` | Siph | — | свободно |

## Правила, чтобы не столкнуться

- Один пункт = один исполнитель. Хочешь помочь — возьми другой пункт.
- Если два пункта трогают одни и те же файлы, бери их по очереди, а не одновременно.
- Заметки к тестам (что почувствовал, какие цифры визуализатора) пиши прямо в свою задачу или в `docs/PROGRESS.md`, чтобы второй видел результат.
