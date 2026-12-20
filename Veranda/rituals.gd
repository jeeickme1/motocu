extends Node

# A demonstration is three gestures. Keep the tempo as well as the gestures.
enum Kind { RAIN, SUN }
const TITLES := ["Regenlied", "Sonnentanz"]
const SIGNS := [["Tief", "Hoch"], ["Hüpf", "Wink"]]
var scene
var performer
var witness
var kind := -1
var next_beat := 0.0
var beat := 0
var solo := false
var encore_at := 0.0
var weather_event := -1
var last_note := -1
var note_age := 10.0

func _ready() -> void:
	scene = get_parent()

func can_watch(actor) -> bool:
	return actor.care < 0 and actor.mood not in [actor.Mood.SLEEP,actor.Mood.SNACK] and not scene.cuddling

func ready_to_try(actor) -> bool:
	return can_watch(actor) and actor.hunger < 0.93 and actor.energy > 0.16

func teach(actor, lesson: int, notes: Array, delays: Array) -> bool:
	if performer != null or not can_watch(actor) or notes.size() != 3 or delays.size() != 2:
		return false
	var old: Dictionary = actor.skills.get(lesson,{})
	if old.get("notes",[]) != notes or old.get("delays",[]) != delays:
		actor.skills[lesson] = memory(notes,delays,"Dir")
	actor.praise_time = 0
	scene.set_weather(lesson)
	weather_event = -1
	scene.save_game()
	if ready_to_try(actor):
		begin(actor,lesson,false)
	else:
		scene.controls.show_message(actor.display_name + " übt nach der Pause",3,3.0)
	return true

func memory(notes: Array, delays: Array, source: String) -> Dictionary:
	return {"notes":notes.duplicate(), "delays":delays.duplicate(), "source":source,
		"count":0, "praise":0, "solo":0}

func begin(actor, lesson: int, spontaneous: bool) -> void:
	performer = actor
	kind = lesson
	solo = spontaneous
	beat = 0
	next_beat = 0.85
	actor.praise_time = 0
	actor.answer = -1
	actor.invited = false
	actor.start(actor.Mood.WATCH,scene.instrument(actor),10.0)
	actor.expression = 11
	witness = null
	# Only a creature present from the beginning can pick up the whole sequence.
	var other = actor.partner
	if can_watch(other) and other.mood == other.Mood.DRUM:
		release(other)
	if can_watch(other) and not other.skills.has(kind):
		witness = other
		other.answer = -1
		other.start(other.Mood.WATCH,other.position,10.0)
		other.expression = 11
	var verb := " erinnert sich!" if spontaneous else " probiert es aus"
	scene.controls.show_message(actor.display_name + verb, int(actor.child),2.6)

func release(actor) -> void:
	actor.expression = -1
	actor.start(actor.Mood.WATCH,actor.position,1.3)

func interrupt(actor) -> void:
	if actor == witness or actor == performer:
		if witness != null:
			release(witness)
			witness = null
		if actor == performer:
			release(performer)
			performer = null
			encore_at = scene.time + 4.0

func finish() -> void:
	var actor = performer
	var skill: Dictionary = actor.skills[kind]
	skill.count += 1
	if solo:
		skill.solo += 1
	actor.joy = minf(1,actor.joy + 0.25)
	actor.praise_kind = kind
	actor.praise_time = 9.0
	actor.look_time = 1.4
	if witness != null:
		witness.skills[kind] = memory(skill.notes,skill.delays,actor.display_name)
		scene.controls.show_message(witness.display_name + " hat zugeschaut",int(witness.child),2.5)
		release(witness)
		witness = null
	release(actor)
	performer = null
	encore_at = scene.time + 3.2
	scene.save_game()

func praise(actor) -> bool:
	if actor.praise_time <= 0:
		return false
	actor.praise_time = 0
	actor.skills[actor.praise_kind].praise += 1
	actor.reward_time = 1.6
	actor.last_reward = true
	actor.look_time = 1.6
	actor.affection = minf(1,actor.affection+0.12)
	scene.sounds.play_note(1)
	scene.controls.show_message(actor.display_name + " freut sich über dein Lob",5)
	scene.save_game()
	return true

func tick(dt: float) -> void:
	note_age += dt
	for actor in [scene.lio,scene.pip]:
		actor.praise_time = maxf(0,actor.praise_time-dt)
	if performer != null:
		if performer.moving:
			return
		next_beat -= dt
		if next_beat > 0:
			return
		if beat == 3:
			finish()
			return
		var skill: Dictionary = performer.skills[kind]
		last_note = skill.notes[beat]
		note_age = 0
		if kind == Kind.RAIN:
			scene.strike(performer,last_note)
		else:
			scene.sounds.play_note(last_note)
		next_beat = skill.delays[beat] if beat < 2 else 0.8
		beat += 1
		return
	if scene.cuddling or scene.time < encore_at:
		return
	# Practise new observations before responding to subsequent weather changes.
	for actor in [scene.lio,scene.pip]:
		if not ready_to_try(actor):
			continue
		for lesson in actor.skills:
			if actor.skills[lesson].count == 0:
				begin(actor,lesson,false)
				return
	if weather_event < 0:
		return
	var preferred = scene.pip if weather_event == Kind.SUN else scene.lio
	for actor in [preferred,preferred.partner]:
		if not ready_to_try(actor) or not actor.skills.has(weather_event):
			continue
		var skill: Dictionary = actor.skills[weather_event]
		var probability: float = minf(0.98,0.44 + actor.curiosity*0.25 + skill.praise*0.17)
		if randf() < probability:
			begin(actor,weather_event,true)
			break
	weather_event = -1
