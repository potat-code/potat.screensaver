extends Control

@onready var audio_player: AudioStreamPlayer2D = $"../../AudioStreamPlayer2D"
@onready var cassette_eject: AudioStreamPlayer2D = $"../../CassetteEject"

@onready var soundpack_switcher: Control = $SoundpackSwitcher
@onready var soundpack_title: Label = $SoundpackSwitcher/Title
@onready var songs_left_label: Label = $SoundpackSwitcher/SongsLeft

@onready var music_switcher: Control = $MusicSwitcher
@onready var music_title: Label = $MusicSwitcher/Title

@onready var music_help_modal: Panel = $"../MusicHelpModal"

const STARTER_SOUNDPACK_PATH = "res://Assets/Music/Celeste/"
const MUSIC_BASE_PATH = "user://Save/Music/"
const LAST_SOUNDPACK_PATH = "user://Save/LastSoundpack.txt"
var soundpacks = []
var current_soundpack = "??????"
var soundpack_index = -1
var total_songs = 0
var songs_left = {}

var tweens = {}
func pulse_text(label: Label):
	label.modulate = Color.BLACK
	label.scale.x = 1.1
	
	if label in tweens and tweens[label].is_running():
		tweens[label].kill()
	
	var tween = create_tween()
	tween.set_parallel()
	tweens[label] = tween
	tween.tween_property(label, "modulate", Color.WHITE, 1.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	tween.tween_property(label, "scale:x", 1, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)

func play_random_song():
	if len(songs_left) == 0:
		load_soundpack(current_soundpack, false)
		return
	
	var key = songs_left.keys().pick_random()
	music_title.text = key
	pulse_text(music_title)
	
	songs_left_label.text = "%d/%d" % [len(songs_left.keys()), total_songs]
	
	var song = songs_left[key]
	songs_left.erase(key)
	audio_player.stream = song
	audio_player.play()

func load_soundpack(soundpack: String, play_cassette: bool = true):
	songs_left.clear()
	current_soundpack = soundpack
	soundpack_index = soundpacks.find(current_soundpack)
	var last_soundpack: FileAccess = FileAccess.open(LAST_SOUNDPACK_PATH, FileAccess.WRITE)
	last_soundpack.store_string(current_soundpack)
	soundpack_title.text = current_soundpack
	pulse_text(soundpack_title)
	music_title.text = "New soundpack!"
	pulse_text(music_title)
	var file_names = DirAccess.get_files_at(MUSIC_BASE_PATH + current_soundpack)
	var num_songs = 0
	for file_name: String in file_names:
		if file_name.ends_with(".import"): continue
		num_songs += 1
		songs_left[file_name.get_basename()] = load(MUSIC_BASE_PATH + current_soundpack + "/" + file_name)
	total_songs = num_songs
	
	audio_player.stop()
	if play_cassette:
		cassette_eject.play()
		await get_tree().create_timer(0.5).timeout
	
	if audio_player.finished.is_connected(play_random_song):
		audio_player.finished.disconnect(play_random_song)
	
	play_random_song()
	audio_player.finished.connect(play_random_song)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(MUSIC_BASE_PATH)
	soundpacks = DirAccess.get_directories_at(MUSIC_BASE_PATH)
	if len(soundpacks) == 0:
		DirAccess.make_dir_absolute(MUSIC_BASE_PATH + "Celeste")
		for file_name: String in DirAccess.get_files_at(STARTER_SOUNDPACK_PATH):
			var file = STARTER_SOUNDPACK_PATH + file_name
			DirAccess.copy_absolute(file, MUSIC_BASE_PATH + "Celeste/" + file_name)
	soundpacks = DirAccess.get_directories_at(MUSIC_BASE_PATH)
	
	var last_soundpack: FileAccess = FileAccess.open(LAST_SOUNDPACK_PATH, FileAccess.READ)
	if not last_soundpack:
		load_soundpack(soundpacks[0])
	else:
		load_soundpack(last_soundpack.get_as_text())


func _on_prev_pressed() -> void:
	soundpack_index -= 1
	if soundpack_index < 0:
		soundpack_index = len(soundpacks) - 1
	load_soundpack(soundpacks[soundpack_index])


func _on_next_pressed() -> void:
	soundpack_index += 1
	soundpack_index %= len(soundpacks)
	load_soundpack(soundpacks[soundpack_index])


func _on_skip_pressed() -> void:
	play_random_song()


func _on_new_pressed() -> void:
	music_help_modal.set_enabled(not music_help_modal.enabled)
