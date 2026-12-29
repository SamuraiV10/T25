extends Node3D

const TractorScript = preload("res://scripts/tractor.gd")
const FieldScript = preload("res://scripts/field.gd")
const HudScript = preload("res://scripts/hud.gd")
const SAVE_PATH := "user://t25_vladimirec_save.json"

var tractor: T25Tractor
var field: T25Field
var hud: T25HUD
var game_active: bool = false
var game_paused: bool = false
var _hud_update_accumulator: float = 0.0

func _ready() -> void:
	_build_environment()
	field = FieldScript.new() as T25Field
	field.name = "WorkingField"
	add_child(field)

	tractor = TractorScript.new() as T25Tractor
	tractor.name = "T25Tractor"
	tractor.global_position = Vector3(0.0, 0.0, 0.0)
	add_child(tractor)
	tractor.plough_segment.connect(Callable(field, "add_furrow_segment"))
	tractor.set_soil_source(field)

	hud = HudScript.new() as T25HUD
	hud.name = "GameHUD"
	add_child(hud)
	hud.start_requested.connect(_on_start_requested)
	hud.continue_requested.connect(_on_continue_requested)
	hud.pause_requested.connect(_toggle_pause)
	hud.save_requested.connect(_save_game)
	hud.audio_settings_changed.connect(_on_audio_settings_changed)
	hud.help_state_changed.connect(_on_help_state_changed)
	tractor.notice.connect(hud.show_notice)
	tractor.interaction_hint_changed.connect(hud.set_interaction_hint)
	hud.set_save_available(FileAccess.file_exists(SAVE_PATH))
	tractor.set_session_state(false, false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_environment() -> void:
	var environment_node := WorldEnvironment.new()
	environment_node.name = "WorldEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.22, 0.39, 0.52)
	sky_material.sky_horizon_color = Color(0.72, 0.76, 0.72)
	sky_material.ground_bottom_color = Color(0.25, 0.28, 0.20)
	sky_material.ground_horizon_color = Color(0.62, 0.60, 0.48)
	sky_material.sun_angle_max = 18.0
	sky_material.sun_curve = 0.12
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.08
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.67, 0.70, 0.65)
	environment.fog_density = 0.00115
	environment_node.environment = environment
	add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.name = "AfternoonSun"
	sun.rotation_degrees = Vector3(-48.0, -31.0, 0.0)
	sun.light_color = Color(1.0, 0.91, 0.77)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 110.0
	sun.shadow_bias = 0.045
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.name = "SkyFill"
	fill.rotation_degrees = Vector3(28.0, 152.0, 0.0)
	fill.light_color = Color(0.54, 0.65, 0.73)
	fill.light_energy = 0.22
	fill.shadow_enabled = false
	add_child(fill)

func _process(delta: float) -> void:
	if not game_active or game_paused:
		return
	_hud_update_accumulator += delta
	if _hud_update_accumulator >= 0.08:
		_hud_update_accumulator = 0.0
		hud.update_status(tractor.get_telemetry(), field.get_status())

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if game_active:
				if hud.is_help_visible():
					hud.toggle_help()
					_set_paused(false)
				else:
					_toggle_pause()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_F1 and game_active:
			hud.toggle_help()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_F5 and game_active:
			_save_game()
			get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and game_active and not game_paused:
		_set_paused(true)
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		if game_active and tractor != null and field != null:
			_save_game()
		get_tree().quit()

func _on_start_requested() -> void:
	game_active = true
	game_paused = false
	hud.set_started(true)
	hud.set_paused(false)
	tractor.set_session_state(true, false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.show_notice("Смена началась. Проверь органы управления и подготовь двигатель к запуску.")

func _on_continue_requested() -> void:
	if _load_game():
		_on_start_requested()

func _toggle_pause() -> void:
	if not game_active:
		return
	_set_paused(not game_paused)

func _set_paused(value: bool) -> void:
	game_paused = value
	hud.set_paused(value)
	tractor.set_session_state(true, value)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _on_help_state_changed(opened: bool) -> void:
	if not game_active:
		return
	game_paused = opened
	hud.set_paused(false)
	tractor.set_session_state(true, opened)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if opened else Input.MOUSE_MODE_CAPTURED

func _on_audio_settings_changed(muted: bool, volume: float) -> void:
	if tractor != null:
		tractor.set_audio_settings(muted, volume)

func _save_game() -> void:
	if tractor == null or field == null:
		return
	var save_data := {
		"version": 3,
		"tractor": tractor.export_state(),
		"field": field.export_state(),
		"saved_at": Time.get_datetime_string_from_system()
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		hud.show_notice("Не удалось записать файл сохранения.")
		return
	file.store_string(JSON.stringify(save_data, "\t"))
	file.close()
	hud.set_save_available(true)
	hud.show_notice("Смена сохранена на этом компьютере.")

func _load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		hud.show_notice("Сохранение не найдено. Начни новую смену.")
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		hud.show_notice("Не удалось открыть сохранение.")
		return false
	if file.get_length() > 12_000_000:
		file.close()
		hud.show_notice("Файл сохранения слишком большой или повреждён.")
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		hud.show_notice("Файл сохранения повреждён.")
		return false
	var data: Dictionary = parsed
	var version_value: Variant = data.get("version", 1)
	if not _is_supported_save_version(version_value):
		hud.show_notice("Версия сохранения не поддерживается этой сборкой.")
		return false
	var save_version := int(version_value)
	if save_version < 1 or save_version > 3:
		hud.show_notice("Версия сохранения не поддерживается этой сборкой.")
		return false
	if not data.has("tractor") or not (data["tractor"] is Dictionary):
		hud.show_notice("В сохранении отсутствуют данные трактора.")
		return false
	if not data.has("field") or not (data["field"] is Dictionary):
		hud.show_notice("В сохранении отсутствуют данные поля.")
		return false
	var tractor_data: Dictionary = data["tractor"]
	var field_data: Dictionary = data["field"]
	if tractor_data.has("position") and not _numeric_array_is_valid(tractor_data["position"], 3, 3):
		hud.show_notice("Сохранение содержит неверные координаты трактора.")
		return false
	if not _optional_numeric_fields_valid(tractor_data, ["rotation_y", "hand_throttle", "fuel_percent", "oil_temperature", "direction", "gear", "gear_slot", "plough_depth_setting", "engine_hours", "working_seconds", "clutch_wear", "plough_depth_actual"]):
		hud.show_notice("Сохранение содержит неверные числовые параметры трактора.")
		return false
	if not _optional_integer_fields_valid(tractor_data, ["direction", "gear", "gear_slot"]):
		hud.show_notice("Сохранение содержит дробное положение рычагов трансмиссии.")
		return false
	if field_data.has("segments") and not _saved_segments_are_valid(field_data["segments"]):
		hud.show_notice("Сохранение содержит неверный список борозд.")
		return false
	if not _optional_numeric_fields_valid(field_data, ["worked_area_ha", "worked_distance_m", "segment_count", "working_width_m"]):
		hud.show_notice("Сохранение содержит неверные параметры обработанного поля.")
		return false
	if not _optional_integer_fields_valid(field_data, ["segment_count"]):
		hud.show_notice("Сохранение содержит дробный счётчик борозд.")
		return false
	# All serialized values are checked before either the tractor or field is mutated.
	tractor.load_state(tractor_data)
	field.load_state(field_data)
	hud.set_save_available(true)
	hud.show_notice("Смена загружена. Двигатель выключен — запусти его заново.")
	return true

func _is_json_number(value: Variant) -> bool:
	return value is int or value is float

func _is_supported_save_version(value: Variant) -> bool:
	if not _is_json_number(value):
		return false
	var version_number := float(value)
	return version_number == floorf(version_number) and version_number >= 1.0 and version_number <= 3.0

func _numeric_array_is_valid(value: Variant, min_size: int, max_size: int) -> bool:
	if not (value is Array):
		return false
	var values: Array = value
	if values.size() < min_size or values.size() > max_size:
		return false
	for item in values:
		if not _is_json_number(item):
			return false
	return true

func _saved_segments_are_valid(value: Variant) -> bool:
	if not (value is Array):
		return false
	var segments: Array = value
	if segments.size() > 30000:
		return false
	for segment_value in segments:
		if not _numeric_array_is_valid(segment_value, 4, 4):
			return false
		var segment_array: Array = segment_value
		for coordinate in segment_array:
			if absf(float(coordinate)) > 500.0:
				return false
	return true

func _optional_numeric_fields_valid(data: Dictionary, keys: Array) -> bool:
	for key in keys:
		if data.has(key) and not _is_json_number(data[key]):
			return false
	return true

func _optional_integer_fields_valid(data: Dictionary, keys: Array) -> bool:
	for key in keys:
		if not data.has(key):
			continue
		if not _is_json_number(data[key]):
			return false
		var value := float(data[key])
		if value != float(int(value)):
			return false
	return true
