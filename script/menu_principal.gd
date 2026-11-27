extends Control

# Script del Menú Principal para TwoCats
# Proporciona una pantalla de inicio estética, interactiva y adaptativa.

@onready var play_button: Button = $UI/MarginContainer/MainVBox/ActionBox/PlayButton
@onready var audio_button: Button = $UI/MarginContainer/TopBar/AudioButton
@onready var p1_name_input: LineEdit = $UI/MarginContainer/MainVBox/ActionBox/NamesPanel/NamesHBox/P1NameBox/P1NameInput
@onready var p2_name_input: LineEdit = $UI/MarginContainer/MainVBox/ActionBox/NamesPanel/NamesHBox/P2NameBox/P2NameInput
@onready var gato1: AnimatedSprite2D = $CenterStage/CatsContainer/Gato1
@onready var gato2: AnimatedSprite2D = $CenterStage/CatsContainer/Gato2
@onready var clouds_rect: TextureRect = $Background/NubesRect

var cat_bob_time: float = 0.0
var is_starting_game: bool = false

func _ready() -> void:
	# Asegurar que el árbol de escenas no esté pausado
	if get_tree():
		get_tree().paused = false
	
	# Configurar campos de nombre para partida nueva
	if p1_name_input:
		p1_name_input.text = ""
		if not p1_name_input.text_submitted.is_connected(_on_p1_name_submitted):
			p1_name_input.text_submitted.connect(_on_p1_name_submitted)
	if p2_name_input:
		p2_name_input.text = ""
		if not p2_name_input.text_submitted.is_connected(_on_p2_name_submitted):
			p2_name_input.text_submitted.connect(_on_p2_name_submitted)

	# Configurar y conectar botón JUGAR
	if play_button:
		if not play_button.pressed.is_connected(_on_play_button_pressed):
			play_button.pressed.connect(_on_play_button_pressed)
		if is_inside_tree():
			play_button.grab_focus()
	
	# Configurar y conectar botón de audio
	if audio_button:
		if not audio_button.pressed.is_connected(_on_audio_button_pressed):
			audio_button.pressed.connect(_on_audio_button_pressed)
		_update_audio_button_ui()
	
	# Reproducir animación de reposo de ambos gatos
	if gato1:
		gato1.play("reposo")
	if gato2:
		gato2.play("reposo")
	
	# Escuchar eventos de cambio de estado de audio
	var am: Node = get_node_or_null("/root/AudioManager")
	if am:
		if am.has_method("play_menu_music"):
			am.play_menu_music()
		if am.has_signal("music_toggled"):
			if not am.music_toggled.is_connected(_on_music_toggled):
				am.music_toggled.connect(_on_music_toggled)

func _process(delta: float) -> void:
	# Desplazamiento sutil y continuo de las nubes de fondo
	if clouds_rect:
		clouds_rect.position.x -= delta * 14.0
		if clouds_rect.position.x <= -1200.0:
			clouds_rect.position.x = 0.0
	
	# Animación suave de respiración y balanceo en reposo para ambos gatos
	cat_bob_time += delta * 2.4
	var offset_y1: float = sin(cat_bob_time) * 3.5
	var offset_y2: float = sin(cat_bob_time + 0.8) * 3.5
	if gato1:
		gato1.position.y = offset_y1
	if gato2:
		gato2.position.y = offset_y2

func _unhandled_input(event: InputEvent) -> void:
	# Confirmación con el botón de salto de cualquiera de los dos mandos
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm and gm.has_method("is_gamepad_confirm_pressed") and gm.is_gamepad_confirm_pressed(event):
		get_viewport().set_input_as_handled()
		_on_play_button_pressed()
		return

	# Atajos de teclado para alternar pantalla completa (F11 o Alt+Enter)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11:
			_toggle_fullscreen()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ENTER and event.alt_pressed:
			_toggle_fullscreen()
			get_viewport().set_input_as_handled()

func _toggle_fullscreen() -> void:
	var mode: int = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _on_p1_name_submitted(_new_text: String) -> void:
	if p2_name_input:
		p2_name_input.grab_focus()

func _on_p2_name_submitted(_new_text: String) -> void:
	if play_button:
		play_button.grab_focus()

func _on_play_button_pressed() -> void:
	if is_starting_game:
		return
	is_starting_game = true

	# Deshabilitar botón para prevenir pulsaciones múltiples o duplicación de cargas
	if play_button:
		play_button.disabled = true
	
	# Sonido de confirmación y cambio de pista al nivel 1
	var am: Node = get_node_or_null("/root/AudioManager")
	if am:
		if am.has_method("play_jump"):
			am.play_jump()
		if am.has_method("play_level_music"):
			am.play_level_music(1)
	
	# Reiniciar métricas globales y guardar nombres personalizados en GameManager
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm:
		if gm.has_method("reset_adventure"):
			gm.reset_adventure()
		if gm.has_method("set_player_names"):
			var p1_name: String = p1_name_input.text if p1_name_input else ""
			var p2_name: String = p2_name_input.text if p2_name_input else ""
			gm.set_player_names(p1_name, p2_name)
	
	# Transición limpia al nivel 1
	if get_tree():
		get_tree().change_scene_to_file("res://scenes/escena_1.tscn")

func _on_audio_button_pressed() -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am and am.has_method("set_music_enabled"):
		am.set_music_enabled(not am.music_enabled)

func _on_music_toggled(_enabled: bool) -> void:
	_update_audio_button_ui()

func _update_audio_button_ui() -> void:
	if not audio_button:
		return
	var am: Node = get_node_or_null("/root/AudioManager")
	if am and "music_enabled" in am:
		if am.music_enabled:
			audio_button.text = "🎵 Música: ON"
			audio_button.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			audio_button.text = "🔇 Música: OFF"
			audio_button.modulate = Color(0.9, 0.7, 0.7, 1.0)
