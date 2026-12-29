# Т-25 «Владимирец» — Windows build

Репозиторий настроен для автоматической сборки Windows-версии проекта на Godot 4.8.

## Что делает GitHub Actions

При добавлении или изменении файлов проекта workflow:
1. Устанавливает Godot 4.8 Standard и Windows export templates.
2. Запускает статические проверки Python.
3. Импортирует ресурсы Godot в headless-режиме.
4. Экспортирует `build/T25_Simulator.exe`.
5. Публикует EXE как Actions artifact (хранится 30 дней).

При push тега вида `v1.4.0` EXE также прикладывается к GitHub Release.

## Важно: добавить исходники проекта

Сейчас в репозитории находится только конфигурация сборки. Чтобы workflow собрал игру, нужно загрузить содержимое папки `T25_Godot_Project` из архива `T25_Godot_Project_v1.4.zip` в корень этого репозитория.

В корне репозитория должны появиться как минимум:
- `project.godot`
- `export_presets.cfg`
- `assets/`
- `scenes/`
- `scripts/`
- `tests/`

Не загружай сам Godot Editor и его ZIP — движок и export templates GitHub устанавливает автоматически.

## Где скачать EXE

После загрузки исходников открой вкладку **Actions**, выбери успешный запуск **Build Windows EXE**, затем скачай artifact **T25-Simulator-Windows** внизу страницы запуска.

Для постоянной ссылки на EXE создай и отправь тег, например `v1.4.0`: workflow соберёт игру и создаст GitHub Release с приложенным EXE.
