extends Node

const STEPS := 8
var trial := []
var slip := -1
var difficulty := 1
const MODES := ["Sanft", "Normal", "Knifflig"]
# Old three- and five-note songs keep their original pitches and rhythm.
enum Kind { RAIN, SUN }
const TITLES := ["Regenlied", "Sonnentanz"]
const SIGNS := [["C", "D", "E", "F", "G", "A", "H", "C′"], ["Hüpf", "Wink", "Links", "Rechts", "Tief", "Dreh", "Nick", "Hoch"]]
const LEGACY := [["Tief","Hoch"],["Hüpf","Wink"]]
const POSES := [4,2,3,5,6,0,1,4]

static func signs(lesson: int, length: int) -> Array:
	if length < STEPS: return LEGACY[lesson]
	return SIGNS[lesson]

var scene
var performer
var witness
var kind := -1
var next_beat := 0.0
var beat := 0
var solo := false
var encore_at := 0.0
var next_example := 45.0
var weather_event := -1
var last_note := -1
var note_age := 10.0

func _ready() -> void:
	scene = get_parent()

func can_watch(actor) -> bool:
	return not scene.swing.busy(actor) and actor.angry <= 0 and not scene.house.busy(actor) and actor.care < 0 and actor.mood not in [actor.Mood.SLEEP,actor.Mood.SNACK,actor.Mood.TRAIN] and not scene.cuddling

func ready_to_try(actor) -> bool:
	return can_watch(actor) and actor.hunger < 0.93 and actor.energy > 0.16

func teach(actor, lesson: int, notes: Array, delays: Array) -> bool:
	if performer != null or not can_watch(actor) or lesson not in [Kind.RAIN,Kind.SUN]:
		return false
	if notes.size() != STEPS or delays.size() != notes.size()-1:
		return false
	for pitch in notes:
		if pitch < 0 or pitch >= SIGNS[lesson].size(): return false
	if actor not in scene.residents:
		return false
	var old: Dictionary = actor.skills.get(lesson,{})
	if old.get("notes",[]) != notes:
		actor.skills[lesson] = memory(notes,delays,"Dir")
		actor.practice_log.erase(lesson)
		actor.learn(lesson,"Dir",0.65)
	else:
		old.delays = delays.duplicate()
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

func error_chance(actor, lesson: int) -> float:
	var base: float = [0.12,0.42,0.72][difficulty]
	var fatigue: float = maxf(0,0.55-actor.energy)*0.45
	return clampf((base + fatigue)/(1.0+0.38*maxf(0,actor.practice(lesson)-0.65)),0.015,0.9)

func begin(actor, lesson: int, spontaneous: bool) -> void:
	performer = actor
	var skill: Dictionary = actor.skills[lesson]
	slip = randi_range(0,skill.notes.size()-1) if randf() < error_chance(actor,lesson) else -1
	kind = lesson
	# Try a deliberate new ending only after two clean renditions of an inherited tune.
	# Until the last beat succeeds, neither the original nor the archive changes.
	trial = []
	if kind == Kind.RAIN and skill.notes.size() == STEPS and skill.source != "Dir" and skill.get("clean",0) >= 2 and not skill.has("original"):
		trial = skill.notes.duplicate()
		trial[STEPS-1] = (trial.back()+2)%8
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
	if other != null and can_watch(other) and other.mood == other.Mood.DRUM:
		release(other)
	if other != null and can_watch(other) and not other.skills.has(kind):
		witness = other
		other.answer = -1
		other.start(other.Mood.WATCH,other.position,10.0)
		other.expression = 11
	var verb := " erinnert sich!" if spontaneous else " probiert es aus"
	if actor.room == scene.room:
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
	actor.learn(kind,skill.source,1.0)
	skill.last_slip = slip
	if slip >= 0:
		actor.frustration = minf(1,actor.frustration+0.33)
		skill.errors = skill.get("errors",0) + 1
	if slip < 0 and kind == Kind.RAIN:
		skill.clean = skill.get("clean",0)+1
		if not trial.is_empty():
			skill.original = skill.notes.duplicate()
			skill.notes = trial.duplicate()
			scene.life.tune(actor,skill,true)
		elif skill.clean == 1:
			scene.life.tune(actor,skill,false)
	if solo:
		skill.solo += 1
	actor.joy = minf(1,actor.joy + 0.25)
	actor.praise_kind = kind
	actor.praise_time = 9.0
	actor.look_time = 1.4
	if witness != null:
		# A missed beat never silently becomes another creature's ritual.
		if slip < 0:
			if witness.child and not actor.child:
				scene.diary.observe(witness,actor,TITLES[kind])
			witness.learn(kind,actor.display_name,0.65)
			witness.skills[kind] = memory(skill.notes,skill.delays,actor.display_name)
			if actor.room == scene.room:
				scene.controls.show_message(witness.display_name + " hat zugeschaut",int(witness.child),2.5)
		release(witness)
		witness = null
	release(actor)
	performer = null
	encore_at = scene.time + 3.2
	scene.save_game()

func can_retry(actor) -> bool:
	return performer == null and ready_to_try(actor)

func praise(actor) -> bool:
	if actor.praise_time <= 0:
		return false
	if actor.skills[actor.praise_kind].get("last_slip",-1) >= 0:
		if not can_retry(actor):
			return false
		begin(actor,actor.praise_kind,false)
		return true
	actor.praise_time = 0
	actor.skills[actor.praise_kind].praise += 1
	actor.learn(actor.praise_kind,"Dir",0.65)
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
	for actor in scene.residents:
		if actor.praise_time > 0 and actor.skills[actor.praise_kind].get("last_slip",-1) >= 0 and not can_retry(actor):
			continue
		actor.praise_time = maxf(0,actor.praise_time-dt)
	if performer != null:
		if performer.moving:
			return
		next_beat -= dt
		if next_beat > 0:
			return
		if beat == performer.skills[kind].notes.size():
			finish()
			return
		var skill: Dictionary = performer.skills[kind]
		last_note = skill.notes[beat] if trial.is_empty() else trial[beat]
		if beat == slip:
			var count := signs(kind,skill.notes.size()).size()
			last_note = (last_note+1)%count
		note_age = 0
		if kind == Kind.RAIN:
			scene.strike(performer,last_note,skill.notes.size() == STEPS)
		elif performer.room == scene.room:
			if skill.notes.size() == STEPS: scene.sounds.play_pitch(last_note)
			else: scene.sounds.play_note(last_note)
		next_beat = skill.delays[beat] if beat < skill.delays.size() else 0.8
		beat += 1
		return
	if scene.cuddling or scene.time < encore_at:
		return
	# Practise new observations before responding to subsequent weather changes.
	for actor in scene.residents:
		if not ready_to_try(actor):
			continue
		for lesson in actor.skills:
			var skill: Dictionary = actor.skills[lesson]
			if skill.count == 0 or (lesson == Kind.RAIN and skill.source != "Dir" and skill.notes.size() == STEPS and not skill.has("original") and skill.count < 4 and actor.praise_time <= 0):
				begin(actor,lesson,false)
				return
	if scene.time >= next_example and weather_event < 0:
		next_example = scene.time+60
		for pupil in scene.residents:
			if not pupil.child or not ready_to_try(pupil) or pupil.praise_time > 0: continue
			var mentor = pupil.partner
			if mentor == null or mentor.child or not ready_to_try(mentor) or mentor.praise_time > 0: continue
			for lesson in mentor.skills:
				if not pupil.skills.has(lesson) and mentor.skills[lesson].count > 0:
					begin(mentor,lesson,true)
					return
	if weather_event < 0:
		return
	var preferred = scene.pip if weather_event == Kind.SUN and scene.pip != null else scene.lio
	var order: Array = scene.residents.duplicate()
	order.erase(preferred)
	if preferred != null: order.push_front(preferred)
	for actor in order:
		if not ready_to_try(actor) or not actor.skills.has(weather_event):
			continue
		var probability: float = minf(0.98,0.22 + actor.curiosity*0.25 + actor.practice(weather_event)*0.16)
		if randf() < probability:
			begin(actor,weather_event,true)
			break
	weather_event = -1
