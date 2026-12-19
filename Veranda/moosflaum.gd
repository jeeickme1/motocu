extends Node2D

signal tap
signal greeting
enum Mood { WATCH, WAVE, SNACK, SLEEP, DRUM, CHASE, EXPLORE }
const FUR = preload("res://fur.gdshader")
const LIO = preload("res://art/lio.png")
const PIP = preload("res://art/pip.png")
# Baseline relative to the upper left corner of each painted cel.
const FEET = [[396,396,396,402,375,401,382,379,376],
	[394,394,395,398,373,398,391,392,368]]
const BOUNDS = [[0,411,829,1254],[0,419,835,1254]]
const HEIGHT = [389.0,374.0]

var child: bool
var side: float
var facing: float
var partner
var atlas: Texture2D
var mood := Mood.WATCH
var age := 0.0
var remaining := 0.0
var energy := 1.0
var hunger := 0.0
var next_blink := 2.2
var since_hit := 1.0
var step := 0.0
var beat := 0
var answer := -1.0
var destination := Vector2.ZERO
var moving := false
var lift := 0.0
var height := 1.0
var frame := 0
var invited := false

func setup(is_child: bool, other) -> void:
	child = is_child
	partner = other
	side = 1.0 if child else -1.0
	facing = -side
	atlas = PIP if child else LIO
	var mat := ShaderMaterial.new()
	mat.shader = FUR
	mat.set_shader_parameter("cutoff", 0.12 if child else 0.54)
	material = mat
	next_blink = 1.45 if child else 0.77
	hunger = 0.45 if child else 0.22
	energy = 0.74 if child else 0.92
	remaining = 2.5 if child else 0.9

func start(action: Mood, target: Vector2, duration: float) -> void:
	mood = action
	destination = target
	remaining = duration
	age = 0.0
	beat = 0
	moving = position.distance_to(target) > height * 0.13
	if moving:
		step = 0
		facing = signf(target.x - position.x) if target.x != position.x else -side
	else:
		facing = -side

func choose(scene) -> void:
	var home: Vector2 = scene.home(self)
	# Life runs on local needs. Invitations wait while eating or napping.
	if energy < 0.24:
		start(Mood.SLEEP, home, randf_range(7.5, 12.0))
	elif hunger > 0.82 and partner.mood != Mood.SNACK:
		start(Mood.SNACK, scene.picnic(self), randf_range(4.0, 6.0))
	elif invited:
		invited = false
		start(Mood.DRUM, scene.instrument(self), 3.2)
	elif mood == Mood.WATCH and scene.time < 4.0:
		start(Mood.WAVE if child else Mood.DRUM, scene.instrument(self), 3.4)
	elif mood != Mood.CHASE and randf() < (0.42 if child else 0.2):
		start(Mood.CHASE, scene.garden(self), randf_range(2.4,4.0))
	elif mood != Mood.DRUM and randf() < 0.45:
		start(Mood.DRUM, scene.instrument(self), 3.5)
	elif mood != Mood.WAVE and randf() < 0.46:
		start(Mood.WAVE, scene.instrument(self), 2.2)
	elif mood == Mood.EXPLORE:
		start(Mood.WATCH, position, randf_range(1.7,3.8))
	else:
		start(Mood.EXPLORE, home.lerp(scene.instrument(self), randf_range(0.0,0.65)), 2.4)

func react() -> void:
	if not moving and mood in [Mood.WATCH,Mood.EXPLORE,Mood.CHASE]:
		answer = randf_range(0.32,0.66)

func update_life(dt: float, scene) -> void:
	since_hit += dt
	next_blink -= dt
	if next_blink < -0.17:
		next_blink = randf_range(2.2,5.1)
	hunger += dt * (0.027 if child else 0.021)
	energy -= dt * (0.027 if moving else 0.017)
	if answer > 0:
		answer -= dt
		if answer <= 0 and not moving and mood in [Mood.WATCH,Mood.EXPLORE,Mood.CHASE]:
			start(Mood.WAVE, position, 1.65)
	lift = 0.0
	if moving:
		var step_time := 0.34 if child else 0.41
		var distance := height * 0.56
		step += dt / step_time
		position = position.move_toward(destination, distance * dt / step_time)
		var phase := fmod(step, 1.0)
		var flight := clampf((phase - 0.16) / 0.68, 0, 1)
		lift = 4.0 * flight * (1.0-flight) * height * (0.099 if child else 0.071)
		frame = 4 if phase > 0.25 and phase < 0.75 else (3 if roundi(step)%2 == 0 else 5)
		if position == destination:
			moving = false
			facing = -side if mood != Mood.SNACK else signf(scene.basket.x - position.x)
	else:
		age += dt
		remaining -= dt
		frame = 1 if next_blink <= 0 else 0
		match mood:
			Mood.SLEEP:
				frame = 8
				energy = minf(1, energy + dt * 0.12)
			Mood.SNACK:
				frame = 7
				hunger = maxf(0, hunger - dt * 0.27)
				lift = height * 0.013 * maxf(0,sin(age*12))
			Mood.DRUM:
				var strikes := [0.42, 0.89, 1.85, 2.58]
				if beat < strikes.size() and age >= strikes[beat]:
					beat += 1
					since_hit = 0.0
					tap.emit()
					if beat == 1 and not invited:
						partner.react()
				if age > 0.25 and age < 3.08:
					frame = 6
				elif age <= 0.25:
					frame = 2
			Mood.WAVE, Mood.CHASE:
				if age < 0.8 or (age > 1.24 and age < 1.94):
					frame = 2
				if age < 0.56:
					lift = sin(PI * age/0.56) * height * 0.093
				if age <= dt and mood == Mood.WAVE:
					greeting.emit()
			Mood.EXPLORE:
				if age < 1.45:
					frame = 6
		if remaining <= 0:
			choose(scene)
	queue_redraw()

func _draw() -> void:
	var id := int(child)
	var edges: Array = BOUNDS[id]
	var col := frame % 3
	var top := 418 * (frame / 3)
	var src := Rect2(edges[col],top,edges[col+1]-edges[col],418)
	var unit: float = height / HEIGHT[id]
	var foot: float = FEET[id][frame]
	var pivot := Vector2(209 + col*418 - edges[col],foot)
	if frame == 8:
		pivot.x = src.size.x / 2.0
	var breathing := 0.012 * sin(age * (2.8 if frame == 8 else 4.0))
	var lean := 0.0 if moving else breathing
	if frame == 6 and mood == Mood.DRUM:
		lean += -0.10 + 0.13 * exp(-since_hit * 10)
	if frame == 2:
		lean += sin(age*8.0) * 0.034
	draw_set_transform(Vector2(0,-lift),lean*facing,Vector2(facing,1))
	draw_texture_rect_region(atlas,Rect2(-pivot*unit,src.size*unit),src)
