extends Node

# Shared: main.gd has one player for effects and one for the music.
static var banks = JSON.parse_string(FileAccess.get_file_as_string("res://events.dat"))
static var raw = FileAccess.open("res://samples.dat",FileAccess.READ)
static var buffers = {}
var voices = []
var queue = []
var elapsed = 0.0
var index = 0
var unit = 0.0
var archive = 0
var category = 0
var gain = 0.52
var duration = 0.0
var span = 0.0 # length of the score itself, without the last notes ringing on
var song = -1 # the music playing now
var fall = 0.0 # seconds the fade to silence takes, or 0
var level = 1.0

func sample(key):
	var id = str(archive)+":"+key
	if not buffers.has(id):
		var info = banks[archive].waves[key]
		var wave = AudioStreamWAV.new()
		wave.format = AudioStreamWAV.FORMAT_16_BITS
		raw.seek(int(info[2]))
		wave.data = raw.get_buffer(int(info[3]))
		wave.mix_rate = int(info[0])
		if info[1] >= 0:
			wave.loop_begin = int(info[1])
			wave.loop_end = int(info[3]/2)
			wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
		buffers[id] = wave
	return buffers[id]

func halt():
	song = -1
	queue = []
	for voice in voices:
		voice[0].stop()
		voice[0].queue_free()
	voices.clear()

# Music as in the original: the same song carries on, another one starts from the top, -1 is silence.
func music(n):
	if n==song and fall<=0:
		return
	fall = 0.0
	level = 1.0
	if n<0:
		halt()
	else:
		play(0,0,n)
	song = n

func fade(seconds):
	fall = seconds

func play(bank,kind,n):
	halt()
	archive = bank
	category = kind
	var entry = banks[bank].groups[kind][n]
	queue = entry[3]
	unit = 1.25 / entry[1]
	span = unit*entry[2]
	duration = span
	elapsed = 0.0
	index = 0
	_process(0)

func _process(dt):
	if fall>0:
		level -= dt/fall
		if level<=0:
			fall = 0.0
			level = 1.0
			halt()
			return
	elapsed += dt
	if song>=0 and elapsed>=span:
		# Every song of the original loops from its end to its first note.
		var turns = floorf(elapsed/span)*span
		elapsed -= turns
		index = 0
		for voice in voices:
			voice[1] -= turns
	while index < queue.size() and queue[index][0]*unit <= elapsed:
		var e = queue[index]
		index += 1
		if elapsed-e[0]*unit>0.25: # after a stall, skip the notes that were missed
			continue
		var v = AudioStreamPlayer.new()
		add_child(v)
		v.stream = sample(e[1])
		v.pitch_scale = e[2]
		var life = maxf(0.03,e[3]*unit)
		if category == 1 and v.stream.loop_mode == 0:
			life = v.stream.get_length()/e[2]
		duration = maxf(duration,elapsed+life)
		voices.append([v,elapsed+life,e[4]*(0.65 if category else 0.18)])
		v.volume_db = linear_to_db(gain*voices.back()[2])
		v.play()
	for j in range(voices.size()-1,-1,-1):
		var a = voices[j]
		var left = a[1]-elapsed
		if left < -0.04 or not a[0].playing:
			a[0].stop()
			a[0].queue_free()
			voices.remove_at(j)
		else:
			a[0].volume_db = linear_to_db(maxf(0.00001,gain*level*a[2]*clampf(1+left*25,0,1)))

