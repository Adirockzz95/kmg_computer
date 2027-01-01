# MIT License
#
# Copyright (c) 2026 Aditya Khandkar
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.

extends Control

onready var keypress_lbl = $KeypressLabel
onready var actualkey = $ActualKey
onready var animation_controller = get_node("/root/KMG_Screen")

var blink_timer = 0.0
var blink_interval = 0.9
var blink_state = true

# Required order: B -> C -> F -> E
var sequence = [KEY_B, KEY_C, KEY_F, KEY_E]
var display_sequence = ["B", "C", "F", "E"]
var sequence_index = -1
var sequence_armed = false

var key_sounds = {
	KEY_B: preload("res://assets/audio/key_1.wav"),
	KEY_C: preload("res://assets/audio/key_2.wav"),
	KEY_E: preload("res://assets/audio/key_4.wav"),
	KEY_F: preload("res://assets/audio/key_3.wav")
}

var sound_players = {}
var sound_player_index = {}

func _ready():
	actualkey.text = "_"
	_create_sound_players()

func _create_sound_players():
	for key_code in key_sounds.keys():
		var players = []
		for i in range(3):
			var player = AudioStreamPlayer.new()
			player.name = "KeySound_%s_%d" % [OS.get_scancode_string(key_code), i]
			player.stream = key_sounds[key_code]
			player.bus = "Master"
			add_child(player)	
			players.append(player)
		sound_players[key_code] = players
		sound_player_index[key_code] = 0

func _play_key_sound(key_code):
	if not sound_players.has(key_code):
		return

	var players = sound_players[key_code]
	var index = sound_player_index[key_code]
	var selected_player = null

	# Prefer an idle player; never restart a sound that is already playing.
	for i in range(players.size()):
		var candidate_index = (index + i) % players.size()
		if not players[candidate_index].playing:
			selected_player = players[candidate_index]
			index = candidate_index
			break

	# If all three are busy, skip this sound rather than cut one off.
	if selected_player == null:
		return

	selected_player.play()
	sound_player_index[key_code] = (index + 1) % players.size()

func _process(delta):
	blink_timer += delta
	if blink_timer >= blink_interval:
		blink_timer = 0.0
		blink_state = not blink_state
		actualkey.visible = blink_state


func _input(event):
	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	if event.scancode == KEY_ENTER:
		sequence_armed = true
		sequence_index = 0
		_show_current_key()

"""
func _input(event):
	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	# Enter arms/re-arms sequence recognition; it has no key sound.
	if event.scancode == KEY_ENTER:
		sequence_armed = true
		sequence_index = 0
		_show_current_key()
		return

	# Play mapped sound for every B/C/E/F press, even if out of sequence
	# or before Enter. Other keys do not have mapped sounds.
	if key_sounds.has(event.scancode):
		_play_key_sound(event.scancode)

	# Audio is independent of sequence validation.
	if not sequence_armed:
		return

	if event.scancode == sequence[sequence_index]:
		sequence_index += 1

		if sequence_index >= sequence.size():
			# Only a complete B-C-F-E sequence starts the TX/Q2 animation.
			get_tree().call_group("kmg_animation_controller", "start_sending")
			sequence_index = 0
	else:
		# Wrong key resets matching. If it is B, use it as the start
		# of the next possible sequence.
		if event.scancode == sequence[0]:
			sequence_index = 1
		else:
			sequence_index = 0

	_show_current_key()
"""


func process_key(key_code):
	print(key_code)
	# Play mapped sound for every B/C/F/E press.
	if key_sounds.has(key_code):
		_play_key_sound(key_code)

	# At the beginning of process_key()
	#if animation_controller.q2_active:
	#	return

	if key_code == KEY_B and !animation_controller.q2_active:
		animation_controller.start_sending()

	if not sequence_armed:
		return

	if key_code == sequence[sequence_index]:
		sequence_index += 1

		if sequence_index >= sequence.size():
			#get_tree().call_group(
			#	"kmg_animation_controller",
			#	"start_sending"
			#)
			sequence_index = 0
	else:
		if key_code == sequence[0]:
			sequence_index = 1
		else:
			sequence_index = 0

	_show_current_key()


func _show_current_key():
	actualkey.text = display_sequence[sequence_index]
	actualkey.visible = true
	blink_state = true
	blink_timer = 0.0
