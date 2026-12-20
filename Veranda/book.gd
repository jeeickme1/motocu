extends RefCounted

const Diary = preload("res://diary.gd")
const H = preload("res://household.gd")
const TOPICS := ["Orte","Wünsche","Vormachen","Hochbeet","Kochen","Sauberkeit","Gefühle","Übung","Kleidung","Familie","Nest","Punkte","Schaukel"]
const WORDS := [
	"Wische zum Ortswechsel. Ein Tag mit Nacht dauert 15 Minuten. In Menüs steht die Zeit still.",
	"Die Blase zeigt, was deinem Flaum fehlt. Eine Beere aus dem Korb stillt seinen Hunger.",
	"Spiele acht Töne oder tippe acht Tanzschritte. Junge Flaums lernen die Folge beim Zuschauen.",
	"Auf der Lichtung findest du Holz und Samen. Die Gießkanne oder Regen lässt dein Beet wachsen.",
	"Eine Möhre und Kräuter ergeben in der Baumstube zwei Portionen Suppe. Ihr könnt sie teilen.",
	"Einige Flaums stören sich schon an Krümeln. Unter Putzen könnt ihr zusammen aufräumen.",
	"Arbeit macht hungrig und kostet Spaß und Nähe. Tröste traurige Flaums und lass wütenden Zeit.",
	"Übung gibt Sicherheit. Auch nach einer langen Spielzeit ohne Übung kennt dein Flaum das Rezept.",
	"Hut und Tuch kannst du kombinieren. Die eigenen Fellfarben bleiben unter der Kleidung erhalten.",
	"Im Nest unter „Momente“ findest du Geschenke, Lieder und Erinnerungen. Junge lernen beim Zuschauen.",
	"Ein Ei kostet fünf Punkte und brütet 15 Spielminuten. Lebt kein Flaum mehr, wartet ein Ei im Nest.",
	"Erfüllte Wünsche, neue Lektionen und gemeinsame Erfolge bringen Punkte. Deine Herzen bleiben dir.",
	"Tippe auf das Plus neben dem Nest. Zeig den Bau und schließe die Karte. Streiche später über den Sitz."
]
enum View { CLOSED, GUIDE, NEST, HISTORY, STOCK, MOMENTS, BUILD }
var workshop := preload("res://workshop.gd").new()
var view := View.CLOSED
var entries := []
var current := 0
var song := []
var delays := []
var beat := -1
var wait := 0.0
var prior := View.CLOSED
var topic := -1
var demo := -1.0
var offset := 0
var ui
var game
var diary
var hint := ""
var tutorial := -1
var dry_bed := -1
var age := 0.0
var next_tip := 1.0

func setup(parent) -> void:
	ui = parent
	game = ui.scene
	diary = game.diary
	workshop.setup(self)

func active() -> bool:
	return view != View.CLOSED

func show_help() -> void:
	prior = view
	open(View.GUIDE,context())

func close() -> void:
	beat = -1
	view = prior if view == View.GUIDE else View.CLOSED
	prior = View.CLOSED
	demo = -1
	ui.ui.queue_redraw()

func open(page: View, index := -1) -> void:
	view = page
	if page == View.BUILD: workshop.reset()
	beat = -1
	topic = index
	offset = 0
	hint = ""
	demo = -1
	ui.ui.queue_redraw()

func context() -> int:
	if view == View.BUILD: return 12
	if view == View.STOCK: return 3
	if view == View.NEST: return 10
	if view in [View.HISTORY,View.MOMENTS]: return 9
	if ui.panel == ui.Page.DAILY: return [3,4,5,8,7][ui.daily.tab]
	if ui.panel == ui.Page.FAMILY: return 9
	if ui.panel == ui.Page.LESSON: return 2
	if ui.panel == ui.Page.ALBUM: return 7
	if ui.selected != null: return 6 if ui.selected.feeling() >= 0 else 1
	return 0 if ui.modal_open() else -1

func rect(x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(ui.card_rect().position+Vector2(x,y),Vector2(w,h))

func tab(i: int) -> Rect2:
	var step := 164 if ui.wide else 96
	return rect(11+i*step,10,step-3,40)

func tile(i: int) -> Rect2:
	var n := 5 if ui.wide else 3
	var w := 109
	var h := 80
	return rect(15+i%n*w,55+i/n*h,w-5,h-5)

func action(i: int) -> Rect2:
	return rect(16+i*(274 if ui.wide else 164),244 if ui.wide else 399,268 if ui.wide else 159,48)

func tag(r: Rect2, title: String, on := true) -> void:
	ui.box(r,16,ui.MOSS if on else Color("f1e4c3"))
	ui.label(title,r.get_center()+Vector2(0,5),14,ui.CREAM if on else ui.PINE,true,true)

func sprite(i: int, p: Vector2, width: float) -> void:
	ui.ui.draw_texture_rect_region(Diary.ART,Rect2(p-Vector2.ONE*width/2,Vector2.ONE*width),Rect2(418*(i%3)+3,418*(i/3)+3,412,410))

func picture(i: int, p: Vector2, w: float, after := false) -> void:
	match i:
		0:
			var art = game.GLADE if after else game.LANDSCAPE
			ui.ui.draw_texture_rect(art,Rect2(p-Vector2(0.65,0.38)*w,Vector2(1.3,0.76)*w),false)
		1: ui.icon(5 if after else 2,p,w)
		2:
			if after: ui.icon(0,p,w)
			else: ui.ui.draw_texture_rect_region(game.PROPS,Rect2(p-Vector2(0.5,0.35)*w,Vector2(1,0.7)*w),Rect2(40,74,589,461))
		3: ui.item(0 if after else 8,p,w)
		4: ui.item(7 if after else 2,p,w)
		5: ui.item(3 if after else 9,p,w)
		6:
			if after: ui.icon(5,p,w)
			elif demo >= 0: sprite(mini(2,int(demo/2.0)),p,w)
			else: sprite(0,p,w)
		7:
			if after: ui.icon(6,p,w)
			else: ui.item(6,p,w)
		8: ui.item(15 if after else 12,p,w)
		9: ui.icon(1 if after else 0,p,w)
		10: sprite(8 if after else 7,p,w)
		12: workshop.picture(p,w,after)
		11:
			if after: sprite(7,p,w)
			else: ui.icon(6,p,w)

# A fingertip traces a gesture without dispatching an input event.
func hand(point: Vector2, t: float) -> void:
	var color := Color("ffe6bc")
	var tip := point+Vector2(0,6*absf(sin(t*PI)))
	ui.ui.draw_arc(point,13+fmod(t,1.0)*12,0,TAU,32,Color(1,0.92,0.58,1-fmod(t,1.0)),3,true)
	for border in [true,false]:
		var ink: Color = ui.PINE if border else color
		var extra := 2 if border else 0
		for i in 4:
			var start := tip+Vector2(7*i,0 if i==0 else 12+i*2)
			ui.ui.draw_circle(start,4+extra,ink,true,-1,true)
			ui.ui.draw_line(start,start+Vector2(0,30-start.y+tip.y),ink,8+extra*2,true)
		ui.ui.draw_circle(tip+Vector2(10,30),15+extra,ink,true,-1,true)
		ui.ui.draw_line(tip+Vector2(-12,21),tip+Vector2(1,34),ink,9+extra*2,true)

func preview(p: Vector2, w: float) -> void:
	var t := fmod(maxf(0,demo),2.6)
	var shift := smoothstep(0.1,1.25,t)
	var after := t > 1.35
	picture(topic,p,w,after)
	if demo >= 0 and not after:
		hand(p+Vector2((0.5-shift)*w if topic==0 else 0,7),t)

func paint() -> void:
	ui.backdrop()
	var origin: Vector2 = ui.card_rect().position
	if view == View.BUILD:
		workshop.paint()
		return
	if view == View.STOCK:
		paint_stock()
		return
	if view == View.GUIDE:
		sprite(6,origin+Vector2(37,28),42)
		ui.label("Almanach" if topic < 0 else TOPICS[topic],origin+Vector2(70,36),21,ui.PINE,true)
		if topic < 0:
			for i in TOPICS.size():
				var r := tile(i)
				ui.box(r,14,Color("f6e8c8"))
				picture(i,r.get_center()-Vector2(0,10),46)
				ui.label(TOPICS[i],Vector2(r.get_center().x,r.end.y-10),13,ui.PINE,true,true)
			return
		preview(origin+(Vector2(135,142) if ui.wide else Vector2(177,149)),138)
		var bounds := rect(251,72,298,140) if ui.wide else rect(28,253,298,128)
		ui.ui.draw_multiline_string(ui.font,bounds.position+Vector2(0,18),WORDS[topic],HORIZONTAL_ALIGNMENT_CENTER,bounds.size.x,17,-1,ui.PINE)
		tag(action(0),"Alle Themen",false)
		tag(action(1),"Zeig es mir")
		return
	tag(tab(0),"Nest",view == View.NEST)
	tag(tab(1),"Familie",view == View.HISTORY)
	tag(tab(2),"Momente",view == View.MOMENTS)
	if view == View.MOMENTS:
		paint_moments()
		return
	if view == View.HISTORY:
		paint_history()
		return
	var busy: bool = not diary.egg.is_empty()
	var center := origin+(Vector2(139,145) if ui.wide else Vector2(177,146))
	var late: bool = busy and diary.egg.age >= Diary.DURATION*0.68
	if busy and diary.egg.capsule:
		ui.ui.draw_texture_rect_region(ui.Family.ART,Rect2(center-Vector2(76,76),Vector2(152,152)),Rect2(836 if late else 418,0,418,410))
	else:
		sprite(8 if late else 7,center,152)
	var p := origin+(Vector2(397,89) if ui.wide else Vector2(177,255))
	ui.icon(6,p-Vector2(63,6),30)
	ui.label("1 Punkt" if diary.points == 1 else "%d Punkte" % diary.points,p+Vector2(14,0),21,ui.PINE,true,true)
	var count: float = diary.egg.age/Diary.DURATION if busy else float(diary.points)/Diary.PRICE
	ui.box(Rect2(p+Vector2(-111,19),Vector2(222,14)),7,Color("e4d1aa"))
	if count > 0: ui.box(Rect2(p+Vector2(-111,19),Vector2(222*minf(1,count),14)),7,ui.MOSS)
	var msg := "Noch %d Punkte bis zum Ei" % (Diary.PRICE-diary.points) if count < 1 else "Dein Ei ist bereit!"
	if diary.points == Diary.PRICE-1: msg = "Noch 1 Punkt bis zum Ei"
	if busy: msg = "Schlüpft in %s Min." % diary.remaining()
	elif diary.full(): msg = "Alle Schlafplätze sind belegt."
	ui.label(msg,p+Vector2(0,60),15,ui.PINE,true,true)
	var advice := "Schließe das Nest zum Brüten." if busy else "Erfülle Wünsche und zeige Neues."
	if game.residents.is_empty(): advice = "Du kannst dein Ei jetzt schlüpfen lassen."
	elif busy and diary.egg.has("carer"):
		advice = "Zuletzt gewärmt von "+diary.egg.carer
	ui.label(advice,p+Vector2(0,86),14,ui.MOSS,false,true)
	ui.label(hint,p+Vector2(0,111),13,ui.MOSS,true,true)
	var left := "Zur Familie"
	if diary.founder != "": left = "Gast einladen" if diary.partner() == "" else "Kapsel · 1 Beere"
	if game.residents.is_empty(): left = "Jetzt schlüpfen"
	tag(action(0),left,game.residents.is_empty())
	var can_buy: bool = not busy and count >= 1 and not diary.full()
	tag(action(1),"Zur Veranda" if busy else "Ei · 5 Punkte",busy or can_buy)
	if can_buy and not diary.seen.has(10):
		var r := action(1)
		ui.ui.draw_arc(r.position+Vector2(23,24),13,0,TAU,32,ui.GOLD,2,true)
		ui.icon(6,r.position+Vector2(23,24),20)

func paint_stock() -> void:
	var h = game.house
	var p: Vector2 = ui.card_rect().position
	ui.label("Vorräte",p+Vector2(22,38),22,ui.PINE,true)
	var titles := ["Holz","Beeren","Möhren","Kräuter","Beerensamen","Möhrensamen","Kräutersamen","Obststücke","Beerenmus","Kräutersuppe"]
	var values: Array = [h.wood,game.berries,h.carrots,h.herbs]+h.seeds+h.pantry
	for i in titles.size():
		var r := rect(14+(i/5)*(275 if ui.wide else 166),57+(i%5)*(36 if ui.wide else 64),270 if ui.wide else 161,33 if ui.wide else 58)
		ui.box(r,12,Color("f6e8c8"))
		var at := r.position+Vector2(18,r.size.y/2)
		if i<4: ui.stock_icon(i,at,28)
		elif i<7: ui.icon(7,at,27)
		elif i==7: ui.icon(2,at,27)
		else: ui.item(i-2,at,29)
		ui.label(titles[i],at+Vector2(17,4),14 if ui.wide else 12,ui.PINE,true)
		ui.label(str(values[i]),Vector2(r.end.x-19,at.y+4),13,ui.MOSS,true,true)
	tag(action(0),"Zur Lichtung",false)
	tag(action(1),"Hochbeete")

func person(i: int) -> Rect2:
	var step := (544 if ui.wide else 324)/maxi(3,game.residents.size())
	return rect(14+i*step,56,step-3,60)

func paint_history() -> void:
	for i in game.residents.size():
		var r := person(i)
		var who: String = game.residents[i].display_name
		ui.box(r,12,Color("f5e5c4"))
		ui.portrait(who,r.get_center()-Vector2(0,9),39)
		ui.label(who,r.get_center()+Vector2(0,21),11,ui.PINE,true,true)
	var origin: Vector2 = ui.card_rect().position
	if diary.events.is_empty():
		ui.label("Hier erscheinen eure Erlebnisse.",origin+Vector2(24,153),15)
	for i in mini(rows(),diary.events.size()-offset):
		var p := origin+Vector2(26,144+i*(29 if ui.wide else 35))
		ui.icon(7,p-Vector2(0,5),19)
		ui.label(diary.events[offset+i],p+Vector2(16,0),13,ui.PINE,true)
	tag(action(0),"Neuer",offset>0)
	tag(action(1),"Älter",offset+rows()<diary.events.size())

func rows() -> int:
	return 4 if ui.wide else 7

func click(p: Vector2) -> void:
	var card: Rect2 = ui.card_rect()
	if not card.has_point(p) or p.distance_to(card.position+Vector2(card.size.x-28,28)) < 24:
		close()
		return
	if view == View.BUILD:
		workshop.click(p)
		return
	if view == View.STOCK:
		if action(0).has_point(p):
			close()
			game.visit(3)
		elif action(1).has_point(p):
			close()
			game.visit(0)
			ui.daily.open(ui,0)
		return
	if view == View.GUIDE:
		if topic < 0:
			for i in TOPICS.size():
				if tile(i).has_point(p): topic = i
		elif action(0).has_point(p):
			topic = -1
			demo = -1
		elif action(1).has_point(p):
			demo = 0
		return
	for i in 3:
		if tab(i).has_point(p):
			if i == 2: show_card()
			else: open(View.NEST if i==0 else View.HISTORY)
			return
	if view == View.MOMENTS:
		moment_input(p)
		return
	if view == View.HISTORY:
		for i in game.residents.size():
			if person(i).has_point(p):
				close()
				ui.open_profile(game.residents[i])
				return
		if action(0).has_point(p): offset = maxi(0,offset-rows())
		if action(1).has_point(p) and offset+rows()<diary.events.size(): offset += rows()
		return
	if action(0).has_point(p):
		if game.residents.is_empty():
			close()
			game.visit(0)
			diary.tick(game,Diary.DURATION)
		elif diary.founder == "":
			close()
			ui.panel = ui.Page.FAMILY
		elif diary.partner() == "":
			var guest: Dictionary = diary.invite()
			if guest.is_empty():
				hint = "Gerade ist kein Platz frei."
				return
			var actor = game.add_relative(guest,false)
			game.save_game()
			close()
			game.visit(actor.room)
			ui.show_message(guest.who+" ist eingezogen!",5)
		elif diary.begin(game,true): show_egg()
		else: hint = "Nest, zwei Erwachsene und Beere nötig."
	elif action(1).has_point(p):
		if not diary.egg.is_empty() or diary.begin(game): show_egg()
		else: hint = "Alle Plätze sind belegt." if diary.full() else "Erfülle den nächsten Wunsch."

func show_egg() -> void:
	close()
	game.visit(0)
	game.save_game()
	ui.show_message("Das Nest steht auf der Veranda",5)

func finish_tip() -> void:
	if tutorial < 0: return
	diary.seen[tutorial] = true
	tutorial = -1
	next_tip = game.time+6.0

func tick(dt: float) -> void:
	if view == View.BUILD: workshop.tick(dt)
	if beat >= 0: play_step(dt)
	if demo >= 0:
		demo += dt
		if demo > 5.2: demo = -1
		ui.ui.queue_redraw()
	if ui.modal_open() or game.frozen: return
	if tutorial >= 0:
		age += dt
		if age >= 3.2: finish_tip()
	if game.time < next_tip or tutorial >= 0: return
	var tips := [0] if game.room == 0 else []
	if diary.points >= Diary.PRICE and diary.egg.is_empty(): tips.append(10)
	if game.room == 0:
		for i in game.house.beds.size():
			if game.house.bed_action(i) == H.WATER:
				dry_bed = i
				tips.append(3)
				break
	if game.house.dirt[game.room] != 0 and game.here().any(func(a): return a.frustration > 0.38): tips.append(5)
	if game.here().any(func(a): return game.rituals.can_watch(a)): tips.append(2)
	for id in tips:
		if not diary.seen.has(id):
			tutorial = id
			age = 0
			break

func paint_tip() -> void:
	if tutorial < 0: return
	var p: Vector2
	match tutorial:
		0:
			var t := smoothstep(0,1.6,fmod(age,1.6))
			p = ui.screen*Vector2(0.72-0.44*t,0.45)
			var r := Rect2(ui.screen.x-67*t,ui.screen.y*0.39,96,60)
			ui.ui.draw_texture_rect_region(game.ROOMS,r,Rect2(0,0,1254,625))
		2: p = game.to_global(game.bowl-Vector2(0,44)*game.unit)/ui.factor
		3:
			p = game.to_global(game.station(0,H.WATER,dry_bed)-Vector2(0,155)*game.unit)/ui.factor
			ui.item(8,p,62)
		5:
			p = ui.daily_button().get_center()
			var from: Vector2 = ui.thought(game.here()[0]) if game.here().size() else p
			for i in 7: ui.ui.draw_circle(from.lerp(p,i/7.0),3,ui.GOLD)
		10: p = ui.nest_button().get_center()
	hand(p,age)

# Only indices go in the page history. One shared moment can appear in both albums.
func show_card(id := -1, who := "") -> void:
	open(View.MOMENTS)
	entries.clear()
	current = 0
	for i in range(game.life.cards.size()-1,-1,-1):
		var c: Dictionary = game.life.cards[i]
		if c.get("status","") == "unterwegs": continue
		if who == "" or who in [c.who,c.get("other",""),c.get("source","")] or who in c.get("builders",[]):
			if id == i: current = entries.size()
			entries.append(i)

func actions(c: Dictionary) -> Array:
	if c.kind == "gift" and c.status == "für dich": return ["Annehmen","Ausstellen","Teilen"]
	if c.kind == "memory":
		var items := ["Blume pflanzen"] if game.life.flower != entries[current] else []
		if game.residents.is_empty(): items.append("Zum Nest")
		return items
	if c.kind == "farewell" and not c.has("group") and game.member(c.who) != null:
		return ["Zusammen sein"]
	if c.has("notes"):
		return ["Original","Variante"] if c.has("original") else ["Lied anhören"]
	return []

func option(i: int, n: int) -> Rect2:
	var w := (352 if ui.wide else 326)/n
	return rect((201 if ui.wide else 16)+i*w,193 if ui.wide else 347,w-4,42)

func paint_moments() -> void:
	var pos: Vector2 = ui.card_rect().position
	var mid := pos+(Vector2(379,0) if ui.wide else Vector2(177,151))
	var photo := pos+(Vector2(103,143) if ui.wide else Vector2(177,125))
	if entries.is_empty():
		sprite(6,photo,119)
		ui.label("Hier sammeln wir eure Geschichten.",mid+Vector2(0,116),16,ui.PINE,true,true)
		ui.label("Spielt zusammen oder zeigt ein Lied.",mid+Vector2(0,143),15,ui.MOSS,false,true)
		return
	var c: Dictionary = game.life.cards[entries[current]]
	var cell: int = c.face
	var portrait := photo-Vector2(16,0)
	ui.ui.draw_circle(portrait,62,Color("f6dfaa"),true,-1,true)
	ui.ui.draw_texture_rect_region(ui.Family.ART,Rect2(portrait-Vector2.ONE*55,Vector2.ONE*110),Rect2(cell%3*418+2,cell/3*418+2,413,401))
	if c.outfit[0] >= 0: ui.item(c.outfit[0],portrait-Vector2(0,38),58)
	if c.outfit[1] >= 0: ui.item(c.outfit[1],portrait+Vector2(0,37),35)
	var badge := photo+Vector2(45,28)
	if c.has("group"):
		for i in c.group.size():
			var face: int = c.group[i]
			var center := photo+Vector2((i-(c.group.size()-1)*0.5)*27,47)
			ui.ui.draw_texture_rect_region(ui.Family.ART,Rect2(center-Vector2.ONE*21,Vector2.ONE*42),Rect2(face%3*418+2,face/3*418+2,413,401))
	elif c.kind == "gift": game.life.draw_token(ui.ui,c.gift,badge,79)
	elif c.kind == "memory": game.life.draw_token(ui.ui,3,badge,79)
	elif c.kind == "recipe": ui.item(7,badge,62)
	elif c.kind == "song": picture(2,badge,57)
	else: ui.icon(5,badge,43)
	ui.label(c.who+"  ·  "+game.life.STAGES[c.stage],mid+Vector2(0,75),19,ui.PINE,true,true)
	var sub: String = game.PLACES[c.room]
	if c.kind == "gift": sub = game.life.GIFTS[c.gift]+"  ·  "+c.status
	elif c.kind == "memory" and game.life.flower == entries[current]: sub = "Eine Blume auf der Veranda"
	elif c.has("source") and c.kind == "song": sub = "Regenlied  ·  von "+("dir" if c.source == "Dir" else c.source)
	ui.label(sub,mid+Vector2(0,97),14,ui.MOSS,true,true)
	ui.ui.draw_multiline_string(ui.font,mid+Vector2(-156,121),c.text,HORIZONTAL_ALIGNMENT_CENTER,312,15,-1,ui.PINE)
	if c.has("notes"):
		var notes: Array = song if beat >= 0 else c.notes
		for i in notes.size():
			var center := mid+Vector2((i-(notes.size()-1)*0.5)*35,174)
			ui.ui.draw_circle(center,14,ui.GOLD if beat == i+1 else Color("f6dfaa"),true,-1,true)
			ui.label(ui.Rituals.signs(0,notes.size())[notes[i]],center+Vector2(0,5),13,ui.PINE,true,true)
	var choices := actions(c)
	for i in choices.size(): tag(option(i,choices.size()),choices[i])
	tag(action(0),"Neuer",current>0)
	tag(action(1),"Älter",current+1<entries.size())

func moment_input(p: Vector2) -> void:
	if entries.is_empty(): return
	if action(0).has_point(p) or action(1).has_point(p):
		current = clampi(current+(-1 if action(0).has_point(p) else 1),0,entries.size()-1)
		beat = -1
		return
	var id: int = entries[current]
	var c: Dictionary = game.life.cards[id]
	var choices := actions(c)
	for i in choices.size():
		if not option(i,choices.size()).has_point(p): continue
		if c.kind == "gift":
			game.life.respond(id,i)
		elif c.kind == "memory":
			if choices[i] == "Zum Nest":
				open(View.NEST)
			else:
				game.life.flower = id
				game.diary.note("Eine Blume für "+c.who+" wächst.")
				game.rear.queue_redraw()
				game.save_game()
		elif choices[i] == "Zusammen sein":
			game.life.gather(c)
		elif c.has("notes"):
			song = c.original if i == 0 and c.has("original") else c.notes
			delays = c.delays
			beat = 0
			wait = 0
		return

func play_step(dt: float) -> void:
	wait -= dt
	if wait > 0: return
	if beat >= song.size():
		beat = -1
	else:
		# Explicit replay is local to this page and leaves the ambient sound setting alone.
		var voice: int = song[beat] + (game.sounds.EFFECTS.size() if song.size() == 8 else 0)
		game.sounds.voices[voice].play()
		wait = delays[beat] if beat < delays.size() else 0.7
		beat += 1
	ui.ui.queue_redraw()
