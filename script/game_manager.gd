extends Node

# Gestor global de progresión cooperativa y sistema de competencia entre ambos gatos.
# Gestiona el avance por los 5 niveles, el registro de leche recolectada por jugador,
# los ganadores de cada nivel y la clasificación general acumulada.

const TOTAL_AVAILABLE_LEVELS: int = 5
const DEFAULT_P1_NAME: String = "Gato 1"
const DEFAULT_P2_NAME: String = "Gato 2"

var current_level: int = 1
var player_1_name: String = DEFAULT_P1_NAME
var player_2_name: String = DEFAULT_P2_NAME

# Registro de métricas por nivel (tiempo, leche gato 1, leche gato 2, completado, ganador, diferencia)
var level_records: Dictionary = {
	1: {"time": 0.0, "p1_milk": 0, "p2_milk": 0, "completed": false, "winner": 0, "diff": 0},
	2: {"time": 0.0, "p1_milk": 0, "p2_milk": 0, "completed": false, "winner": 0, "diff": 0},
	3: {"time": 0.0, "p1_milk": 0, "p2_milk": 0, "completed": false, "winner": 0, "diff": 0},
	4: {"time": 0.0, "p1_milk": 0, "p2_milk": 0, "completed": false, "winner": 0, "diff": 0},
	5: {"time": 0.0, "p1_milk": 0, "p2_milk": 0, "completed": false, "winner": 0, "diff": 0}
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if _is_fullscreen():
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				var vp: Viewport = get_viewport()
				if vp:
					vp.set_input_as_handled()
		elif event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and event.alt_pressed):
			_toggle_fullscreen()
			var vp: Viewport = get_viewport()
			if vp:
				vp.set_input_as_handled()

func _is_fullscreen() -> bool:
	var mode: int = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func _toggle_fullscreen() -> void:
	if _is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func is_gamepad_confirm_pressed(event: InputEvent) -> bool:
	if not (event is InputEventJoypadButton):
		return false
	if InputMap.has_action("p1_jump") and event.is_action_pressed("p1_jump", false):
		return true
	if InputMap.has_action("p2_jump") and event.is_action_pressed("p2_jump", false):
		return true
	return false

func set_player_names(p1_name: String, p2_name: String) -> void:
	var clean_p1: String = p1_name.strip_edges()
	var clean_p2: String = p2_name.strip_edges()
	player_1_name = clean_p1 if clean_p1 != "" else DEFAULT_P1_NAME
	player_2_name = clean_p2 if clean_p2 != "" else DEFAULT_P2_NAME

func get_player_name(player_id: int) -> String:
	if player_id == 1:
		return player_1_name if player_1_name.strip_edges() != "" else DEFAULT_P1_NAME
	elif player_id == 2:
		return player_2_name if player_2_name.strip_edges() != "" else DEFAULT_P2_NAME
	return DEFAULT_P1_NAME

func record_level(level_num: int, time: float, p1_milk: int, p2_milk: int) -> void:
	var winner_id: int = 0
	var diff: int = abs(p1_milk - p2_milk)
	if p1_milk > p2_milk:
		winner_id = 1
	elif p2_milk > p1_milk:
		winner_id = 2
	
	level_records[level_num] = {
		"time": time,
		"p1_milk": p1_milk,
		"p2_milk": p2_milk,
		"completed": true,
		"winner": winner_id,
		"diff": diff
	}
	print("[GameManager] Nivel %d completado -> Tiempo: %.2fs | %s: %d | %s: %d | Ganador: %d | Dif: %d" % [
		level_num, time, get_player_name(1), p1_milk, get_player_name(2), p2_milk, winner_id, diff
	])

func get_cumulative_stats() -> Dictionary:
	var total_p1: int = 0
	var total_p2: int = 0
	var wins_p1: int = 0
	var wins_p2: int = 0
	var ties: int = 0
	var total_time: float = 0.0
	var completed_count: int = 0
	
	for lvl in range(1, TOTAL_AVAILABLE_LEVELS + 1):
		if level_records.has(lvl) and level_records[lvl]["completed"]:
			var rec: Dictionary = level_records[lvl]
			total_p1 += rec["p1_milk"]
			total_p2 += rec["p2_milk"]
			total_time += rec["time"]
			completed_count += 1
			if rec["winner"] == 1:
				wins_p1 += 1
			elif rec["winner"] == 2:
				wins_p2 += 1
			else:
				ties += 1
				
	var overall_winner: int = 0
	if total_p1 > total_p2:
		overall_winner = 1
	elif total_p2 > total_p1:
		overall_winner = 2
		
	return {
		"total_p1_milk": total_p1,
		"total_p2_milk": total_p2,
		"wins_p1": wins_p1,
		"wins_p2": wins_p2,
		"ties": ties,
		"overall_winner": overall_winner,
		"total_time": total_time,
		"completed_count": completed_count
	}

func get_next_scene_path(from_level: int) -> String:
	match from_level:
		1:
			return "res://scenes/escena_2.tscn"
		2:
			return "res://scenes/escena_3.tscn"
		3:
			return "res://scenes/escena_4.tscn"
		4:
			return "res://scenes/escena_5.tscn"
		_:
			return "" # No hay más escenarios; se ha completado el nivel 5

func reset_adventure() -> void:
	current_level = 1
	for lvl in level_records:
		level_records[lvl] = {
			"time": 0.0,
			"p1_milk": 0,
			"p2_milk": 0,
			"completed": false,
			"winner": 0,
			"diff": 0
		}
	print("[GameManager] Aventura reiniciada al Nivel 1.")
