# PROTOTYPE для Nintendo Switch

[English](README.md)

Нативный порт **Xbox 360**-версии Prototype (2009) на Nintendo Switch, сделанный **статической
рекомпиляцией** ([ReXGlue](https://github.com/rexglue/rexglue-sdk)): код игры переведён из PowerPC в
C++ и собран под ARM64 для Horizon OS, а команды Direct3D рисуются через Vulkan (NVK/Mesa). Без
эмулятора и без эмуляции видеочипа Xbox 360.

**Бесплатно. Не для продажи.** Новости: [t.me/fspores](https://t.me/fspores)

В репозитории **нет файлов игры** — нужна своя копия игры для Xbox 360.

## Скачать

Готовые сборки (NRO, настройки, NSP-форвардер для HOME) — в разделе **Releases**.

## Что получается

| | Prototype |
|---|---|
| Порт | этот проект (fungalspores) |
| Картинка | 720x400 + FSR 1, настраивается (от 640 до 1280) |
| FPS* | меню и ролики 30–60, в игре 22–30 (минимум 17 вместо 9 с версии 1.4.0) |
| Звук | есть |
| Сохранения | работают (исправлены) |
| Плотность NPC | настраивается (0%, 5%, 10%, 25%, 50%; рекомендуется 10%) |

\* Switch Lite (Mariko), Horizon OC: CPU 1963 / GPU 1152 / RAM 2333 МГц. На штатных частотах ниже.

## Установка

Нужны Atmosphère 1.8.0+ с sigpatches, DBI (или другой установщик NSP), ~7 ГБ на SD. FAT32 подходит.

1. Скопируйте папку `switch/` из релиза в корень SD-карты:
   ```
   sdmc:/switch/rex-start.nro
   sdmc:/switch/prototype-nx/prototype.nro, prototype.toml
   ```
2. Положите файлы своей игры:
   - Prototype → `sdmc:/switch/prototype-nx/game/` (внутри `default.xex`)

   Из ISO: `extract-xiso -x "Prototype.iso" -d game`. Папка `$SystemUpdate` не нужна.
3. Установите NSP из `nsp/` через DBI и запускайте игру с HOME. Она стартует через
   `rex-start.nro`: 5 секунд показывается игра, **+** открывает настройки (количество NPC),
   которые пишутся прямо в TOML.
   Без NSP: удерживайте **R** при запуске любой установленной игры и выберите порт в Homebrew-меню.
   **Не через Альбом** — в режиме апплета не хватает памяти.

### Проверенное издание

- Prototype: Xbox 360, title ID 4156084E (русское издание).

Код рекомпилирован под конкретный `default.xex`, другие издания могут не запуститься.

## Настройки

`prototype.toml` рядом с NRO. После изменения перезапустите игру.

| Настройка | По умолчанию | |
|---|---:|---|
| `proto_render_width` x `_height` | 720x400 | внутреннее разрешение, 640 до 1280 |
| `proto_npc_density` | 0.10 | плотность NPC, 0.0 до 1.0 |
| `p2_native_shadow_max_cascades` | 2 | каскады теней (4 = как в игре) |
| `p2_min_frame_vblanks` | 1 | потолок 60 Гц (2 = ровно 30 FPS) |
| `user_language` | 12 | 12 русский, 1 английский (зависит от копии) |

## Экран настроек (`rex-start/`)

Маленькая homebrew-программа между иконкой HOME и портом, по образцу
[winenx-start](https://github.com/fungalspores/winenx-start): фреймбуфер libnx и системный шрифт через
FreeType, без SDL. Предлагает четыре настройки, которые действительно влияют на игру — разрешение,
количество NPC, каскады теней и потолок кадров, — остальные строки копирует как есть.

## Что исправлено

**Prototype** (порт с нуля: ReXGlue + SDK masseffect-nx со слоем Horizon + нативный рендер из
Prototype 2 NX):
- Зависания в роликах, переходах и после паузы: главный поток держал критические секции сцены и ждал,
  пока поток отрисовки разберёт переполненный буфер команд, а тому были нужны эти секции. Теперь на
  время ожидания главный поток отпускает свои секции (`src/proto_deadlock_fix.cpp`).
- «Повреждённые» сохранения: игра пишет в первое слово сейва размер файла и сверяет его при загрузке,
  а SDK отдавал размер, запомненный при открытии (0). Исправлено в `XFile::Write` / `SetLength`.
- Заглушки подписи консоли (`XeKeysConsolePrivateKeySign` / `...SignatureVerification`) отвечали
  «неверно».
- Оптимизация по профилю (PGO) со своим профилем: сборка с `-DPROTO_PGO=GEN` пишет `/pgo-proto` на
  карту (`src/proto_pgo.cpp`), после игры профиль забирается с консоли, релиз собирается с
  `-DPROTO_PGO=USE -DPROTO_PGO_DATA=<папка>`.
- Настраиваемое внутреннее разрешение: игра жёстко создаёт буфер 1280x720 в `sub_82A0E118`;
  `tools/prepare_proto_codegen.py` переводит его на `proto_render_width` / `proto_render_height`.
- Настраиваемая плотность NPC: константы ambient в сгенерированном коде переведены на
  `proto_npc_density` (`src/proto_npc.cpp`).
- Рендер обновлён до версии из Prototype 2 0.2.0 (кэш текстур, пакетные запросы видимости, материалы
  больше не исчезают после долгого открытия карты).
- Замки по адресу вместо одного мьютекса на весь процесс для атомарных участков игры; обращения к
  памяти гостя без `volatile` (из Prototype 2 NX); звук и 30–60 FPS в меню с нативным рендером.
- Качество UI: half-res оптимизация больше не задевает интерфейс.

## Сборка

Всё собиралось **на Android-телефоне** (Alpine Linux в PRoot, aarch64) без Docker; на обычном Linux
так же. Кратко — в [README.md](README.md#building), раздел Building.

## Благодарности

- **NebadasSwifty** — [masseffect-nx](https://github.com/nebadasSwifty/masseffect-nx), SDK со слоем
  Horizon.
- **StevensND** — слой Horizon для ReXGlue и [nfsmw-nx](https://github.com/StevensND/nfsmw-nx).
- **R-drg** — [project8-sw](https://github.com/R-drg/project8-sw), основа нативного рендера.
- **penettrator** — [prototype2-nx](https://github.com/penettrator/prototype2-nx), нативный рендер.
- **tuancapoo**: [mgr-nx-deko](https://github.com/tuancapoo/mgr-nx-deko), ускоряющие проходы по
  сгенерированному коду в `tools/mgr/`.
- **Tom Clay** и [ReXGlue SDK](https://github.com/rexglue/rexglue-sdk); проект
  [Xenia](https://xenia.jp).
- **danfromtico** — [mesa-switch](https://github.com/danfromtico/mesa-switch); проект
  [Mesa](https://mesa3d.org).
- **Skywalker25** — [Forwarder-Mod](https://github.com/Skywalker25/Forwarder-Mod); switchbrew
  (libnx); devkitPro.
- AMD FidelityFX Super Resolution 1.

## Лицензия

GPL-3.0 (`LICENSE`). Prototype — торговая марка её владельцев. Проект не связан с Radical
Entertainment, Activision, Microsoft или Nintendo и не содержит их файлов.
