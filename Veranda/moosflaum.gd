extends Node2D

signal tap
signal greeting
signal cared(actor, need: int, fulfilled: bool)
enum Need { FOOD, REST, PLAY, LOVE }
const WISHES := ["Ich habe Hunger.", "Ich bin müde.", "Spielst du mit mir?", "Streichelst du mich?"]
const ACTIONS := ["Füttern", "Ausruhen", "Spielen", "Streicheln"]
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
var joy := 0.72
var affection := 0.78
var hearts := 0
var care := -1
var fulfilled := false
var reward_time := 0.0
var last_reward := false
var display_name: String
var story: String

# All meters read in the same direction. Full means satisfied.
func levels() -> Array[float]:
	return [1.0 - hunger, energy, joy, affection]

func wish() -> int:
	if care >= 0 or mood in [Mood.SNACK,Mood.SLEEP]:
		return -1
	var values := levels()
	var weakest := values.find(values.min())
	return weakest if values[weakest] < 0.5 else -1

func activity() -> String:
	if moving:
		return "Unterwegs"
	if care == Need.LOVE:
		return "Genießt die Nähe"
	return ["Schaut sich um","Winkt","Knabbert","Schläft","Trommelt","Spielt","Schnuppert"][mood]

func available(need: int) -> bool:
	return care == -1 and levels()[need] < 0.96 and not (
		(need == Need.FOOD and mood == Mood.SNACK) or
		(need == Need.REST and mood == Mood.SLEEP))

func offer(need: int, scene) -> bool:
	if not available(need):
		return false
	fulfilled = wish() == need
	care = need
	reward_time = 0.0
	answer = -1.0
	invited = false
	match need:
		Need.FOOD: start(Mood.SNACK, scene.picnic(self), 3.6)
		Need.REST: start(Mood.SLEEP, scene.home(self), 6.0)
		Need.PLAY: start(Mood.CHASE, scene.garden(self), 4.0)
		Need.LOVE: start(Mood.WATCH, position, 2.4)
	return true

func finish_care() -> void:
	var done := care
	match done:
		Need.FOOD: hunger = 0.0
		Need.REST: energy = 1.0
		Need.PLAY: joy = 1.0
		Need.LOVE: affection = 1.0
	care = -1
	reward_time = 2.1
	last_reward = fulfilled
	if fulfilled:
		hearts += 1
	start(Mood.WATCH, position, 2.1)
	cared.emit(self,done,fulfilled)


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
	display_name = "Pip" if child else "Lio"
	story = ("Meine Ohren sind golden wie die von Miri. Ich jage gern Falter!" if child else
		"Ich bin Pips Papa. Wenn es regnet, zeige ich Pip neue Takte auf der Schale.")
	hunger = 0.25 if child else 0.64
	affection = 0.28 if child else 0.83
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
	if energy < 0.16:
		start(Mood.SLEEP, home, randf_range(7.5, 12.0))
	elif hunger > 0.93 and partner.mood != Mood.SNACK:
		start(Mood.SNACK, scene.picnic(self), randf_range(4.0, 6.0))
	elif affection < 0.14:
		start(Mood.WAVE, scene.instrument(self), 2.5)
	elif joy < 0.16:
		start(Mood.CHASE, scene.garden(self), 3.5)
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
	if care == -1 and not moving and mood in [Mood.WATCH,Mood.EXPLORE,Mood.CHASE]:
		answer = randf_range(0.32,0.66)

func update_life(dt: float, scene) -> void:
	since_hit += dt
	next_blink -= dt
	if next_blink < -0.17:
		next_blink = randf_range(2.2,5.1)
	reward_time = maxf(0,reward_time-dt)
	hunger = minf(1, hunger + dt * (0.016 if child else 0.012))
	energy = maxf(0, energy - dt * (0.018 if moving else 0.011))
	joy = maxf(0, joy - dt * (0.023 if child else 0.018))
	affection = maxf(0, affection - dt * 0.012)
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
				energy = minf(1, energy + dt * (0.18 if care >= 0 else 0.12))
			Mood.SNACK:
				frame = 7
				hunger = maxf(0, hunger - dt * 0.27)
				lift = height * 0.013 * maxf(0,sin(age*12))
			Mood.DRUM:
				joy = minf(1,joy+dt*0.047)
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
				if mood == Mood.WAVE:
					affection = minf(1,affection+dt*0.07)
				else:
					joy = minf(1,joy+dt*(0.29 if care >= 0 else 0.094))
				if age < 0.8 or (age > 1.24 and age < 1.94):
					frame = 2
				if age < 0.56:
					lift = sin(PI * age/0.56) * height * 0.093
				if age <= dt and mood == Mood.WAVE:
					greeting.emit()
			Mood.EXPLORE:
				if age < 1.45:
					frame = 6
		if care == Need.LOVE:
			frame = 1
			affection = minf(1,affection+dt*0.45)
			lift = height * 0.024 * pow(sin(age*4),2)
		if remaining <= 0:
			if care >= 0:
				finish_care()
			else:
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
