extends Camera2D

# ==============================================================================
# CÁMARA COOPERATIVA DINÁMICA: PANTALLA COMPARTIDA Y PANTALLA DIVIDIDA
# Cambia automáticamente entre pantalla única (seguimiento de punto medio)
# y pantalla dividida (SubViewports independientes para cada jugador)
# según la distancia entre ambos gatos, con histéresis y transición suave.
# ==============================================================================

@export var player_1: Node2D
@export var player_2: Node2D

@export var min_zoom: float = 2.2
@export var max_zoom: float = 3.8
@export var margin: Vector2 = Vector2(80.0, 50.0)
@export var move_speed: float = 6.0
@export var zoom_speed: float = 4.5

@export var custom_limit_left: int = -160
@export var custom_limit_top: int = -450
@export var custom_limit_right: int = 2880
@export var custom_limit_bottom: int = 80

@export_group("Split Screen Settings")
@export var split_distance: float = 260.0
@export var rejoin_distance: float = 190.0
@export var split_zoom: float = 3.0
@export var transition_speed: float = 5.0
@export var divider_width: int = 4
@export var divider_color: Color = Color(0.28, 0.54, 0.36, 1.0)
@export var divider_inner_color: Color = Color(0.96, 0.98, 0.95, 0.95)

const MAX_VALID_Y: float = 75.0

# Nodos de pantalla dividida (SubViewports y cámaras independientes)
var split_layer: CanvasLayer = null
var split_container: VBoxContainer = null
var container_1: SubViewportContainer = null
var container_2: SubViewportContainer = null
var sub_viewport_1: SubViewport = null
var sub_viewport_2: SubViewport = null
var cam_1: Camera2D = null
var cam_2: Camera2D = null
var divider: PanelContainer = null
var hud_node: CanvasLayer = null

var is_split_mode: bool = false
var transition_progress: float = 0.0
var _split_bg_synced: bool = false

var recorded_real_p1: Vector2 = Vector2.ZERO
var recorded_real_p2: Vector2 = Vector2.ZERO

func _ready() -> void:
	_find_players()
	_setup_split_screen()
	_update_limits()
	_find_hud()
	_connect_player_signals()
	
	# Inicializar posiciones de cámaras
	if player_1:
		recorded_real_p1 = player_1.global_position
		if cam_1:
			cam_1.global_position = player_1.global_position
	if player_2:
		recorded_real_p2 = player_2.global_position
		if cam_2:
			cam_2.global_position = player_2.global_position

func _find_players() -> void:
	var parent_node: Node = get_parent()
	if not player_1 and parent_node:
		player_1 = parent_node.get_node_or_null("jugador")
	if not player_1:
		player_1 = get_tree().get_first_node_in_group("jugador1")
	
	if not player_2 and parent_node:
		player_2 = parent_node.get_node_or_null("jugador2")
	if not player_2:
		player_2 = get_tree().get_first_node_in_group("jugador2")

func _connect_player_signals() -> void:
	if player_1 and player_1.has_signal("stats_changed"):
		if not player_1.stats_changed.is_connected(_on_p1_stats_changed):
			player_1.stats_changed.connect(_on_p1_stats_changed)
	if player_2 and player_2.has_signal("stats_changed"):
		if not player_2.stats_changed.is_connected(_on_p2_stats_changed):
			player_2.stats_changed.connect(_on_p2_stats_changed)

func _on_p1_stats_changed(_id: int, _lives: int, _milk: int) -> void:
	# Detección inmediata tras respawn/muerte
	if is_instance_valid(player_1) and cam_1:
		cam_1.global_position = player_1.global_position
		recorded_real_p1 = player_1.global_position

func _on_p2_stats_changed(_id: int, _lives: int, _milk: int) -> void:
	if is_instance_valid(player_2) and cam_2:
		cam_2.global_position = player_2.global_position
		recorded_real_p2 = player_2.global_position

func _find_hud() -> void:
	var parent_node: Node = get_parent()
	if parent_node:
		hud_node = parent_node.get_node_or_null("HUD")
	if not hud_node:
		hud_node = get_tree().get_first_node_in_group("hud")

func _update_limits() -> void:
	limit_left = custom_limit_left
	limit_top = custom_limit_top
	limit_right = custom_limit_right
	limit_bottom = custom_limit_bottom
	limit_smoothed = true
	
	if cam_1:
		cam_1.limit_left = custom_limit_left
		cam_1.limit_top = custom_limit_top
		cam_1.limit_right = custom_limit_right
		cam_1.limit_bottom = custom_limit_bottom
		cam_1.limit_smoothed = true
	if cam_2:
		cam_2.limit_left = custom_limit_left
		cam_2.limit_top = custom_limit_top
		cam_2.limit_right = custom_limit_right
		cam_2.limit_bottom = custom_limit_bottom
		cam_2.limit_smoothed = true

func _setup_split_screen() -> void:
	# CanvasLayer sobre el que se despliegan los SubViewports de pantalla dividida
	split_layer = CanvasLayer.new()
	split_layer.name = "SplitScreenLayer"
	split_layer.layer = 1
	split_layer.visible = false
	add_child(split_layer)

	split_container = VBoxContainer.new()
	split_container.name = "SplitContainer"
	split_container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	split_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	split_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split_container.add_theme_constant_override("separation", 0)
	split_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	split_container.modulate.a = 0.0
	split_layer.add_child(split_container)

	var world: World2D = get_viewport().find_world_2d()

	# SubViewport 1 (Gato 1 / Jugador 1 - Vista Superior)
	container_1 = SubViewportContainer.new()
	container_1.name = "ViewportContainer1"
	container_1.stretch = true
	container_1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container_1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container_1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	split_container.add_child(container_1)

	sub_viewport_1 = SubViewport.new()
	sub_viewport_1.name = "SubViewport1"
	sub_viewport_1.world_2d = world
	sub_viewport_1.handle_input_locally = false
	sub_viewport_1.render_target_update_mode = SubViewport.UPDATE_DISABLED
	container_1.add_child(sub_viewport_1)
	_configure_split_viewport(container_1, sub_viewport_1)

	cam_1 = Camera2D.new()
	cam_1.name = "CameraP1"
	cam_1.enabled = true
	cam_1.limit_left = custom_limit_left
	cam_1.limit_top = custom_limit_top
	cam_1.limit_right = custom_limit_right
	cam_1.limit_bottom = custom_limit_bottom
	cam_1.limit_smoothed = true
	cam_1.zoom = Vector2(split_zoom, split_zoom)
	sub_viewport_1.add_child(cam_1)

	# Barra divisoria estética horizontal acorde a la paleta del juego
	var div_panel: PanelContainer = PanelContainer.new()
	div_panel.name = "Divider"
	div_panel.custom_minimum_size = Vector2(0, divider_width)
	div_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	div_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var div_style: StyleBoxFlat = StyleBoxFlat.new()
	div_style.bg_color = divider_inner_color
	div_style.border_width_top = 1
	div_style.border_width_bottom = 1
	div_style.border_width_left = 0
	div_style.border_width_right = 0
	div_style.border_color = divider_color
	div_panel.add_theme_stylebox_override("panel", div_style)
	
	split_container.add_child(div_panel)
	divider = div_panel

	# SubViewport 2 (Gato 2 / Jugador 2 - Vista Inferior)
	container_2 = SubViewportContainer.new()
	container_2.name = "ViewportContainer2"
	container_2.stretch = true
	container_2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container_2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container_2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	split_container.add_child(container_2)

	sub_viewport_2 = SubViewport.new()
	sub_viewport_2.name = "SubViewport2"
	sub_viewport_2.world_2d = world
	sub_viewport_2.handle_input_locally = false
	sub_viewport_2.render_target_update_mode = SubViewport.UPDATE_DISABLED
	container_2.add_child(sub_viewport_2)
	_configure_split_viewport(container_2, sub_viewport_2)

	cam_2 = Camera2D.new()
	cam_2.name = "CameraP2"
	cam_2.enabled = true
	cam_2.limit_left = custom_limit_left
	cam_2.limit_top = custom_limit_top
	cam_2.limit_right = custom_limit_right
	cam_2.limit_bottom = custom_limit_bottom
	cam_2.limit_smoothed = true
	cam_2.zoom = Vector2(split_zoom, split_zoom)
	sub_viewport_2.add_child(cam_2)

	_sync_split_backgrounds()
	if not _split_bg_synced:
		call_deferred("_sync_split_backgrounds")

func _configure_split_viewport(container: SubViewportContainer, viewport: SubViewport) -> void:
	# Conservar nitidez pixel art en ambos SubViewports sin suavizado lineal ni saltos subpíxel
	if container:
		container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if viewport:
		viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		viewport.snap_2d_transforms_to_pixel = true
		viewport.snap_2d_vertices_to_pixel = true
		viewport.disable_3d = true

func _sync_split_backgrounds() -> void:
	# ParallaxBackground es un CanvasLayer del viewport principal (no de World2D);
	# cada SubViewport necesita su propia copia para mostrar el fondo correcto (p. ej. rosado en Nivel 2).
	if _split_bg_synced:
		return
	var source_bg: Node = null
	var parent_node: Node = get_parent()
	if parent_node:
		source_bg = parent_node.get_node_or_null("ParallaxBackground")
	if not source_bg and get_tree() and get_tree().current_scene:
		source_bg = get_tree().current_scene.get_node_or_null("ParallaxBackground")
	if not source_bg:
		return
	for vp in [sub_viewport_1, sub_viewport_2]:
		if vp and not vp.get_node_or_null("ParallaxBackground"):
			var bg_copy: Node = source_bg.duplicate()
			if bg_copy:
				bg_copy.name = "ParallaxBackground"
				vp.add_child(bg_copy)
	_split_bg_synced = true

func _get_fallback_pos(player: Node2D) -> Vector2:
	if not is_instance_valid(player):
		return global_position
	if "calculate_respawn_position" in player and player.has_method("calculate_respawn_position"):
		return player.calculate_respawn_position()
	elif "checkpoint_position" in player and player.checkpoint_position != Vector2.ZERO:
		return player.checkpoint_position
	elif "last_safe_position" in player and player.last_safe_position != Vector2.ZERO:
		return player.last_safe_position
	return player.global_position

func _process(delta: float) -> void:
	var has_p1: bool = is_instance_valid(player_1)
	var has_p2: bool = is_instance_valid(player_2)

	if not has_p1 or not has_p2:
		_find_players()
		_connect_player_signals()
		has_p1 = is_instance_valid(player_1)
		has_p2 = is_instance_valid(player_2)

	if not has_p1 and not has_p2:
		return

	# Solo considerar como válidas posiciones en el escenario (no en caída al abismo)
	var p1_valid: bool = has_p1 and not player_1.is_dead and not player_1.is_game_over and player_1.global_position.y <= MAX_VALID_Y
	var p2_valid: bool = has_p2 and not player_2.is_dead and not player_2.is_game_over and player_2.global_position.y <= MAX_VALID_Y

	# Detección preventiva de teletransporte o reaparición en checkpoint
	if has_p1:
		var cur_real_p1: Vector2 = player_1.global_position
		if recorded_real_p1 != Vector2.ZERO and cur_real_p1.distance_to(recorded_real_p1) > 50.0:
			if cam_1:
				cam_1.global_position = cur_real_p1
		recorded_real_p1 = cur_real_p1

	if has_p2:
		var cur_real_p2: Vector2 = player_2.global_position
		if recorded_real_p2 != Vector2.ZERO and cur_real_p2.distance_to(recorded_real_p2) > 50.0:
			if cam_2:
				cam_2.global_position = cur_real_p2
		recorded_real_p2 = cur_real_p2

	var p1_pos: Vector2 = player_1.global_position if p1_valid else _get_fallback_pos(player_1)
	var p2_pos: Vector2 = player_2.global_position if p2_valid else _get_fallback_pos(player_2)

	# Cálculo de distancia y evaluación con histéresis (umbral doble para evitar parpadeos)
	var players_dist: float = p1_pos.distance_to(p2_pos)
	if not is_split_mode and players_dist > split_distance:
		is_split_mode = true
	elif is_split_mode and players_dist < rejoin_distance:
		is_split_mode = false

	# Transición suave (fade in/out y seguimiento)
	var target_progress: float = 1.0 if is_split_mode else 0.0
	transition_progress = move_toward(transition_progress, target_progress, transition_speed * delta)

	# --- 1. SEGUIMIENTO DE CÁMARAS INDEPENDIENTES (P1 y P2) ---
	if cam_1:
		var dist_c1: float = cam_1.global_position.distance_to(p1_pos)
		var spd_c1: float = move_speed * (2.5 if dist_c1 > 100.0 else 1.0)
		cam_1.global_position = cam_1.global_position.lerp(p1_pos, spd_c1 * delta)
		cam_1.zoom = Vector2(split_zoom, split_zoom)

	if cam_2:
		var dist_c2: float = cam_2.global_position.distance_to(p2_pos)
		var spd_c2: float = move_speed * (2.5 if dist_c2 > 100.0 else 1.0)
		cam_2.global_position = cam_2.global_position.lerp(p2_pos, spd_c2 * delta)
		cam_2.zoom = Vector2(split_zoom, split_zoom)

	# --- 2. PANTALLA COMPARTIDA (Cámara principal en el punto medio) ---
	var center: Vector2 = (p1_pos + p2_pos) * 0.5
	var dist_x: float = abs(p1_pos.x - p2_pos.x) + margin.x * 2.0
	var dist_y: float = abs(p1_pos.y - p2_pos.y) + margin.y * 2.0

	var vp_size: Vector2 = get_viewport_rect().size
	var z_x: float = vp_size.x / max(dist_x, 1.0)
	var z_y: float = vp_size.y / max(dist_y, 1.0)
	var target_shared_zoom: float = clamp(min(z_x, z_y), min_zoom, max_zoom)

	var dist_to_center: float = global_position.distance_to(center)
	var current_move_speed: float = move_speed * (2.5 if dist_to_center > 100.0 else 1.0)
	global_position = global_position.lerp(center, current_move_speed * delta)

	var current_zoom: float = zoom.x
	var new_zoom: float = lerp(current_zoom, target_shared_zoom, zoom_speed * delta)
	zoom = Vector2(new_zoom, new_zoom)

	# --- 3. GESTIÓN DE VISIBILIDAD Y RENDERIZADO DE PANTALLA DIVIDIDA ---
	if transition_progress > 0.0:
		if split_layer and not split_layer.visible:
			split_layer.visible = true
			if sub_viewport_1:
				sub_viewport_1.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			if sub_viewport_2:
				sub_viewport_2.render_target_update_mode = SubViewport.UPDATE_ALWAYS

		if split_container:
			split_container.modulate.a = transition_progress
	else:
		if split_layer and split_layer.visible:
			split_layer.visible = false
			if sub_viewport_1:
				sub_viewport_1.render_target_update_mode = SubViewport.UPDATE_DISABLED
			if sub_viewport_2:
				sub_viewport_2.render_target_update_mode = SubViewport.UPDATE_DISABLED

	# --- 4. NOTIFICACIÓN Y ADAPTACIÓN DEL HUD ---
	if not hud_node or not is_instance_valid(hud_node):
		_find_hud()
	if hud_node and is_instance_valid(hud_node) and hud_node.has_method("set_split_screen_mode"):
		hud_node.set_split_screen_mode(is_split_mode)
