extends CanvasLayer

const Lumi = preload("res://moosflaum.gd")
const ICONS = preload("res://art/care.png")
const CREAM := Color("fff7de")
const PINE := Color("214537")
const MOSS := Color("39674f")
const GOLD := Color("eab467")
const TINT := [Color("e27b4f"),Color("9580bb"),Color("419c9e"),Color("e87385"),Color("e8a133")]
const NEEDS := ["Sättigung", "Energie", "Spielspaß", "Nähe", "Fitness"]
const Family = preload("res://family.gd")
const Book = preload("res://book.gd")
var book := Book.new()
var down := false
var pressed_at := Vector2.ZERO
var swipe_allowed := false
var on_seat := false
var focus := 2
const Rituals = preload("res://rituals.gd")
enum Page { NONE, LESSON, HOME, PLACES, FAMILY, ALBUM, DAILY }
const H = preload("res://household.gd")
var daily := preload("res://daily_panel.gd").new()
var panel := Page.NONE
var pupil
var lesson := 0
var notes := []
var delays := []
var last_press := 0
var ui := Node2D.new()
var gestures: Array[Sprite2D] = []
var selected = null
var scene
var screen := Vector2.ZERO
var factor := 1.0
var wide := false
var message := ""
var message_icon := -1
var timer := 0.0
var font: Font
var bold := FontVariation.new()

func _ready() -> void:
	scene = get_parent()
	book.setup(self)
	font = ThemeDB.fallback_font
	bold.base_font = font
	bold.variation_embolden = 0.55
	add_child(ui)
	ui.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# The original dance frames need the same alpha cutoff as the on-stage sprites.
	for i in Rituals.POSES.size():
		var gesture := Sprite2D.new()
		gesture.hframes = 3
		gesture.vframes = 3
		gesture.frame = Rituals.POSES[i]
		gesture.flip_h = i == 2
		gesture.rotation = [0.0,0.0,-0.16,0.16,0.0,0.45,0.18,0.0][i]
		gesture.scale = Vector2.ONE*(32.0/418)
		gesture.hide()
		ui.add_child(gesture)
		gestures.append(gesture)
	ui.draw.connect(paint)
	if not scene.family.invited:
		timer = 0
	elif scene.family.growing():
		show_message("Die Samenkapsel wartet in der Stube",7,5.0)
	else:
		show_message("Tippe auf Vormachen",6,5.0)

func layout(pixels: Vector2) -> void:
	wide = pixels.aspect() > 1.28
	factor = minf(pixels.x/610.0,pixels.y/358.0) if wide else minf(pixels.x/384.0,pixels.y/570.0)
	# Keep the world visible on tablets and on very large displays.
	factor = minf(factor, maxf(1.0,pixels.y/570.0)) if wide else factor
	screen = pixels/factor
	ui.scale = Vector2.ONE*factor
	ui.queue_redraw()

func modal_open() -> bool:
	return book.active() or selected != null or panel != Page.NONE

func open_profile(actor) -> void:
	panel = Page.NONE
	selected = actor
	if actor != null:
		scene.visit(actor.room)
		actor.look_time = 1.4
	timer = 0
	ui.queue_redraw()

func show_message(text: String, icon: int, duration := 2.2) -> void:
	timer = duration
	message = text
	message_icon = icon
	ui.queue_redraw()

func feedback(actor, need: int, earned: bool) -> void:
	var responses := [" ist satt", " ist ausgeruht", " hat sich ausgetobt", " schnurrt zufrieden"," ist fit!"]
	if earned and scene.total_hearts() <= 15 and scene.total_hearts() % 3 == 0:
		show_message("Neue Blumen auf der Veranda!",8,3.8)
	elif earned:
		show_message(actor.display_name + responses[need] + "  +1",5,3.0)
	else:
		show_message(actor.display_name + responses[need],need+2)

func _process(dt: float) -> void:
	book.tick(dt)
	if modal_open() or scene.frozen:
		return
	timer = maxf(0,timer-dt)
	ui.queue_redraw()

func hud_offset() -> int:
	return 0 if wide else 40

func stock_button() -> Rect2:
	if wide:
		var gap := daily_button().position.x-nest_button().end.x
		var width := minf(390,gap-12)
		return Rect2(nest_button().end.x+(gap-width)/2,70,width,38)
	return Rect2((screen.x-364)/2,5,364,38)

func stock_icon(i: int, p: Vector2, width: float) -> void:
	match i:
		0: item(10,p,width)
		1: icon(2,p,width)
		2: item(4,p,width)
		3: item(5,p,width)
		4: icon(7,p,width)
		5: item(7,p,width)

func paint_stock() -> void:
	var r := stock_button()
	var h = scene.house
	var amounts := [h.wood,scene.berries,h.carrots,h.herbs,h.seeds[0]+h.seeds[1]+h.seeds[2],h.pantry[0]+h.pantry[1]+h.pantry[2]]
	box(r,18,CREAM,GOLD,true)
	var step := (r.size.x-8)/amounts.size()
	var width := minf(29,step*0.52)
	for i in amounts.size():
		var p := r.position+Vector2(4+step*i,19)
		stock_icon(i,p+Vector2(width/2,0),width)
		var count := str(amounts[i]) if amounts[i]<100 else "99+"
		label(count,p+Vector2((width+step)*0.5,5),11 if step < 48 or count.length()>2 else 14,PINE,true,true)

func avatar(actor) -> Rect2:
	if scene.residents.size() > 2:
		var step := mini(49 if wide else 60,(196 if wide else 240)/scene.residents.size())
		return Rect2(10+step*scene.residents.find(actor),9+hud_offset(),step-4,56)
	return Rect2(14 + 99*scene.residents.find(actor),15+hud_offset(),93,48)

func card_rect() -> Rect2:
	var dim := Vector2(574,307) if wide else Vector2(354,462)
	var origin := (screen-dim)*0.5
	origin.y = maxf(48,origin.y)
	return Rect2(origin,dim)

func row_rect(i: int) -> Rect2:
	var origin := card_rect().position
	return Rect2(origin + (Vector2(242,48+i*50) if wide else Vector2(13,178+i*50)),
		Vector2(319 if wide else 328,47))

func head(actor) -> Vector2:
	var p: Vector2 = actor.global_position
	p.y -= actor.height * actor.scale.y * scene.scale.y * (0.67 if actor.frame == 8 else 1.0)
	return p/factor

func thought(actor) -> Vector2:
	var p := head(actor) + Vector2(0,-29+sin(scene.time*2.7+actor.side)*3)
	if scene.rituals.performer == actor or scene.rituals.witness == actor:
		p.x = clampf(p.x,44,screen.x-44)
	return Vector2(clampf(p.x,30,screen.x-30),maxf(136 if wide else 224,p.y))

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if book.active(): book.close()
			elif modal_open(): open_profile(null)
			else: scene.frozen = not scene.frozen
			ui.queue_redraw()
		elif event.keycode == KEY_M:
			toggle_sound()
		elif event.keycode == KEY_SPACE and not modal_open():
			scene.frozen = not scene.frozen
			ui.queue_redraw()
	# Godot forwards primary touches as mouse events. Commit taps only on release.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = event.position/factor
		if event.pressed:
			pressed_at = p
			down = true
			on_seat = not modal_open() and not scene.frozen and scene.swing.ready() and scene.swing.hit(scene.to_local(p*factor))
			swipe_allowed = not modal_open() and not scene.frozen and p.y > (112 if wide else 200) and p.y < screen.y-63
		elif down:
			down = false
			var delta := p-pressed_at
			if on_seat and not modal_open() and not scene.frozen and absf(delta.x) >= 12:
				scene.swing.push(delta.x)
				ui.queue_redraw()
				return
			if swipe_allowed and not modal_open() and not scene.frozen and absf(delta.x) >= 55 and absf(delta.x) > absf(delta.y)*1.5:
				book.finish_tip()
				scene.diary.seen[0] = true
				scene.visit(posmod(scene.room-int(signf(delta.x)),scene.PLACES.size()))
				scene.save_game()
				timer = 0
				ui.queue_redraw()
			elif delta.length() < 18:
				click(p)

func book_button() -> Rect2:
	if modal_open(): return Rect2(screen.x/2-67,card_rect().position.y-46,134,41)
	return Rect2(back_button().end.x+7,back_button().position.y,44,40)

func nest_button() -> Rect2:
	return Rect2(back_button().end.x+58,back_button().position.y,95,40)

func menu_button() -> Rect2:
	return Rect2(screen/2-Vector2(103,27),Vector2(206,54))

func toggle_sound() -> void:
	scene.sounds.enabled = not scene.sounds.enabled
	scene.sounds.play_note(1)
	scene.save_game()
	ui.queue_redraw()

func click(p: Vector2) -> void:
	ui.queue_redraw()
	book.finish_tip()
	if not scene.frozen and book.view != Book.View.GUIDE and book_button().has_point(p):
		book.show_help()
		return
	if book.active():
		book.click(p)
		return
	if not modal_open() and not scene.frozen and stock_button().has_point(p):
		book.open(Book.View.STOCK)
		return
	if not modal_open() and not scene.frozen and nest_button().has_point(p):
		book.open(Book.View.NEST)
		return
	if modal_open():
		var card := card_rect()
		if not card.has_point(p) or p.distance_to(card.position+Vector2(card.size.x-28,28)) < 25:
			open_profile(null)
			return
		if panel == Page.DAILY:
			daily.click(p)
			return
		if panel == Page.ALBUM and moments_button().has_point(p):
			book.show_card(-1,selected.display_name)
			return
		if panel == Page.ALBUM and knowledge_button().has_point(p):
			daily.open(self,4,selected)
			return
		if panel in [Page.LESSON,Page.HOME,Page.PLACES,Page.FAMILY]:
			panel_input(p)
			return
		if album_button().has_point(p):
			panel = Page.NONE if panel == Page.ALBUM else Page.ALBUM
			return
		if panel == Page.ALBUM:
			return
		for i in 5:
			if row_rect(i).has_point(p):
				scene.offer(i,selected)
				return
		return
	if p.distance_to(Vector2(screen.x-39,39+hud_offset())) < 25:
		scene.frozen = not scene.frozen
		return
	if p.distance_to(Vector2(screen.x-93,39+hud_offset())) < 25:
		toggle_sound()
		return
	if scene.frozen:
		if menu_button().has_point(p):
			scene.return_home.emit()
			return
		scene.frozen = false
		return
	for animal in scene.here():
		if has_gift(animal) and gift_button(animal).has_point(p):
			book.show_card(animal.gift)
			return
		if animal.angry <= 0 and wants_cleaning(animal) and p.distance_to(thought(animal)) < 28:
			daily.open(self,2,animal)
			daily.select_mess()
			return
		if animal.praise_time > 0 and praise_rect(animal).has_point(p):
			scene.rituals.praise(animal)
			return
	for i in 3:
		if tool_rect(i).has_point(p):
			open_tool(i)
			return
	if back_button().has_point(p):
		scene.visit(scene.previous)
		return
	if daily_button().has_point(p):
		daily.open(self,1 if scene.room == 1 else (0 if scene.room == 0 else 2))
		if daily.tab == 2: daily.select_mess()
		return
	if scene.swing.hit(scene.to_local(p*factor)):
		book.open(Book.View.BUILD)
		return
	if scene.room == 3 and garden_button().has_point(p):
		show_message(scene.house.start(3,H.GATHER,0),7)
		return
	if scene.room == 2 and garden_button().has_point(p):
		scene.tend()
		return
	for animal in scene.residents:
		if avatar(animal).has_point(p) or (animal.room == scene.room and (animal.wish() >= 0 or animal.angry > 0) and p.distance_to(thought(animal)) < 28):
			open_profile(animal)
			return
	var world: Vector2 = scene.to_local(p*factor)
	if scene.room == 0 and not scene.diary.egg.is_empty() and world.distance_to(scene.nest_position()) < 95*scene.unit:
		book.open(Book.View.NEST)
		return
	if scene.room == 1 and scene.family.growing() and world.distance_to(scene.seed_position()) < 80*scene.unit:
		panel = Page.FAMILY
		focus = 3
		return
	if scene.painted_hug() and scene.lio.room == scene.room and world.distance_to(scene.hug_spot()-Vector2(0,164*scene.unit)) < 176*scene.unit:
		open_profile(scene.lio if world.x < scene.size.x/2 else scene.pip)
		return
	# The floor icons are drawn on the same foreground layer as the basket.
	for kind in H.MESSES.size():
		if not scene.house.dirt[scene.room] & (1 << kind): continue
		var point: Vector2 = scene.station(scene.room,H.CLEAN_UP,kind)
		if world.distance_to(point) <= maxf(63*scene.unit,22*factor/scene.scale.x):
			daily.open(self,2)
			daily.choice = kind
			return
	# Prefer a visible prop over the corners of a character's bounding box.
	var reach: float = maxf(24*factor/scene.scale.x,80*scene.unit)
	if world.distance_to(scene.basket-Vector2(0,63)*scene.unit) < reach:
		quick_action(Lumi.Need.FOOD)
		return
	if world.distance_to(scene.bowl-Vector2(0,40)*scene.unit) < reach:
		if scene.rituals.performer != null:
			return
		scene.diary.seen[2] = true
		scene.strike(null,0)
		for animal in scene.here():
			if animal.care == -1 and animal.mood not in [Lumi.Mood.SLEEP,Lumi.Mood.SNACK]:
				animal.invited = true
		show_message("Ein Takt für die beiden", 6)
		return
	var local: Array = scene.here()
	local.sort_custom(func(a,b): return a.z_index > b.z_index)
	for actor in local:
		var h: float = actor.height*actor.scale.x
		if Rect2(actor.position-Vector2(h*0.53,h+actor.lift),Vector2(h*1.06,h*1.08+actor.lift)).has_point(world):
			open_profile(actor)
			return
	if scene.room == 1 and scene.kitchen_rect().has_point(world):
		daily.open(self,1)
		return
	for i in (scene.house.beds.size() if scene.room == 0 else 2):
		var at: Vector2 = scene.station(scene.room,H.SOW,i)-Vector2(0,82)*scene.unit
		if at.distance_to(world) < 109*scene.unit:
			if scene.room == 0:
				daily.open(self,0)
				daily.bed = i
				return
			if scene.room == 3:
				show_message(scene.house.start(3,H.GATHER,0),7)
				return
	if world.distance_to(scene.butterfly) < maxf(30*factor/scene.scale.x,40):
		quick_action(Lumi.Need.PLAY)
		return
	show_message("Tippe auf Orte oder ein Porträt",7)

func quick_action(need: int) -> void:
	var best = null
	for animal in scene.here():
		if animal.available(need) and animal.mood not in [Lumi.Mood.SLEEP,Lumi.Mood.SNACK]:
			if best == null or animal.levels()[need] < best.levels()[need]:
				best = animal
	if best != null:
		scene.offer(need,best)
	else:
		show_message("Gerade braucht das niemand",7)

func box(rect: Rect2, radius: int, fill: Color, edge := Color.TRANSPARENT, shadow := false) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	if edge.a > 0:
		style.set_border_width_all(2)
		style.border_color = edge
	if shadow:
		style.shadow_color = Color("29170e55")
		style.shadow_offset = Vector2(0,3)
		style.shadow_size = 5
	ui.draw_style_box(style,rect)

func label(text: String, pos: Vector2, px: int, ink := PINE, strong := false, centered := false) -> void:
	var f: Font = bold if strong else font
	if centered:
		pos.x -= f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x * 0.5
	ui.draw_string(f,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)

func icon(index: int, center: Vector2, width: float, alpha := 1.0) -> void:
	var src := Rect2(index%3*418+2,index/3*418+2,414,414)
	if index == 8:
		src = Rect2(826,830,425,407)
	ui.draw_texture_rect_region(ICONS,Rect2(center-Vector2.ONE*width/2,Vector2.ONE*width),src,Color(1,1,1,alpha))

func paint() -> void:
	for gesture in gestures: gesture.hide()
	if book.active():
		book.paint()
	else:
		paint_game()
	if scene.frozen:
		book.tag(menu_button(),"Zum Hauptmenü")
		return
	if book.view != Book.View.GUIDE:
		var r := book_button()
		box(r,18,CREAM,GOLD,true)
		book.sprite(6,r.position+Vector2(22,20),34)
		if modal_open(): label("Almanach",r.position+Vector2(45,26),14,PINE,true)
	if not modal_open():
		var r := nest_button()
		box(r,18,CREAM,GOLD,true)
		book.sprite(7,r.position+Vector2(21,19),34)
		if scene.diary.egg.is_empty():
			icon(6,r.position+Vector2(54,19),20)
			label(str(scene.diary.points),r.position+Vector2(76,25),14,PINE,true,true)
		else:
			label(scene.diary.remaining(),r.position+Vector2(63,25),14,PINE,true,true)
		book.paint_tip()

func paint_game() -> void:
	if panel == Page.DAILY:
		daily.paint()
		return
	if panel in [Page.LESSON,Page.HOME,Page.PLACES,Page.FAMILY]:
		paint_panel()
		return
	if selected != null:
		paint_profile()
		return
	for actor in scene.residents:
		var rect := avatar(actor)
		box(rect,24,CREAM if actor.room == scene.room else Color("dedbc4"),GOLD,true)
		var pos := rect.position
		if scene.residents.size() > 2:
			portrait(actor.display_name,rect.get_center()-Vector2(0,8),minf(35,rect.size.x))
			label(actor.display_name.left(3) if rect.size.x < 41 else actor.display_name,rect.get_center()+Vector2(0,20),10,PINE,true,true)
		else:
			portrait(actor.display_name,pos+Vector2(24,24),43)
			label(actor.display_name,pos+Vector2(46,20),12 if actor.display_name.length()>4 else 16,PINE,true)
			icon(5,pos+Vector2(55,33),16)
			label(str(mini(999,actor.hearts)), pos+Vector2(65,38),12,PINE,true)
		if actor.room == scene.room:
			paint_thought(actor)
			if has_gift(actor):
				var r := gift_button(actor)
				box(r,23,CREAM,GOLD,true)
				scene.life.draw_token(ui,scene.life.cards[actor.gift].gift,r.get_center(),40)
	if scene.room == 3:
		var gather := garden_button()
		box(gather,17,CREAM,GOLD,true)
		item(10,gather.position+Vector2(19,19),32)
		label("Sammeln" if scene.house.forage <= 0 else "%d s" % ceili(scene.house.forage),gather.position+Vector2(67,24),13,PINE,true,true)
	if scene.room == 2:
		var g := garden_button()
		box(g,17,CREAM,GOLD,true)
		icon(2,g.position+Vector2(21,19),27)
		var caption := "Gießen"
		if scene.growth > 0:
			caption = "Ernten" if scene.growth >= 1 else "%d %%" % floori(scene.growth*100)
		label(caption,g.position+Vector2(66,24),14,PINE,true,true)
	paint_switches()
	paint_tools()
	paint_stock()
	if scene.frozen:
		banner("Pause  ·  Tippen zum Fortsetzen",7)
	elif scene.swing.courier != null and scene.swing.courier.room == scene.room:
		banner(scene.swing.courier.display_name+(" bringt Holz zur Veranda" if scene.swing.route.leg >= 4 else " geht zur Lichtung"),7)
	elif scene.house.jobs.has(scene.room) and (wide or not has_feedback()):
		banner(scene.house.progress(scene.room),7)
	elif timer > 0 and (wide or not has_feedback()):
		banner(message,message_icon)

func has_gift(actor) -> bool:
	return actor.gift >= 0 and scene.life.cards[actor.gift].status == "für dich"

func gift_button(actor) -> Rect2:
	var pos := thought(actor)
	var offset: float = actor.side*57
	if pos.x+offset < 28 or pos.x+offset > screen.x-28: offset = -offset
	pos.x += offset
	pos.y = clampf(pos.y,140 if wide else 228,screen.y-28)
	return Rect2(Vector2(clampf(pos.x,28,screen.x-28),pos.y)-Vector2.ONE*24,Vector2.ONE*48)

func wants_cleaning(actor) -> bool:
	return actor.bothered(scene.house.cleanliness(scene.room)) and (actor.frustration > 0.38 or fmod(scene.time,8.0) < 2.5) and actor.care < 0 and actor.expression < 0 and actor.mood not in [Lumi.Mood.TRAIN,Lumi.Mood.SLEEP]

func paint_thought(actor) -> void:
	if scene.swing.busy(actor):
		if actor == scene.swing.worker:
			var at := thought(actor)
			box(Rect2(at-Vector2(40,17),Vector2(80,34)),16,CREAM,GOLD)
			label(["Balken","Seile","Sitz","Blüten"][scene.swing.stage],at+Vector2(0,5),13,PINE,true,true)
		return
	if actor in scene.pair:
		if actor.side > 0 and scene.hug_time > 0:
			icon(5,scene.to_global(scene.hug_spot()-Vector2(0,356)*scene.unit)/factor,26)
		return
	var need: int = actor.wish()
	var p := thought(actor)
	var song = scene.rituals
	if scene.house.busy(actor):
		var job: Dictionary = scene.house.jobs[actor.room]
		box(Rect2(p-Vector2(36,16),Vector2(72,32)),15,CREAM,GOLD,true)
		if job.worker == actor and job.action == H.WARM:
			icon(5,p-Vector2(22,0),17)
			label("Wärmt",p+Vector2(9,4),12,PINE,true,true)
		elif job.worker == actor and job.action in [H.SOW,H.WATER,H.HARVEST]:
			label(H.GARDEN[job.action-1],p+Vector2(0,5),13,PINE,true,true)
		else:
			label("Hilft" if job.worker == actor else "Schaut",p+Vector2(0,5),13,PINE,true,true)
		return
	if actor.mood == Lumi.Mood.TRAIN and not actor.moving:
		box(Rect2(p-Vector2(38,17),Vector2(76,34)),16,CREAM,GOLD,true)
		icon(6,p-Vector2(21,0),24)
		label("%d / 5" % mini(5,1+floori(actor.age)),p+Vector2(-7,5),14,PINE,true)
		return
	if actor == song.performer or actor == song.witness:
		var words := "Lauscht" if song.kind == Rituals.Kind.RAIN else "Schaut"
		if actor == song.performer:
			words = "Probiert" if song.beat == 0 else Rituals.signs(song.kind,actor.skills[song.kind].notes.size())[song.last_note]
		box(Rect2(p-Vector2(41,17),Vector2(82,34)),16,CREAM,GOLD,true)
		var wrong: bool = actor == song.performer and song.beat > 0 and song.beat-1 == song.slip
		label(words+" !" if wrong else words,p+Vector2(0,4),14,Color("b53627") if wrong else PINE,true,true)
		if actor == song.performer:
			var length: int = actor.skills[song.kind].notes.size()
			for i in length:
				var ink := Color("bd3726") if i == song.slip else MOSS
				ui.draw_circle(p+Vector2((i-(length-1)*0.5)*9,11),3,ink if i < song.beat else GOLD)
	elif (actor.reward_time > 0 and actor.last_reward) or actor.care == Lumi.Need.LOVE:
		var t: float = fposmod(scene.time,1.35)/1.35
		for i in 3:
			var u := fposmod(t+i/3.0,1.0)
			icon(5,p+Vector2(23*sin(i*3+u*5),27-u*51),16+10*u,sin(PI*u))
	elif actor.angry > 0 and actor.care < 0:
		box(Rect2(p-Vector2(36,16),Vector2(72,32)),15,CREAM,GOLD,true)
		label("Ruhe",p+Vector2(0,5),14,PINE,true,true)
	elif wants_cleaning(actor):
		box(Rect2(p-Vector2(24,24),Vector2(48,48)),24,CREAM,GOLD,true)
		H.draw_mess(ui,scene.house.first_mess(scene.room),p,40)
	elif need >= 0:
		box(Rect2(p-Vector2(24,24),Vector2(48,48)),24,CREAM,GOLD,true)
		ui.draw_circle(p+Vector2(9,24),5,CREAM,true,-1,true)
		ui.draw_circle(p+Vector2(5,32),2.6,CREAM,true,-1,true)
		icon(need+2,p,34)

func banner(text: String, id: int) -> void:
	var px := 15
	var max_width := minf(255,screen.x*0.47-58) if wide else screen.x-84
	while px > 10 and bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > max_width:
		px -= 1
	var w := bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+58
	var rect := Rect2((screen.x-w)*0.5,screen.y-57,w,39)
	if wide:
		rect.position = Vector2((screen.x-w)*0.5,screen.y-53)
		if has_feedback(-1) and has_feedback(1):
			return
		rect.position.x = screen.x-w-14 if has_feedback(-1) else 14
	box(rect,20,Color("193c32f7"),Color("ebcb8d"),true)
	icon(id,rect.position+Vector2(22,20),26)
	label(text,rect.position+Vector2(40,25),px,CREAM,true)

func paint_switches() -> void:
	var p := Vector2(screen.x-39,39+hud_offset())
	for offset in [0,-54]:
		box(Rect2(p+Vector2(offset-21,-21),Vector2(42,42)),21,PINE,GOLD,true)
	if scene.frozen:
		ui.draw_colored_polygon([p+Vector2(-5,-9),p+Vector2(9,0),p+Vector2(-5,9)],CREAM)
	else:
		for x in [-3.6,3.6]:
			ui.draw_line(p+Vector2(x,-7),p+Vector2(x,7),CREAM,4,true)
	p.x -= 54
	ui.draw_colored_polygon([p+Vector2(-10,-3),p+Vector2(-6,-3),p+Vector2(0,-8),
		p+Vector2(0,8),p+Vector2(-6,3),p+Vector2(-10,3)],CREAM)
	if scene.sounds.enabled:
		for radius in [6,10]:
			ui.draw_arc(p,radius,-0.83,0.83,10,CREAM,2,true)
	else:
		ui.draw_line(p+Vector2(4,-3),p+Vector2(10,3),CREAM,2,true)
		ui.draw_line(p+Vector2(4,3),p+Vector2(10,-3),CREAM,2,true)

func backdrop() -> void:
	var card := card_rect()
	var pos := card.position
	ui.draw_rect(Rect2(Vector2.ZERO,screen),Color("11291f91"))
	box(card,27,CREAM,GOLD,true)
	var close := pos+Vector2(card.size.x-28,28)
	ui.draw_circle(close,17,PINE,true,-1,true)
	for j in [-1,1]:
		ui.draw_line(close+Vector2(-6,6*j),close+Vector2(6,-6*j),CREAM,2.4,true)
func paint_profile() -> void:
	backdrop()
	var pos := card_rect().position
	portrait(selected.display_name,pos+Vector2(51,48),78)
	label(selected.display_name,pos+Vector2(97,46),21 if selected.display_name.length()>4 else 28,PINE,true)
	label(scene.life.STAGES[selected.stage],pos+Vector2(98,66),14,MOSS)
	var album := album_button()
	box(album,16,MOSS)
	label("Pflege" if panel == Page.ALBUM else "Album",album.get_center()+Vector2(0,5),14,CREAM,true,true)
	if panel == Page.ALBUM:
		paint_album()
		return
	var blurb := Rect2(pos+Vector2(20,88),Vector2(206 if wide else 316,60))
	ui.draw_multiline_string(font,blurb.position+Vector2(0,14),selected.story,
		HORIZONTAL_ALIGNMENT_LEFT,blurb.size.x,14,-1,PINE)
	var wish: int = selected.wish()
	var words: String = Lumi.WISHES[wish] if wish >= 0 else selected.activity()
	var advice: String = selected.advice(scene.house.cleanliness(scene.room))
	if advice != "": words = advice
	if selected in scene.pair:
		words = "Zeit zum Kuscheln"
	elif selected == scene.rituals.witness:
		words = "Lauscht aufmerksam"
	elif selected == scene.rituals.performer:
		words = "Übt das Regenlied" if scene.rituals.kind == 0 else "Übt den Sonnentanz"
	if scene.swing.busy(selected):
		words = "Baut die Schaukel" if scene.swing.worker == selected else "Schaukelt"
		if scene.swing.courier == selected: words = "Holt Holz auf der Lichtung"
	if selected.care >= 0 or scene.house.busy(selected):
		words = "Schließen zum Fortsetzen"
	var y := 192 if wide else 140
	var width := 207 if wide else 318
	box(Rect2(pos+Vector2(17,y),Vector2(width,31)),15,Color("f3e4bb"))
	label(words,pos+Vector2(17+width*0.5,y+21),14,PINE,true,true)
	var footer := pos + (Vector2(18,239) if wide else Vector2(18,443))
	icon(5,footer+Vector2(7,-4),20)
	label(str(selected.hearts),footer+Vector2(20,1),14,PINE,true)
	var count: int = scene.total_hearts()
	var goal := "Alle Blumen blühen!" if count >= 15 else "Nächste Blüte bei %d Herzen" % ((count/3+1)*3)
	if wide:
		label("Gemeinsam  ·  %d" % count,footer+Vector2(60,0),13,MOSS,true)
		label(goal,footer+Vector2(0,30),13,MOSS)
		icon(8,pos+Vector2(218,274),47)
	else:
		label("Gemeinsam %d / %d" % [count,(count/3+1)*3] if count < 15 else goal,footer+Vector2(74,0),14,MOSS,true)
		icon(8,pos+Vector2(303,437),36)
	if wide:
		label("Bedürfnisse",pos+Vector2(251,33),17,PINE,true)
	var values: Array = selected.levels()
	for i in 5:
		var r := row_rect(i)
		var p := r.position
		box(r,16,Color("ffedc0") if i == wish else Color("f5ecd4"),GOLD if i == wish else Color.TRANSPARENT)
		icon(i+2,p+Vector2(25,23),38)
		label(NEEDS[i],p+Vector2(50,20),14,PINE,true)
		label("%d %%" % roundi(values[i]*100),p+Vector2(148,20),13,MOSS)
		box(Rect2(p+Vector2(50,29),Vector2(138,9)),5,Color("dacfb4"))
		if values[i] > 0.02:
			box(Rect2(p+Vector2(50,29),Vector2(138*values[i],9)),5,TINT[i])
		var enabled: bool = selected.available(i)
		var action: String = Lumi.ACTIONS[i]
		if not enabled:
			action = "Gleich" if selected.care >= 0 or selected.mood == Lumi.Mood.TRAIN else "Versorgt"
			if i == Lumi.Need.SPORT and not selected.fit_to_train():
				action = "Später" if selected.mood != Lumi.Mood.TRAIN else "Trainiert"
			if i == selected.care or (i == Lumi.Need.FOOD and selected.mood == Lumi.Mood.SNACK) or (i == Lumi.Need.REST and selected.mood == Lumi.Mood.SLEEP):
				action = "Läuft …"
		var btn := Rect2(p+Vector2(r.size.x-117,4),Vector2(109,40))
		box(btn,14,MOSS if enabled else Color("e2d9be"))
		label(action,btn.get_center()+Vector2(0,5),14,CREAM if enabled else MOSS,true,true)

func album_button() -> Rect2:
	return Rect2(card_rect().position + (Vector2(419,7) if wide else Vector2(198,20)),Vector2(94,39))

func tool_rect(i: int) -> Rect2:
	var widths := [132,100,100]
	var left := [0,140,248]
	if wide:
		var ratio := minf(1,(screen.x-346)/348.0)
		return Rect2((screen.x+80-348*ratio)/2+left[i]*ratio,17,widths[i]*ratio,44)
	return Rect2((screen.x-348)/2+left[i],69+hud_offset(),widths[i],42)

func praise_rect(actor) -> Rect2:
	var x := (screen.x-346)*0.5
	if wide:
		x = 14
	if actor.side > 0:
		x = screen.x-x-169
	return Rect2(x,screen.y-62,169,48)

func moments_button() -> Rect2:
	return Rect2(card_rect().position+(Vector2(16,248) if wide else Vector2(206,65)),Vector2(128,40))

func knowledge_button() -> Rect2:
	return Rect2(card_rect().position+(Vector2(16,202) if wide else Vector2(206,116)),Vector2(128,40))

func back_button() -> Rect2:
	return Rect2(14 if wide else (screen.x-348)/2,69 if wide else 118+hud_offset(),45,40)

func daily_button() -> Rect2:
	return Rect2(screen.x-155 if wide else (screen.x+66)/2,69 if wide else 118+hud_offset(),141,40)

func item(index: int, center: Vector2, width: float) -> void:
	ui.draw_texture_rect_region(H.ART,Rect2(center-Vector2.ONE*width/2,Vector2.ONE*width),H.cell(index))

func paint_tools() -> void:
	var back := back_button()
	box(back,19,CREAM,GOLD,true)
	var at := back.get_center()
	ui.draw_polyline([at+Vector2(1,-8),at+Vector2(-8,0),at+Vector2(1,8)],MOSS,3,true)
	ui.draw_line(at-Vector2(8,0),at+Vector2(10,0),MOSS,3,true)
	var daily_rect := daily_button()
	box(daily_rect,19,CREAM,GOLD,true)
	var badge := daily_rect.position+Vector2(21,19)
	var kind: int = scene.house.first_mess(scene.room)
	if kind >= 0: H.draw_mess(ui,kind,badge,34)
	else: item(2 if scene.room == 1 else 0,badge,34)
	label("Alltag",daily_rect.position+Vector2(42,25),15,PINE,true)
	label("%d %%" % scene.house.cleanliness(scene.room),daily_rect.position+Vector2(110,25),12,MOSS,true,true)
	var words := ["Vormachen","Regen rufen" if scene.weather else "Aufklaren","Orte"]
	for i in 3:
		var r := tool_rect(i)
		var center := r.get_center()
		box(r,21,PINE,GOLD,true)
		if i == 2:
			label("Orte",center+Vector2(0,-2),14,CREAM,true,true)
			label(scene.PLACES[scene.room],center+Vector2(0,13),11,GOLD,true,true)
			continue
		if i == 1:
			var point := center-Vector2(25,7)
			if scene.daylight.night > 0.5:
				ui.draw_circle(point,7,CREAM,true,-1,true)
				ui.draw_circle(point-Vector2(-3,2),6,PINE,true,-1,true)
			else:
				ui.draw_circle(point,4,GOLD,true,-1,true)
				for ray in 8:
					var v := Vector2.from_angle(PI*ray/4)
					ui.draw_line(point+5*v,point+8*v,GOLD,1.4,true)
			label(scene.daylight.clock_text(),center+Vector2(8,-2),14,CREAM,true,true)
			label(words[i],center+Vector2(0,13),11,GOLD,true,true)
			continue
		if wide and screen.x < 690:
			label(words[i],center+Vector2(0,5),14,CREAM,true,true)
			continue
		var p := r.position+Vector2(19,21)
		icon(6,p,23)
		label(words[i],center+Vector2(14,5),14,CREAM,true,true)
	if scene.frozen:
		return
	for actor in scene.here():
		if actor.praise_time <= 0:
			continue
		var r := praise_rect(actor)
		box(r,23,CREAM,GOLD,true)
		var skill: Dictionary = actor.skills[actor.praise_kind]
		var missed: int = skill.get("last_slip",-1)
		icon(5 if missed < 0 else 6,r.position+Vector2(23,23),27)
		var msg: String = actor.display_name+" loben" if missed < 0 else "%d/%d · Üben" % [skill.notes.size()-1,skill.notes.size()]
		if missed >= 0 and not scene.rituals.can_retry(actor):
			msg = "Üben nach Pause"
		label(msg,r.position+Vector2(95,28),15,PINE,true,true)
		ui.draw_line(r.position+Vector2(41,37),r.position+Vector2(41+actor.praise_time*11,37),MOSS,3,true)

func weather_icon(p: Vector2, kind: int) -> void:
	if kind == Rituals.Kind.SUN:
		ui.draw_circle(p,8,Color("ffce56"),true,-1,true)
		for j in 8:
			var v := Vector2.from_angle(PI*j/4)
			ui.draw_line(p+10*v,p+14*v,GOLD,2.4,true)
	else:
		for j in 3:
			var x := (j-1)*8
			ui.draw_circle(p+Vector2(x,-3 if j != 1 else -6),6 if j != 1 else 8,Color("dfedf4"),true,-1,true)
			ui.draw_line(p+Vector2(x,6),p+Vector2(x-2,11),Color("8dd6ef"),2.6,true)

func open_tool(i: int) -> void:
	timer = 0
	match i:
		0:
			if scene.rituals.performer != null or scene.cuddling:
				show_message("Gleich ist wieder Zeit zum Üben",6)
				return
			if scene.here().is_empty():
				panel = Page.PLACES
				return
			panel = Page.LESSON
			pupil = scene.here()[0]
			for actor in scene.here():
				if scene.rituals.can_watch(actor):
					pupil = actor
					break
			lesson = 0
			clear_notes()
		1:
			scene.set_weather(1-scene.weather)
			show_message("Es klart auf" if scene.weather else "Es regnet!",7)
			scene.save_game()
		2:
			panel = Page.PLACES

func clear_notes() -> void:
	notes.clear()
	delays.clear()

# Reuse the same three rows of touch targets in both orientations.
func panel_rect(row: int, col := 0) -> Rect2:
	var pos := card_rect().position
	if panel == Page.PLACES:
		if wide: return Rect2(pos+Vector2(14+row*137,82),Vector2(132,207))
		return Rect2(pos+Vector2(14+(row%2)*166,82+(row/2)*183),Vector2(159,175))
	if panel == Page.HOME:
		if wide:
			return Rect2(pos+Vector2(12+row*185,73),Vector2(179,216))
		return Rect2(pos+Vector2(15,77+row*122),Vector2(324,114))
	if row == 2:
		var step := 69 if wide else 82
		var start := Vector2(284,132) if wide else Vector2(15,316)
		return Rect2(pos+start+Vector2(col%4*step,col/4*57),Vector2(step-5,52))
	if wide:
		return Rect2(pos+Vector2(14+col*131,96+row*107),Vector2(124,76))
	return Rect2(pos+Vector2(15+col*165,[87,171][row]),Vector2(159,[59,56][row]))

func panel_input(p: Vector2) -> void:
	if panel in [Page.HOME,Page.PLACES,Page.FAMILY]:
		for i in 3:
			if page_tab(i).has_point(p):
				if i == 2 and scene.diary.founder != "":
					open_profile(null)
					book.open(Book.View.NEST)
					return
				panel = [Page.PLACES,Page.HOME,Page.FAMILY][i]
				return
	if panel == Page.FAMILY:
		for i in 4:
			if relative_rect(i).has_point(p):
				focus = i
				return
		if family_action().has_point(p):
			if scene.family.born and scene.diary.departed.has(Family.NAMES[focus]):
				book.show_card(-1,Family.NAMES[focus])
			elif scene.family.born:
				open_profile(scene.member(Family.NAMES[focus]))
			else:
				scene.grow_family()
		return
	if panel == Page.PLACES:
		if site_button().has_point(p):
			open_profile(null)
			scene.visit(0)
			book.open(Book.View.BUILD)
			return
		if expand_button().has_point(p):
			scene.expand_garden()
			return
		for i in scene.PLACES.size():
			if panel_rect(i).has_point(p):
				scene.visit(i)
				open_profile(null)
				if scene.here().is_empty():
					show_message("Über die Porträts findest du alle",7)
				return
		return
	if panel == Page.HOME:
		for i in 3:
			if panel_rect(i).has_point(p):
				if i < 2:
					scene.toggle_decor(i)
				elif scene.can_hug():
					open_profile(null)
					scene.begin_hug()
				return
		return
	if mode_button().has_point(p):
		scene.rituals.difficulty = (scene.rituals.difficulty+1)%3
		scene.save_game()
		return
	for i in 2:
		if panel_rect(0,i).has_point(p) and i < scene.here().size():
			pupil = scene.here()[i]
			clear_notes()
		elif panel_rect(1,i).has_point(p):
			lesson = i
			clear_notes()
	for i in Rituals.SIGNS[lesson].size():
		if panel_rect(2,i).has_point(p) and scene.rituals.can_watch(pupil):
			demonstrate(i)
			return

func demonstrate(value: int) -> void:
	scene.diary.seen[2] = true
	var now := Time.get_ticks_msec()
	if not notes.is_empty():
		delays.append(snappedf(clampf((now-last_press)/1000.0,0.35,1.3),0.05))
	last_press = now
	notes.append(value)
	scene.sounds.play_pitch(value)
	if notes.size() == Rituals.STEPS:
		if scene.rituals.teach(pupil,lesson,notes,delays):
			panel = Page.NONE
		clear_notes()

func paint_panel() -> void:
	backdrop()
	var pos := card_rect().position
	if panel in [Page.PLACES,Page.HOME,Page.FAMILY]:
		for i in 3:
			var tab := page_tab(i)
			var active: bool = panel == [Page.PLACES,Page.HOME,Page.FAMILY][i]
			box(tab,14,MOSS if active else Color("efe3c1"))
			label(["Orte","Möbel","Familie"][i],tab.get_center()+Vector2(0,5),14,CREAM if active else PINE,true,true)
	if panel == Page.FAMILY:
		paint_family()
		return
	if panel == Page.PLACES:
		paint_places()
		return
	if panel == Page.HOME:
		icon(5,pos+Vector2(31,56),21)
		label("%d gesammelt  ·  Herzen bleiben erhalten" % scene.total_hearts(),pos+Vector2(47,61),13,MOSS)
		for i in 3:
			paint_item(i)
		return
	label("Vormachen",pos+Vector2(20,37),24,PINE,true)
	label("Wer schaut zu?",pos+Vector2(20,73),15,MOSS,true)
	var mode := mode_button()
	box(mode,16,Color("f1e2bb"),GOLD)
	label(Rituals.MODES[scene.rituals.difficulty]+" ›",mode.get_center()+Vector2(0,5),14,PINE,true,true)
	for i in 2:
		var r := panel_rect(0,i)
		if i < scene.here().size():
			var actor = scene.here()[i]
			box(r,17,Color("ffebbf") if pupil == actor else Color("f3ebd5"),GOLD if pupil == actor else Color.TRANSPARENT)
			portrait(actor.display_name,r.get_center()-Vector2(34,0),46)
			label(actor.display_name,r.get_center()+Vector2(19,5),17,PINE,true,true)
		else:
			label("Allein hier",r.get_center()+Vector2(0,4),14,MOSS,false,true)
		r = panel_rect(1,i)
		box(r,17,MOSS if lesson == i else Color("ede3c7"))
		label(Rituals.TITLES[i],r.get_center()+Vector2(0,5),15,CREAM if lesson == i else PINE,true,true)
	var target := pos+(Vector2(420,72) if wide else Vector2(177,258))
	var ready: bool = scene.rituals.can_watch(pupil)
	var prompt := "Spiele acht Töne im Takt" if lesson == 0 else "Tippe acht Tanzschritte"
	label(prompt if ready else pupil.display_name+" ist beschäftigt",target,16,PINE,true,true)
	var count: int = Rituals.STEPS
	var stride := 34 if wide else 41
	for i in count:
		var marker := target+Vector2((i-(count-1)*0.5)*stride,34)
		box(Rect2(marker-Vector2((stride-4)*0.5,17),Vector2(stride-4,34)),15,Color("ffdf9a") if i < notes.size() else Color("eee3c5"))
		var caption: String = Rituals.SIGNS[lesson][notes[i]] if i < notes.size() else str(i+1)
		var px := 13
		while px > 9 and bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > stride-6:
			px -= 1
		label(caption,marker+Vector2(0,4),px,PINE,true,true)
	var colors := ["256364","347453","5e7434","91652c","a25233","98445a","71487f","425f91"]
	for i in Rituals.SIGNS[lesson].size():
		var r := panel_rect(2,i)
		box(r,14,Color(colors[i]) if ready else Color("867f70"),GOLD,true)
		var center := r.get_center()
		if lesson == Rituals.Kind.RAIN:
			var d: float = 32-i*1.25
			var bowl := center-Vector2(13,0)
			ui.draw_texture_rect_region(scene.PROPS,Rect2(bowl-Vector2(d/2,d*0.4),Vector2(d,d*0.8)),Rect2(40,74,589,461))
			label(Rituals.SIGNS[lesson][i],center+Vector2(14,6),18,CREAM,true,true)
		else:
			var sprite := gestures[i]
			sprite.texture = pupil.atlas
			sprite.material = pupil.material
			sprite.position = center-Vector2(0,9)
			sprite.show()
			label(Rituals.SIGNS[lesson][i],center+Vector2(0,19),13,CREAM,true,true)
	var hint := "Danach loben oder üben."
	if pupil.skills.has(lesson):
		hint = "Neue Folge ersetzt die alte."
	label(hint if ready else "Wähle ein waches Moosflaum.",target+Vector2(0,197 if wide else 186),13,MOSS,false,true)

func paint_item(i: int) -> void:
	var r := panel_rect(i)
	var item: String = ["Mooskissen","Eichellaterne","Kuscheln"][i]
	var details: String = ["Schneller erholen","Warmes Licht","Nähe für beide"][i]
	var enabled: bool = scene.can_hug() if i == 2 else scene.total_hearts() >= scene.COSTS[i]
	var action := "Zusammen" if enabled else "Beschäftigt"
	if i == 2 and not enabled:
		details = "Zu zweit am selben Ort" if scene.here().size() != 2 else "Nach der Pause"
	if i < 2:
		action = "Wegräumen" if scene.decor[i] else "Aufstellen"
		if not enabled:
			action = "Ab 1 Herz" if i == 0 else "Ab 3 Herzen"
	box(r,18,Color("f4e8c9"))
	var pos := r.position
	var center := pos+(Vector2(89,49) if wide else Vector2(60,57))
	var src: Rect2 = [Rect2(433,909,390,302),Rect2(836,836,418,418),Rect2(0,836,427,418)][i]
	var dim := Vector2(104,80) if i == 0 else Vector2(90,90)
	ui.draw_texture_rect_region(Lumi.EXPRESSIONS,Rect2(center-dim/2,dim),src)
	var anchor := pos+(Vector2(89,116) if wide else Vector2(212,26))
	label(item,anchor,16,PINE,true,true)
	label(details,anchor+Vector2(0,21),13,MOSS,false,true)
	var button := Rect2(anchor+Vector2(-74,31),Vector2(148,44))
	box(button,18,MOSS if enabled else Color("e1d3b3"))
	label(action,button.get_center()+Vector2(0,5),14,CREAM if enabled else PINE,true,true)

func paint_album() -> void:
	book.tag(moments_button(),"Momente")
	var knowledge := knowledge_button()
	box(knowledge,15,MOSS)
	label("Fertigkeiten",knowledge.get_center()+Vector2(0,5),14,CREAM,true,true)
	var pos := card_rect().position
	var origin := pos+Vector2(20,108)
	label(selected.traits(),origin,15,PINE,true)
	label("Mag besonders",origin+Vector2(0,23),13,MOSS)
	label(selected.favorite(),origin+Vector2(0,44),16,PINE,true)
	label("Sport  %d   ·   Kuscheln  %d" % [selected.workouts,scene.family.hugs_for(selected)],origin+Vector2(0,71),14,MOSS)
	if wide:
		label("Erinnerungen",pos+Vector2(250,33),17,PINE,true)
	for i in 2:
		var r := Rect2(pos+(Vector2(240,55+121*i) if wide else Vector2(14,195+124*i)),Vector2(321,115))
		box(r,18,Color("f1e7c9"))
		var p := r.position+Vector2(15,25)
		label(Rituals.TITLES[i],p,16,PINE,true)
		var badge := p+Vector2(274,-5)
		ui.draw_circle(badge,17,MOSS,true,-1,true)
		weather_icon(badge,i)
		if not selected.skills.has(i):
			label("Noch nicht gelernt",p+Vector2(0,30),15,MOSS)
			label("Zeig mir eine Folge mit „Vormachen“.",p+Vector2(0,58),13,MOSS)
			continue
		var skill: Dictionary = selected.skills[i]
		var words: Array = []
		for value in skill.notes:
			words.append(Rituals.signs(i,skill.notes.size())[value])
		if i == Rituals.Kind.SUN and words.size() == Rituals.STEPS:
			for row in 2:
				label(" · ".join(words.slice(row*4,row*4+4)),p+Vector2(0,19+row*14),13,PINE,true)
		else:
			label(" · ".join(words),p+Vector2(0,24),14,PINE,true)
		var source := "Von dir" if skill.source == "Dir" else "Von "+str(skill.source)
		var missed: int = skill.get("last_slip",-1)
		var result := "   ·   Fehler bei %d" % (missed+1) if missed >= 0 else ""
		label(source+(" abgeschaut" if skill.count == 0 else " gelernt")+result,p+Vector2(0,47),13,MOSS)
		label("%d Mal geübt   ·   %d allein   ·   %d Lob" % [skill.count,skill.solo,skill.praise],p+Vector2(0,72),13,MOSS)

func mode_button() -> Rect2:
	return Rect2(card_rect().position+Vector2(170,11),Vector2(119,39))

func garden_button() -> Rect2:
	return Rect2(screen.x*0.5-53,screen.y*0.44-19,106,38)

func page_tab(i: int) -> Rect2:
	return Rect2(card_rect().position+Vector2(14+94*i,8),Vector2(89,36))

func expand_button() -> Rect2:
	return Rect2(card_rect().position+Vector2(105,45),Vector2(225,30))

func site_button() -> Rect2:
	return Rect2(panel_rect(0).position+Vector2(11,24 if wide else 12),Vector2(51,48))

func paint_places() -> void:
	var pos := card_rect().position
	icon(2,pos+Vector2(28,59),25)
	label(str(scene.berries),pos+Vector2(46,64),14,PINE,true)
	var expand := expand_button()
	var ready: bool = scene.berries >= 2 and not scene.expanded
	box(expand,14,MOSS if ready else Color("f1e7c9"))
	label("Schnelles Beet gebaut" if scene.expanded else "Beet ausbauen · 2 Beeren",expand.get_center()+Vector2(0,5),13,CREAM if ready else PINE,true,true)
	for i in scene.PLACES.size():
		var r := panel_rect(i)
		box(r,18,Color("f4e8c9"),GOLD if scene.room == i else Color.TRANSPARENT)
		var names := []
		for who in scene.occupants(i):
			names.append(who.display_name)
		var center := Vector2(r.get_center().x,r.position.y+(58 if wide else 45))
		var src := Rect2(0,1+627*maxi(0,i-1),1254,625)
		var art: Texture2D = scene.ROOMS
		if i in [0,3]:
			art = scene.LANDSCAPE if i == 0 else scene.GLADE
			src = Rect2(Vector2.ZERO,art.get_size())
		var dim := Vector2(r.size.x-16,76)
		ui.draw_texture_rect_region(art,Rect2(center-dim/2,dim),src)
		if i == 0:
			var site := site_button()
			box(site,14,CREAM,GOLD)
			if scene.swing.ready(): book.workshop.picture(site.get_center(),42,true)
			else: scene.Workshop.part(ui,1 if scene.swing.planned else 0,site.get_center(),43)
		var title := center+Vector2(0,58)
		label(scene.PLACES[i],title,16,PINE,true,true)
		label(" · ".join(names) if names else "Gerade leer",title+Vector2(0,19),13,MOSS,false,true)
		box(Rect2(title+Vector2(-56,27),Vector2(112,38)),16,MOSS)
		label("Hier bleiben" if scene.room == i else "Besuchen",title+Vector2(0,51),13,CREAM,true,true)

func has_feedback(side := 0) -> bool:
	for actor in scene.here():
		if actor.praise_time > 0 and (side == 0 or actor.side == side):
			return true
	return false

func portrait(who: String, center: Vector2, width: float) -> void:
	var live = scene.member(who)
	if live != null and not live.genes.is_empty():
		var cell := Family.face(live.genes)
		ui.draw_texture_rect_region(Family.ART,Rect2(center-Vector2.ONE*width/2,Vector2.ONE*width),Rect2(cell%3*418+2,cell/3*418+2,413,401))
		return
	if who in ["Lio","Pip"]:
		icon(int(who == "Pip"),center,width)
		return
	var index: int = scene.family.picture(who)
	ui.draw_texture_rect_region(Family.ART,Rect2(center-Vector2.ONE*width/2,Vector2.ONE*width),
		Rect2(index%3*418+2,index/3*418+2,413,401))

func relative_rect(i: int) -> Rect2:
	var pos := card_rect().position
	var step := Vector2(141,119) if wide else Vector2(168,114)
	return Rect2(pos + Vector2(14,60) + Vector2(i%2,i/2)*step,step-Vector2(10,21))

func family_action() -> Rect2:
	return Rect2(card_rect().position+(Vector2(301,239) if wide else Vector2(18,399)),
		Vector2(255 if wide else 318,47))

func paint_family() -> void:
	var pos := card_rect().position
	var family = scene.family
	var join := relative_rect(0).end + Vector2(5,10)
	for i in 4:
		var r := relative_rect(i)
		var who: String = Family.NAMES[i]
		var line := Vector2(r.get_center().x,join.y)
		ui.draw_polyline([r.get_center(),line,join],GOLD,3,true)
		box(r,18,Color("ffe7af") if focus == i else Color("f5ecd4"),GOLD if focus == i else Color.TRANSPARENT)
		var center := r.get_center()
		portrait(who,center-Vector2(0,16),52)
		var live = scene.member(who)
		var place: String = scene.PLACES[live.room] if live != null else "Noch unterwegs"
		if scene.diary.departed.has(who): place = "Im Album"
		if i == 3 and not family.born:
			place = "Samenkapsel" if family.growing() else "Nachwuchs"
		label(who,center+Vector2(0,19),15,PINE,true,true)
		label(place,center+Vector2(0,36),12,MOSS,false,true)
	icon(5,join,20)
	var info := pos+(Vector2(304,71) if wide else Vector2(23,300))
	var name: String = Family.NAMES[focus]
	var details := ["Papa von Pip","Mama von Pip","Kind von Lio und Miri","Kind von Lio und Miri"]
	if family.born and focus < 2:
		details[focus] += " und Juna"
	label(details[focus],info,15,PINE,true)
	if name == "Juna" and not family.born:
		label("Die Farben siehst du beim Schlüpfen.",info+Vector2(0,23),13,MOSS)
		label("Beide Eltern geben je einen Samen.",info+Vector2(0,43),13,MOSS)
	else:
		var pair: Array = family.genes[name]
		var fur: String = Family.fur(pair)
		var ears: String = Family.ears(pair)
		label("Fell  "+fur+"    ·    Ohren  "+ears,info+Vector2(0,21),14,MOSS)
		# Rows for parents describe their available alleles. For children the
		# two rows identify each contribution, including recessive traits.
		for i in 2:
			var words: String
			if focus >= 2:
				words = "Von %s   ·   %s und %s" % [Family.NAMES[i],Family.ALLELES[pair[0][i]],Family.ALLELES[pair[1][i]]]
			else:
				words = "%s   ·   %s und %s" % [["Fellsamen","Ohrsamen"][i],Family.ALLELES[pair[i][0]],Family.ALLELES[pair[i][1]]]
			label(words,info+Vector2(0,41+i*18),13,PINE)
	var button := family_action()
	var action := "Miri einladen"
	var hint := "Miri zieht zu ihrer Familie."
	if family.born:
		action = "Zum Album" if scene.diary.departed.has(name) else name+" besuchen"
		var who = scene.member(name)
		var other = scene.companion(who) if who != null else null
		var shared: int = family.close_to(who,other) if other != null else 0
		hint = "%d Mal mit %s gekuschelt" % [shared,other.display_name] if shared > 0 else "Tippe auf ein Familienmitglied."
	elif family.growing():
		if family.progress >= Family.GROW_TIME:
			action = "Juna schlüpfen lassen"
			hint = "Die Kapsel öffnet sich!"
		else:
			action = "Zur Samenkapsel"
			hint = "Wachstum  %d %%   ·   Pflege hilft" % floori(100*family.progress/Family.GROW_TIME)
	elif family.invited:
		action = "Kapsel pflanzen" if scene.berries > 0 else "Zum Garten"
		hint = "Für Juna brauchst du eine Beere."
	label(hint,button.position+Vector2(button.size.x/2,-14),13,MOSS,true,true)
	box(button,18,MOSS)
	label(action,button.get_center()+Vector2(0,5),16,CREAM,true,true)
