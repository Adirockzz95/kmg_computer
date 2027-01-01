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

extends ColorRect


onready var uplink = $UPLINK
onready var azim = $AZIM
onready var inc = $INC
onready var dec = $DEC
onready var signal_label = $Signal
onready var bcdef = $BCDEF

var rng = RandomNumberGenerator.new()

var uplink_timer = 0.0
var azim_timer = 0.0
var inc_timer = 0.0
var dec_timer = 0.0
var signal_timer = 0.0
var bcdef_timer = 0.0

var uplink_interval = 2.0
var azim_interval = 0.7
var inc_interval = 1.1
var dec_interval = 0.9
var signal_interval = 0.4
var bcdef_interval = 1.3

func set_uplink(value):
	uplink.text = "UPLINK - %s" % value

func set_azim(value):
	azim.text = "AZIM. - %d°" % value

func set_inc(value):
	inc.text = "INC. - %d °POS" % value

func set_dec(value):
	dec.text = "DEC - %d °NEG" % value

func set_signal(value):
	signal_label.text = "SIGNAL - %d%%" % value

func set_bcdef(a1, a2, a3, a4, a5):
	bcdef.text = "B: %d\nC: %d\nD: %d\nE: %d\nF: %d" % [a1, a2, a3, a4, a5]

func _ready():
	rng.randomize()
	set_uplink("YES")
	set_azim(rng.randi_range(0, 360))

func _process(delta):
	uplink_timer += delta
	azim_timer += delta
	inc_timer += delta
	dec_timer += delta
	signal_timer += delta
	bcdef_timer += delta

	if uplink_timer >= uplink_interval:
		uplink_timer = 0.0
		set_uplink("YES" if rng.randi_range(0, 1) == 1 else "YES")

	if azim_timer >= azim_interval:
		azim_timer = 0.0
		set_azim(rng.randi_range(0, 360))

	if inc_timer >= inc_interval:
		inc_timer = 0.0
		set_inc(rng.randi_range(0, 90))

	if dec_timer >= dec_interval:
		dec_timer = 0.0
		set_dec(rng.randi_range(0, 90))

	if signal_timer >= signal_interval:
		signal_timer = 0.0
		set_signal(rng.randi_range(0, 100))

	if bcdef_timer >= bcdef_interval:
		bcdef_timer = 0.0
		set_bcdef(
			rng.randi_range(0, 999),
			rng.randi_range(0, 999),
			rng.randi_range(0, 999),
			rng.randi_range(0, 999),
			rng.randi_range(0, 999)
		)
