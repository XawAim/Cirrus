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
| 1.5 | Два клиента, 100 и 200 мс, Rollback и смещение назад `b4f5076`; проценты визуализатора не сняты | `docs/STAGE1_PLAN.md` | Siph | `feat/siph-fixed-fov` | на проверке |
| 1.6 | Server Authority для прототипа, повтор 1.5 до слияния | `docs/DECISIONS.md` | Siph | `feat/siph-fixed-fov` | готово |
| 1.7 | Принудительный вид от первого лица (FPP): `StarterPlayer.CameraMode = LockFirstPerson` в проекте и клиентский контроллер камеры, который не даёт переключиться в третий вид. **Сделано 2026-12-24 (Siph):** в `default.project.json` добавлен `StarterPlayer.CameraMode = LockFirstPerson`; `CameraController.client.luau` при смене `CameraMode` возвращает `LockFirstPerson`. **Проверено в Studio (соло, Play):** при старте `CameraMode = LockFirstPerson`, попытка выставить `Classic` через 0,2 с откатывается на `LockFirstPerson`; камера `Custom` с целью `Humanoid`, голова скрыта, на скриншоте персонажа нет. Коммит `d66a8e9` | `default.project.json`, `src/client/CameraController.client.luau` | Siph | `feat/siph-forced-fpp` | готово |
| 1.8 | Фиксированный вертикальный FOV 80–120, настройка на ПК `1f6a5d9` | `src/client/FixedFov.client.luau` | Siph | `feat/siph-fixed-fov` | готово |

## Движение после 1.6 (схема «Без названия»)

- 1.9 — на проверке: `30f5361`, ходьба, спринты, инерция, прыжок.
- 1.10 — на проверке: `0cf3bb2`, стойки, столкновения, слайд и отмена, нырок.
- 1.11 — на проверке: Siph, `feat/siph-fixed-fov`, `f3fab5a`: модель M4A1 из Assets в Cirrus, проверка положения в кадре.

- 1.12 — готово: Siph, `feat/siph-fixed-fov`, `30ab949`: стандартное блочное тело на R15, проверен респавн.

- 1.13 — на проверке: Siph, `5d4ab5c`: дуга прыжка, задержка и высота глаз лёжа.
- 1.14 — на проверке: Siph, `4cc23d2`, дальность нырка и плавность слайда. Нужен совместный тест 1.5.

- 1.15 — на проверке: Siph, `feat/siph-fixed-fov`, `7189b38`: стрейф, серия прыжков, переходы и устойчивость слайда. Проверить вдвоём и на неровной карте.

- 1.16 — на проверке: Siph, `feat/siph-fixed-fov`, `e42ee8b`: фиксация направления, переход лёжа, восстановление после нырка, подъём Space. Остался совместный тест 1.5.

- 1.17 — на проверке: Siph, `25527f1`: инерция прыжков, дистанция нырка, камера слайда и курсор.
- 1.18 — готово: Siph, `feat/siph-fixed-fov`, `5e17443`: подняты мушка и целик на клиентской M4A1. В Cirrus проверены кадры от бедра и через прицел.

- 1.19 — на проверке: Siph, `feat/siph-fixed-fov`, `0d9dcc7`: камера подката, более короткий прыжок и выход из слайда. Совместный забег — 1.5.

- 1.20 — готово: Siph, `feat/siph-fixed-fov`, `ce9dff7`: камера подката 2,7, Studio-тюнер F4 с предпросмотром и экспортом.

- 1.21 — готово: Siph, `feat/siph-fixed-fov`, `6d7bc0e`: экспорт M4A1 из F4 закреплён в TestWeapon.

- 1.22 — готово: Siph, `05b7580`: точка от бедра и проверка движения в Cirrus. Результаты — в PROGRESS.md.
- 1.23 и 1.24 — на проверке: Siph, `d19470c`: поверхности, стены, обрыв и восстановление TacSprint.

- 1.25 — готово: Siph, `5541148`: полигон Studio рядом со спавном.
- 1.26 — на проверке: Siph, `ccf5f12`: перелезание по Space и настройки движения.
- 1.27 — готово: Siph, `e062cdf`: эффекты камеры, инерция оружия, звуки движения.
- 1.28 — готово: Siph, `05072b4`: совместный забег двух клиентов Studio, замеры в STAGE1_PLAN.md.

- 1.29 — готово: Siph, `b4f5076`: подтягивание до 7,5 студа и сетевые прогоны CirrusHigh / CirrusRange.

## Этап 2 — после согласования оружия

- 2.1 — в работе: Siph, `feat/siph-weapon-design`: согласовать характеристики M4, структуру конфигов и разделение клиентских и серверных задач. Файлы: `AGENTS.md`, `docs/WEAPON_DESIGN.md`, `docs/STAGE2_PLAN.md`.

## Правила, чтобы не столкнуться

- Один пункт = один исполнитель. Хочешь помочь — возьми другой пункт.
- Если два пункта трогают одни и те же файлы, бери их по очереди, а не одновременно.
- Заметки к тестам (что почувствовал, какие цифры визуализатора) пиши прямо в свою задачу или в `docs/PROGRESS.md`, чтобы второй видел результат.
