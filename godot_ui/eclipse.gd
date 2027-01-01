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

export(float) var radius_x = 55.0
export(float) var radius_y = 30.0
export(int) var resolution = 80
export(float) var rotation_speed = 15.0
export(float) var rotation_direction = 1.0

var start_rotation = 0.0

func _ready():
	start_rotation = rotation
	var new_points = PoolVector2Array()
	for i in range(resolution):
		var t = float(i) / float(resolution) * TAU
		new_points.append(Vector2(cos(t) * radius_x, sin(t) * radius_y))
	points = new_points

func _process(delta):
	rotation += deg2rad(rotation_speed * rotation_direction) * delta
