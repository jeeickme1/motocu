extends RefCounted

const Family = preload("res://family.gd")
const H = preload("res://household.gd")
const ART = preload("res://art/stories.png")
const PRICE := 5
const DURATION := 900.0
const WARM_BONUS := 15.0
const CARE_INTERVAL := 90.0
const LIMIT := 6
const NAMES := ["Fini","Taro","Nela","Kimi","Lumi","Oli","Yori","Mila"]
const FIELDS := ["founder","colors","members","egg","points","events","rewards","seen","departed"]
var founder := ""
var colors := []
var members := []
var egg := {}
var points := 0
var events := []
var rewards := {}
var seen := {}
var departed := {}

func restore(data: ConfigFile) -> void:
	for key in FIELDS: set(key,data.get_value("diary",key,get(key)))

	# Retain the fraction of incubation already completed in older saves.
	if not egg.is_empty() and not egg.has("duration"):
		egg.age = clampf(egg.age/45.0,0,1)*DURATION
		egg.duration = DURATION
		egg.erase("next_care")

func remaining() -> String:
	var left := ceili(maxf(0,DURATION-egg.age))
	return "%d:%02d" % [left/60,left%60]

func save(data: ConfigFile) -> void:
	for key in FIELDS: data.set_value("diary",key,get(key))
	data.set_value("diary","time",Time.get_unix_time_from_system())

func note(words: String) -> void:
	if not events.is_empty() and events[0] == words: return
	events.push_front(words)

func milestone(key: String, words: String, score := 1) -> void:
	if rewards.has(key): return
	rewards[key] = true
	points += score
	note(words+"  +%d" % score)

func lesson(who: String, index: int, source: String) -> void:
	if source == who: return
	var teacher := "dir" if source == "Dir" else source
	milestone(who+"/"+str(index),who+" lernt von "+teacher+" · "+H.SKILLS[index])

func full() -> bool:
	# Leave room for Miri and Juna in imported families.
	return members.size()-departed.size() >= (LIMIT-4 if founder.is_empty() else LIMIT-1)

func next_name() -> String:
	for who in NAMES:
		if who != founder and not members.any(func(m): return m.who == who):
			return who
	var i := 1
	while true:
		var candidate := "F"+str(i)
		if not members.any(func(m): return m.who == candidate): return candidate
		i += 1
	return ""

func ensure_egg() -> void:
	if not egg.is_empty(): return
	egg = {"who":next_name(),"genes":Family.inherit(Family.PARENTS[0],Family.PARENTS[1]),
		"capsule":false,"age":0.0,"duration":DURATION,"free":true}
	note("Ein kostenloses Ei wartet im Nest.")

func invite() -> Dictionary:
	if founder.is_empty() or full() or partner() != "" or not egg.is_empty(): return {}
	var guest := {"who":next_name(),"genes":["Ak","gg"],"adult":true}
	members.append(guest)
	note(guest.who+" ist eingezogen.")
	return guest

func partner() -> String:
	for m in members:
		if m.get("adult",false) and not departed.has(m.who): return m.who
	return ""

func begin(scene, capsule := false) -> bool:
	if not egg.is_empty() or full(): return false
	var genes: Array
	var parent = scene.member(founder)
	if capsule:
		if partner() == "" or scene.berries < 1: return false
		if parent == null:
			for resident in scene.residents:
				if not resident.child and resident.display_name != partner():
					parent = resident
					break
		if parent == null: return false
		genes = Family.inherit(parent.genes,scene.member(partner()).genes)
		scene.berries -= 1
	else:
		if points < PRICE: return false
		points -= PRICE
		genes = Family.inherit(Family.PARENTS[0],Family.PARENTS[1])
	egg = {"who":next_name(),"genes":genes,"capsule":capsule,"age":0.0,"duration":DURATION}
	if capsule: egg.parents = parent.display_name+" und "+partner()
	seen[10] = true
	if scene.save_game() != OK:
		if capsule: scene.berries += 1
		else: points += PRICE
		egg = {}
		return false
	return true

func observe(child, adult, activity: String) -> void:
	var key: String = "watch/"+child.display_name+"/"+adult.display_name+"/"+activity
	if rewards.has(key): return
	rewards[key] = true
	note(child.display_name+" schaut bei "+adult.display_name+" zu · "+activity)

func warm(scene, actor) -> void:
	if egg.is_empty(): return
	egg.age = minf(DURATION-0.1,egg.age+WARM_BONUS)
	egg.next_care = egg.age+CARE_INTERVAL
	egg.carer = actor.display_name
	egg.visits = egg.get("visits",0)+1
	actor.affection = minf(1,actor.affection+0.12)
	note(actor.display_name+" wärmt das Nest von "+egg.who)
	scene.save_game()
	if scene.room == 0: scene.controls.show_message(actor.display_name+" wärmt das Nest · 15 s schneller",5)

func tick(scene, dt: float) -> void:
	if egg.is_empty(): return
	egg.age += dt
	if egg.age < DURATION: return
	var hatch := egg
	egg = {}
	members.append(hatch)
	var baby = scene.add_relative(hatch,false)
	var origin := " aus dem Ei geschlüpft."
	if hatch.capsule: origin = " · Kind von "+hatch.get("parents",founder+" und "+partner())
	note(hatch.who+origin)
	scene.refresh_rooms()
	scene.controls.show_message(hatch.who+" schlüpft · "+scene.PLACES[baby.room],5,5)
	scene.save_game()
