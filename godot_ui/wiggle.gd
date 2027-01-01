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

extends Line2D

export(float) var amplitude = 4.0
export(float) var cycles = 7.0
export(float) var speed = 2.0
export(float) var randomness = 2.5
export(int) var resolution = 100

var start_point = Vector2()
var end_point = Vector2()
var time = 0.0
var is_wiggling = false

func _ready():
	add_to_group("kmg_wiggle_lines")
	if points.size() >= 2:
		start_point = points[0]
		end_point = points[points.size() - 1]
	_set_flat_points()

func set_wiggling(active):
	is_wiggling = active
	if not is_wiggling:
		_set_flat_points()

func _set_flat_points():
	if resolution < 2:
		return
	var new_points = PoolVector2Array()
	for i in range(resolution):
		var t = float(i) / float(resolution - 1)
		new_points.append(Vector2(
			lerp(start_point.x, end_point.x, t),
			lerp(start_point.y, end_point.y, t)
		))
	points = new_points

func _process(delta):
	if not is_wiggling or resolution < 2:
		return

	time += delta * speed
	var new_points = PoolVector2Array()
	for i in range(resolution):

		#This works for now
		var t = float(i) / float(resolution - 1)
		var x = lerp(start_point.x, end_point.x, t)
		var wave = sin(t * cycles * TAU + time)
		var variation = sin(t * cycles * 1.7 * TAU + time * 0.6)
		var y = lerp(start_point.y, end_point.y, t)
		y += (wave + variation * randomness) * amplitude
		new_points.append(Vector2(x, y))
	points = new_points
