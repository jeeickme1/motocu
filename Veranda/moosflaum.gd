extends Node2D

signal tap
signal greeting
signal cared(actor, need: int, fulfilled: bool)
enum Need { FOOD, REST, PLAY, LOVE, SPORT }
const WISHES := ["Ich habe Hunger.", "Ich bin müde.", "Spielst du mit mir?", "Streichelst du mich?", "Lass uns hüpfen!"]
const ACTIONS := ["Füttern", "Ausruhen", "Spielen", "Streicheln", "Sport"]
enum Mood { WATCH, WAVE, SNACK, SLEEP, DRUM, CHASE, EXPLORE, TRAIN }
const EXPRESSIONS = preload("res://art/rituals.png")
const FUR = preload("res://fur.gdshader")
const LIO = preload("res://art/lio.png")
const PIP = preload("res://art/pip.png")
# Baseline relative to the upper left corner of each painted cel.
const FEET = [[396,396,396,402,375,401,382,379,376],
	[394,394,395,398,373,398,391,392,368]]
const BOUNDS = [[0,411,829,1254],[0,419,835,1254]]
const HEIGHT = [389.0,374.0]

var lived := 0.0
var stage := 0
var gift := -1
var delivery := 0.0
var bringing := false
var cooldown := 0.0
var drip := 0.0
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
var dance_shift := 0.0
var dance_turn := 0.0
var dance_scale := Vector2.ONE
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
var curiosity: float
var playfulness: float
var sociability: float
var skills := {}
var praise_time := 0.0
var praise_kind := -1
var look_time := 0.0
var expression := -1
var likes := [0,0,0,0,0]
var fitness := 0.57
var workouts := 0
var room := 0
var next_trip := 0.0
var chestnut := false
var stature := 328.0
const Stories = preload("res://art/stories.png")
var genes := []
var custom_member := false
var hygiene := 0.6
var frustration := 0.0
var angry := 0.0

func bothered(cleanliness: int) -> bool:
	return (100-cleanliness)*hygiene >= 16

func feeling() -> int:
	if angry > 0: return 2
	if frustration >= 0.38: return 1
	if affection < 0.28 or joy < 0.17 or hunger > 0.78 or energy < 0.23: return 0
	return -1

func advice(cleanliness: int) -> String:
	if angry > 0: return "Wütend · Bitte kurz Ruhe."
	if frustration >= 0.38:
		return "Frust · Bitte aufräumen." if bothered(cleanliness) else "Frust · Ich brauche Zeit."
	if feeling() == 0:
		if hunger > 0.78: return "Hungrig · Eine Beere?"
		if energy < 0.23: return "Müde · Ich will schlafen."
		return "Traurig · Spiel mit mir." if joy < 0.17 else "Traurig · Drück mich."
	return ""

func push_back() -> void:
	if angry > 0: return
	frustration = minf(1,frustration+0.29)
	if frustration >= 0.78:
		angry = 5
		refusal = 7
		pending.clear()
		if expression < 0 and care < 0 and mood not in [Mood.SLEEP,Mood.TRAIN,Mood.SNACK]:
			start(Mood.WATCH,get_parent().home(self),5)

func exert(seconds: float) -> void:
	hunger = minf(1,hunger+0.034*seconds)
	joy = maxf(0,joy-0.037*seconds)
	affection = maxf(0,affection-0.028*seconds)

const Household = preload("res://household.gd")
var practice_log := {}
var outfit := [-1,-1]
var pending := []
var train_later := false
var refusal := 0.0
var waypoint := Vector2.ZERO
var next_cross := 29.0
var layers: Array[Sprite2D] = []

func favorite_dish() -> int:
	var index := ["Pip","Juna","Lio","Miri"].find(display_name)
	return index%3 if index >= 0 else display_name.hash()%3

func learn(index: int, source: String, amount: float) -> void:
	if not practice_log.has(index) and is_inside_tree() and get_parent().is_node_ready():
		get_parent().diary.lesson(display_name,index,source)
	var record: Dictionary = practice_log.get(index,{"level":0.0,"source":source,"idle":0.0})
	record.level = minf(5,record.level+amount)
	record.idle = 0.0
	practice_log[index] = record

func practice(index: int) -> float:
	return practice_log[index].level if practice_log.has(index) else 0.0

func confidence(index: int) -> String:
	var level := practice(index)
	if level >= 3: return "Vertraut"
	if level >= 1: return "Geübt"
	if level >= 0.5: return "Gesehen"
	return "Aus der Übung" if level > 0 else "Unbekannt"

func fade(dt: float) -> void:
	refusal = maxf(0,refusal-dt)
	for record in practice_log.values():
		record.idle += dt
		if record.idle > 180:
			record.level = maxf(0.2,record.level-dt/120.0)

func dress() -> void:
	for i in 2:
		var sprite := layers[i]
		sprite.visible = outfit[i] >= 0 and frame != 8
		if not sprite.visible: continue
		sprite.region_rect = Household.cell(outfit[i])
		var y := 0.90 if i == 0 else 0.30
		if frame in [6,7]: y -= 0.085
		var offset := Vector2(facing*(0.01 if i == 0 else 0.09),-y)
		sprite.position = (offset*dance_scale).rotated(dance_turn)*height+Vector2(dance_shift,-lift)
		sprite.rotation = dance_turn
		sprite.scale = Vector2(facing,1)*dance_scale*height*(0.55 if i == 0 else 0.32)/307


func configure_member(who: String, pair: Array, custom := false) -> void:
	genes = pair
	display_name = who
	chestnut = genes[0] == "kk"
	var gold: bool = genes[1] == "gg"
	atlas = PIP if chestnut else LIO
	material.set_shader_parameter("cutoff",0.12 if chestnut else 0.54)
	material.set_shader_parameter("leaves",int(gold)-int(chestnut))
	if custom:
		custom_member = true
		hygiene = 0.35+0.15*(who.hash()%5)
		story = "Ich bin im Nest geschlüpft und lerne gern von meiner Familie." if child else "Ich entdecke gern Neues. Was zeigst du mir heute?"
		return
	if who == "Miri":
		hygiene = 1.0
		stature = 305
		curiosity = 0.73
		playfulness = 0.57
		sociability = 0.98
		hunger = 0.25
		affection = 0.36
		story = "Ich bin Pips Mama. Ich kenne jedes Blatt im Garten und kuschle gern."
	elif who == "Juna":
		stature = 207
		curiosity = 0.9
		playfulness = 0.81
		sociability = 0.7
		story = "Ich bin Pips kleine Schwester. Ich mag Sprünge und trage eine Blüte."
		fitness = 0.42
		affection = 0.68
		# A small flower distinguishes Juna even when she has Pip's colours.
		var flower := Sprite2D.new()
		flower.texture = preload("res://art/family.png")
		flower.region_enabled = true
		flower.region_rect = Rect2(837,420,411,400)
		flower.name = "Flower"
		flower.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(flower)

func favorite() -> String:
	if likes.max() == 0:
		if not custom_member and display_name == "Miri":
			return "Kuscheln"
		if not custom_member and display_name == "Juna":
			return "Hüpftraining"
		return "Falter jagen" if child else "Trommeln"
	return ["Erdbeeren", "Nickerchen", "Falter jagen", "Streicheln", "Sport"][likes.find(likes.max())]

func traits() -> String:
	if not custom_member and display_name == "Miri":
		return "Gesellig und fürsorglich"
	if not custom_member and display_name == "Juna":
		return "Neugierig und sportlich"
	return "Verspielt und anhänglich" if child else "Neugierig und musikalisch"

func save_to(data: ConfigFile) -> void:
	data.set_value(display_name,"lived",lived)
	data.set_value(display_name,"gift",[gift,delivery,cooldown])
	data.set_value("friendship",display_name,hearts)
	data.set_value(display_name,"needs",levels())
	data.set_value(display_name,"skills",skills)
	data.set_value(display_name,"likes",likes)
	data.set_value(display_name,"workouts",workouts)
	data.set_value(display_name,"room",room)
	data.set_value(display_name,"practice",practice_log)
	data.set_value(display_name,"outfit",outfit)
	data.set_value(display_name,"feelings",[hygiene,frustration,angry])

func load_from(data: ConfigFile) -> void:
	var present: Array = data.get_value(display_name,"gift",[-1,0,0])
	gift = present[0]
	delivery = present[1]
	cooldown = present[2]
	hearts = maxi(0,int(data.get_value("friendship",display_name,0)))
	var values: Array = data.get_value(display_name,"needs",levels())
	room = clampi(data.get_value(display_name,"room",0),0,3)
	workouts = data.get_value(display_name,"workouts",0)
	if values.size() == 5:
		fitness = clampf(values[4],0,1)
	if values.size() >= 4:
		hunger = clampf(1-values[0],0,1)
		energy = clampf(values[1],0,1)
		joy = clampf(values[2],0,1)
		affection = clampf(values[3],0,1)
	likes = data.get_value(display_name,"likes",likes)
	if likes.size() == 4:
		likes.append(0)
	skills = data.get_value(display_name,"skills",{})
	var feelings: Array = data.get_value(display_name,"feelings",[hygiene,0,0])
	hygiene = feelings[0]
	frustration = feelings[1]
	angry = feelings[2]
	refusal = angry
	outfit = data.get_value(display_name,"outfit",outfit)
	practice_log = data.get_value(display_name,"practice",{})
	for lesson in skills:
		if not practice_log.has(lesson):
			learn(lesson,skills[lesson].source,0.65+skills[lesson].count)
	if workouts > 0 and not practice_log.has(2): learn(2,"Dir",workouts)

# All meters read in the same direction. Full means satisfied.
func levels() -> Array[float]:
	return [1.0 - hunger, energy, joy, affection, fitness]

func wish() -> int:
	if care >= 0 or mood in [Mood.SNACK,Mood.SLEEP]:
		return -1
	var values := levels()
	if not fit_to_train():
		values[Need.SPORT] = 1.0
	var weakest := values.find(values.min())
	return weakest if values[weakest] < 0.5 else -1

func activity() -> String:
	if moving:
		return "Unterwegs"
	if care == Need.LOVE:
		return "Genießt die Nähe"
	return ["Schaut sich um","Winkt","Knabbert","Schläft","Trommelt","Spielt","Schnuppert","Trainiert"][mood]

func fit_to_train() -> bool:
	return energy >= 0.32 and hunger < 0.83 and mood not in [Mood.SLEEP,Mood.SNACK,Mood.TRAIN]

func available(need: int) -> bool:
	if get_parent().swing.busy(self) and self != get_parent().swing.worker: return false
	if (expression >= 0 and get_parent().house.busy(self)) or mood == Mood.TRAIN or (need == Need.SPORT and not fit_to_train()):
		return false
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
		Need.SPORT: start(Mood.TRAIN,scene.garden(self),5.0)
	return true

func finish_care() -> void:
	var done := care
	likes[done] += 1
	match done:
		Need.FOOD: hunger = 0.0
		Need.REST: energy = 1.0
		Need.PLAY: joy = 1.0
		Need.LOVE: affection = 1.0
		Need.SPORT: fitness = 1.0
	care = -1
	reward_time = 2.1
	last_reward = fulfilled
	if fulfilled:
		hearts += 1
	start(Mood.WATCH, position, 2.1)
	cared.emit(self,done,fulfilled)


func setup(is_child: bool, other) -> void:
	for i in 2:
		var sprite := Sprite2D.new()
		sprite.texture = Household.ART
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sprite.region_enabled = true
		sprite.visible = false
		layers.append(sprite)
		add_child(sprite)
	child = is_child
	hygiene = 0.3 if child else 0.74
	chestnut = child
	stature = 238 if child else 328
	next_trip = 74.0 if child else 99.0
	curiosity = 0.65 if child else 0.93
	playfulness = 0.94 if child else 0.45
	sociability = 0.86 if child else 0.54
	partner = other
	side = 1.0 if child else -1.0
	facing = -side
	atlas = PIP if child else LIO
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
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
	if action == Mood.TRAIN: train_later = false
	waypoint = Vector2.ZERO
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
	if energy < 0.16 or (scene.daylight.night > 0.7 and energy < 0.48 and hunger < 0.8):
		start(Mood.SLEEP, home, randf_range(17,26) if scene.daylight.night > 0.7 else randf_range(9,14))
	elif hunger > 0.93 and (partner == null or partner.mood != Mood.SNACK):
		start(Mood.SNACK, scene.picnic(self), randf_range(4.0, 6.0))
	elif stage == 3 and energy < 0.35:
		start(Mood.SLEEP,home,18.0)
	elif train_later and energy < 0.32:
		start(Mood.SLEEP, home, 6.0)
	elif train_later and hunger >= 0.83:
		start(Mood.SNACK, scene.picnic(self), 4.0)
	elif train_later:
		# The previous nap or snack has ended. Both needs were checked above.
		start(Mood.TRAIN,scene.garden(self),5.0)
	elif scene.time > next_cross and scene.cross_floor(self):
		return
	elif fitness < 0.29 + 0.03*practice(2) and fit_to_train():
		start(Mood.TRAIN,scene.garden(self),5.0)
	elif affection < 0.08 + 0.08*sociability:
		start(Mood.WAVE, scene.instrument(self), 2.5)
	elif joy < 0.16:
		start(Mood.CHASE, scene.garden(self), 3.5)
	elif scene.rituals.performer != null:
		start(Mood.WATCH,position,1.8)
	elif invited:
		invited = false
		start(Mood.DRUM, scene.instrument(self), 3.2)
	elif mood == Mood.WATCH and scene.time < 4.0 and skills.is_empty():
		start(Mood.WAVE if child else Mood.DRUM, scene.instrument(self), 3.4)
	elif mood != Mood.WATCH and randf() < (0.72 if scene.daylight.night > 0.65 else 0.42):
		start(Mood.WATCH,position,randf_range(4,8))
	elif mood != Mood.CHASE and randf() < playfulness*0.45 + minf(likes[Need.PLAY]*0.02,0.15):
		start(Mood.CHASE, scene.garden(self), randf_range(2.4,4.0))
	elif mood != Mood.DRUM and randf() < curiosity*0.54:
		start(Mood.DRUM, scene.instrument(self), 3.5)
	elif mood != Mood.WAVE and randf() < 0.18 + sociability*0.4:
		start(Mood.WAVE, scene.instrument(self), 2.2)
	elif mood == Mood.EXPLORE:
		start(Mood.WATCH, position, randf_range(4,7))
	else:
		start(Mood.EXPLORE, home.lerp(scene.instrument(self), randf_range(0.0,0.65)), 2.4)

func react() -> void:
	if expression < 0 and care == -1 and not moving and mood in [Mood.WATCH,Mood.EXPLORE,Mood.CHASE]:
		answer = randf_range(0.32,0.66)

func update_life(dt: float, scene) -> void:
	drip = maxf(0,drip-dt)
	fade(dt)
	angry = maxf(0,angry-dt)
	var dirty := bothered(scene.house.cleanliness(room))
	var annoyed := dirty and mood != Mood.SLEEP and care < 0
	frustration = clampf(frustration+dt*(0.045*hygiene if annoyed else -0.105),0,1)
	look_time = maxf(0,look_time-dt)
	since_hit += dt
	next_blink -= dt
	if next_blink < -0.17:
		next_blink = randf_range(2.2,5.1)
	reward_time = maxf(0,reward_time-dt)
	# Slow passive needs without stretching touch responses, lessons or animations.
	var elapsed := dt*0.4
	hunger = minf(1, hunger + elapsed * (0.016 if child else 0.012))
	fitness = maxf(0,fitness - elapsed*0.006)
	energy = maxf(0, energy - elapsed * (0.022 - 0.008*fitness if moving else 0.011))
	joy = maxf(0, joy - elapsed * ((0.023 if child else 0.018)+(100-scene.house.cleanliness(room))*0.00028*hygiene))
	affection = maxf(0, affection - elapsed * (0.006+0.009*sociability))
	if answer > 0:
		answer -= dt
		if answer <= 0 and not moving and mood in [Mood.WATCH,Mood.EXPLORE,Mood.CHASE]:
			start(Mood.WAVE, position, 1.65)
	lift = 0.0
	dance_shift = 0
	dance_turn = 0
	dance_scale = Vector2.ONE
	if moving:
		var step_time := 0.34 if child else (0.53 if stage == 3 else 0.41)
		var distance := height * (0.44 if energy < 0.23 or hunger > 0.85 else 0.56)
		step += dt / step_time
		var target := waypoint if waypoint != Vector2.ZERO else destination
		position = position.move_toward(target, distance * dt / step_time)
		if position == waypoint: waypoint = Vector2.ZERO
		var phase := fmod(step, 1.0)
		var flight := clampf((phase - 0.16) / 0.68, 0, 1)
		lift = 4.0 * flight * (1.0-flight) * height * (0.099 if child else 0.071)
		frame = 4 if phase > 0.25 and phase < 0.75 else (3 if roundi(step)%2 == 0 else 5)
		if position == destination and waypoint == Vector2.ZERO:
			moving = false
			facing = -side if mood != Mood.SNACK else signf(scene.basket.x - position.x)
	else:
		age += dt
		remaining -= dt
		frame = 1 if next_blink <= 0 else 0
		match mood:
			Mood.SLEEP:
				frame = 8
				energy = minf(1, energy + dt * (0.18 if care >= 0 else 0.12) * (1.3 if scene.decor[0] else 1.0))
			Mood.SNACK:
				frame = 7
				if age <= dt:
					var meal := favorite_dish()
					if scene.house.pantry[meal] == 0: meal = scene.house.pantry.find(scene.house.pantry.max())
					scene.house.serve(self,meal)
					scene.house.mess(room,2)
				hunger = maxf(0, hunger - dt * 0.27)
				lift = height * 0.013 * maxf(0,sin(age*12))
			Mood.DRUM:
				joy = minf(1,joy+dt*0.047)
				var strikes := [0.42, 0.89, 1.85, 2.58]
				if beat < strikes.size() and age >= strikes[beat]:
					beat += 1
					since_hit = 0.0
					tap.emit()
					if beat == 1 and not invited and partner != null:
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
			Mood.TRAIN:
				# Five jumps with a short crouch and landing between flights.
				var phase := clampf((fmod(age,1.0)-0.18)/0.64,0,1)
				frame = 4 if phase > 0 and phase < 1 else 6
				lift = height*0.26*4*phase*(1-phase)
				energy = maxf(0,energy-dt*0.032)
				hunger = minf(1,hunger+dt*0.016)
				joy = minf(1,joy+dt*0.05)
				fitness = minf(1,fitness+dt*(0.19 if room == 2 else 0.15))
				if remaining <= 0:
					workouts += 1
					learn(2,"Dir" if care == Need.SPORT else display_name,1)
			Mood.EXPLORE:
				if age < 1.45:
					frame = 6
		if care == Need.LOVE:
			frame = 9 if age < 0.4 else 1
			affection = minf(1,affection+dt*0.45)
			lift = height * 0.024 * pow(sin(age*4),2)
		if frame == 0 and mood == Mood.WATCH and age < 0.9:
			frame = 9
		if frame == 8 and age < 1.15:
			frame = 10
		if mood == Mood.WATCH and care == -1 and look_time > 0:
			frame = 9
		if expression >= 0:
			frame = expression
		if expression < 0 and care < 0 and feeling() >= 0 and mood in [Mood.WATCH,Mood.EXPLORE,Mood.WAVE,Mood.DRUM]:
			if mood != Mood.DRUM or age < 0.5 or angry > 0:
				frame = 12+feeling()
				if frame == 14: lift = height*0.035*maxf(0,sin(age*12))
		if scene.rituals.performer == self:
			var song = scene.rituals
			if song.beat > 0 and song.note_age < 0.38:
				if song.kind == 0:
					frame = 6
					since_hit = song.note_age
				else:
					dance(song.last_note,minf(1,song.note_age/0.35))
			else:
				frame = 11 if song.beat == 0 else 0
		if remaining <= 0 and expression < 0:
			if care >= 0:
				finish_care()
			else:
				choose(scene)
	queue_redraw()

# Steps return to the same footprint even at the shortest beat interval.
func dance(move: int, phase: float) -> void:
	var pulse := sin(PI*phase)
	frame = preload("res://rituals.gd").POSES[move]
	match move:
		0: lift = pulse*height*0.19
		1: dance_turn = 0.13*sin(TAU*phase)*facing
		2,3:
			dance_shift = (-1 if move == 2 else 1)*pulse*height*0.24
			dance_turn = dance_shift/height*0.55
			lift = pulse*height*0.06
		4: dance_scale = Vector2(1+0.12*pulse,1-0.29*pulse)
		5:
			dance_scale.x = cos(TAU*phase)
			lift = pulse*height*0.09
		6:
			dance_turn = 0.29*pulse*facing
			dance_scale.y = 1-0.11*pulse
		7:
			lift = pulse*height*0.32
			dance_turn = -0.23*pulse*facing

func _draw() -> void:
	dress()
	var id := int(chestnut)
	if has_node("Flower"):
		var flower: Sprite2D = $Flower
		var point := Vector2(-0.15,-0.83)
		if frame == 8:
			point = Vector2(0.13,-0.57)
		elif frame == 6 or frame == 7:
			point.y = -0.75
		flower.position = (Vector2(point.x*facing,point.y)*dance_scale).rotated(dance_turn)*height + Vector2(dance_shift,-lift)
		flower.rotation = dance_turn
		flower.scale = dance_scale*height*0.00059
	if frame >= 12:
		var src := Rect2((frame-12)*418+3,418*id+2,412,404)
		var d := height*1.04
		draw_set_transform(Vector2(0,-lift),0,Vector2(facing,1))
		draw_texture_rect_region(Stories,Rect2(-d*0.5,-d,d,d),src)
		return
	if frame >= 9:
		var cell := Rect2((frame-9)*418,418*id,418,407)
		var k := height/395
		draw_set_transform(Vector2(0,-lift),0.018*sin(age*4)*facing,Vector2(facing,1))
		draw_texture_rect_region(EXPRESSIONS,Rect2(Vector2(-209,-401)*k,cell.size*k),cell)
		return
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
	if drip > 0:
		var drop := Vector2(0.24*facing,-0.83-maxf(0,drip-0.8)*0.68)*height
		if drip > 0.8:
			draw_circle(drop,height*0.036,Color("79dcff"))
			draw_circle(drop-Vector2.ONE*height*0.012,height*0.013,Color.WHITE)
		else:
			lean += 0.18*drip*sin(22*drip)
	if frame == 6 and (mood == Mood.DRUM or expression >= 0):
		lean += -0.10 + 0.13 * exp(-since_hit * 10)
	if frame == 2:
		lean += sin(age*8.0) * 0.034
	draw_set_transform(Vector2(dance_shift,-lift),lean*facing+dance_turn,Vector2(facing,1)*dance_scale)
	draw_texture_rect_region(atlas,Rect2(-pivot*unit,src.size*unit),src)
