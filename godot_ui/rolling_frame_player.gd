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


# This file is responsible for loading the image textures in a sliding window
# in order to not overflow the OpenGL memory.

# If you're using Pi 4, delete this file and use SpriteAnimation for Q1/Q2.
# The values below are found to be working on Pi 3B 1GB RAM.

extends Sprite

signal animation_started
signal animation_finished

export(String) var frame_directory = "res://assets/Q1"
export(String) var filename_prefix = "final_for_now_sept_190"
export(int) var first_animation_frame = 24
export(int) var last_animation_frame = 110
export(int) var cache_size = 24
export(float) var playback_fps = 12.0
export(int) var uploads_per_process = 2

# Decoded images retained in system RAM.
var image_cache = {}

# GPU texture cache.
var cache = {}

var playing = false
var current_frame = 24
var frame_timer = 0.0
var displayed_frame = -1

var start_signal_pending = false
var start_pending = false
var next_upload_frame = 24


func _ready():
	_load_static_frame()
	_preload_images()


func _frame_path(index):
	return frame_directory.plus_file(
		filename_prefix + str(index).pad_zeros(3) + ".png"
	)


func _load_frame_image(index):
	var path = _frame_path(index)
	var texture = ResourceLoader.load(path, "Texture", true)

	if texture == null:
		push_error("Failed to load frame resource: " + path)
		return null

	var image = texture.get_data()

	if image == null or image.is_empty():
		push_error("Failed to get image data: " + path)
		texture = null
		return null

	texture = null
	return image


func _make_texture(image):
	var texture = ImageTexture.new()
	texture.create_from_image(image, 0)
	return texture


func _load_static_frame():
	var image = _load_frame_image(0)

	if image == null:
		push_error("Static frame load failed.")
		return

	self.texture = _make_texture(image)
	image = null


# Decode every animation frame once into RAM.
func _preload_images():
	print("Preloading animation images into RAM...")

	for i in range(first_animation_frame, last_animation_frame + 1):
		var image = _load_frame_image(i)

		if image != null:
			image_cache[i] = image

	print("RAM image cache ready: ", image_cache.size(), " frames")


func play_animation():
	playing = false

	current_frame = first_animation_frame
	frame_timer = 0.0
	displayed_frame = -1

	start_signal_pending = true
	start_pending = true

	# Start rebuilding the GPU window from RAM.
	_clear_gpu_cache()
	next_upload_frame = first_animation_frame


func stop_animation():
	playing = false
	start_pending = false
	start_signal_pending = false


func _clear_gpu_cache():
	cache.clear()


# Upload a single frame from RAM to GPU.
func _request_frame(index):
	if cache.has(index):
		return true

	if not image_cache.has(index):
		push_error("RAM cache missing frame: " + str(index))
		return false

	cache[index] = _make_texture(image_cache[index])
	return true

func _trim_cache(window_start, window_end):
	for index in cache.keys():
		if index < window_start or index > window_end:
			cache.erase(index)


func _fill_gpu_cache():
	var end_index = min(
		current_frame + max(cache_size, 1) - 1,
		last_animation_frame
	)

	_trim_cache(current_frame, end_index)

	var uploads = 0

	while next_upload_frame <= end_index:
		if cache.has(next_upload_frame):
			next_upload_frame += 1
			continue

		if uploads >= max(uploads_per_process, 1):
			break

		if not _request_frame(next_upload_frame):
			break

		uploads += 1
		next_upload_frame += 1


func _process(delta):
	if start_pending or playing:
		_fill_gpu_cache()

	#
	# Wait until the first texture is available.
	if start_pending:
		if cache.has(first_animation_frame):
			start_pending = false
			playing = true
		else:
			return

	if not playing:
		return

	if not cache.has(current_frame):
		return

	if displayed_frame != current_frame:
		self.texture = cache[current_frame]
		displayed_frame = current_frame

		if start_signal_pending:
			start_signal_pending = false
			emit_signal("animation_started")

	frame_timer += delta
	var frame_duration = 1.0 / max(playback_fps, 0.001)

	while frame_timer >= frame_duration:
		var next_frame = current_frame + 1

		if next_frame > last_animation_frame:
			playing = false
			frame_timer = 0.0
			start_signal_pending = false
			emit_signal("animation_finished")
			return

		# skip until the next texture is ready
		if not cache.has(next_frame):
			return

		frame_timer -= frame_duration
		current_frame = next_frame

		self.texture = cache[current_frame]
		displayed_frame = current_frame

		# Rolling window will be filled gradually.
