extends Node

const ART = preload("res://art/household.png")
const MESS_ART := preload("res://art/messes.png")
const CROPS := ["Beeren","Möhren","Kräuter"]
const RECIPES := ["Obststücke","Beerenmus","Kräutersuppe"]
const INGREDIENTS := ["1 Beere","2 Beeren","1 Möhre + 1 Kraut"]
const STEPS := [["Waschen","Schneiden"],["Waschen","Zerdrücken","Einkochen"],["Waschen","Schneiden","Mischen","Garen"]]
const CLEAN := ["Fegen","Abwaschen","Wegräumen"]
const MESSES := ["Erde und Blätter","Schmutzige Schalen","Krümel und Reste"]
const GARDEN := ["Säen","Gießen","Ernten"]
const SKILLS := ["Regenlied","Sonnentanz","Sport","Anbau","Aufräumen","Obststücke","Beerenmus","Kräutersuppe","Bauen","Schaukeln"]
const BUILD := 0
const SOW := 1
const WATER := 2
const HARVEST := 3
const COOK := 4
const CLEAN_UP := 5
const GATHER := 6
const WARM := 7
const BED_COUNT := 4
const COST := 2
const GROWTH_TIME := 60.0

var scene
var beds := []
var dirt := [0,0,0,0]
# Normalized floor positions stay clear of the basket, the bowl and the beds.
# The kitchen and garden also have two open spaces farther back.
const FLOOR := [Vector2(0.10,0.87),Vector2(0.275,0.83),Vector2(0.67,0.865),
	Vector2(0.89,0.83),Vector2(0.10,0.685),Vector2(0.895,0.685)]
var mess_spots := [{},{},{},{}]
var placement := RandomNumberGenerator.new()
var seeds := [1,1,1]
var wood := 2
var carrots := 0
var herbs := 0
var pantry := [0,0,0]
var forage := 0.0
var jobs := {}
var next_try := 12.0
var last_gardener := ""

static func cell(index: int) -> Rect2:
	return Rect2(313.5*(index%4)+3,313.5*(index/4)+3,307,307)

func _ready() -> void:
	scene = get_parent()
	for key in ["beds","dirt","mess_spots","seeds","wood","carrots","herbs","pantry","forage"]:
		set(key,scene.saved_game.get_value("household",key,get(key)))

	# Older families saved only the dirty flags. Place each active type once.
	for place in dirt.size():
		for kind in MESSES.size():
			if dirt[place] & (1 << kind) and not mess_spots[place].has(kind):
				place_mess(place,kind)

	# Keep both beds from 0.8.0 and add independent construction sites.
	while beds.size() < BED_COUNT:
		beds.append({"built":false,"crop":-1,"water":0.0,"growth":0.0})

func save(data: ConfigFile) -> void:
	for key in ["beds","dirt","mess_spots","seeds","wood","carrots","herbs","pantry","forage"]:
		data.set_value("household",key,get(key))

static func draw_mess(layer: Node2D, kind: int, center: Vector2, width: float) -> void:
	var cell_width := MESS_ART.get_width()/3.0
	var src := Rect2(kind*cell_width,0,cell_width,MESS_ART.get_height())
	layer.draw_texture_rect_region(MESS_ART,Rect2(center-Vector2.ONE*width/2,Vector2.ONE*width),src)

func place_mess(place: int, kind: int) -> void:
	var spots: Dictionary = mess_spots[place]
	var free := range(FLOOR.size() if place in [1,2] else 4)
	# Keep the last spot after cleaning so the next spill moves elsewhere.
	for other in spots:
		if other == kind or dirt[place] & (1 << other):
			free.erase(spots[other])
	spots[kind] = free[placement.randi_range(0,free.size()-1)]

func mess(place: int, kind: int) -> void:
	if dirt[place] & (1 << kind): return
	place_mess(place,kind)
	dirt[place] |= 1 << kind

func first_mess(place: int) -> int:
	for kind in MESSES.size():
		if dirt[place] & (1 << kind): return kind
	return -1

func cleanliness(place: int) -> int:
	var value := 100
	for i in 3:
		if dirt[place] & (1 << i):
			value -= [30,40,30][i]
	return value

func bed_action(i: int) -> int:
	var b: Dictionary = beds[i]
	if not b.built: return BUILD
	if b.crop < 0: return SOW
	if b.growth >= 1: return HARVEST
	return WATER if b.water <= 0 else -1

func enough(recipe: int) -> bool:
	return carrots > 0 and herbs > 0 if recipe == 2 else scene.berries > recipe

func problem(place: int, action: int, slot: int, crop: int) -> String:
	if jobs.has(place) and action != BUILD: return "Hier wird gerade gearbeitet"
	match action:
		BUILD,SOW,WATER,HARVEST:
			if slot < 0 or slot >= beds.size(): return "Kein freier Platz"
			if action == BUILD and beds[slot].built: return "Dieses Beet steht schon"
			if place != 0 or bed_action(slot) != action: return "Das Beet wächst noch"
			if action == BUILD and wood < COST: return "Holz findest du auf der Lichtung"
			if action == SOW and seeds[crop] == 0: return "Auf der Lichtung gibt es Samen"
		COOK:
			if place != 1 or not enough(slot): return "Es fehlt noch " + INGREDIENTS[slot]
		CLEAN_UP:
			if not dirt[place] & (1 << slot): return "Schon sauber"
		WARM:
			if place != 0 or scene.diary.egg.is_empty(): return "Das Nest ist leer"
		GATHER:
			if place != 3 or forage > 0: return "Das Eichhörnchen sucht noch"
		_: return "Warte, bis die Pflanze reif ist"
	return ""

func skill(action: int, slot: int) -> int:
	if action == COOK: return 5+slot
	if action == CLEAN_UP: return 4
	return 3

func free_to_help(actor) -> bool:
	return actor.expression < 0 and scene.rituals.can_watch(actor) and actor.praise_time <= 0

func request(actor, action: int, slot: int, crop: int) -> String:
	var place: int = actor.room
	var reason := problem(place,action,slot,crop)
	var who: String = actor.display_name
	if reason != "": return reason
	if actor.refusal > 0 or actor.angry > 0 or actor.frustration > 0.62 and action != CLEAN_UP:
		actor.push_back()
		actor.refusal = maxf(4,actor.refusal)
		return who+" braucht noch Zeit"
	if not actor.pending.is_empty(): return who+" denkt noch darüber nach"
	var index := skill(action,slot)
	if actor.practice(index) == 0:
		return who+" möchte erst zuschauen"
	if not free_to_help(actor) or actor.energy < 0.32 or actor.hunger > 0.8:
		actor.pending = [place,action,slot,crop]
		if free_to_help(actor):
			if actor.energy < 0.32: actor.start(actor.Mood.SLEEP,scene.home(actor),6.0)
			elif actor.hunger > 0.8: actor.start(actor.Mood.SNACK,scene.picnic(actor),4.0)
		if actor.energy < 0.32: return who+" hilft nach dem Schlafen"
		if actor.hunger > 0.8: return who+" hilft nach dem Essen"
		return who+" macht erst noch fertig"
	var interest: float = actor.sociability if action == CLEAN_UP else actor.curiosity
	if action == COOK and slot == actor.favorite_dish(): interest = 1.0
	if randf() > minf(0.98,0.44+interest*0.32+actor.practice(index)*0.07):
		actor.push_back()
		actor.refusal = 12
		actor.look_time = 1.2
		return who+" möchte lieber spielen"
	return start(place,action,slot,crop,actor)

func start(place: int, action: int, slot: int, crop := 0, worker = null) -> String:
	var reason := problem(place,action,slot,crop)
	if reason != "": return reason
	if action == BUILD:
		var first: bool = not scene.diary.rewards.has("build")
		scene.diary.milestone("build","Erstes Hochbeet gebaut")
		wood -= COST
		beds[slot].built = true
		if scene.save_game() != OK:
			beds[slot].built = false
			wood += COST
			if first:
				scene.diary.points -= 1
				scene.diary.rewards.erase("build")
				scene.diary.events.pop_front()
			return "Bau konnte nicht gespeichert werden"
		scene.refresh_rooms()
		return "Hochbeet gebaut · Wähle die Saat"
	if action == GATHER:
		wood += 2
		for i in 3: seeds[i] += 1
		forage = 45
		scene.save_game()
		return "Gefunden!  2 Holz und 3 Samen"
	var watchers := []
	for actor in scene.occupants(place):
		# Routine care leaves experienced bystanders free for other activities.
		if action == WARM: break
		if worker != null and action in [SOW,WATER,HARVEST] and actor.practice(3) >= 1: continue
		if actor != worker and free_to_help(actor) and actor.energy > 0.16 and actor.hunger < 0.93:
			watchers.append(actor)
			var point: Vector2 = scene.station(place,action,slot)
			var view: Vector2 = actor.position
			if worker != null:
				var work: Vector2 = scene.work_spot(worker,action,slot)
				if work.distance_to(view) < actor.height*0.85:
					view = scene.fit_actor(actor,point+Vector2(signf(point.x-work.x)*actor.height*0.67,-65*scene.unit))
			actor.start(actor.Mood.WATCH,view,15)
			actor.answer = -1
			actor.expression = 11
	if worker != null:
		worker.answer = -1
		worker.start(worker.Mood.WATCH,scene.work_spot(worker,action,slot),15)
		worker.expression = 6
	jobs[place] = {"worker":worker,"watchers":watchers,"action":action,"slot":slot,"crop":crop,"elapsed":0.0}
	var name: String = "Du" if worker == null else worker.display_name
	if watchers.size() > 0: return name+" · "+watchers[0].display_name+" schaut zu"
	return name+" · "+progress(place)

func progress(place: int) -> String:
	var job: Dictionary = jobs[place]
	if job.worker != null and job.worker.moving: return "Unterwegs"
	if job.action == WARM: return job.worker.display_name+" wärmt das Nest"
	if job.action == COOK:
		var steps: Array = STEPS[job.slot]
		var step := mini(floori(job.elapsed/1.35),steps.size()-1)
		return "%s   %d/%d" % [steps[step],step+1,steps.size()]
	if job.action == CLEAN_UP: return CLEAN[job.slot]
	return GARDEN[job.action-1]

func release(actor) -> void:
	actor.expression = -1
	actor.start(actor.Mood.WATCH,actor.position,1.3)

func finish(place: int) -> void:
	var j: Dictionary = jobs[place]
	jobs.erase(place)
	var actor = j.worker
	if j.action == WARM:
		release(actor)
		for watcher in j.watchers: release(watcher)
		scene.diary.warm(scene,actor)
		return
	var i: int = j.slot
	var index := skill(j.action,i)
	var source: String = "Dir" if actor == null else actor.display_name
	var result := problem(place,j.action,i,j.crop)
	if actor != null:
		release(actor)
		if actor.room != place: result = "Zu weit weg"
	if result == "" and actor != null and j.action == COOK:
		var chance: float = (0.12+0.12*i)/(1+actor.practice(index))
		if randf() < chance:
			var step: String = STEPS[i].pick_random()
			actor.frustration = minf(1,actor.frustration+0.45)
			actor.learn(index,source,0.4)
			actor.practice_log[index].retry = step
			result = actor.display_name+" übt noch · "+step
	var success := result == ""
	if success:
		match j.action:
			SOW:
				seeds[j.crop] -= 1
				beds[i].crop = j.crop
				mess(place,0)
				result = CROPS[j.crop]+" gesät"
			WATER:
				beds[i].water = GROWTH_TIME+2.0
				result = "Erde bewässert"
			HARVEST:
				var crop: int = beds[i].crop
				seeds[crop] += 1
				match crop:
					0: scene.berries += 2
					1: carrots += 2
					2: herbs += 2
				scene.diary.milestone("crop/"+str(crop),CROPS[crop]+" geerntet")
				beds[i].last_crop = crop
				beds[i].rest = 60.0
				beds[i].merge({"crop":-1,"water":0.0,"growth":0.0},true)
				mess(place,0)
				result = "Ernte · 2 "+CROPS[crop]+" und Saatgut"
			CLEAN_UP:
				dirt[place] &= ~(1 << i)
				for local in scene.occupants(place):
					if actor != local: local.joy = minf(1,local.joy+0.09)
					local.frustration = maxf(0,local.frustration-0.26)
				result = "Sauberkeit · %d %%" % cleanliness(place)
			COOK:
				if i == 2:
					carrots -= 1
					herbs -= 1
				else:
					scene.berries -= i+1
				scene.diary.milestone("meal/"+str(i),RECIPES[i]+" gekocht")
				pantry[i] += 2
				mess(place,1)
				result = RECIPES[i]+" fertig · 2 Portionen"
				for local in scene.occupants(place):
					if local.hunger > 0.3 and local.mood != local.Mood.SLEEP:
						serve(local,i)
						if actor != null and actor != local:
							scene.diary.note(actor.display_name+" teilt mit "+local.display_name+" · "+RECIPES[i])
		if actor != null:
			if index == 3: last_gardener = source
			actor.learn(index,source,1.0)
			if j.action == COOK: actor.practice_log[index].erase("retry")
			result = actor.display_name+" · "+result
	for watcher in j.watchers:
		if success and watcher.room == place:
			var guided: bool = actor != null and not actor.child and watcher.child
			watcher.learn(index,source,1.0 if guided else 0.65)
			if guided: scene.diary.observe(watcher,actor,SKILLS[index])
			if j.action == COOK:
				scene.life.recipe(watcher,source,RECIPES[i])
				if i == 2 and actor == null and scene.life.offer(watcher,2,"Ihr habt gekocht. "+watcher.display_name+" bringt dir eine Portion."):
					result = "Eine Suppe für dich, eine für die Familie"
		release(watcher)
	if place == scene.room: scene.controls.show_message(result,7,3)
	scene.save_game()

func serve(actor, recipe: int) -> void:
	if pantry[recipe] <= 0: return
	pantry[recipe] -= 1
	actor.hunger = maxf(0,actor.hunger-0.65-0.12*recipe)
	actor.joy = minf(1,actor.joy+(0.26 if actor.favorite_dish() == recipe else 0.12))
	mess(actor.room,2)

func try_help(actor) -> void:
	var place: int = actor.room
	if not free_to_help(actor) or actor.energy < 0.32 or actor.hunger > 0.8 or jobs.has(place) or actor.refusal > 0:
		return
	if not actor.pending.is_empty():
		var p: Array = actor.pending
		actor.pending = []
		if p[0] == place and problem(place,p[1],p[2],p[3]) == "":
			start(place,p[1],p[2],p[3],actor)
			return
	var actions := []
	if place == 1 and actor.hunger > 0.45:
		for i in [2,1,0]:
			if enough(i): actions.append([COOK,i])
	for i in 3:
		if dirt[place] & (1 << i): actions.append([CLEAN_UP,i])
	for task in actions:
		var level: float = actor.practice(skill(task[0],task[1]))
		if level < 1 or randf() > minf(0.95,level*0.21*(0.5+actor.hygiene if task[0] == CLEAN_UP else 1.0)): continue
		var crop := seeds.find(seeds.max())
		if problem(place,task[0],task[1],crop) == "":
			start(place,task[0],task[1],crop,actor)
			return

func willing(actor) -> bool:
	return free_to_help(actor) and actor.energy >= 0.32 and actor.hunger < 0.8 and actor.refusal <= 0 and actor.pending.is_empty()

# A visitor only travels for a real task and leaves the camera where it is.
func visit_veranda(actor) -> void:
	if actor.room != 0:
		actor.next_trip = scene.time+60
		scene.arrive(actor,0)

func look_after_home() -> void:
	if jobs.has(0): return
	var helpers := []
	for actor in scene.residents:
		if willing(actor) and (actor.room == 0 or scene.can_enter(actor,0)):
			helpers.append(actor)
	if helpers.is_empty(): return
	var egg: Dictionary = scene.diary.egg
	if not egg.is_empty() and egg.age >= egg.get("next_care",2.0) and egg.age < scene.Diary.DURATION-scene.Diary.WARM_BONUS-6:
		var guardian = helpers[0]
		for actor in helpers:
			if not actor.child and (guardian.child or actor.room == 0):
				guardian = actor
		visit_veranda(guardian)
		start(0,WARM,0,0,guardian)
		return
	# Water and harvest first. A new empty bed waits for the player's first crop.
	for task in [WATER,HARVEST,SOW]:
		for i in beds.size():
			if bed_action(i) != task: continue
			var crop: int = beds[i].get("last_crop",-1)
			if task == SOW and (crop < 0 or seeds[crop] == 0 or beds[i].get("rest",0) > 0): continue
			var gardener = null
			var best := -1.0
			for actor in helpers:
				var level: float = actor.practice(3)
				if task == SOW and level < 1: continue
				if actor.child and level < 0.5: continue
				var score := minf(1,level)*2 + (1.0 if actor.room == 0 else 0.0)
				if actor.display_name == last_gardener: score -= 2
				if gardener == null or score > best:
					best = score
					gardener = actor
			if gardener == null: continue
			visit_veranda(gardener)
			if not gardener.child and scene.occupants(0).size() == 1:
				for young in helpers:
					if young.child and young.practice(3) < 1:
						visit_veranda(young)
						break
			start(0,task,i,maxi(0,crop),gardener)
			return

func tick(dt: float) -> void:
	forage = maxf(0,forage-dt)
	for i in beds.size():
		var b: Dictionary = beds[i]
		if b.crop < 0:
			if b.get("rest",0) > 0: b.rest = maxf(0,b.rest-dt)
			continue
		if b.growth >= 1: continue
		if scene.rain > 0.5: b.water = GROWTH_TIME+2.0
		if b.water > 0:
			b.growth = minf(1,b.growth+dt/GROWTH_TIME)
			b.water = maxf(0,b.water-dt)
	for place in jobs.keys():
		var j: Dictionary = jobs[place]
		var point: Vector2 = scene.station(place,j.action,j.slot)
		for watcher in j.watchers:
			if not watcher.moving and watcher.position.x != point.x:
				watcher.facing = signf(point.x-watcher.position.x)
		if j.action == WARM and scene.diary.egg.is_empty():
			finish(place)
			continue
		if j.worker != null:
			if j.worker.moving: continue
			if j.action == WARM:
				j.worker.expression = 9 if fmod(j.elapsed,1.4) < 0.9 else 1
			else:
				j.worker.exert(dt*(1.3 if j.action == CLEAN_UP else 1.0))
				j.worker.expression = 6 if fmod(j.elapsed,0.9) < 0.55 else 2
			j.worker.facing = signf(point.x-j.worker.position.x)
		j.elapsed += dt
		var duration: float = STEPS[j.slot].size()*1.35 if j.action == COOK else 2.2
		if j.action == WARM: duration = 3.5
		if j.elapsed >= duration: finish(place)
	if scene.time >= next_try:
		next_try = scene.time+12
		look_after_home()
		for actor in scene.residents: try_help(actor)

func busy(actor) -> bool:
	if not jobs.has(actor.room): return false
	var job: Dictionary = jobs[actor.room]
	return actor == job.worker or actor in job.watchers
