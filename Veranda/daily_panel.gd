extends RefCounted

const H = preload("res://household.gd")
const NAMES := ["Beete","Küche","Putzen","Kleidung","Wissen"]
var ui
var scene
var house
var tab := 0
var actor
var choice := 0
var bed := 0
var hint := ""

func open(parent, page: int, pupil = null) -> void:
	ui = parent
	scene = ui.scene
	house = scene.house
	ui.open_profile(null)
	ui.panel = ui.Page.DAILY
	tab = page
	actor = pupil
	if actor == null and scene.here().size(): actor = scene.here()[0]
	if actor == null and tab >= 3:
		if scene.residents.is_empty():
			ui.open_profile(null)
			ui.book.open(ui.book.View.NEST)
			return
		actor = scene.residents[0]
	choice = 0
	hint = ""

func rect(x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(ui.card_rect().position+Vector2(x,y),Vector2(w,h))

func tab_rect(i: int) -> Rect2:
	var step := 100 if ui.wide else 59
	return rect(9+i*step,10,step-2,38)

func people() -> Array:
	return scene.residents if tab >= 3 else scene.here()

func face(i: int) -> Rect2:
	var step := (524 if ui.wide else 328)/maxi(4,people().size())
	return rect(14+i*step,55,step-4,38)

func opt(i: int, n: int) -> Rect2:
	var w := (323 if not ui.wide else 254)/n
	return rect(16+i*w,104,w-4,89 if ui.wide else 93)

func detail(y: int) -> Vector2:
	return ui.card_rect().position+(Vector2(411,110+y) if ui.wide else Vector2(177,223+y))

func submit(secondary: bool) -> Rect2:
	return rect(15+(274 if ui.wide else 164)*int(secondary),244 if ui.wide else 399,269 if ui.wide else 159,48)

func tag(r: Rect2, title: String, active: bool, px := 14) -> void:
	ui.box(r,14,ui.MOSS if active else Color("efe3c1"))
	ui.label(title,r.get_center()+Vector2(0,5),px,ui.CREAM if active else ui.PINE,true,true)

func line(y: int, title: String, large := false) -> void:
	ui.label(title,detail(y),17 if large else 13,ui.PINE if large else ui.MOSS,large,true)

func options() -> Array:
	match tab:
		0: return [[0,4,5],H.CROPS]
		1: return [[2,6,7],["Obst","Mus","Suppe"]]
		2: return [range(H.MESSES.size()),["Fegen","Spülen","Räumen"]]
		_: return [[12,13,14,15],["Hut","Mütze","Fliege","Tuch"]]

func action() -> int:
	if tab == 0: return house.bed_action(bed)
	return H.COOK if tab == 1 else H.CLEAN_UP

func slot() -> int:
	return bed if tab == 0 else choice

func bed_rect(i: int) -> Rect2:
	return rect(16+i*(63 if ui.wide else 81),199 if ui.wide else 339,60 if ui.wide else 78,40)

func paint() -> void:
	ui.backdrop()
	for i in NAMES.size():
		tag(tab_rect(i),NAMES[i],tab == i,14 if ui.wide else 12)
	var group := people()
	if group.is_empty():
		ui.label("Niemand hier",face(0).position+Vector2(2,24),14,ui.MOSS)
		tag(rect(157,55,175,38),"Zum Lernen rufen",true)
	for i in group.size():
		var r := face(i)
		var active: bool = group[i] == actor
		ui.box(r,16,ui.MOSS if active else Color("efe3c1"))
		if r.size.x >= 74: ui.portrait(group[i].display_name,r.position+Vector2(18,19),33)
		ui.label(group[i].display_name,r.get_center()+Vector2(15 if r.size.x>=74 else 0,5),11 if group[i].display_name.length()>4 else 13,ui.CREAM if active else ui.PINE,true,true)
	if tab == 4:
		paint_knowledge()
		return
	var menu := options()
	for i in menu[0].size():
		var r := opt(i,menu[0].size())
		ui.box(r,16,Color("f9dea1") if choice == i else Color("f1e7c9"),ui.GOLD if choice == i else Color.TRANSPARENT)
		var at := r.get_center()-Vector2(0,10)
		if tab == 2:
			H.draw_mess(ui.ui,i,at,63)
		elif i == 0 and tab in [0,1]:
			ui.icon(2,at,57)
		else:
			ui.item(menu[0][i],at,minf(65,r.size.x-3))
		ui.label(menu[1][i],r.get_center()+Vector2(0,34),13,ui.PINE,true,true)
	var main := ""
	var ask := "Fragen"
	var can_ask := actor != null
	var extra := ""
	match tab:
		0:
			var b: Dictionary = house.beds[bed]
			for i in house.beds.size():
				var title := "Beet " if house.beds[i].built else "+ Bau "
				tag(bed_rect(i),title+str(i+1),bed == i,12)
			line(0,"Hochbeet "+str(bed+1),true)
			line(23,"%d Holz   ·   %d Samen für %s" % [house.wood,house.seeds[choice],H.CROPS[choice]])
			var state := "Bauen kostet 2 Holz." if house.wood >= 2 else "Holz findest du auf der Lichtung."
			main = "Bauen · 2 Holz" if house.wood >= H.COST else "Holz holen"
			can_ask = can_ask and action() > 0
			if b.built:
				state = "Wähle oben eine Sorte."
				main = "Säen"
				if b.crop >= 0:
					state = "%s  ·  %d %%  ·  %s" % [H.CROPS[b.crop],floori(b.growth*100),"trocken" if action() == H.WATER else "feucht"]
					main = "Ernten" if action() == H.HARVEST else ("Gießen" if action() == H.WATER else "Wachsen lassen")
			line(46,state)
			extra = "Freien Platz mit + Bau wählen." if not b.built else "Weitere Beete über + Bau."
			if house.beds.all(func(plot): return plot.built): extra = "Alle vier Beete stehen."
		1:
			line(0,H.RECIPES[choice],true)
			line(22,H.INGREDIENTS[choice]+"   ·   %d Portionen" % house.pantry[choice])
			line(43,"Vorrat   %d Beeren   %d Möhren   %d Kräuter" % [scene.berries,house.carrots,house.herbs])
			var steps := " · ".join(H.STEPS[choice])
			ui.label(steps,detail(65),11 if ui.wide and choice == 2 else 13,ui.MOSS,false,true)
			if actor != null:
				var retry: String = actor.practice_log.get(5+choice,{}).get("retry","")
				extra = actor.display_name+"   ·   "+(actor.confidence(5+choice) if retry == "" else retry+" üben")
			main = "Kochen"
		2:
			line(0,scene.PLACES[scene.room]+" · %d %% sauber" % house.cleanliness(scene.room),true)
			line(26,H.MESSES[choice])
			line(49,"Hier gibt es etwas zu tun." if house.dirt[scene.room] & (1<<choice) else "Schon sauber")
			main = H.CLEAN[choice]
			extra = "Saubere Räume machen Freude."
		3:
			var enabled: bool = actor.outfit[choice/2] == 12+choice
			line(0,actor.display_name+" · "+menu[1][choice],true)
			line(28,"Kombiniere Hut oder Mütze mit")
			line(48,"einer Fliege oder einem Halstuch.")
			main = "Ausziehen" if enabled else "Anziehen"
			ask = "Alles ablegen"
			can_ask = true
			extra = "Jeder hat seine eigene Garderobe."
	if tab < 2 and scene.room != tab:
		main = "Zur "+scene.PLACES[tab]
		can_ask = false
		extra = "Besuche die "+scene.PLACES[tab]+"."
	elif actor != null and tab < 3:
		ask = actor.display_name+" fragen"
	if tab < 3 and action() != H.BUILD and house.jobs.has(scene.room) and (tab == scene.room or tab == 2):
		extra = house.progress(scene.room)+" · Menü schließen"
	line(92 if ui.wide else 103,hint if hint else extra)
	tag(submit(false),main,true)
	tag(submit(true),ask if can_ask else "Fragen",can_ask,14 if can_ask else 12)

func paint_knowledge() -> void:
	for i in 8:
		var col := i/4 if ui.wide else 0
		var row := i%4 if ui.wide else i
		var r := rect(13+col*277,100+row*(40 if ui.wide else 39),271 if ui.wide else 328,36)
		ui.box(r,10,Color("f1e7c9"))
		ui.label(H.SKILLS[i],r.position+Vector2(9,23),13,ui.PINE,true)
		var source: String = actor.practice_log.get(i,{}).get("source","")
		var text: String = actor.confidence(i)
		if source: text += " · von "+("dir" if source == "Dir" else source)
		ui.label(text,r.position+Vector2(110,23),12,ui.MOSS)
	var pt := rect(18,275 if ui.wide else 434,0,0).position
	ui.label("Lieblingsessen   ·   "+H.RECIPES[actor.favorite_dish()],pt,14,ui.PINE,true)

func click(p: Vector2) -> void:
	hint = ""
	for i in 5:
		if tab_rect(i).has_point(p):
			open(ui,i,actor if i >= 3 or actor in scene.here() else null)
			if i == 2: select_mess()
			return
	var group := people()
	if group.is_empty() and rect(157,55,175,38).has_point(p):
		hint = scene.call_for_help()
		if scene.here().size(): actor = scene.here()[0]
		return
	for i in group.size():
		if face(i).has_point(p):
			actor = group[i]
			return
	if tab == 4: return
	var n: int = options()[0].size()
	for i in n:
		if opt(i,n).has_point(p):
			choice = i
			return
	if tab == 0:
		for i in house.beds.size():
			if bed_rect(i).has_point(p):
				bed = i
				return
	var ask := submit(true).has_point(p)
	if not ask and not submit(false).has_point(p): return
	if tab == 3:
		if ask:
			actor.outfit = [-1,-1]
		else:
			var item := choice+12
			actor.outfit[choice/2] = -1 if actor.outfit[choice/2] == item else item
		actor.queue_redraw()
		scene.save_game()
		ui.open_profile(null)
		return
	if tab < 2 and scene.room != tab:
		if not ask:
			scene.visit(tab)
			open(ui,tab)
		return
	if ask and (actor == null or action() <= 0): return
	if action() == H.BUILD and house.wood < H.COST:
		scene.visit(3)
		ui.open_profile(null)
		ui.show_message("Sammle Holz und tippe dann auf Zurück",7,4)
		return
	var error: String = house.problem(scene.room,action(),slot(),choice)
	if error:
		hint = error
		if action() == -1: ui.open_profile(null)
		return
	var result: String
	if ask:
		result = house.request(actor,action(),slot(),choice)
	else:
		if action() == H.WATER: scene.diary.seen[3] = true
		if action() == H.CLEAN_UP: scene.diary.seen[5] = true
		result = house.start(scene.room,action(),slot(),choice)
	ui.open_profile(null)
	ui.show_message(result,7,3.0)

func select_mess() -> void:
	choice = maxi(0,house.first_mess(scene.room))
