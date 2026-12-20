extends Node

# Short procedural ceramic notes and a two-part bird call, generated locally.
# Keep the original effects separate so E can never trigger the bird call.
const EFFECTS := [440,659,1760]
const SCALE := [261.6256,293.6648,329.6276,349.2282,391.9954,440.0,493.8833,523.2512]
var voices := []
var enabled := false

func _ready() -> void:
	for pitch in EFFECTS + SCALE:
		var stream := AudioStreamWAV.new()
		stream.mix_rate = 22050
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		var samples := PackedByteArray()
		samples.resize(2*stream.mix_rate)
		for j in stream.mix_rate:
			var t := float(j)/stream.mix_rate
			var phase: float = pitch * TAU*t
			var v := sin(phase)+0.23*sin(phase*2.71)+0.18*sin(phase*3.92)
			v *= minf(1,280*t)*exp(-6*t)
			if pitch == 1760:
				var p := fmod(t,0.5)
				v = sin(phase+370*p*p)*pow(sin(TAU*p),6)*0.28
			samples.encode_s16(j*2,roundi(v*9000))
		stream.data = samples
		var player := AudioStreamPlayer.new()
		player.stream = stream
		add_child(player)
		voices.append(player)

func play_note(index: int) -> void:
	if enabled:
		voices[index].play()


func play_pitch(index: int) -> void:
	play_note(EFFECTS.size()+index)
