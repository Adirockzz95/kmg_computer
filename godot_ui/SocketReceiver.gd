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

extends Node

const PORT = 5000

var server = TCP_Server.new()
var client = StreamPeerTCP.new()
var connected = false

func _ready():
	var result = server.listen(PORT, "127.0.0.1")

	if result == OK:
		print("KMG socket listening on port ", PORT)
	else:
		print("Socket server error: ", result)


func _process(_delta):
	if not connected:
		if server.is_connection_available():
			client = server.take_connection()
			connected = true
			print("Python controller connected")
		return

#	client.poll()

	if client.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		connected = false
		print("Python controller disconnected")
		return

	var available = client.get_available_bytes()

	if available > 0:
		var data = client.get_utf8_string(available)

		for character in data:
			match character.to_upper():
				"B":
					get_parent().process_key(KEY_B)
				"C":
					get_parent().process_key(KEY_C)
				"F":
					get_parent().process_key(KEY_F)
				"E":
					get_parent().process_key(KEY_E)
