# Т-25 «Владимирец» — Windows build

Репозиторий подготовлен для автоматической сборки Windows-версии проекта на Godot 4.8.

## Текущее состояние исходников

В корне уже лежат основные конфигурационные и справочные файлы проекта, включая `project.godot` и `export_presets.cfg`. Но в текущем дереве GitHub пока не хватает папок с кодом и ресурсами:
- `assets/`
- `scenes/`
- `scripts/`
- `tests/`

Без них игра не соберётся: главная сцена и GDScript-файлы находятся именно там.

## Как добавить недостающие файлы

1. Распакуй архив `T25_Godot_Project_v1.4.zip` на компьютере.
2. Открой папку `T25_Godot_Project`.
3. Перейди в репозиторий GitHub: https://github.com/SamuraiV10/T25
4. Нажми **Add file → Upload files**.
5. Перетащи папки `assets`, `scenes`, `scripts`, `tests` в корень репозитория и нажми **Commit changes**.

Не загружай Godot Editor и его ZIP — движок и export templates GitHub устанавливает автоматически.

## Автоматическая сборка

При добавлении или изменении файлов проекта в ветке `main` GitHub Actions:
1. Устанавливает Godot 4.8 Standard и Windows export templates.
2. Запускает статические проверки Python.
3. Импортирует ресурсы Godot в headless-режиме.
4. Экспортирует `build/T25_Simulator.exe`.
5. Публикует EXE как Actions artifact (хранится 30 дней).

Запуск также можно выполнить вручную: **Actions → Build Windows EXE → Run workflow**.

При публикации GitHub Release сборка дополнительно прикрепит EXE к релизу.

## Где скачать EXE

После успешной сборки открой вкладку **Actions**, выбери запуск **Build Windows EXE**, затем скачай artifact **T25-Simulator-Windows** внизу страницы запуска.

Для постоянной ссылки на EXE создай и опубликуй GitHub Release. Workflow соберёт игру и прикрепит `T25_Simulator.exe` к релизу.
