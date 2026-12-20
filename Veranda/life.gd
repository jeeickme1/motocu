extends RefCounted

# One game day is 900 active seconds. Never use wall time for a lifespan.
const YOUTH := 900.0
const ADULT := 2700.0
const ELDER := 10800.0
const GOODBYE := 11700.0
const END := 12600.0
const NEXT_STAGE := [YOUTH,ADULT,ELDER,INF]
const STAGES := ["Schlüpfling","Jugendlich","Erwachsen","Greis"]
const GIFTS := ["Blumenstrauß","Zeichnung","Kräutersuppe"]
const Family = preload("res://family.gd")
var scene
var cards := []
var shelf := -1
var flower := -1
var next_surprise := 40.0

func setup(world, data: ConfigFile) -> void:
	scene = world
	cards = data.get_value("diary","cards",[])
	shelf = data.get_value("diary","shelf",-1)
	flower = data.get_value("diary","flower",-1)

func save(data: ConfigFile) -> void:
	data.set_value("diary","cards",cards)
	data.set_value("diary","shelf",shelf)
	data.set_value("diary","flower",flower)

func join(actor, data: ConfigFile, existing: bool) -> void:
	var initial := ADULT
	if actor.child: initial = YOUTH if existing and not actor.custom_member else 0.0
	actor.lived = data.get_value(actor.display_name,"lived",initial)
	apply_age(actor)
	if not existing:
		record(actor,"arrival",actor.display_name+(" ist geschlüpft!" if actor.child else " zieht bei uns ein."))

func apply_age(actor) -> void:
	var t: float = actor.lived
	actor.stage = 3 if t >= ELDER else (2 if t >= ADULT else (1 if t >= YOUTH else 0))
	actor.child = actor.stage < 2
	actor.stature = [188,238,328,301][actor.stage]
	if not actor.custom_member and actor.display_name == "Miri" and actor.stage == 2:
		actor.stature = 305
	actor.height = actor.stature*scene.unit
	actor.material.set_shader_parameter("silver",0.36 if actor.stage == 3 else 0.0)

func record(actor, kind: String, text: String, extra := {}) -> int:
	var genes: Array = actor.genes if not actor.genes.is_empty() else scene.family.genes[actor.display_name]
	var card := {"who":actor.display_name,"face":Family.face(genes),"outfit":actor.outfit.duplicate(),
		"room":actor.room,"stage":actor.stage,"kind":kind,"text":text}
	card.merge(extra,true)
	cards.append(card)
	return cards.size()-1

# Only one offer at a time per Flaum. The dish comes from the actual harvest.
func offer(actor, gift: int, reason: String) -> bool:
	if actor.gift >= 0 or actor.cooldown > 0: return false
	if gift == 2:
		if scene.house.pantry[2] < 2: return false
		scene.house.pantry[2] -= 1
	actor.gift = record(actor,"gift",reason,{"gift":gift,"status":"unterwegs"})
	actor.delivery = 3.0
	actor.cooldown = 120.0
	return true

func deliver(actor) -> void:
	var card: Dictionary = cards[actor.gift]
	if card.status != "unterwegs": return
	card.status = "für dich"
	actor.look_time = 2.5
	scene.diary.note(actor.display_name+" schenkt dir etwas · "+GIFTS[card.gift])
	scene.controls.show_message(actor.display_name+" hat etwas für dich!",5,4)
	scene.save_game()

func respond(id: int, choice: int) -> void:
	var c: Dictionary = cards[id]
	if c.kind != "gift" or c.status != "für dich" or choice not in [0,1,2]: return
	c.status = ["angenommen","ausgestellt","geteilt"][choice]
	var giver = scene.member(c.who)
	if giver != null:
		giver.gift = -1
		giver.affection = minf(1,giver.affection+0.18)
	if choice == 1:
		if shelf >= 0: cards[shelf].status = "angenommen"
		shelf = id
	elif choice == 2:
		for a in scene.residents:
			a.joy = minf(1,a.joy+0.18)
			if c.gift == 2: a.hunger = maxf(0,a.hunger-0.7/scene.residents.size())
		scene.diary.note("Ihr teilt das Geschenk von "+c.who+".")
	elif c.gift == 2:
		scene.house.pantry[2] += 1
	scene.save_game()

func tune(actor, skill: Dictionary, variation: bool) -> void:
	var source: String = skill.source
	var words: String = actor.display_name+" spielt dein Regenlied."
	if source != "Dir": words = actor.display_name+" spielt das Lied von "+source+"."
	if variation: words = actor.display_name+" hat einen eigenen Schluss erfunden!"
	var details := {"notes":skill.notes.duplicate(),"delays":skill.delays.duplicate(),"source":source}
	if variation: details.original = skill.original.duplicate()
	record(actor,"song",words,details)
	scene.diary.note(words)

func recipe(actor, source: String, title: String) -> void:
	var key := "recipe/"+str(actor.display_name)+"/"+title
	if scene.diary.rewards.has(key): return
	scene.diary.rewards[key] = true
	var teacher := "dir" if source == "Dir" else source
	record(actor,"recipe",actor.display_name+" lernt von "+teacher+", wie man "+title+" macht.",{"source":source})

func advance_age(actor, dt: float) -> void:
	var before: float = actor.lived
	actor.lived += dt
	if actor.lived >= NEXT_STAGE[actor.stage]:
		apply_age(actor)
		var words: String = actor.display_name+[""," ist jetzt jugendlich."," ist erwachsen geworden."," ist jetzt ein Greis."][actor.stage]
		record(actor,"age",words)
		scene.diary.note(words)
		scene.controls.show_message(words,5,4)
	if before < GOODBYE and actor.lived >= GOODBYE:
		var words: String = actor.display_name+" ist sehr alt. Bald heißt es Abschied nehmen."
		var details := {}
		if actor.skills.has(0):
			details.notes = actor.skills[0].notes.duplicate()
			details.delays = actor.skills[0].delays.duplicate()
		var id := record(actor,"farewell",words+" Ihr habt noch Zeit füreinander.",details)
		scene.diary.note(words)
		scene.save_game()
		scene.controls.book.show_card(id)

func gather(card: Dictionary) -> void:
	if card.kind != "farewell" or card.has("group") or scene.member(card.who) == null: return
	card.group = []
	for a in scene.residents:
		var genes: Array = a.genes if not a.genes.is_empty() else scene.family.genes[a.display_name]
		card.group.append(Family.face(genes))
		a.affection = minf(1,a.affection+0.25)
	card.text = "Wir sitzen bei "+card.who+" und halten einander ganz fest."
	scene.diary.note("Ein gemeinsamer Abend mit "+card.who)
	scene.save_game()

func depart(actor) -> void:
	# Leave the current activity intact until the next quiet moment.
	if scene.house.busy(actor) or actor in scene.pair or actor.care >= 0 or actor.expression >= 0: return
	var who: String = actor.display_name
	if actor.gift >= 0: deliver(actor)
	var words := who+" ist sehr alt geworden und gestorben. Du hast nichts falsch gemacht. Im Album bleibt eure Geschichte."
	var id := record(actor,"memory",words)
	scene.diary.departed[who] = {"hearts":actor.hearts,"card":id}
	scene.diary.note(who+" ist gestorben. Wir erinnern uns.")
	scene.residents.erase(actor)
	if scene.lio == actor: scene.lio = null
	if scene.pip == actor: scene.pip = null
	actor.hide()
	actor.queue_free()
	for other in scene.residents:
		other.affection = minf(0.23,other.affection)
	scene.refresh_rooms()
	scene.next_hug = scene.time+2.0
	if scene.residents.is_empty():
		scene.visit(0)
		scene.diary.ensure_egg()
	scene.save_game()
	scene.controls.book.show_card(id)

func tick(dt: float) -> void:
	for actor in scene.residents:
		advance_age(actor,dt)
		if scene.controls.modal_open(): return
		if actor.lived >= END:
			depart(actor)
			if scene.controls.modal_open(): return
		actor.cooldown = maxf(0,actor.cooldown-dt)
		if actor.gift < 0 or cards[actor.gift].status != "unterwegs": continue
		actor.delivery -= dt
		if actor.delivery > 0 or not scene.house.free_to_help(actor): continue
		if not actor.bringing:
			actor.start(actor.Mood.WAVE,scene.picnic(actor),2.6)
			actor.bringing = true
		elif not actor.moving:
			deliver(actor)
			actor.bringing = false
	if scene.time >= next_surprise:
		next_surprise = scene.time+53
		if scene.can_hug() and scene.here().all(func(a): return a.child and a.playfulness > 0.6):
			scene.begin_hug()
			return
		for a in scene.here():
			if a.moving or not scene.house.free_to_help(a): continue
			if scene.rain > 0.5 and a.room != 1 and a.curiosity > 0.5:
				a.drip = 1.4
				break
			if a.room == 0 and a.energy < 0.6 and scene.house.beds.any(func(b): return b.built):
				a.start(a.Mood.SLEEP,scene.work_spot(a,scene.Household.WATER,0),6)
				break

const ART = preload("res://art/keepsakes.png")

static func draw_token(layer: Node2D, item: int, center: Vector2, width: float) -> void:
	var dest := Rect2(center-Vector2.ONE*width/2,Vector2.ONE*width)
	if item == 2:
		const H = preload("res://household.gd")
		layer.draw_texture_rect_region(H.ART,dest,H.cell(7))
	else:
		var tile := ART.get_width()/3.0
		layer.draw_texture_rect_region(ART,dest,Rect2(mini(item,2)*tile,0,tile,ART.get_height()))
