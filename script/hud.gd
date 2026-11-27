extends CanvasLayer

@onready var p1_lives_label: Label = $HUD/MarginContainer/HBoxContainer/P1Panel/VBox/LivesLabel
@onready var p1_milk_label: Label = $HUD/MarginContainer/HBoxContainer/P1Panel/VBox/MilkLabel
@onready var p1_title_label: Label = $HUD/MarginContainer/HBoxContainer/P1Panel/VBox/Title

@onready var timer_label: Label = $HUD/MarginContainer/HBoxContainer/TimerPanel/TimerLabel
@onready var audio_button: Button = $HUD/MarginContainer/HBoxContainer/AudioButton

@onready var p2_lives_label: Label = $HUD/MarginContainer/HBoxContainer/P2Panel/VBox/LivesLabel
@onready var p2_milk_label: Label = $HUD/MarginContainer/HBoxContainer/P2Panel/VBox/MilkLabel
@onready var p2_title_label: Label = $HUD/MarginContainer/HBoxContainer/P2Panel/VBox/Title

@onready var game_over_panel: Control = $GameOverPanel
@onready var game_over_card: Control = $GameOverPanel/CenterContainer/Card
@onready var game_over_backdrop: ColorRect = $GameOverPanel/Backdrop
@onready var game_over_reason: Label = $GameOverPanel/CenterContainer/Card/VBox/ReasonLabel
@onready var game_over_summary_p1: Label = $GameOverPanel/CenterContainer/Card/VBox/SummaryP1
@onready var game_over_summary_p2: Label = $GameOverPanel/CenterContainer/Card/VBox/SummaryP2
@onready var retry_button: Button = $GameOverPanel/CenterContainer/Card/VBox/RetryButton

@onready var victory_panel: Control = $VictoryPanel
@onready var victory_card: Control = $VictoryPanel/CenterContainer/Card
@onready var victory_backdrop: ColorRect = $VictoryPanel/Backdrop
@onready var victory_time_label: Label = $VictoryPanel/CenterContainer/Card/VBox/TimeLabel
@onready var victory_summary_p1_row: HBoxContainer = $VictoryPanel/CenterContainer/Card/VBox/SummaryP1Row
@onready var victory_summary_p2_row: HBoxContainer = $VictoryPanel/CenterContainer/Card/VBox/SummaryP2Row
@onready var victory_summary_p1: Label = $VictoryPanel/CenterContainer/Card/VBox/SummaryP1Row/SummaryP1
@onready var victory_summary_p2: Label = $VictoryPanel/CenterContainer/Card/VBox/SummaryP2Row/SummaryP2
@onready var victory_milk_icon_p1: TextureRect = $VictoryPanel/CenterContainer/Card/VBox/SummaryP1Row/MilkIcon1
@onready var victory_milk_icon_p2: TextureRect = $VictoryPanel/CenterContainer/Card/VBox/SummaryP2Row/MilkIcon2
@onready var victory_sep2: HSeparator = $VictoryPanel/CenterContainer/Card/VBox/HSeparator2
@onready var champion_stage: CenterContainer = $VictoryPanel/CenterContainer/Card/VBox/ChampionStage
@onready var champion_cat_1: AnimatedSprite2D = $VictoryPanel/CenterContainer/Card/VBox/ChampionStage/ChampionBadge/CatCanvas/ChampionCat1
@onready var champion_cat_2: AnimatedSprite2D = $VictoryPanel/CenterContainer/Card/VBox/ChampionStage/ChampionBadge/CatCanvas/ChampionCat2
@onready var champion_hero_box: VBoxContainer = $VictoryPanel/CenterContainer/Card/VBox/ChampionHeroBox
@onready var champion_caption: Label = $VictoryPanel/CenterContainer/Card/VBox/ChampionHeroBox/ChampionCaption
@onready var champion_name_label: Label = $VictoryPanel/CenterContainer/Card/VBox/ChampionHeroBox/ChampionNameRow/ChampionNameLabel
@onready var champion_star_left: TextureRect = $VictoryPanel/CenterContainer/Card/VBox/ChampionHeroBox/ChampionNameRow/StarLeft
@onready var champion_star_right: TextureRect = $VictoryPanel/CenterContainer/Card/VBox/ChampionHeroBox/ChampionNameRow/StarRight
@onready var final_stats_row: HBoxContainer = $VictoryPanel/CenterContainer/Card/VBox/FinalStatsRow
@onready var final_time_value: Label = $VictoryPanel/CenterContainer/Card/VBox/FinalStatsRow/TimeCard/VBox/TimeStatValue
@onready var final_p1_caption: Label = $VictoryPanel/CenterContainer/Card/VBox/FinalStatsRow/P1MilkCard/VBox/TopRow/P1StatCaption
@onready var final_p1_value: Label = $VictoryPanel/CenterContainer/Card/VBox/FinalStatsRow/P1MilkCard/VBox/P1StatValue
@onready var final_p2_caption: Label = $VictoryPanel/CenterContainer/Card/VBox/FinalStatsRow/P2MilkCard/VBox/TopRow/P2StatCaption
@onready var final_p2_value: Label = $VictoryPanel/CenterContainer/Card/VBox/FinalStatsRow/P2MilkCard/VBox/P2StatValue
@onready var play_again_button: Button = $VictoryPanel/CenterContainer/Card/VBox/PlayAgainButton

# Panel de Ajustes de Audio
@onready var audio_settings_panel: Control = $AudioSettingsPanel
@onready var audio_card: Control = $AudioSettingsPanel/CenterContainer/Card
@onready var audio_backdrop: ColorRect = $AudioSettingsPanel/Backdrop
@onready var audio_music_toggle: Button = $AudioSettingsPanel/CenterContainer/Card/VBox/MusicToggleBox/MusicToggleBtn
@onready var audio_music_label: Label = $AudioSettingsPanel/CenterContainer/Card/VBox/MusicSliderBox/MusicVolLabel
@onready var audio_music_slider: HSlider = $AudioSettingsPanel/CenterContainer/Card/VBox/MusicSliderBox/MusicSlider
@onready var audio_sfx_label: Label = $AudioSettingsPanel/CenterContainer/Card/VBox/SFXSliderBox/SFXVolLabel
@onready var audio_sfx_slider: HSlider = $AudioSettingsPanel/CenterContainer/Card/VBox/SFXSliderBox/SFXSlider
@onready var audio_close_button: Button = $AudioSettingsPanel/CenterContainer/Card/VBox/CloseAudioBtn

var p1_ref: Node2D = null
var p2_ref: Node2D = null
var elapsed_time: float = 0.0
var timer_running: bool = true
var is_game_finished: bool = false
var is_restarting: bool = false
var is_advancing_victory: bool = false
var was_paused_before_audio_menu: bool = false
var is_split_screen_active: bool = false
var timer_prefix: String = " ⏱️ "
var timer_suffix: String = " "
var p1_default_title: String = ""
var p2_default_title: String = ""

func set_split_screen_mode(is_split: bool) -> void:
	if is_split_screen_active == is_split:
		return
	is_split_screen_active = is_split
	# No sobrescribir los títulos visuales definidos en el editor para evitar alterar el diseño del usuario.

func _get_audio_manager() -> Node:
	return get_node_or_null("/root/AudioManager")

func _get_player_name(player_id: int) -> String:
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm and gm.has_method("get_player_name"):
		return gm.get_player_name(player_id)
	return "Gato 1" if player_id == 1 else "Gato 2"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("hud")
	game_over_panel.visible = false
	victory_panel.visible = false
	audio_settings_panel.visible = false
	
	# Mostrar nombres personalizados en los paneles de jugadores del HUD
	if p1_title_label:
		p1_default_title = "🌼 %s" % _get_player_name(1)
		p1_title_label.text = p1_default_title
	if p2_title_label:
		p2_default_title = "🌸 %s" % _get_player_name(2)
		p2_title_label.text = p2_default_title
	if timer_label and timer_label.text != "":
		var raw_text: String = timer_label.text
		if raw_text.contains("00:00"):
			var parts: PackedStringArray = raw_text.split("00:00", false, 1)
			if parts.size() >= 1:
				timer_prefix = parts[0]
			if parts.size() >= 2:
				timer_suffix = parts[1]
	
	retry_button.pressed.connect(_restart_game)
	play_again_button.pressed.connect(_on_victory_button_pressed)
	
	# Controles de audio
	if audio_button:
		audio_button.pressed.connect(_toggle_audio_settings)
	if audio_close_button:
		audio_close_button.pressed.connect(_close_audio_settings)
	if audio_music_toggle:
		audio_music_toggle.pressed.connect(_on_music_toggle_pressed)
	if audio_music_slider:
		audio_music_slider.value_changed.connect(_on_music_slider_changed)
	if audio_sfx_slider:
		audio_sfx_slider.value_changed.connect(_on_sfx_slider_changed)
	
	_sync_audio_ui()
	
	var am: Node = _get_audio_manager()
	if am and am.has_method("play_level_music"):
		am.play_level_music(get_current_level_number())

	# Buscar jugadores en la escena
	p1_ref = get_parent().get_node_or_null("jugador")
	if not p1_ref:
		p1_ref = get_tree().get_first_node_in_group("jugador1")

	p2_ref = get_parent().get_node_or_null("jugador2")
	if not p2_ref:
		p2_ref = get_tree().get_first_node_in_group("jugador2")

	if p1_ref:
		p1_ref.stats_changed.connect(_on_stats_changed)
		p1_ref.player_died.connect(_on_player_died)
		update_p1(p1_ref.lives, p1_ref.milk)

	if p2_ref:
		p2_ref.stats_changed.connect(_on_stats_changed)
		p2_ref.player_died.connect(_on_player_died)
		update_p2(p2_ref.lives, p2_ref.milk)

	# Buscar la puerta final
	var puerta: Node = get_parent().get_node_or_null("Puerta")
	if puerta and puerta.has_signal("victory_achieved"):
		puerta.victory_achieved.connect(_on_victory_achieved)

func _process(delta: float) -> void:
	if timer_running and not get_tree().paused:
		elapsed_time += delta
		if timer_label:
			timer_label.text = timer_prefix + format_time(elapsed_time) + timer_suffix

func get_current_level_number() -> int:
	var path: String = ""
	if get_parent():
		if get_parent().scene_file_path != "":
			path = get_parent().scene_file_path.to_lower()
		else:
			path = get_parent().name.to_lower()
	elif get_tree() and get_tree().current_scene and get_tree().current_scene.scene_file_path != "":
		path = get_tree().current_scene.scene_file_path.to_lower()
		
	if "5" in path or "escena_5" in path or "escena5" in path:
		return 5
	elif "4" in path or "escena_4" in path or "escena4" in path:
		return 4
	elif "3" in path or "escena_3" in path or "escena3" in path:
		return 3
	elif "2" in path or "escena_2" in path or "escena2" in path:
		return 2
	return 1

func _unhandled_input(event: InputEvent) -> void:
	if audio_settings_panel and audio_settings_panel.visible:
		if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and (event.keycode == KEY_ESCAPE or event.keycode == KEY_M)):
			_close_audio_settings()
			get_viewport().set_input_as_handled()
			return
		elif event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER)):
			_close_audio_settings()
			get_viewport().set_input_as_handled()
			return
		return

	if game_over_panel.visible:
		if _is_panel_confirm_input(event):
			get_viewport().set_input_as_handled()
			_restart_game()
	elif victory_panel.visible:
		if _is_panel_confirm_input(event):
			get_viewport().set_input_as_handled()
			_on_victory_button_pressed()
	else:
		# Atajo con tecla 'M' para abrir el menú de audio en cualquier momento
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
			_toggle_audio_settings()
			get_viewport().set_input_as_handled()

func _on_stats_changed(player_id: int, lives: int, milk: int) -> void:
	if player_id == 1:
		update_p1(lives, milk)
	elif player_id == 2:
		update_p2(lives, milk)
	
	# Si las vidas de cualquiera llegaron a 0 y no se ha finalizado, terminar inmediatamente
	if lives <= 0 and not is_game_finished:
		_on_player_died(player_id)

func update_p1(lives: int, milk: int) -> void:
	if p1_lives_label:
		p1_lives_label.text = "Vidas: %s" % _format_hearts(lives)
	if p1_milk_label:
		p1_milk_label.text = "🥛 Leche: %d" % milk

func update_p2(lives: int, milk: int) -> void:
	if p2_lives_label:
		p2_lives_label.text = "Vidas: %s" % _format_hearts(lives)
	if p2_milk_label:
		p2_milk_label.text = "🥛 Leche: %d" % milk

func _format_hearts(count: int, max_lives: int = 3) -> String:
	var res: String = ""
	var current: int = clampi(count, 0, max_lives)
	for i in range(max_lives):
		if i < current:
			res += "💖 "
		else:
			res += "🤍 "
	return res.strip_edges()

func format_time(time_seconds: float) -> String:
	var total_secs: int = int(time_seconds)
	var minutes: int = total_secs / 60
	var seconds: int = total_secs % 60
	return "%02d:%02d" % [minutes, seconds]

func _on_player_died(player_id: int) -> void:
	if is_game_finished:
		return
	is_game_finished = true
	timer_running = false

	# Detener inmediatamente a ambos jugadores y enemigos
	get_tree().call_group("jugadores", "trigger_game_over")
	get_tree().call_group("enemigos", "trigger_game_over")

	# Efecto de Game Over y pausa de música de fondo
	var am: Node = _get_audio_manager()
	if am:
		am.play_game_over()

	var p1_name: String = _get_player_name(1)
	var p2_name: String = _get_player_name(2)
	var dead_cat_name: String = p1_name if player_id == 1 else p2_name
	game_over_reason.text = "¡%s se ha quedado sin energías y necesita una siesta!" % dead_cat_name

	var p1_m: int = p1_ref.milk if p1_ref else 0
	var p2_m: int = p2_ref.milk if p2_ref else 0

	game_over_summary_p1.text = "%s: %d botellitas de leche" % [p1_name, p1_m]
	game_over_summary_p2.text = "%s: %d botellitas de leche" % [p2_name, p2_m]

	game_over_panel.visible = true
	_animate_card_entry(game_over_card, game_over_backdrop)
	get_tree().paused = true
	retry_button.grab_focus()

func _on_victory_achieved() -> void:
	if is_game_finished:
		return
	is_game_finished = true
	timer_running = false

	# Detener a ambos jugadores y enemigos
	var tree: SceneTree = get_tree()
	if tree:
		tree.call_group("jugadores", "trigger_game_over")
		tree.call_group("enemigos", "trigger_game_over")

	# Fanfarria de victoria
	var am: Node = _get_audio_manager()
	if am:
		am.play_victory()

	var p1_m: int = p1_ref.milk if p1_ref else 0
	var p2_m: int = p2_ref.milk if p2_ref else 0
	var current_lvl: int = get_current_level_number()

	# Registrar métricas en GameManager
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm:
		gm.record_level(current_lvl, elapsed_time, p1_m, p2_m)
		gm.current_level = current_lvl + 1

	var p1_name: String = _get_player_name(1)
	var p2_name: String = _get_player_name(2)

	var title_lbl: Label = $VictoryPanel/CenterContainer/Card/VBox/Title
	var subtitle_lbl: Label = $VictoryPanel/CenterContainer/Card/VBox/Subtitle
	var summary_title_lbl: Label = $VictoryPanel/CenterContainer/Card/VBox/SummaryTitle
	var winner_title_lbl: Label = $VictoryPanel/CenterContainer/Card/VBox/WinnerTitle
	var winner_detail_lbl: Label = $VictoryPanel/CenterContainer/Card/VBox/WinnerDetail
	var cumulative_lbl: Label = $VictoryPanel/CenterContainer/Card/VBox/CumulativeStats
	var sep3: HSeparator = $VictoryPanel/CenterContainer/Card/VBox/HSeparator3

	var is_level_complete_screen: bool = current_lvl < 5

	if victory_time_label:
		victory_time_label.visible = is_level_complete_screen
	if victory_summary_p1_row:
		victory_summary_p1_row.visible = is_level_complete_screen
	if victory_summary_p2_row:
		victory_summary_p2_row.visible = is_level_complete_screen
	if victory_sep2:
		victory_sep2.visible = is_level_complete_screen
	if winner_title_lbl:
		winner_title_lbl.visible = is_level_complete_screen

	if subtitle_lbl:
		subtitle_lbl.visible = not is_level_complete_screen
	if summary_title_lbl:
		summary_title_lbl.visible = false
	if winner_detail_lbl:
		winner_detail_lbl.visible = false
	if cumulative_lbl:
		cumulative_lbl.visible = false
	if sep3:
		sep3.visible = false

	if champion_stage:
		champion_stage.visible = not is_level_complete_screen
	if champion_hero_box:
		champion_hero_box.visible = not is_level_complete_screen
	if final_stats_row:
		final_stats_row.visible = not is_level_complete_screen

	if is_level_complete_screen:
		victory_time_label.text = "Tiempo final: " + format_time(elapsed_time)
		victory_summary_p1.text = "%s: %d %s de leche" % [p1_name, p1_m, "botella" if p1_m == 1 else "botellas"]
		victory_summary_p2.text = "%s: %d %s de leche" % [p2_name, p2_m, "botella" if p2_m == 1 else "botellas"]
		if victory_milk_icon_p1:
			victory_milk_icon_p1.visible = true
		if victory_milk_icon_p2:
			victory_milk_icon_p2.visible = true

		# 1. Determinación del ganador del nivel actual
		if p1_m > p2_m:
			if winner_title_lbl:
				winner_title_lbl.text = "GANADOR: %s" % p1_name
				winner_title_lbl.modulate = Color.WHITE
		elif p2_m > p1_m:
			if winner_title_lbl:
				winner_title_lbl.text = "GANADOR: %s" % p2_name
				winner_title_lbl.modulate = Color.WHITE
		else:
			if winner_title_lbl:
				winner_title_lbl.text = "EMPATE"
				winner_title_lbl.modulate = Color.WHITE

		if title_lbl:
			title_lbl.text = "NIVEL %d COMPLETADO" % current_lvl
		play_again_button.text = "CONTINUAR AL NIVEL %d" % (current_lvl + 1)
	else:
		# Pantalla final moderna del Nivel 5 (sin emojis ni textos redundantes)
		if title_lbl:
			title_lbl.text = "¡CAMPEÓN DE LA AVENTURA!"
		if subtitle_lbl:
			subtitle_lbl.text = "Has completado los 5 niveles"

		var stats: Dictionary = gm.get_cumulative_stats() if (gm and gm.has_method("get_cumulative_stats")) else {
			"total_p1_milk": p1_m,
			"total_p2_milk": p2_m,
			"overall_winner": 1 if p1_m > p2_m else (2 if p2_m > p1_m else 0),
			"total_time": elapsed_time
		}
		var total_p1: int = stats.get("total_p1_milk", p1_m)
		var total_p2: int = stats.get("total_p2_milk", p2_m)
		var overall_winner: int = stats.get("overall_winner", 0)
		var total_time: float = stats.get("total_time", elapsed_time)

		if final_time_value:
			final_time_value.text = format_time(total_time)
		if final_p1_caption:
			final_p1_caption.text = p1_name.to_upper()
		if final_p1_value:
			final_p1_value.text = "%d %s" % [total_p1, "botella" if total_p1 == 1 else "botellas"]
		if final_p2_caption:
			final_p2_caption.text = p2_name.to_upper()
		if final_p2_value:
			final_p2_value.text = "%d %s" % [total_p2, "botella" if total_p2 == 1 else "botellas"]

		_configure_champion_display(overall_winner, p1_name, p2_name)
		play_again_button.text = "VOLVER A JUGAR (Nivel 1)"

	victory_panel.visible = true
	_animate_card_entry(victory_card, victory_backdrop)
	if not is_level_complete_screen:
		_animate_champion_celebration()
	get_tree().paused = true
	play_again_button.grab_focus()

func _configure_champion_display(overall_winner: int, p1_name: String, p2_name: String) -> void:
	if overall_winner == 1:
		if champion_caption:
			champion_caption.text = "GANADOR DE LA AVENTURA"
		if champion_name_label:
			champion_name_label.text = p1_name
		if champion_cat_1:
			champion_cat_1.visible = true
			champion_cat_1.position = Vector2(42, 38)
			champion_cat_1.scale = Vector2(2.8, 2.8)
			champion_cat_1.play("reposo")
		if champion_cat_2:
			champion_cat_2.visible = false
	elif overall_winner == 2:
		if champion_caption:
			champion_caption.text = "GANADOR DE LA AVENTURA"
		if champion_name_label:
			champion_name_label.text = p2_name
		if champion_cat_1:
			champion_cat_1.visible = false
		if champion_cat_2:
			champion_cat_2.visible = true
			champion_cat_2.position = Vector2(42, 38)
			champion_cat_2.scale = Vector2(2.8, 2.8)
			champion_cat_2.play("reposo")
	else:
		if champion_caption:
			champion_caption.text = "EMPATE EN LA AVENTURA"
		if champion_name_label:
			champion_name_label.text = "%s y %s" % [p1_name, p2_name]
		if champion_cat_1:
			champion_cat_1.visible = true
			champion_cat_1.position = Vector2(26, 38)
			champion_cat_1.scale = Vector2(2.2, 2.2)
			champion_cat_1.play("reposo")
		if champion_cat_2:
			champion_cat_2.visible = true
			champion_cat_2.position = Vector2(58, 38)
			champion_cat_2.scale = Vector2(2.2, 2.2)
			champion_cat_2.play("reposo")

func _animate_champion_celebration() -> void:
	if champion_name_label and champion_name_label.material is ShaderMaterial:
		var mat: ShaderMaterial = champion_name_label.material as ShaderMaterial
		call_deferred("_sync_winner_gradient_height", mat)

	if champion_stage:
		champion_stage.modulate.a = 0.0
		champion_stage.scale = Vector2(0.75, 0.75)
		champion_stage.pivot_offset = champion_stage.size / 2.0 if champion_stage.size != Vector2.ZERO else Vector2(52, 46)
	if champion_hero_box:
		champion_hero_box.modulate.a = 0.0
		champion_hero_box.scale = Vector2(0.88, 0.88)
		champion_hero_box.pivot_offset = champion_hero_box.size / 2.0 if champion_hero_box.size != Vector2.ZERO else Vector2(180, 32)
	if final_stats_row:
		final_stats_row.modulate.a = 0.0

	var intro_tween: Tween = create_tween().bind_node(self)
	intro_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	intro_tween.set_parallel(true)

	if champion_stage:
		intro_tween.tween_property(champion_stage, "modulate:a", 1.0, 0.32).set_delay(0.08)
		intro_tween.tween_property(champion_stage, "scale", Vector2.ONE, 0.45).set_delay(0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if champion_hero_box:
		intro_tween.tween_property(champion_hero_box, "modulate:a", 1.0, 0.32).set_delay(0.18)
		intro_tween.tween_property(champion_hero_box, "scale", Vector2.ONE, 0.45).set_delay(0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if final_stats_row:
		intro_tween.tween_property(final_stats_row, "modulate:a", 1.0, 0.35).set_delay(0.28)

	# Flotado suave y continuo del gato ganador
	for cat in [champion_cat_1, champion_cat_2]:
		if cat and cat.visible:
			var float_tween: Tween = create_tween().bind_node(self)
			float_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			float_tween.set_loops()
			float_tween.tween_property(cat, "position:y", 34.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			float_tween.tween_property(cat, "position:y", 39.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Brillo sutil en las estrellas doradas
	for star in [champion_star_left, champion_star_right]:
		if star:
			star.pivot_offset = Vector2(12, 12)
			var star_tween: Tween = create_tween().bind_node(self)
			star_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			star_tween.set_loops()
			star_tween.tween_property(star, "scale", Vector2(1.12, 1.12), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			star_tween.tween_property(star, "scale", Vector2(0.94, 0.94), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _sync_winner_gradient_height(mat: ShaderMaterial) -> void:
	if champion_name_label and mat and champion_name_label.size.y > 0.0:
		mat.set_shader_parameter("label_height", champion_name_label.size.y)

func _on_victory_button_pressed() -> void:
	if is_advancing_victory:
		return
	is_advancing_victory = true
	if play_again_button:
		play_again_button.disabled = true
	var current_lvl: int = get_current_level_number()
	is_game_finished = false
	get_tree().paused = false
	
	var am: Node = _get_audio_manager()
	if am:
		am.start_music()

	var gm: Node = get_node_or_null("/root/GameManager")
	var next_path: String = ""
	if gm and gm.has_method("get_next_scene_path"):
		next_path = gm.get_next_scene_path(current_lvl)

	if next_path != "" and ResourceLoader.exists(next_path):
		get_tree().change_scene_to_file(next_path)
	else:
		if gm and gm.has_method("reset_adventure"):
			gm.reset_adventure()
		get_tree().change_scene_to_file("res://scenes/escena_1.tscn")

func _animate_card_entry(card: Control, backdrop: ColorRect) -> void:
	if not card:
		return
	var center: Vector2 = card.size / 2.0 if card.size != Vector2.ZERO else card.custom_minimum_size / 2.0
	card.pivot_offset = center
	card.scale = Vector2(0.85, 0.85)
	var tween: Tween = create_tween().bind_node(self)
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_parallel(true)
	tween.tween_property(card, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if backdrop:
		var target_alpha: float = backdrop.color.a
		backdrop.color.a = 0.0
		tween.tween_property(backdrop, "color:a", target_alpha, 0.25)

func _is_panel_confirm_input(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_accept", false):
		return true
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm and gm.has_method("is_gamepad_confirm_pressed") and gm.is_gamepad_confirm_pressed(event):
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		return event.keycode == KEY_R or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER
	return false

func _restart_game() -> void:
	if is_restarting:
		return
	is_restarting = true
	if retry_button:
		retry_button.disabled = true
	is_game_finished = false
	get_tree().paused = false
	var am: Node = _get_audio_manager()
	if am:
		am.start_music()
	get_tree().reload_current_scene()

# ----------------- FUNCIONES DE AJUSTES DE AUDIO -----------------

func _sync_audio_ui() -> void:
	var am: Node = _get_audio_manager()
	if not am:
		return
	_update_music_toggle_ui(am.music_enabled)
	if audio_music_slider:
		audio_music_slider.value = am.music_volume
	if audio_music_label:
		audio_music_label.text = "Volumen Música: %d%%" % int(am.music_volume * 100)
	if audio_sfx_slider:
		audio_sfx_slider.value = am.sfx_volume
	if audio_sfx_label:
		audio_sfx_label.text = "Volumen Efectos: %d%%" % int(am.sfx_volume * 100)

func _update_music_toggle_ui(enabled: bool) -> void:
	if not audio_music_toggle:
		return
	if enabled:
		audio_music_toggle.text = "🎵 Música: ACTIVADA 🔊"
		audio_music_toggle.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		audio_music_toggle.text = "🔇 Música: DESACTIVADA ❌"
		audio_music_toggle.modulate = Color(0.9, 0.7, 0.7, 1.0)

func _on_music_toggle_pressed() -> void:
	var am: Node = _get_audio_manager()
	if am:
		var new_state: bool = not am.music_enabled
		am.set_music_enabled(new_state)
		_update_music_toggle_ui(new_state)

func _on_music_slider_changed(value: float) -> void:
	var am: Node = _get_audio_manager()
	if am:
		am.set_music_volume(value)
		if audio_music_label:
			audio_music_label.text = "Volumen Música: %d%%" % int(value * 100)

func _on_sfx_slider_changed(value: float) -> void:
	var am: Node = _get_audio_manager()
	if am:
		am.set_sfx_volume(value)
		if audio_sfx_label:
			audio_sfx_label.text = "Volumen Efectos: %d%%" % int(value * 100)
		am.play_milk()

func _toggle_audio_settings() -> void:
	if audio_settings_panel.visible:
		_close_audio_settings()
	else:
		_open_audio_settings()

func _open_audio_settings() -> void:
	_sync_audio_ui()
	was_paused_before_audio_menu = get_tree().paused
	audio_settings_panel.visible = true
	_animate_card_entry(audio_card, audio_backdrop)
	get_tree().paused = true
	if audio_close_button:
		audio_close_button.grab_focus()

func _close_audio_settings() -> void:
	audio_settings_panel.visible = false
	if not is_game_finished and not was_paused_before_audio_menu:
		get_tree().paused = false
