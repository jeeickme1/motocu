extends Node2D

const Lumi = preload("res://moosflaum.gd")
const LANDSCAPE = preload("res://art/veranda.png")
const PORTRAIT = preload("res://art/portrait.png")
const BLANKET = preload("res://art/blanket.png")
const PROPS = preload("res://art/objects.png")
const Controls = preload("res://controls.gd")
const Sounds = preload("res://sounds.gd")

var time := 0.0
var daylight := preload("res://daylight.gd").new()
var size := Vector2.ZERO
var tall := false
signal return_home
const Slots = preload("res://slots.gd")
const Diary = preload("res://diary.gd")
var diary := Diary.new()
var swing := preload("res://swing.gd").new()
const Workshop = preload("res://workshop.gd")
var life := preload("res://life.gd").new()
var lio: Lumi
var pip: Lumi
var residents: Array = []
const Family = preload("res://family.gd")
var family := Family.new()
var pair := []

func member(who: String):
	for animal in residents:
		if animal.display_name == who:
			return animal
	return null

func add_resident(animal, load_saved: bool) -> void:
	add_child(animal)
	if load_saved:
		animal.load_from(saved_game)
	life.join(animal,saved_game,load_saved)
	animal.cared.connect(remember)
	animal.tap.connect(strike.bind(animal))
	animal.greeting.connect(greet.bind(animal))
	if swing.route.get("who","") == animal.display_name:
		swing.courier = animal
		residents.append(animal)
		return
	if not space(animal.room):
		for place in PLACES.size():
			if space(place):
				animal.room = place
				break
	place_actor(animal,animal.room)
	residents.append(animal)

func place_actor(animal,place: int) -> void:
	var present := occupants(place)
	animal.room = place
	if not present.is_empty():
		animal.side = -present[0].side
	animal.facing = -animal.side

func add_relative(record: Dictionary, load_saved: bool):
	var animal := Lumi.new()
	animal.setup(not record.get("adult",false),null)
	animal.room = 0 if animal.child else 2
	animal.configure_member(record.who,record.genes,true)
	if pip == null and animal.child: pip = animal
	animal.next_trip = time+75
	add_resident(animal,load_saved)
	if not load_saved:
		animal.height = animal.stature*unit
		animal.position = home(animal)
		animal.start(Lumi.Mood.WATCH,animal.position,2.0)
		refresh_rooms()
	return animal

func new_member(who: String, load_saved: bool) -> void:
	var animal := Lumi.new()
	animal.setup(who == "Juna",null)
	animal.room = 2 if who == "Miri" else 1
	animal.configure_member(who,family.genes[who])
	animal.next_trip = time + (90 if who == "Miri" else 70)
	add_resident(animal,load_saved)
	if not load_saved:
		animal.height = animal.stature*unit
		animal.position = home(animal)
		animal.start(Lumi.Mood.WATCH,instrument(animal),2.5)
		visit(animal.room)
		controls.open_profile(null)
		diary.note(who+(" ist eingezogen." if who == "Miri" else " ist aus der Kapsel geschlüpft."))
		controls.show_message("Willkommen, " + who + "!",5,4.0)
		save_game()

func grow_family() -> void:
	if not family.invited:
		family.invited = true
		new_member("Miri",false)
	elif not family.growing() and not family.born:
		if berries < 1:
			visit(2)
			controls.open_profile(null)
			controls.show_message("Ernte eine Beere für die Kapsel",2)
		elif family.start_seed():
			berries -= 1
			visit(1)
			controls.open_profile(null)
			controls.show_message("Die Samenkapsel wächst",7)
			save_game()
	elif family.growing():
		if family.progress >= Family.GROW_TIME:
			family.born = true
			new_member("Juna",false)
		else:
			visit(1)
			controls.open_profile(null)
			controls.show_message("Pflege Lio oder Miri zum Wachsen",7)

const ROOMS := preload("res://art/rooms.png")
const PLACES := ["Veranda","Baumstube","Garten","Lichtung"]
const GLADE = preload("res://art/glade.png")
const Household = preload("res://household.gd")
var house := Household.new()
var previous := 1
var furniture := Node2D.new()
var rear := Node2D.new()
var fruit := Node2D.new()
var room := 0
var berries := 0
var growth := 1.0
var expanded := false
var bowl := Vector2.ZERO
var basket := Vector2.ZERO
var unit := 1.0
var hit := 10.0
var rain := 0.0
var rituals := preload("res://rituals.gd").new()
var weather := 1
var next_weather := 120.0
var next_save := 10.0
var decor := [false,false]
const COSTS := [1,3]
var cuddling := false
var hug_time := 0.0
var hugs := 0
var next_hug := 30.0
var frozen := false
var controls := Controls.new()
var sounds := Sounds.new()
var front := Node2D.new()
var light := GradientTexture2D.new()
var next_call := 28.0
var butterfly := Vector2.ZERO
var saved_game := ConfigFile.new()
var save_path := "user://friendship.cfg"

func total_hearts() -> int:
	var result := 0
	for past in diary.departed.values(): result += past.hearts
	for animal in residents:
		result += animal.hearts
	return result

func occupants(place: int) -> Array:
	return residents.filter(func(a): return a.room == place and a != swing.courier)

func space(place: int) -> bool:
	var reserved := 1 if place == 0 and not swing.route.is_empty() else 0
	return occupants(place).size()+reserved < 2

func here() -> Array:
	return occupants(room)

func refresh_rooms() -> void:
	for animal in residents:
		animal.visible = animal.room == room and not (painted_hug() and animal in pair)
		animal.partner = null
		for other in residents:
			if animal != other and animal.room == other.room and animal != swing.courier and other != swing.courier:
				animal.partner = other
	queue_redraw()
	front.queue_redraw()
	furniture.queue_redraw()
	rear.queue_redraw()
	if daylight.is_node_ready() and size.y > 0: daylight.layout()
	fruit.queue_redraw()

func visit(place: int) -> void:
	if room != place:
		previous = room
	room = place
	hit = 10
	refresh_rooms()

func can_enter(actor,place: int) -> bool:
	return actor.room != place and space(place)

func companion(actor):
	var best = null
	for other in residents:
		if other == actor or other == swing.courier:
			continue
		if best == null or family.close_to(actor,other) > family.close_to(actor,best):
			best = other
	return best

func travel(actor) -> void:
	if actor.angry > 0 or not actor.pending.is_empty() or time < actor.next_trip or actor.care >= 0 or actor.expression >= 0 or actor.moving or actor.praise_time > 0:
		return
	if actor.mood in [Lumi.Mood.TRAIN,Lumi.Mood.SLEEP,Lumi.Mood.SNACK]:
		return
	actor.next_trip = time + randf_range(75,115)
	var target := 2 if actor.fitness < 0.6 or actor.hunger > 0.6 else 0
	if actor.room == 0 and actor.energy > 0.55 and actor.hunger < 0.55:
		target = 3
	if actor.energy < 0.45:
		target = 1
	elif actor.affection < 0.38:
		var friend = companion(actor)
		if friend == null or actor.partner == friend:
			return
		target = friend.room
	if not can_enter(actor,target):
		for offset in range(1,PLACES.size()):
			target = (actor.room+offset)%PLACES.size()
			if can_enter(actor,target): break
	if not can_enter(actor,target):
		return
	arrive(actor,target)

func call_for_help() -> String:
	for actor in residents:
		if can_enter(actor,room) and house.free_to_help(actor) and actor.energy > 0.32 and actor.hunger < 0.8 and actor.pending.is_empty() and actor.refusal <= 0:
			actor.next_trip = time+75
			arrive(actor,room)
			return actor.display_name+" kommt zum Zuschauen"
	return "Gerade hat niemand Zeit"

func arrive(actor, target: int) -> void:
	var before: int = actor.room
	place_actor(actor,target)
	actor.pending = []
	actor.answer = -1
	actor.invited = false
	actor.position = home(actor)
	actor.start(Lumi.Mood.WATCH,instrument(actor),1.6)
	if before == room:
		controls.show_message(actor.display_name+" geht zur "+PLACES[target] if target != 2 else actor.display_name+" geht in den Garten",7)
	refresh_rooms()
	save_game()

func tend() -> void:
	if room != 2:
		return
	if growth >= 1:
		berries += 1
		diary.milestone("garden","Erste Erdbeerernte")
		growth = 0
		house.mess(2,0)
		controls.show_message("Ernte  +1  ·  Vorrat  %d" % berries,2)
	elif growth <= 0:
		growth = 0.01
		controls.show_message("Die Erdbeeren wachsen",7)
	else:
		return
	save_game()

func expand_garden() -> void:
	if not expanded and berries >= 2:
		berries -= 2
		expanded = true
		save_game()
		queue_redraw()

func save_game() -> Error:
	diary.save(saved_game)
	life.save(saved_game)
	swing.save(saved_game)
	house.save(saved_game)
	family.save(saved_game)
	saved_game.set_value("home","previous",previous)
	for animal in residents:
		animal.save_to(saved_game)
	saved_game.set_value("home","difficulty",rituals.difficulty)
	saved_game.set_value("home","garden",[berries,growth,expanded])
	saved_game.set_value("home","room",room)
	saved_game.set_value("home","decor",decor)
	saved_game.set_value("home","hugs",hugs)
	saved_game.set_value("home","sound",sounds.enabled)
	saved_game.set_value("home","weather",weather)
	saved_game.set_value("home","daytime",daylight.seconds)
	saved_game.set_value("home","weather_left",maxf(0,next_weather-time))
	var result := Slots.write(saved_game,save_path)
	if result != OK:
		push_warning("Der Spielstand konnte nicht gespeichert werden.")
	next_save = time + 10
	return result

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_APPLICATION_FOCUS_OUT] and is_node_ready():
		save_game()

func set_weather(value: int) -> void:
	if value != weather:
		weather = value
		rituals.weather_event = value
	next_weather = time + (120 if value == 1 else 60)

func toggle_decor(i: int) -> void:
	if total_hearts() >= COSTS[i]:
		decor[i] = not decor[i]
		queue_redraw()
		save_game()

func young_pair() -> bool:
	return cuddling and pair.size() == 2 and pair[0].child and pair[1].child

func hug_spot() -> Vector2:
	if young_pair(): return size*Vector2(0.5,0.77)
	return size * Vector2(0.5,0.835 if tall else 0.87)

func can_hug() -> bool:
	var local := here()
	return local.size() == 2 and rituals.performer == null and rituals.ready_to_try(local[0]) and rituals.ready_to_try(local[1])

func painted_hug() -> bool:
	return lio != null and pip != null and pip.display_name == "Pip" and pip.child and diary.founder.is_empty() and cuddling and hug_time > 0 and lio in pair and pip in pair

func begin_hug() -> void:
	if not can_hug():
		return
	pair = here()
	cuddling = true
	hug_time = 0.0
	for animal in pair:
		animal.answer = -1
		animal.expression = 9
		animal.start(Lumi.Mood.WATCH,hug_spot()+Vector2(animal.side*animal.height*0.29,0),12.0)

func update_hug(dt: float) -> void:
	if not cuddling:
		if time > next_hug and can_hug() and minf(here()[0].affection,here()[1].affection) < 0.36:
			begin_hug()
		return
	if pair[0].moving or pair[1].moving:
		return
	hug_time += dt
	for animal in pair:
		animal.expression = 1 if not young_pair() or hug_time < 1.8 else 9
		animal.visible = not painted_hug() and animal.room == room
	if hug_time >= 3.8:
		end_hug(true)

func end_hug(completed: bool) -> void:
	cuddling = false
	next_hug = time + 46
	for animal in pair:
		animal.visible = animal.room == room
		animal.expression = -1
		animal.start(Lumi.Mood.WATCH,instrument(animal),1.6)
		if completed:
			animal.affection = minf(1,animal.affection+0.38)
	if completed:
		hugs += 1
		family.bond(pair[0],pair[1])
		if family.close_to(pair[0],pair[1]) == 1:
			life.record(pair[0],"hug",pair[0].display_name+" und "+pair[1].display_name+" kuscheln zum ersten Mal.",{"other":pair[1].display_name})
		diary.milestone("hug/"+family.key(pair[0],pair[1]),pair[0].display_name+" kuschelt mit "+pair[1].display_name)
		if pair[0].room == room:
			controls.show_message(pair[0].display_name+" und "+pair[1].display_name+" kuscheln",5)
		save_game()
	pair = []

func remember(actor, need: int, fulfilled: bool) -> void:
	if need in [Lumi.Need.LOVE,Lumi.Need.PLAY,Lumi.Need.SPORT]:
		var gift := 0 if actor.room == 2 or need == Lumi.Need.SPORT else 1
		var reason: String = "Nach dem Spielen hat "+actor.display_name+" etwas für dich gemalt."
		if need == Lumi.Need.LOVE: reason = "Nach dem Streicheln malt "+actor.display_name+" dir ein Bild."
		if gift == 0: reason = actor.display_name+" hat dir nach eurer Zeit zusammen Blumen gepflückt."
		life.offer(actor,gift,reason)
	if fulfilled:
		diary.points += 1
	diary.note("Du · "+actor.display_name+" · "+Lumi.ACTIONS[need]+("  +1" if fulfilled else ""))
	if not actor.child and family.nurture(6.0):
		controls.show_message("Die Samenkapsel ist bereit!",7,4.0)
		save_game()
		return
	save_game()
	if fulfilled:
		queue_redraw()
	if actor.room != room:
		return
	controls.feedback(actor,need,fulfilled)
	sounds.play_note(1 if fulfilled else 0)

func offer(need: int, animal) -> bool:
	if animal.angry > 0 and need in [Lumi.Need.SPORT,Lumi.Need.PLAY]:
		controls.open_profile(null)
		controls.show_message(animal.display_name+" möchte kurz Ruhe.",3)
		return false
	if not frozen and need == Lumi.Need.SPORT and animal.care == -1 and animal.mood != Lumi.Mood.TRAIN and not animal.fit_to_train():
		animal.train_later = true
		controls.open_profile(null)
		var food: bool = animal.hunger >= 0.83 or animal.mood == Lumi.Mood.SNACK
		controls.show_message(animal.display_name+(" trainiert nach dem Essen" if food else " trainiert nach dem Schlafen"),2 if food else 3,3)
		return false
	if animal == swing.worker and not frozen:
		swing.stop_work()
	if frozen or not animal.available(need):
		return false
	if cuddling and animal in pair:
		end_hug(false)
	rituals.interrupt(animal)
	if not animal.offer(need,self):
		return false
	controls.open_profile(null)
	controls.show_message(animal.display_name + [" bekommt eine Beere", " kuschelt sich ein", " jagt den Falter", " genießt die Nähe", " trainiert fünf Sprünge"][need],need + 2)
	return true


func _ready() -> void:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.28),Color.TRANSPARENT])
	gradient.offsets = PackedFloat32Array([0.0,0.46,1.0])
	light.gradient = gradient
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5,0.5)
	light.fill_to = Vector2(1.0,0.5)
	add_child(sounds)
	if FileAccess.file_exists(save_path):
		saved_game.load(save_path)
		room = clampi(saved_game.get_value("home","room",0),0,PLACES.size()-1)
		previous = clampi(saved_game.get_value("home","previous",1 if room == 0 else 0),0,PLACES.size()-1)
		rituals.difficulty = clampi(saved_game.get_value("home","difficulty",1),0,2)
		var plot: Array = saved_game.get_value("home","garden",[0,1.0,false])
		berries = plot[0]
		growth = plot[1]
		expanded = plot[2]
		decor = saved_game.get_value("home","decor",decor)
		hugs = saved_game.get_value("home","hugs",0)
		weather = saved_game.get_value("home","weather",1)
		next_weather = saved_game.get_value("home","weather_left",120.0 if weather else 60.0)
		rain = 1-weather
		sounds.enabled = saved_game.get_value("home","sound",false)
	add_child(house)
	add_child(rituals)
	family.restore(saved_game,hugs)
	diary.restore(saved_game)
	life.setup(self,saved_game)
	swing.setup(self,saved_game)
	lio = Lumi.new()
	if diary.founder.is_empty():
		pip = Lumi.new()
		lio.setup(false,pip)
		pip.setup(true,lio)
		if diary.departed.has("Pip"):
			pip.free()
			pip = null
		if diary.departed.has("Lio"):
			lio.free()
			lio = null
		if lio != null: add_resident(lio,true)
		if pip != null: add_resident(pip,true)
		if family.invited and not diary.departed.has("Miri"): new_member("Miri",true)
		if family.born and not diary.departed.has("Juna"): new_member("Juna",true)
	else:
		lio.setup(false,null)
		lio.configure_member(diary.founder,diary.colors,true)
		if diary.departed.has(diary.founder):
			lio.free()
			lio = null
		else:
			add_resident(lio,true)
		if diary.events.is_empty(): diary.note(diary.founder+" gründet ein Zuhause.")
	for record in diary.members:
		if not diary.departed.has(record.who): add_relative(record,true)
	if residents.is_empty(): diary.ensure_egg()
	add_child(rear)
	rear.draw.connect(draw_rear)
	add_child(furniture)
	furniture.draw.connect(draw_furniture)
	add_child(fruit)
	fruit.draw.connect(draw_basket)
	add_child(front)
	front.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	front.draw.connect(draw_front)
	add_child(daylight)
	add_child(controls)
	refresh_rooms()
	resize_stage()
	swing.resume()
	get_viewport().size_changed.connect(resize_stage)

func greet(animal) -> void:
	if animal.partner != null:
		animal.partner.react()

func resize_stage() -> void:
	var screen := get_viewport_rect().size
	if screen.x < 1 or screen.y < 1:
		return
	var old := size
	if old.x > 0 and swing.courier != null: swing.route.x = swing.courier.position.x/old.x
	tall = screen.aspect() < 0.91
	size = Vector2(941.0 * screen.aspect(),941)
	scale = screen / size
	unit = minf(1.0,size.x / 898)
	bowl = size * Vector2(0.5,0.704 if tall else 0.755)
	basket = size * Vector2(0.47,0.9 if tall else 0.914)
	fruit.z_index = roundi(basket.y)
	furniture.z_index = roundi(size.y*0.762)
	rear.z_index = roundi(size.y*0.575)
	front.z_index = roundi(bowl.y)
	for animal in residents:
		animal.height = animal.stature*unit
		if old == Vector2.ZERO:
			animal.position = instrument(animal) + Vector2(animal.side * unit * 52,0)
		else:
			animal.position = fit_actor(animal, animal.position * size / old)
			animal.destination = fit_actor(animal, animal.destination * size / old)
			if animal.waypoint != Vector2.ZERO: animal.waypoint *= size/old
			if animal == swing.courier:
				swing.walk_leg()
				continue
			if animal in swing.riders:
				animal.destination = swing.bench(animal)+Vector2(animal.side*swing.width()*0.24,0)
				continue
			if animal == swing.worker:
				animal.destination = swing.bench(animal)
				if not animal.moving: animal.position = animal.destination
				continue
			if house.busy(animal) and house.jobs[animal.room].worker == animal:
				var job: Dictionary = house.jobs[animal.room]
				animal.destination = work_spot(animal,job.action,job.slot)
				if not animal.moving: animal.position = animal.destination
			animal.queue_redraw()
			if cuddling and animal in pair:
				animal.destination = hug_spot()+Vector2(animal.side*animal.height*0.29,0)
				if not animal.moving:
					animal.position = animal.destination
				continue
			if rituals.performer == animal:
				animal.destination = instrument(animal)
				if not animal.moving:
					animal.position = animal.destination
				continue
			match animal.mood:
				Lumi.Mood.DRUM: animal.destination = instrument(animal)
				Lumi.Mood.SNACK: animal.destination = picnic(animal)
				Lumi.Mood.SLEEP: animal.destination = home(animal)
				Lumi.Mood.TRAIN: animal.destination = garden(animal)
				_: continue
			if not animal.moving:
				animal.position = animal.destination
	# A paused scene also needs the correct depth after rotation.
	for animal in residents:
		animal.z_index = roundi(animal.position.y)
	if not swing.riders.is_empty(): swing.ride(0)
	controls.layout(screen)
	queue_redraw()
	front.queue_redraw()
	furniture.queue_redraw()
	rear.queue_redraw()
	daylight.layout()
	fruit.queue_redraw()

func fit_actor(animal, point: Vector2) -> Vector2:
	var edge: float = animal.height*0.5
	point.x = clampf(point.x,edge,size.x-edge)
	return point

func cross_floor(actor) -> bool:
	var other = actor.partner
	if other != null and (not house.free_to_help(other) or other.moving):
		return false
	var group := [actor]
	if other != null: group.append(other)
	for walker in group:
		walker.side *= -1
		walker.next_cross = time + 35 + (7 if walker.child else 0)
		var lane := 0.92 if walker.side > 0 else 0.635
		var goal := size*Vector2(0.5+walker.side*0.29,lane)
		walker.start(Lumi.Mood.EXPLORE,fit_actor(walker,goal),1.6)
		walker.waypoint = size*Vector2(0.5,lane)
	return true

func kitchen_rect() -> Rect2:
	var feet := station(1,Household.COOK,0)
	return Rect2(feet-Vector2(110,192)*unit,Vector2(220,192)*unit)

func station(place: int, action: int, slot: int) -> Vector2:
	if action == Household.CLEAN_UP:
		return size*Household.FLOOR[house.mess_spots[place][slot]]
	if place == 1 and action == Household.COOK:
		return size*Vector2(0.55,0.615)
	if action == Household.WARM: return nest_position()+Vector2(0,75*unit)
	if place == 0 and slot >= 2 and action in [Household.BUILD,Household.SOW,Household.WATER,Household.HARVEST]:
		return size*Vector2(0.13 if slot == 2 else 0.87,0.575)
	return size*Vector2(0.78 if slot == 1 else 0.22,0.762)

func work_spot(actor, action: int, slot: int) -> Vector2:
	var point := station(actor.room,action,slot)
	# Choose the free side, even when approaching a planter near the railing.
	var side: float = actor.side
	var other = actor.partner
	if other != null and absf(other.position.x-point.x) < actor.height:
		side = -1.0 if other.position.x > point.x else 1.0
	if action in [Household.COOK,Household.CLEAN_UP]:
		if point.x < actor.height: side = 1.0
		elif size.x-point.x < actor.height: side = -1.0
	var offset := 58 if action == Household.COOK else 16
	return fit_actor(actor,point+Vector2(side*actor.height*0.54,offset*unit))

func home(animal) -> Vector2:
	return Vector2(size.x/2 + animal.side*(size.x*0.395 - animal.height*0.43),
		size.y*(0.714 if tall else 0.694))

func garden(animal) -> Vector2:
	return Vector2(size.x/2 + animal.side*(size.x*0.475 - animal.height*0.49),size.y*0.823)

func instrument(animal) -> Vector2:
	return bowl + Vector2(animal.side*(animal.height*0.40 + 44*unit),-12*unit)

func picnic(animal) -> Vector2:
	return basket + Vector2(animal.side*(animal.height*0.44 + 75*unit),-11*unit)

func strike(animal, pitch := -1, melodic := false) -> void:
	if animal != null and animal.room != room:
		return
	hit = 0.0
	if melodic: sounds.play_pitch(pitch)
	else: sounds.play_note(int(animal.child) if pitch < 0 else pitch)

func _process(dt: float) -> void:
	if frozen or controls.modal_open():
		return
	dt = minf(dt,0.1)
	time += dt
	diary.tick(self,dt)
	hit += dt
	if family.nurture(dt):
		save_game()
		controls.show_message("Die Samenkapsel ist bereit!",7,5.0)
	if time >= next_weather:
		set_weather(1-weather)
	rain = move_toward(rain,1.0-weather,dt*0.35)
	daylight.tick(dt)
	if growth < 1 and (growth > 0 or rain > 0.5):
		growth = minf(1,growth+dt/(22.5 if expanded else 45.0))
	if time >= next_save:
		save_game()
	house.tick(dt)
	rituals.tick(dt)
	if not residents.is_empty() and time > next_call and daylight.night < 0.65:
		next_call = time + randf_range(36,65)
		var caller = residents.pick_random()
		caller.invited = true
		sounds.play_note(2)
	for animal in residents:
		animal.update_life(dt,self)
		travel(animal)
		animal.z_index = roundi(animal.position.y)
		animal.scale = Vector2.ONE*lerpf(0.86,1.07,inverse_lerp(size.y*0.63,size.y*0.93,animal.position.y))
	update_hug(dt)
	swing.tick(dt)
	life.tick(dt)
	queue_redraw()
	front.queue_redraw()
	furniture.queue_redraw()
	rear.queue_redraw()
	fruit.queue_redraw()

func glow(where: Vector2, dimensions: Vector2, tint: Color) -> void:
	draw_texture_rect(light,Rect2(where - dimensions/2,dimensions),false,tint)

func shadow(point: Vector2, width: float, intensity: float) -> void:
	glow(point,Vector2(width,width*0.25),Color(0.21,0.075,0.018,intensity))
	glow(point,Vector2(width*0.72,width*0.09),Color(0.22,0.09,0.025,intensity*0.92))

func nest_position() -> Vector2:
	return size*Vector2(0.5,0.52 if tall else 0.54)

func seed_position() -> Vector2:
	return Vector2(kitchen_rect().end.x+100*unit,size.y*0.547)

func _draw() -> void:
	daylight.paint_lights()
	draw_weather()
	# A new spray of flowers grows along the railing for every three wishes.
	var sites := [0.20,0.82,0.36,0.66,0.51]
	for i in (5 if expanded and room == 2 else mini(total_hearts()/3,sites.size())):
		var pos := Vector2(sites[i]*size.x, size.y*(0.466 if tall else 0.486))
		var d := minf(0.17*size.x,123)
		draw_texture_rect_region(Controls.ICONS,Rect2(pos-Vector2.ONE*d*0.5,Vector2.ONE*d),
			Rect2(826,830,425,407))
	if room == 0 and not diary.egg.is_empty():
		var age: float = diary.egg.age
		var point := nest_position()
		var diameter := 190*unit
		glow(point,Vector2.ONE*diameter*1.6,Color(1,0.89,0.43,0.66))
		draw_set_transform(point,(0.035+0.08*age/Diary.DURATION)*sin(age*6)*pow(maxf(0,cos(age*0.55)),6),Vector2.ONE)
		var stage := 2 if age > Diary.DURATION*0.68 else 1
		var nest_art := Diary.ART
		var source := Rect2(418*stage+2,839,414,412)
		if diary.egg.capsule:
			nest_art = Family.ART
			source.position.y = 2
		draw_texture_rect_region(nest_art,Rect2(-Vector2.ONE*diameter/2,Vector2.ONE*diameter),source)
		draw_set_transform(Vector2.ZERO)
	if room == 1 and family.growing():
		var origin := seed_position()
		var index := family.picture("Juna")
		var d := 149*unit
		glow(origin,Vector2.ONE*245*unit,Color(1,0.87,0.3,0.55+0.27*sin(4*time)))
		draw_texture_rect_region(Family.ART,Rect2(origin-Vector2.ONE*d*0.5,Vector2.ONE*d),Rect2(418*index,0,418,403))
	if decor[1]:
		var lantern := size*Vector2(0.76,0.33)
		draw_line(Vector2(lantern.x,0),lantern,Color("684125"),4*unit)
		draw_texture_rect_region(Lumi.EXPRESSIONS,Rect2(lantern-Vector2(74,5)*unit,Vector2(148,148)*unit),Rect2(836,836,418,418))
		glow(lantern+Vector2(0,95)*unit,Vector2.ONE*unit*194,Color(1,0.72,0.17,0.58+0.08*sin(time*4)))
	if decor[0]:
		for animal in here():
			var d: float = animal.height*1.1
			var pos := home(animal)
			shadow(pos,d,0.55)
			draw_texture_rect_region(Lumi.EXPRESSIONS,Rect2(pos-Vector2(0.5,0.38)*d,Vector2(1,0.55)*d),Rect2(433,909,390,302))
	if swing.courier != null and swing.courier.room == room:
		shadow(swing.courier.position,swing.courier.height,0.65)
	for animal in here():
		if animal in swing.riders and swing.ride_time > 0: continue
		shadow(animal.position,animal.height*animal.scale.x*1.14,0.78-animal.lift/animal.height*2.0)
	shadow(bowl,221*unit,0.84)
	shadow(basket,217*unit,0.8)

func draw_basket() -> void:
	Workshop.paint_tools(self)
	if young_pair() and hug_time > 0 and pair[0].room == room:
		var reveal := smoothstep(0.0,0.5,hug_time)*(1-smoothstep(3.1,3.8,hug_time))
		var h: float = maxf(pair[0].height,pair[1].height)
		var d := Vector2(1.95,0.72+0.07*sin(5*hug_time))*h*reveal
		fruit.draw_texture_rect(BLANKET,Rect2(hug_spot()-d*Vector2(0.5,0.86),d),false)
	for kind in Household.MESSES.size():
		if house.dirt[room] & (1 << kind):
			var pos := station(room,Household.CLEAN_UP,kind)
			Household.draw_mess(fruit,kind,pos,126*unit)
	fruit.draw_texture_rect_region(PROPS,Rect2(basket-Vector2(93,143)*unit,Vector2(186,159)*unit),Rect2(654,58,589,504))

func draw_weather() -> void:
	# Different rates keep the motes, drizzle and drifting leaves out of sync.
	for i in 62:
		var cycle := time*0.023 + i*0.762
		var point := Vector2(fposmod(i*0.618+0.029*sin(time*0.6+i)+time*0.012,1),1-fposmod(cycle,1))*size
		var opacity := pow(absf(sin(cycle*PI)),2) * (0.55+0.45*cos(time*1.1+i))
		glow(point,Vector2.ONE*(11+i%6+daylight.night*18),Color(1.0,0.87,0.31,opacity))
		draw_circle(point,1.35,Color(1,1,0.93,opacity))
	if room == 1:
		return
	if rain > 0.01:
		for i in 143:
			var p := Vector2(fposmod(i*0.75487-time*0.09,1),fposmod(time*(0.91+i%7*0.065)+i*0.326,1))*size
			draw_line(p,p+Vector2(-1.6,14),Color(0.91,0.98,1,rain*0.42),1.4,true)
		for i in 17:
			var t := time*1.75+i*0.59
			var p := Vector2(fposmod(sin(floor(t)+i)*45,1),0.63+fposmod(i*0.7841,0.35))*size
			var r := fposmod(t,1.0)
			draw_set_transform(p,0,Vector2(1,0.28))
			draw_arc(Vector2.ZERO,3+14*r,0,TAU,18,Color(1,1,0.94,rain*(1-r)*0.63),1.7,true)
			draw_set_transform(Vector2.ZERO)
	for i in 3:
		var t := fposmod(time*0.052+i*0.53,1.58)
		if t > 1: continue
		var p := Vector2(0.28+i*0.22+0.09*sin(9*t+i)+0.06*t, t*0.81-0.05)*size
		draw_set_transform(p,t*6+i,Vector2(0.63+0.36*sin(21*t),1))
		draw_texture_rect_region(PROPS,Rect2(-17,-17,34,34),Rect2(646,635,590,570),Color(1,1,1,1-smoothstep(0.8,1,t)))
		draw_set_transform(Vector2.ZERO)

func draw_front() -> void:
	var pulse := maxf(0.0,1.0-hit*3.0)
	front.draw_texture_rect_region(PROPS,Rect2(bowl - Vector2(87,110)*unit,Vector2(174,118)*unit),
		Rect2(40,74,589,461))
	if painted_hug() and lio.room == room:
		var d := 356*unit
		front.draw_texture_rect_region(Lumi.EXPRESSIONS,Rect2(hug_spot()-Vector2(0.5,0.94)*d,Vector2.ONE*d),Rect2(0,836,427,418))
	if pulse > 0:
		for i in 9:
			var a := PI*(0.12+0.76*i/8.0)
			var path := Vector2(cos(a)*260*hit,450*hit*hit-sin(a)*hit*(340+i%3*70))
			front.draw_circle(bowl+(Vector2(0,-73)+path)*unit,(3+i%3)*unit,Color(1,1,0.85,pulse))
		front.draw_set_transform(bowl-Vector2(0,74*unit),0,Vector2(1,0.28))
		front.draw_arc(Vector2.ZERO,(27+79*(1-pulse))*unit,0,TAU,42,Color(1,1,0.8,pulse),3*unit,true)
		front.draw_set_transform(Vector2.ZERO)
	var target := Vector2(0.5+0.26*sin(time*0.32),0.34+0.073*sin(time*0.91))*size
	for animal in here():
		if animal.mood == Lumi.Mood.CHASE and not animal.moving:
			var pos: Vector2 = animal.position + Vector2(-animal.side*0.57,-1.11)*animal.height
			target = target.lerp(pos,smoothstep(0,0.75,minf(animal.age,animal.remaining)))
	target.y += cos(time*7)*6
	target.y = maxf(target.y,(controls.daily_button().end.y+20)*controls.factor/scale.y)
	butterfly = target
	front.draw_set_transform(target,0.26*sin(time*4.4),Vector2(0.31+0.69*absf(sin(time*15)),1)*sqrt(unit))
	front.draw_texture_rect_region(PROPS,Rect2(-36,-27,72,54),Rect2(35,706,585,455))
	front.draw_set_transform(Vector2.ZERO)

func prop(layer: Node2D, id: int, feet: Vector2, width: float, tint := Color.WHITE) -> void:
	var d := width*unit
	layer.draw_texture_rect_region(Household.ART,Rect2(feet-Vector2(0.5,0.91)*d,Vector2.ONE*d),Household.cell(id),tint)

func draw_rear() -> void:
	if room == 1 and life.shelf >= 0:
		life.draw_token(rear,life.cards[life.shelf].gift,size*Vector2(0.26,0.49),142*unit)
	if room == 0 and life.flower >= 0:
		life.draw_token(rear,3,size*Vector2(0.79,0.435),130*unit)
	if room == 0:
		for i in range(2,house.beds.size()): draw_bed(rear,i,0.84)
		Workshop.paint_site(self)
	elif room == 1:
		var pos := station(1,Household.COOK,0)
		prop(rear,2,pos,218)
		if house.pantry.max() > 0:
			prop(rear,7 if house.pantry[2] else 6,pos-Vector2(81,1)*unit,85)

func draw_bed(layer: Node2D, i: int, depth: float) -> void:
	var b: Dictionary = house.beds[i]
	if not b.built: return
	var pos := station(0,Household.SOW,i)
	var ripe: bool = b.growth >= 1
	var dry: bool = b.crop >= 0 and b.water <= 0 and not ripe
	var k := unit*depth
	prop(layer,0 if ripe and b.crop == 0 else 1,pos,206*depth,Color("d89b6e") if dry else Color.WHITE)
	if b.crop < 0: return
	if b.crop > 0:
		prop(layer,b.crop+3,pos-Vector2(0,84)*k,(58+69*b.growth)*depth)
	if dry:
		prop(layer,8,pos-Vector2(0,123)*k,78*depth)
	elif not ripe:
		layer.draw_rect(Rect2(pos-Vector2(54,22)*k,Vector2(108,11)*k),Color("67412c"))
		layer.draw_rect(Rect2(pos-Vector2(54,22)*k,Vector2(108*b.growth,11)*k),Color("a3d973"))

func draw_furniture() -> void:
	for i in 2:
		var pos := station(room,Household.SOW,i)
		if room == 0:
			draw_bed(furniture,i,1.0)
		elif room == 3:
			if i == 1:
				pos.x += sin(time*0.8)*50*unit
				pos.y -= 24*unit*maxf(0,sin(time*4))
				prop(furniture,11,pos,175)
			elif house.forage <= 0:
				prop(furniture,10,pos,184)
