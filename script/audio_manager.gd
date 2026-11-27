extends Node

# Gestor central de audio para música y efectos de sonido (SFX).
# Autoload singleton que persiste entre niveles sin duplicaciones.
# Soporta bandas sonoras independientes para cada uno de los 5 niveles y el menú.

const TRACK_STAGE_1: String = "res://recursos/audio/musica/chiptune_adv/Juhani Junkala [Chiptune Adventures] 1. Stage 1.ogg"
const TRACK_STAGE_2: String = "res://recursos/audio/musica/chiptune_adv/Juhani Junkala [Chiptune Adventures] 2. Stage 2.ogg"
const TRACK_BOSS_FIGHT: String = "res://recursos/audio/musica/chiptune_adv/Juhani Junkala [Chiptune Adventures] 3. Boss Fight.ogg"
const TRACK_STAGE_SELECT: String = "res://recursos/audio/musica/chiptune_adv/Juhani Junkala [Chiptune Adventures] 4. Stage Select.ogg"
const TRACK_CAROL_OF_THE_BELLS: String = "res://recursos/audio/musica/carol_of_the_bells_chiptune.wav"
const TRACK_COZY_ADVENTURE: String = "res://recursos/audio/musica/musica_aventura_cozy.wav"

const MUSIC_PATH: String = TRACK_STAGE_1 # Preservar compatibilidad hacia atrás

# Mapeo de música por nivel y menú
const LEVEL_MUSIC_MAP: Dictionary = {
	0: TRACK_STAGE_SELECT,         # Menú Principal: relajado y preparatorio
	1: TRACK_STAGE_1,              # Nivel 1: bosque inicial, alegre y tranquilo
	2: TRACK_STAGE_2,              # Nivel 2: bosque de hongos, mágico y exploratorio
	3: TRACK_STAGE_SELECT,         # Nivel 3: río escondido, misterioso y aventurero
	4: TRACK_BOSS_FIGHT,           # Nivel 4: montañas del atardecer, emocionante y épico
	5: TRACK_CAROL_OF_THE_BELLS    # Nivel 5: Navidad mágica, Carol of the Bells chiptune 8-bit
}

const SFX_JUMP_PATH: String = "res://recursos/audio/sfx/sfx_salto.wav"
const SFX_MILK_PATH: String = "res://recursos/audio/sfx/sfx_leche.wav"
const SFX_CHECKPOINT_PATH: String = "res://recursos/audio/sfx/sfx_checkpoint.wav"
const SFX_HURT_PATH: String = "res://recursos/audio/sfx/sfx_dano.wav"
const SFX_LIFE_LOST_PATH: String = "res://recursos/audio/sfx/sfx_vida_perdida.wav"
const SFX_VICTORY_PATH: String = "res://recursos/audio/sfx/sfx_victoria.wav"
const SFX_GAME_OVER_PATH: String = "res://recursos/audio/sfx/sfx_game_over.wav"

var music_player: AudioStreamPlayer
var sfx_streams: Dictionary = {}
var sfx_players_pool: Array[AudioStreamPlayer] = []
const POOL_SIZE: int = 8

var music_enabled: bool = true
var music_volume: float = 0.8 # 0.0 a 1.0
var sfx_volume: float = 0.8   # 0.0 a 1.0

var is_game_over: bool = false
var last_play_times: Dictionary = {}
const MIN_SFX_INTERVAL: float = 0.05

var current_track_path: String = ""
var current_level_num: int = 1

signal music_toggled(enabled: bool)
signal music_volume_changed(volume: float)
signal sfx_volume_changed(volume: float)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_buses()
	_load_resources()
	_setup_players()
	apply_settings()
	if get_tree():
		get_tree().node_added.connect(_on_node_added_to_tree)
	call_deferred("_check_current_scene_music")

func _setup_buses() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, "Music")
		AudioServer.set_bus_send(idx, "Master")
	
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		var idx: int = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, "SFX")
		AudioServer.set_bus_send(idx, "Master")

func _load_resources() -> void:
	var stream_defs: Dictionary = {
		"jump": SFX_JUMP_PATH,
		"milk": SFX_MILK_PATH,
		"checkpoint": SFX_CHECKPOINT_PATH,
		"hurt": SFX_HURT_PATH,
		"life_lost": SFX_LIFE_LOST_PATH,
		"victory": SFX_VICTORY_PATH,
		"game_over": SFX_GAME_OVER_PATH
	}
	
	for sfx_name in stream_defs:
		var path: String = stream_defs[sfx_name]
		if ResourceLoader.exists(path):
			var res: Resource = load(path)
			sfx_streams[sfx_name] = res
		else:
			push_warning("[AudioManager] Archivo SFX no encontrado: " + path)

func _setup_players() -> void:
	if not music_player:
		music_player = AudioStreamPlayer.new()
		music_player.name = "MusicPlayer"
		music_player.bus = "Music"
		music_player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(music_player)
		music_player.finished.connect(_on_music_finished)

	if sfx_players_pool.is_empty():
		for i in range(POOL_SIZE):
			var p: AudioStreamPlayer = AudioStreamPlayer.new()
			p.name = "SFXPlayer_%d" % i
			p.bus = "SFX"
			p.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(p)
			sfx_players_pool.append(p)

func _on_music_finished() -> void:
	if music_enabled and not is_game_over and music_player:
		music_player.play()

func _on_node_added_to_tree(node: Node) -> void:
	if not get_tree():
		return
	if node.get_parent() == get_tree().root and node != self:
		call_deferred("_update_music_for_scene", node)

func _update_music_for_scene(scene: Node) -> void:
	if not is_instance_valid(scene):
		return
	var path_lower: String = scene.scene_file_path.to_lower()
	var name_lower: String = scene.name.to_lower()
	
	if "menu" in path_lower or "menu" in name_lower:
		play_menu_music()
	elif "escena_5" in path_lower or "escena5" in path_lower:
		play_level_music(5)
	elif "escena_4" in path_lower or "escena4" in path_lower:
		play_level_music(4)
	elif "escena_3" in path_lower or "escena3" in path_lower:
		play_level_music(3)
	elif "escena_2" in path_lower or "escena2" in path_lower:
		play_level_music(2)
	elif "escena_1" in path_lower or "escena1" in path_lower:
		play_level_music(1)

func _check_current_scene_music() -> void:
	var tree: SceneTree = get_tree()
	if tree and tree.current_scene:
		_update_music_for_scene(tree.current_scene)
	else:
		play_menu_music()

func play_level_music(level_num: int = 1) -> void:
	is_game_over = false
	current_level_num = level_num
	var track_to_play: String = LEVEL_MUSIC_MAP.get(level_num, TRACK_STAGE_1)
	play_track(track_to_play)

func play_menu_music() -> void:
	is_game_over = false
	current_level_num = 0
	play_track(LEVEL_MUSIC_MAP[0])

func play_track(track_path: String) -> void:
	if not music_player:
		_setup_players()
	if not music_player:
		return
	
	# Evitar reiniciar la canción innecesariamente si ya está sonando la misma pista
	if current_track_path == track_path:
		if is_game_over:
			is_game_over = false
		if music_enabled:
			if not music_player.playing:
				if music_player.is_inside_tree():
					music_player.play()
			music_player.stream_paused = false
		else:
			music_player.stream_paused = true
		return
	
	# Detener inmediatamente la pista anterior para evitar que suenen dos a la vez
	music_player.stop()
	current_track_path = ""
	
	if ResourceLoader.exists(track_path):
		var music_stream: AudioStream = load(track_path)
		if music_stream is AudioStreamWAV:
			music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			music_stream.loop_begin = 0
			if music_stream.loop_end <= 0:
				var total_samples: int = int(music_stream.get_length() * music_stream.mix_rate)
				if total_samples > 0:
					music_stream.loop_end = total_samples
		elif music_stream is AudioStreamOggVorbis:
			music_stream.loop = true
		
		music_player.stream = music_stream
		current_track_path = track_path
		is_game_over = false
		
		if music_enabled:
			if music_player.is_inside_tree():
				music_player.play()
			music_player.stream_paused = false
		else:
			music_player.stream_paused = true
	else:
		push_warning("[AudioManager] Archivo de música no encontrado: " + track_path)

func start_music() -> void:
	is_game_over = false
	if music_player:
		if music_player.stream == null or current_track_path == "":
			play_level_music(current_level_num)
			return
		if not music_player.playing and music_enabled:
			if music_player.is_inside_tree():
				music_player.play()
		music_player.stream_paused = not music_enabled

func stop_music() -> void:
	if music_player and music_player.playing:
		music_player.stop()

func pause_music() -> void:
	if music_player:
		music_player.stream_paused = true

func resume_music() -> void:
	if music_player:
		if not music_player.playing and music_enabled:
			if music_player.is_inside_tree():
				music_player.play()
		music_player.stream_paused = not music_enabled

func apply_settings() -> void:
	set_music_volume(music_volume)
	set_sfx_volume(sfx_volume)
	set_music_enabled(music_enabled)

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	var bus_idx: int = AudioServer.get_bus_index("Music")
	if bus_idx != -1:
		AudioServer.set_bus_mute(bus_idx, not enabled)
	
	if music_player:
		if enabled and not is_game_over:
			if not music_player.playing:
				if music_player.is_inside_tree():
					music_player.play()
			music_player.stream_paused = false
		else:
			music_player.stream_paused = true
	
	music_toggled.emit(enabled)

func set_music_volume(linear_val: float) -> void:
	music_volume = clampf(linear_val, 0.0, 1.0)
	var bus_idx: int = AudioServer.get_bus_index("Music")
	if bus_idx != -1:
		if music_volume <= 0.01:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			if music_enabled:
				AudioServer.set_bus_mute(bus_idx, false)
			var db_val: float = linear_to_db(music_volume)
			AudioServer.set_bus_volume_db(bus_idx, db_val)
	music_volume_changed.emit(music_volume)

func set_sfx_volume(linear_val: float) -> void:
	sfx_volume = clampf(linear_val, 0.0, 1.0)
	var bus_idx: int = AudioServer.get_bus_index("SFX")
	if bus_idx != -1:
		if sfx_volume <= 0.01:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			var db_val: float = linear_to_db(sfx_volume)
			AudioServer.set_bus_volume_db(bus_idx, db_val)
	sfx_volume_changed.emit(sfx_volume)

func _play_sfx(sfx_key: String, min_interval: float = MIN_SFX_INTERVAL) -> void:
	if not sfx_streams.has(sfx_key):
		return

	var current_ticks: int = Time.get_ticks_msec()
	if last_play_times.has(sfx_key):
		var diff: float = (current_ticks - last_play_times[sfx_key]) / 1000.0
		if diff < min_interval:
			return
	last_play_times[sfx_key] = current_ticks

	var stream: AudioStream = sfx_streams[sfx_key]
	var player: AudioStreamPlayer = _get_available_sfx_player()
	if player:
		player.stream = stream
		if player.is_inside_tree():
			player.play()

func _get_available_sfx_player() -> AudioStreamPlayer:
	for p in sfx_players_pool:
		if not p.playing:
			return p
	if sfx_players_pool.size() > 0:
		return sfx_players_pool[0]
	return null

# Métodos públicos para eventos del juego (SFX preservados sin alteración)
func play_jump() -> void:
	_play_sfx("jump", 0.08)

func play_milk() -> void:
	_play_sfx("milk", 0.04)

func play_checkpoint() -> void:
	_play_sfx("checkpoint", 0.2)

func play_hurt() -> void:
	_play_sfx("hurt", 0.15)

func play_life_lost() -> void:
	_play_sfx("life_lost", 0.3)

func play_victory() -> void:
	_play_sfx("victory", 0.5)

func play_game_over() -> void:
	is_game_over = true
	pause_music()
	_play_sfx("game_over", 0.5)
