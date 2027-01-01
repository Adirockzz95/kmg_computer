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

extends Node2D

onready var q1 = $UI/QuadrantOverlay/Q1_FrameSprite
onready var q2 = $UI/QuadrantOverlay/Q2_FrameSprite
onready var q1_wiggle = $UI/Q1_Wiggle
onready var q2_wiggle = $UI/Q2_Wiggle

onready var q1_text = $UI/QuadrantOverlay/Q1_text
onready var q2_text = $UI/QuadrantOverlay/Q2_text

onready var actual_key = $UI/QuadrantOverlay/ActualKey
onready var splash = $UI/SplashScreen

onready var hdiv_top = $UI/QuadrantOverlay/horizontal_divider_top
onready var hdiv_bottom = $UI/QuadrantOverlay/horizontal_divider_keypress_bottom
onready var hdiv_keyup = $UI/QuadrantOverlay/horizontal_divider_keypress_up
onready var hdiv_keybottom = $UI/QuadrantOverlay/horizontal_divider_keypress_bottom
onready var vdiv = $UI/QuadrantOverlay/vertical_divider

onready var receiving_audio = $UI/QuadrantOverlay/ReceivingSoundPlayer
export(Array, AudioStream) var receiving_sounds = []

export(float) var blink_speed = 1.0
export(float) var blink_min_alpha = 0.55

var blink_time = 0.0
var q1_active = false
var q2_active = false
var splash_active = true

func _ready():
	add_to_group("kmg_animation_controller")
	# Keep the existing player stream as the default first sound if the list is empty.
	if receiving_sounds.empty() and receiving_audio.stream != null:
		receiving_sounds.append(receiving_audio.stream)
	randomize()
	_update_wiggle_state()

	splash.visible = true
	hdiv_keybottom.visible = false
	hdiv_top.visible = false
	hdiv_bottom.visible = false
	hdiv_keyup.visible = false
	
	vdiv.color = Color(0.0, 0.90, 0.0, 1.0)
	vdiv.modulate = Color.white
	vdiv.self_modulate = Color.white
	
	print("Vertical divider: ", vdiv.color)
	print("Modulate: ", vdiv.modulate)
	print("Self modulate: ", vdiv.self_modulate)
		
	q1.connect("animation_finished", self, "_on_q1_finished")
	q2.connect("animation_finished", self, "_on_q2_finished")
	q1.connect("animation_started", self, "_on_q1_animation_started")

	q1_text.modulate.a = 1.0
	q2_text.modulate.a = 1.0
	actual_key.modulate = Color("#ff0000")

func _input(event):	
	
	if event is InputEventKey and event.pressed and not event.echo:

		if event.scancode == KEY_R and event.control:
			_reset_to_splash()
			get_tree().set_input_as_handled()
			return


		if splash_active:
			if event.scancode == KEY_ENTER or event.scancode == KEY_KP_ENTER:
				splash_active = false
				splash.hide()
				hdiv_keybottom.visible = true
				hdiv_top.visible = true
				hdiv_bottom.visible = true
				hdiv_keyup.visible = true
				get_tree().set_input_as_handled()
			return

		if event.scancode == KEY_1:
			_start_q1_rx()
		elif event.scancode == KEY_2:
			start_sending()

func _start_q1_rx():
	q1_active = true
	_update_wiggle_state()
	q1.play_animation()

func _on_q1_animation_started():
	if receiving_sounds.empty():
		return

	var selected_index = randi() % receiving_sounds.size()
	receiving_audio.stream = receiving_sounds[selected_index]
	receiving_audio.play()

func start_sending():
	if q2_active:
		return
	q2_active = true
	_update_wiggle_state()
	q2.play_animation()

func _process(delta):
	blink_time += delta

	# values are calculated through trial and error
	var pulse = 0.5 + 0.5 * sin(blink_time * blink_speed * PI)
	var alpha = lerp(blink_min_alpha, 1.0, pulse)

	q1_text.modulate.a = alpha if q1_active else 1.0
	q2_text.modulate.a = alpha if q2_active else 1.0

	actual_key.modulate = Color("#ff0000")
	if q1_active or q2_active:
		actual_key.modulate.a = alpha

func _on_q1_finished():
	q1_active = false
	q1_text.modulate.a = 1.0
	_update_wiggle_state()

func _on_q2_finished():
	q2_active = false
	q2_text.modulate.a = 1.0
	_update_wiggle_state()
	_start_q1_rx()

func _reset_to_splash():
	# Stop any active animations
	q1.stop_animation()
	q2.stop_animation()

	q1_active = false
	q2_active = false
	_update_wiggle_state()

	# Stop receiving audio
	receiving_audio.stop()

	# Restore splash screen
	splash_active = true
	splash.show()

	# Hide quadrant dividers
	hdiv_keybottom.visible = false
	hdiv_top.visible = false
	hdiv_bottom.visible = false
	hdiv_keyup.visible = false

	# Reset text and key indicators
	q1_text.modulate.a = 1.0
	q2_text.modulate.a = 1.0
	actual_key.modulate = Color("#ff0000")


func _update_wiggle_state():
	q1_wiggle.set_wiggling(q1_active)
	q2_wiggle.set_wiggling(q2_active)
