extends RefCounted

# The plan belongs to one family. Only completed steps consume stock.
const STEPS := ["Balken setzen", "Seile befestigen", "Sitz montieren", "Mit Blüten schmücken"]
const BUILD := 8
const RIDE := 9
const DURATION := 4.0
const PATH := [0,1,2,3,3,2,1,0]
const FIELDS := ["planned","stage","shown","work","makers","route","paused","requested"]
var scene
var planned := false
var stage := 0
var shown := {}
var work := 0.0
var makers := {}
var route := {}
var paused := false
var requested := false
var worker
var courier
var retry := 0.0
var riders := []
var ride_time := 0.0
var angle := 0.0
var speed := 0.0
var next_ride := 0.0

func setup(world, data: ConfigFile) -> void:
	scene = world
	for field in FIELDS: set(field,data.get_value("swing",field,get(field)))
	next_ride = 30.0

func save(data: ConfigFile) -> void:
	if courier != null:
		route.x = courier.position.x/scene.size.x
	for field in FIELDS: data.set_value("swing",field,get(field))

func ready() -> bool:
	return stage == STEPS.size()

func busy(a) -> bool:
	return a == worker or a == courier or a in riders

func width() -> float:
	return minf(scene.size.x*0.26,224)

func anchor() -> Vector2:
	return scene.size*Vector2(0.257,0.448 if scene.tall else 0.46)

func cable() -> float:
	return minf(width()*1.04,scene.size.y*0.145)

func seat() -> Vector2:
	return anchor()+Vector2(sin(angle),cos(angle)-1)*cable()

func hit(point: Vector2) -> bool:
	if scene.room != 0: return false
	var d := width()
	if ready():
		return Rect2(seat()-Vector2(0.53*d,maxf(0.23*d,24*scene.controls.factor/scene.scale.x)),
			Vector2(1.06*d,maxf(0.46*d,48*scene.controls.factor/scene.scale.x))).has_point(point)
	return Rect2(anchor()-Vector2(0.43*d,0.35*d),Vector2(0.86*d,0.7*d)).has_point(point)

func announce(words: String, seconds := 4.0) -> void:
	if scene.room == 0: scene.controls.show_message(words,7,seconds)

func confirm() -> bool:
	if planned: return false
	planned = true
	if scene.save_game() != OK:
		planned = false
		return false
	return true

func knows(a) -> bool:
	return shown.has(a.display_name) or a.practice(BUILD) >= 1.9

func teach() -> int:
	if not planned or ready(): return 0
	var count := 0
	for a in scene.occupants(0):
		if a.mood == a.Mood.SLEEP or a.angry > 0 or a.care >= 0 or scene.house.busy(a): continue
		shown[a.display_name] = true
		count += 1
	if count: scene.save_game()
	return count

func choose_helper(need_lesson: bool):
	var best = null
	for a in scene.occupants(0):
		if not scene.house.willing(a) or a.hunger > 0.77: continue
		if need_lesson and not knows(a): continue
		if best == null or makers.get(a.display_name,{}).get("steps",0) < makers.get(best.display_name,{}).get("steps",0):
			best = a
	return best

func stop_work() -> void:
	var a = worker
	worker = null
	scene.house.release(a)
	retry = scene.time+1.5

func toggle_pause() -> void:
	paused = not paused
	if paused and worker != null: stop_work()
	scene.save_game()

func bench(a) -> Vector2:
	return scene.fit_actor(a,Vector2(anchor().x+width()*0.32,scene.size.y*0.67))

func build(dt: float) -> void:
	if worker == null:
		if scene.time < retry: return
		retry = scene.time+1
		var need_wood: bool = scene.house.wood < 1
		var helper = choose_helper(not need_wood)
		if helper == null:
			for a in scene.occupants(0):
				if (not need_wood and not knows(a)) or not scene.house.free_to_help(a): continue
				if a.hunger > 0.77: a.start(a.Mood.SNACK,scene.picnic(a),4)
				elif a.energy < 0.32: a.start(a.Mood.SLEEP,scene.home(a),8)
			return
		if need_wood:
			fetch(helper)
			return
		worker = helper
		worker.answer = -1
		worker.expression = 11
		worker.start(worker.Mood.WATCH,bench(worker),12)
		return
	if worker.hunger >= 0.88 or worker.energy <= 0.2 or worker.angry > 0 or scene.house.wood < 1:
		var tired = worker
		stop_work()
		if tired.hunger >= 0.88: tired.start(tired.Mood.SNACK,scene.picnic(tired),4)
		elif tired.energy <= 0.2: tired.start(tired.Mood.SLEEP,scene.home(tired),8)
		scene.save_game()
		return
	if worker.moving: return
	worker.facing = -1
	worker.expression = 2 if fmod(work,0.86) < 0.42 else 6
	worker.exert(dt*0.8)
	work += dt
	if work >= DURATION: complete_step()

func complete_step() -> void:
	var a = worker
	var who: String = a.display_name
	if not makers.has(who):
		var genes: Array = a.genes if not a.genes.is_empty() else scene.family.genes[who]
		makers[who] = {"steps":0,"face":scene.Family.face(genes)}
	makers[who].steps += 1
	a.learn(BUILD,"Dir" if shown.has(who) else who,1)
	a.next_trip = scene.time+50
	a.next_cross = scene.time+18
	for pupil in scene.occupants(0):
		if pupil != a and scene.house.free_to_help(pupil) and pupil.child and not a.child:
			pupil.learn(BUILD,who,0.7)
			scene.diary.observe(pupil,a,"Bauen")
	scene.house.wood -= 1
	stage += 1
	work = 0.0
	shown.clear()
	stop_work()
	if ready():
		var names := makers.keys()
		var faces := []
		for person in makers.values(): faces.append(person.face)
		var words := "Unsere erste Schaukel! Gebaut von "+", ".join(names)+"."
		scene.life.record(a,"build",words,{"group":faces,"builders":names})
		scene.diary.milestone("swing","Die Zweierschaukel ist fertig!")
		announce("Fertig! Streiche über den Sitz.",6)
		invite(a)
	else:
		announce(who+" hat mitgebaut · %d von 4" % stage)
	scene.save_game()

# A courier walks out of frame and enters each neighbour from the other side.
# Its place on the veranda stays reserved even when it passes a full room.
func fetch(a) -> void:
	courier = a
	route = {"who":a.display_name,"leg":0,"x":a.position.x/scene.size.x}
	a.answer = -1
	walk_leg()
	announce(a.display_name+" holt Holz auf der Lichtung")
	scene.save_game()

func resume() -> void:
	if route.is_empty(): return
	courier = scene.member(route.who)
	if courier == null:
		route.clear()
		return
	walk_leg()

func walk_leg() -> void:
	var leg: int = route.leg
	courier.room = PATH[leg]
	courier.expression = 6
	var edge: float = courier.height*0.87
	var end_x: float = scene.size.x+edge if leg < 3 else -edge
	if leg == 3: end_x = scene.size.x*0.74
	if leg == 7: end_x = bench(courier).x
	var y: float = scene.size.y*0.81
	courier.position = Vector2(route.x*scene.size.x,y)
	courier.start(courier.Mood.WATCH,Vector2(end_x,y),30)
	courier.moving = not is_equal_approx(courier.position.x,end_x)
	courier.facing = 1 if leg < 4 else -1
	scene.refresh_rooms()

func transport() -> void:
	if courier.moving: return
	if route.leg == 7:
		var a = courier
		scene.place_actor(a,0)
		courier = null
		route.clear()
		scene.house.wood += 2
		scene.house.release(a)
		a.next_trip = scene.time+65
		a.next_cross = scene.time+22
		scene.refresh_rooms()
		announce(a.display_name+" bringt zwei Bretter")
		scene.save_game()
		return
	route.leg += 1
	var margin: float = courier.height*0.87/scene.size.x
	route.x = -margin if route.leg < 4 else 1.0+margin
	if route.leg == 4: route.x = 0.74
	walk_leg()
	scene.save_game()

func invite(first = null) -> void:
	if not ready() or not riders.is_empty(): return
	if first == null:
		for a in scene.occupants(0):
			if scene.house.willing(a):
				first = a
				break
	if first == null: return
	riders.append(first)
	for a in scene.occupants(0):
		if a != first and scene.house.willing(a):
			riders.append(a)
			break
	for a in riders:
		a.answer = -1
		a.expression = 9
		a.start(a.Mood.WATCH,bench(a)+Vector2(a.side*width()*0.24,0),25)
	ride_time = 0.0
	next_ride = scene.time+75
	if riders.size() == 2:
		announce(first.display_name+" lädt "+riders[1].display_name+" zum Schaukeln ein",5)

func push(delta: float) -> void:
	if not ready(): return
	invite()
	speed = clampf(speed+signf(delta)*clampf(absf(delta)*0.014,0.7,2.1),-2.6,2.6)
	for a in riders:
		a.learn(RIDE,"Dir",0.6)
		a.joy = minf(1,a.joy+0.12)
	scene.save_game()

func dismount() -> void:
	for a in riders:
		a.scale = Vector2.ONE
		a.rotation = 0
		a.position = a.destination
		a.next_trip = scene.time+40
		scene.house.release(a)
	riders.clear()
	ride_time = 0

func ride(dt: float) -> void:
	# Damped pendulum. A trained rider pumps on the return through the centre.
	speed -= (11.5*sin(angle)+0.62*speed)*dt
	angle += speed*dt
	var limit := minf(0.56,asin(minf(1,0.34*width()/cable())))
	if absf(angle)>limit:
		angle = signf(angle)*limit
		speed *= -0.5
	if riders.is_empty():
		if scene.time >= next_ride:
			next_ride = scene.time+12
			for a in scene.occupants(0):
				if scene.house.willing(a) and a.practice(RIDE)>0 and a.joy < 0.78:
					invite(a)
					break
		return
	if riders.any(func(a): return a.moving): return
	ride_time += dt
	if ride_time > 12:
		dismount()
		return
	if ride_time < 1.0 and absf(speed)+absf(angle) < 0.05: speed = 0.9
	if ride_time < 10 and absf(angle) < 0.075 and absf(speed) < 1.1 and riders[0].practice(RIDE) > 0:
		speed = 1.16 if speed >= 0 else -1.16
	var t := smoothstep(0,0.84,ride_time)*(1-smoothstep(11.16,12,ride_time))
	for a in riders:
		var seat_x: float = 0 if riders.size()==1 else a.side*width()*0.176
		var point := seat()+Vector2(seat_x,-0.063*width())
		a.position = a.destination.lerp(point,t)-Vector2(0,sin(PI*t)*0.32*width())
		a.scale = Vector2.ONE*lerpf(0.9,width()*(0.39 if a.child else 0.44)/a.height,t)
		a.rotation = -angle*0.32*t
		a.expression = 2 if speed>0.6 else 9
		a.z_index = scene.rear.z_index+1
		a.joy = minf(1,a.joy+dt*0.034)
		if ride_time >= 4 and ride_time-dt < 4:
			a.learn(RIDE,a.display_name if a==riders[0] else riders[0].display_name,1)
		if riders.size()==2: a.affection = minf(1,a.affection+dt*0.018)

func tick(dt: float) -> void:
	if not planned:
		if not requested and scene.time > 18 and scene.room == 0 and not scene.here().is_empty():
			requested = true
			announce(scene.here()[0].display_name+" möchte schaukeln · Tippe auf das +",6)
		return
	if ready(): ride(dt)
	elif courier != null: transport()
	elif not paused: build(dt)
