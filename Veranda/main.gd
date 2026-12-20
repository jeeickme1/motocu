extends Node2D

const Game = preload("res://veranda.tscn")
const Slots = preload("res://slots.gd")
const Family = preload("res://family.gd")
const Forest = preload("res://art/glade.png")
const Green := Color("244935")
const Moss := Color("38664b")
const Paper := Color("fff7de")
const Honey := Color("f5bd68")
enum View { SAVES, CREATE, CONFIRM }
var page := View.SAVES
var paths := Slots.PATHS.duplicate()
var slots := []
var last := -1
var chosen := -1
var dark := false
var gold := false
var name_field := LineEdit.new()
var font := FontVariation.new()
var error := ""
var game
var wide := false
var dim := Vector2.ZERO
var card := Rect2()
var replacing := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 0.6
	add_child(name_field)
	name_field.max_length = 6
	name_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_field.add_theme_color_override("font_color",Green)
	name_field.add_theme_color_override("caret_color",Moss)
	name_field.add_theme_color_override("selection_color",Honey)
	name_field.add_theme_font_size_override("font_size",21)
	for state in ["normal","focus"]:
		name_field.add_theme_stylebox_override(state,style(Color.WHITE,13,Green if state=="focus" else Honey))
	name_field.text_submitted.connect(func(_value): name_field.release_focus())
	get_viewport().size_changed.connect(layout)
	show_menu()

func show_menu() -> void:
	if game != null:
		if game.save_game() != OK:
			game.controls.show_message("Speichern fehlgeschlagen",7)
			return
		remove_child(game)
		game.queue_free()
		game = null
	visible = true
	page = View.SAVES
	replacing = false
	error = ""
	name_field.hide()
	last = -1
	slots.clear()
	for i in paths.size():
		var entry := Slots.summary(paths[i])
		slots.append(entry)
		if entry.has("time") and (last < 0 or slots[last].time < entry.time): last = i
	layout()

func layout() -> void:
	var size := get_viewport_rect().size
	if size.x <= 0 or size.y <= 0: return
	wide = size.aspect() > 1.18
	var base := Vector2(634,364) if wide else Vector2(380,572)
	scale = Vector2.ONE*minf(size.x/base.x,size.y/base.y)
	dim = size/scale
	card = Rect2((dim-base)*0.5+Vector2(12,12),base-Vector2(24,24))
	name_field.position = card.position+(Vector2(280,68) if wide else Vector2(35,230))
	name_field.size = Vector2(286,45)
	queue_redraw()

func play(i: int) -> void:
	if i < 0 or not FileAccess.file_exists(paths[i]): return
	name_field.hide()
	game = Game.instantiate()
	game.save_path = paths[i]
	game.return_home.connect(show_menu,CONNECT_DEFERRED)
	# Keep the world independent of the menu's transform.
	game.top_level = true
	add_child(game)
	game.save_game()
	queue_redraw()

func create(i: int) -> void:
	chosen = i
	page = View.CREATE
	dark = false
	gold = false
	error = ""
	name_field.text = "Nuri"
	name_field.show()

func entry_rect(i: int) -> Rect2:
	return Rect2(card.position+(Vector2(260,50+i*70) if wide else Vector2(16,202+i*83)),Vector2(327,64 if wide else 74))

func button(i: int) -> Rect2:
	if wide:
		return Rect2(card.position+Vector2(260+i*167,271),Vector2(160,49))
	return Rect2(card.position+Vector2(15+i*167,478),Vector2(160,50))

func choice(i: int) -> Rect2:
	return Rect2(card.position+(Vector2(260+i%2*167,132+i/2*55) if wide else Vector2(15+i%2*167,298+i/2*66)),Vector2(160,48))

func _input(event: InputEvent) -> void:
	if game != null: return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		show_menu()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if name_field.visible and name_field.get_rect().has_point(event.position/scale): return
		get_viewport().set_input_as_handled()
		name_field.release_focus()
		click(event.position/scale)
		queue_redraw()

func click(p: Vector2) -> void:
	if page == View.SAVES:
		for i in 3:
			if entry_rect(i).has_point(p):
				if slots[i].is_empty(): create(i)
				elif replacing:
					chosen = i
					page = View.CONFIRM
				elif slots[i].has("time"): play(i)
				return
		if last < 0 and not replacing and Rect2(button(0).position,Vector2(327,49)).has_point(p):
			for i in 3:
				if slots[i].is_empty():
					create(i)
					return
			replacing = true
			return
		if button(0).has_point(p):
			if replacing: replacing = false
			elif last >= 0: play(last)
			else: create(0)
		elif button(1).has_point(p):
			for i in 3:
				if slots[i].is_empty():
					create(i)
					return
			replacing = true
		return
	if button(0).has_point(p):
		show_menu()
		return
	if page == View.CONFIRM:
		if button(1).has_point(p): create(chosen)
		return
	for i in 4:
		if choice(i).has_point(p):
			if i < 2: dark = i == 1
			else: gold = i == 3
	if button(1).has_point(p):
		var typed := name_field.text.strip_edges()
		var who := typed.left(1).to_upper()+typed.substr(1).to_lower()
		var result := Slots.create(paths[chosen],who,dark,gold,replacing)
		if result == OK: play(chosen)
		elif result == ERR_INVALID_PARAMETER: error = "Bitte wähle einen Namen mit 1–6 Buchstaben."
		else: error = "Speichern fehlgeschlagen."

func style(fill: Color, radius: int, edge: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_corner_radius_all(radius)
	s.set_border_width_all(2)
	return s

func text_at(words: String, center: Vector2, px: int, ink := Green) -> void:
	draw_string(font,center-Vector2(font.get_string_size(words,0,-1,px).x/2,-px*0.34),words,0,-1,px,ink)

func tag(r: Rect2, words: String, active: bool) -> void:
	draw_style_box(style(Moss if active else Color("f7e7c2"),18,Honey if active else Color("e6cc98")),r)
	text_at(words,r.get_center(),16,Paper if active else Green)

func face(i: int, p: Vector2, w: float) -> void:
	draw_texture_rect_region(Family.ART,Rect2(p-Vector2.ONE*w*0.5,Vector2.ONE*w),Rect2(418*(i%3)+2,418*(i/3)+2,413,401))

func _draw() -> void:
	if game != null: return
	var extent := Forest.get_size()*maxf(dim.x/Forest.get_width(),dim.y/Forest.get_height())
	draw_texture_rect(Forest,Rect2((dim-extent)/2,extent),false)
	draw_rect(Rect2(Vector2.ZERO,dim),Color("173c2f38"))
	var panel := style(Paper,30,Honey)
	panel.shadow_size = 12
	panel.shadow_color = Color("33190566")
	draw_style_box(panel,card)
	var p := card.position
	var title := p+(Vector2(132,69) if wide else Vector2(178,39))
	text_at("Motocu",title,36)
	var hero := title+Vector2(0,106 if wide else 77)
	if page == View.CREATE:
		face(3+int(dark)*3+int(gold),hero,154 if wide else 128)
		text_at("Dein erster Flaum",p+(Vector2(423,37) if wide else Vector2(178,207)),20)
		for i in 4:
			tag(choice(i),["Apricot","Kastanie","Grüne Ohren","Goldohren"][i],(dark if i<2 else gold)==bool(i%2))
		text_at(error if error else "Fell und Blattohren",button(0).get_center()+Vector2(83,-51),13)
		tag(button(0),"Zurück",false)
		tag(button(1),"Los geht’s",true)
		return
	face(3,hero-Vector2(32,0),138 if wide else 110)
	face(7,hero+Vector2(48,18),108 if wide else 87)
	if wide: text_at("Moosflaums  ·  0.8.0-r3",p+Vector2(132,284),16,Moss)
	if page == View.CONFIRM:
		var mid := p+(Vector2(425,136) if wide else Vector2(178,310))
		text_at("Platz %d ersetzen?" % (chosen+1),mid-Vector2(0,52),22)
		text_at(slots[chosen].get("title","Spielstand"),mid,20)
		text_at("Beim Start geht diese Familie verloren.",mid+Vector2(0,41),14)
		tag(button(0),"Abbrechen",false)
		tag(button(1),"Ersetzen",true)
		return
	text_at("Welchen Platz ersetzen?" if replacing else "Meine Familien",p+(Vector2(425,27) if wide else Vector2(178,181)),17)
	for i in 3:
		var r := entry_rect(i)
		var entry: Dictionary = slots[i]
		draw_style_box(style(Color("f9ecc9") if i == last else Color("fffaf0"),18,Honey if i==last else Color("edddb6")),r)
		var center := r.get_center()
		if entry.is_empty():
			text_at("+    Neues Spiel   ·   Platz %d" % (i+1),center,16,Moss)
		elif entry.has("broken"):
			text_at("Platz %d nicht lesbar" % (i+1),center,14)
		else:
			var n: int = entry.pictures.size()
			for j in n:
				face(entry.pictures[j],center+Vector2(-105+(j-(n-1)*0.5)*minf(32,82.0/n),0),48 if n<=2 else 35)
			text_at(entry.title,center+Vector2(44,-10),18)
			var date := Time.get_datetime_dict_from_unix_time(int(entry.time)+Time.get_time_zone_from_system().bias*60)
			text_at("%02d.%02d.%04d   ·   %02d:%02d" % [date.day,date.month,date.year,date.hour,date.minute],center+Vector2(44,13),13,Moss)
	if replacing:
		tag(button(0),"Abbrechen",false)
	elif last >= 0:
		tag(button(0),"Weiterspielen",true)
		tag(button(1),"Neues Spiel",false)
	else:
		tag(Rect2(button(0).position,Vector2(327,49)),"Erste Familie gründen",true)
