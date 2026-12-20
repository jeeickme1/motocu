extends CanvasLayer

const Lumi = preload("res://moosflaum.gd")
const ICONS = preload("res://art/care.png")
const CREAM := Color("fff7de")
const PINE := Color("214537")
const MOSS := Color("39674f")
const GOLD := Color("eab467")
const TINT := [Color("e27b4f"),Color("9580bb"),Color("419c9e"),Color("e87385")]
const NEEDS := ["Sättigung", "Energie", "Spielspaß", "Nähe"]
var ui := Node2D.new()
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
	font = ThemeDB.fallback_font
	bold.base_font = font
	bold.variation_embolden = 0.55
	add_child(ui)
	ui.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	ui.draw.connect(paint)
	show_message("Tippe auf Lio oder Pip", 7, 7.0)

func layout(pixels: Vector2) -> void:
	wide = pixels.aspect() > 1.28
	factor = minf(pixels.x/610.0,pixels.y/358.0) if wide else minf(pixels.x/384.0,pixels.y/515.0)
	# Keep the world visible on tablets and on very large displays.
	factor = minf(factor, maxf(1.0,pixels.y/570.0)) if wide else factor
	screen = pixels/factor
	ui.scale = Vector2.ONE*factor
	ui.queue_redraw()

func open_profile(actor) -> void:
	selected = actor
	timer = 0
	ui.queue_redraw()

func show_message(text: String, icon: int, duration := 2.2) -> void:
	timer = duration
	message = text
	message_icon = icon
	ui.queue_redraw()

func feedback(actor, need: int, earned: bool) -> void:
	var responses := [" ist satt", " ist ausgeruht", " hat sich ausgetobt", " schnurrt zufrieden"]
	if earned and scene.total_hearts() <= 15 and scene.total_hearts() % 3 == 0:
		show_message("Neue Blumen auf der Veranda!",8,3.8)
	elif earned:
		show_message(actor.display_name + responses[need] + "  +1",5,3.0)
	else:
		show_message(actor.display_name + responses[need],need+2)

func _process(dt: float) -> void:
	if not scene.frozen:
		timer = maxf(0,timer-dt)
	ui.queue_redraw()

func avatar(actor) -> Rect2:
	return Rect2(14 + (99 if actor.child else 0),15,93,48)

func card_rect() -> Rect2:
	var dim := Vector2(574,307) if wide else Vector2(354,462)
	return Rect2((screen-dim)*0.5,dim)

func row_rect(i: int) -> Rect2:
	var origin := card_rect().position
	return Rect2(origin + (Vector2(242,48+i*61) if wide else Vector2(13,178+i*61)),
		Vector2(319 if wide else 328,56))

func head(actor) -> Vector2:
	var p: Vector2 = actor.global_position
	p.y -= actor.height * scene.scale.y * (0.67 if actor.frame == 8 else 1.0)
	return p/factor

func thought(actor) -> Vector2:
	var p := head(actor) + Vector2(0,-29+sin(scene.time*2.7+actor.side)*3)
	return Vector2(clampf(p.x,30,screen.x-30),maxf(91,p.y))

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and selected != null:
			open_profile(null)
		elif event.keycode == KEY_M:
			toggle_sound()
		elif event.keycode == KEY_SPACE and selected == null:
			scene.frozen = not scene.frozen
	# Godot sends a single emulated left click for the primary touch.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		click(event.position/factor)

func toggle_sound() -> void:
	scene.sounds.enabled = not scene.sounds.enabled
	scene.sounds.play_note(1)

func click(p: Vector2) -> void:
	if selected != null:
		var card := card_rect()
		if not card.has_point(p) or p.distance_to(card.position+Vector2(card.size.x-28,28)) < 25:
			open_profile(null)
			return
		for i in 4:
			if row_rect(i).has_point(p):
				scene.offer(i,selected)
				return
		return
	if p.distance_to(Vector2(screen.x-39,39)) < 25:
		scene.frozen = not scene.frozen
		return
	if p.distance_to(Vector2(screen.x-93,39)) < 25:
		toggle_sound()
		return
	if scene.frozen:
		scene.frozen = false
		return
	for animal in [scene.lio,scene.pip]:
		if avatar(animal).has_point(p) or (animal.wish() >= 0 and p.distance_to(thought(animal)) < 28):
			open_profile(animal)
			return
	var world: Vector2 = scene.to_local(p*factor)
	# Prefer a visible prop over the corners of a character's bounding box.
	var reach: float = maxf(24*factor/scene.scale.x,80*scene.unit)
	if world.distance_to(scene.basket-Vector2(0,63)*scene.unit) < reach:
		quick_action(Lumi.Need.FOOD)
		return
	if world.distance_to(scene.bowl-Vector2(0,40)*scene.unit) < reach:
		scene.strike(scene.lio)
		for animal in [scene.lio,scene.pip]:
			if animal.care == -1 and animal.mood not in [Lumi.Mood.SLEEP,Lumi.Mood.SNACK]:
				animal.invited = true
		show_message("Ein Takt für die beiden", 6)
		return
	for actor in [scene.lio,scene.pip]:
		var h: float = actor.height
		if Rect2(actor.position-Vector2(h*0.53,h+actor.lift),Vector2(h*1.06,h*1.08+actor.lift)).has_point(world):
			open_profile(actor)
			return
	if world.distance_to(scene.butterfly) < maxf(30*factor/scene.scale.x,40):
		quick_action(Lumi.Need.PLAY)
		return
	show_message("Tippe auf Lio oder Pip",7)

func quick_action(need: int) -> void:
	var best = null
	for animal in [scene.lio,scene.pip]:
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
	if selected != null:
		paint_profile()
		return
	for actor in [scene.lio,scene.pip]:
		var rect := avatar(actor)
		box(rect,24,CREAM,GOLD,true)
		var pos := rect.position
		icon(int(actor.child),pos+Vector2(24,24),43)
		label(actor.display_name,pos+Vector2(48,20),16,PINE,true)
		icon(5,pos+Vector2(55,33),16)
		label(str(mini(999,actor.hearts)), pos+Vector2(65,38),12,PINE,true)
		paint_thought(actor)
	paint_switches()
	if scene.frozen:
		banner("Pause  ·  Tippen zum Fortsetzen",7)
	elif timer > 0:
		banner(message,message_icon)

func paint_thought(actor) -> void:
	var need: int = actor.wish()
	var p := thought(actor)
	if (actor.reward_time > 0 and actor.last_reward) or actor.care == Lumi.Need.LOVE:
		var t: float = fposmod(scene.time,1.35)/1.35
		for i in 3:
			var u := fposmod(t+i/3.0,1.0)
			icon(5,p+Vector2(23*sin(i*3+u*5),27-u*51),16+10*u,sin(PI*u))
	elif need >= 0:
		box(Rect2(p-Vector2(24,24),Vector2(48,48)),24,CREAM,GOLD,true)
		ui.draw_circle(p+Vector2(9,24),5,CREAM,true,-1,true)
		ui.draw_circle(p+Vector2(5,32),2.6,CREAM,true,-1,true)
		icon(need+2,p,34)

func banner(text: String, id: int) -> void:
	var px := 15
	while bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > (screen.x-408 if wide else screen.x-84):
		px -= 1
	var w := bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+58
	var rect := Rect2((screen.x-w)*0.5,screen.y-57,w,39)
	if wide:
		rect.position = Vector2((screen.x+87-w)*0.5,19)
	box(rect,20,Color("193c32f7"),Color("ebcb8d"),true)
	icon(id,rect.position+Vector2(22,20),26)
	label(text,rect.position+Vector2(40,25),px,CREAM,true)

func paint_switches() -> void:
	var p := Vector2(screen.x-39,39)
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

func paint_profile() -> void:
	var card := card_rect()
	var pos := card.position
	ui.draw_rect(Rect2(Vector2.ZERO,screen),Color("11291f91"))
	box(card,27,CREAM,GOLD,true)
	var close := pos+Vector2(card.size.x-28,28)
	ui.draw_circle(close,17,PINE,true,-1,true)
	for j in [-1,1]:
		ui.draw_line(close+Vector2(-6,6*j),close+Vector2(6,-6*j),CREAM,2.4,true)
	var id := int(selected.child)
	icon(id,pos+Vector2(51,48),78)
	label(selected.display_name,pos+Vector2(97,46),28,PINE,true)
	label("Jungtier" if id else "Erwachsen",pos+Vector2(98,66),14,MOSS)
	var blurb := Rect2(pos+Vector2(20,88),Vector2(206 if wide else 316,60))
	ui.draw_multiline_string(font,blurb.position+Vector2(0,14),selected.story,
		HORIZONTAL_ALIGNMENT_LEFT,blurb.size.x,14,-1,PINE)
	var wish: int = selected.wish()
	var words: String = Lumi.WISHES[wish] if wish >= 0 else selected.activity()
	if selected.care >= 0:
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
		label("Was braucht " + selected.display_name + "?",pos+Vector2(251,33),17,PINE,true)
	var values: Array = selected.levels()
	for i in 4:
		var r := row_rect(i)
		var p := r.position
		box(r,16,Color("ffedc0") if i == wish else Color("f5ecd4"),GOLD if i == wish else Color.TRANSPARENT)
		icon(i+2,p+Vector2(25,28),38)
		label(NEEDS[i],p+Vector2(50,24),14,PINE,true)
		label("%d %%" % roundi(values[i]*100),p+Vector2(148,24),13,MOSS)
		box(Rect2(p+Vector2(50,34),Vector2(138,9)),5,Color("dacfb4"))
		if values[i] > 0.02:
			box(Rect2(p+Vector2(50,34),Vector2(138*values[i],9)),5,TINT[i])
		var enabled: bool = selected.available(i)
		var action: String = Lumi.ACTIONS[i]
		if not enabled:
			action = "Gleich" if selected.care >= 0 else "Versorgt"
			if i == selected.care or (i == Lumi.Need.FOOD and selected.mood == Lumi.Mood.SNACK) or (i == Lumi.Need.REST and selected.mood == Lumi.Mood.SLEEP):
				action = "Läuft …"
		var btn := Rect2(p+Vector2(r.size.x-117,8),Vector2(109,40))
		box(btn,14,MOSS if enabled else Color("e2d9be"))
		label(action,btn.get_center()+Vector2(0,5),14,CREAM if enabled else MOSS,true,true)
