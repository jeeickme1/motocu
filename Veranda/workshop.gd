extends RefCounted

const ART = preload("res://art/swing.png")
const CELL := [Rect2(4,93,613,492),Rect2(635,108,611,478),Rect2(6,832,613,221),Rect2(631,790,619,252)]
const DEMO := 2.8
var ui
var game
var model
var book:
	get: return ui.book
var elapsed := 0.0
var showing := false
var caption := ""

func setup(parent) -> void:
	ui = parent.ui
	game = parent.game
	model = game.swing

func reset() -> void:
	elapsed = 0
	showing = false
	caption = ""

static func part(layer, index: int, point: Vector2, width: float, opacity := 1.0) -> void:
	var size := Vector2(width,width/CELL[index].size.aspect())
	layer.draw_texture_rect_region(ART,Rect2(point-size/2,size),CELL[index],Color(1,1,1,opacity))

static func rope(layer, a: Vector2, b: Vector2, size: float, alpha := 1.0) -> void:
	layer.draw_line(a,b,Color(Color("683116"),alpha),size,true)
	layer.draw_line(a,b,Color(Color("ffcf78"),alpha),size*0.52,true)

# The seat is suspended on two parallel ropes from the knots on the branch.
static func draw_swing(layer, root: Vector2, d: float, length: float, end: Vector2, stage: int, ghost := false) -> void:
	var top := root-Vector2(0,length)
	if stage >= 1 or ghost: part(layer,3,top,d*1.22,1 if stage >= 1 else 0.42)
	for side in [-1,1]:
		var delta := Vector2(side*0.307*d,0)
		if stage >= 2 or ghost: rope(layer,top+delta,end+delta,d*0.028,1 if stage >= 2 else 0.45)
	if stage == 3:
		layer.draw_rect(Rect2(end-Vector2(0.42,0.055)*d,Vector2(0.84,0.11)*d),Color("8b4821"))
		layer.draw_line(end-Vector2(0.42,0.04)*d,end+Vector2(0.42,-0.04)*d,Color("ffd582"),d*0.06,true)
	elif stage == 4 or ghost:
		part(layer,2,end,d,1 if stage == 4 else 0.5)

static func paint_site(scene) -> void:
	var s = scene.swing
	var layer = scene.rear
	var at: Vector2 = s.anchor()
	var d: float = s.width()
	if not s.planned:
		part(layer,0,at,d*(0.78+0.025*sin(3*scene.time)))
		return
	if s.stage > 0:
		for side in [-1,1]:
			var knot := at+Vector2(0.307*d*side,-s.cable())
			rope(layer,Vector2(knot.x,0),knot,0.023*d)
	if not s.ready():
		for side in [-1,1]:
			var foot := at+Vector2(side*0.39,0.21)*d
			rope(layer,foot,at+Vector2(side*d*0.34,-s.cable()),d*0.053)
			rope(layer,foot,at+Vector2(-side*0.39,-0.24)*d,d*0.023)
	draw_swing(layer,at,d,s.cable(),s.seat(),s.stage)
	if s.ready(): return
	var stack := at+Vector2(-0.15,0.05)*d
	part(layer,1,stack,d*(0.46 if scene.house.wood == 1 else 0.66),1.0 if scene.house.wood > 0 else 0.38)
	var mark := at+Vector2(0.24,0.025)*d
	layer.draw_circle(mark,0.18*d,Color("244935"),true,-1,true)
	var text := "%d/4" % s.stage
	if s.paused: text = "II"
	elif scene.house.wood == 0: text = "Holz"
	var px := int(d*(0.122 if text == "Holz" else 0.145))
	var offset: float = scene.controls.bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2
	layer.draw_string(scene.controls.bold,mark+Vector2(-offset,px*0.36),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("fff7de"))
	var bar := at+Vector2(-0.39,0.29)*d
	layer.draw_line(bar,bar+Vector2(0.78*d,0),Color("593b21"),d*0.066)
	layer.draw_line(bar,bar+Vector2(0.78*d*(s.stage+s.work/s.DURATION)/4,0),Color("ffcd67"),d*0.048)

static func paint_tools(scene) -> void:
	var s = scene.swing
	if s.courier != null and s.courier.room == scene.room and s.route.leg >= 4:
		var a = s.courier
		var carry: Vector2 = a.position+Vector2(-0.23,-0.33)*a.height-Vector2(0,a.lift)
		part(scene.fruit,1,carry,a.height*0.62)
	if scene.room != 0 or s.worker == null or s.worker.moving: return
	var h: float = s.worker.height*s.worker.scale.x
	var paw: Vector2 = s.worker.position-Vector2(0.31,0.29)*h
	scene.fruit.draw_set_transform(paw,0.05+0.58*cos(s.work*7.3),Vector2.ONE)
	scene.fruit.draw_texture_rect_region(ART,Rect2(Vector2(-0.31,-0.158)*h,Vector2(0.34,0.195)*h),Rect2(785,133,273,158))
	scene.fruit.draw_set_transform(Vector2.ZERO)

func picture(p: Vector2, w: float, after: bool) -> void:
	if not after:
		part(ui.ui,0,p,w)
		return
	var root := p+Vector2(0,w*0.28)
	draw_swing(ui.ui,root,w*0.84,w*0.55,root,4)

func tick(dt: float) -> void:
	elapsed += dt
	if showing and elapsed >= DEMO:
		showing = false
		var count: int = model.teach()
		caption = "Niemand hat zugeschaut." if not count else "Gesehen! Schließe die Karte zum Bauen."
		if model.paused and count: caption = "Gesehen! Tippe zum Bauen auf Fortsetzen."
	ui.ui.queue_redraw()

func small_button(i: int) -> Rect2:
	return book.rect((243 if ui.wide else 16)+i*160,193 if ui.wide else 348,153,39)

func illustration() -> void:
	var frame: Rect2 = book.rect(16,54,213,176) if ui.wide else book.rect(16,53,322,151)
	ui.box(frame,15,Color("f1e4c3"))
	var d := 125.0
	var at := frame.get_center()+Vector2(0,40)
	var length := 83.0
	if not model.planned:
		# Same relative positions as the marked site, nest and back planters.
		d = frame.size.x*0.35
		at.x = frame.position.x+frame.size.x*0.29
		book.sprite(7,frame.get_center()+Vector2(0.22*frame.size.x,28),d*0.75)
		var arc := 0.27*sin(3.0*elapsed)
		draw_swing(ui.ui,at,d,length,at+Vector2(sin(arc),cos(arc)-1)*length,4)
		return
	if model.ready():
		var a := 0.45*sin(3.1*elapsed)
		draw_swing(ui.ui,at,d,length,at+Vector2(sin(a),cos(a)-1)*length,4)
		book.hand(at+Vector2(sin(a)*length,5),elapsed)
		return
	var t := minf(1,elapsed/DEMO) if showing else 0.0
	var n: int = model.stage
	draw_swing(ui.ui,at,d,length,at,n,true)
	if showing:
		var tip := at
		match n:
			0:
				tip += Vector2(0,-length*smoothstep(0,0.85,t))
				part(ui.ui,3,tip,d*1.22)
			1:
				for side in [-1,1]:
					var start := at+Vector2(side*d*0.307,-length)
					var f := clampf(t*2-(1 if side==1 else 0),0,1)
					if f > 0:
						tip = start+Vector2(0,f*length)
						rope(ui.ui,start,tip,5)
			2:
				tip += Vector2(0,22*(1-smoothstep(0,0.78,t)))
				draw_swing(ui.ui,at,d,length,tip,3)
			3:
				part(ui.ui,2,at,d,t)
				tip += Vector2((t-0.5)*d*0.86,0)
		book.hand(tip,elapsed)

func paint() -> void:
	var origin: Vector2 = ui.card_rect().position
	ui.label("Zweierschaukel",origin+Vector2(22,37),22,ui.PINE,true)
	illustration()
	var p := origin+(Vector2(399,71) if ui.wide else Vector2(177,227))
	var title := "Gemeinsam schaukeln"
	var line := "Am Sitz streichen, um Schwung zu geben."
	var help := "Fehlendes Holz holen die Flaums."
	var primary := "Plan wählen"
	var secondary := "Zurück"
	if model.ready():
		title = "Die Schaukel ist fertig!"
		help = "Ein geübter Flaum lädt auch Freunde ein."
		primary = "Flaum rufen" if game.here().is_empty() else "Schaukeln"
		if caption: help = caption
		secondary = "Zum Album"
	elif model.planned:
		title = "%d/4 · " % (model.stage+1)+model.STEPS[model.stage]
		line = "Zeige den nächsten Handgriff."
		if model.paused: line = "Der Bau pausiert."
		elif model.courier != null: line = model.courier.display_name+" holt Holz · "+game.PLACES[model.courier.room]
		elif model.worker != null: line = model.worker.display_name+" baut · %d %%" % int(100*model.work/model.DURATION)
		elif game.here().is_empty(): line = "Rufe einen Flaum zum Zuschauen."
		elif game.here().any(func(a): return model.knows(a)):
			line = "Ein Flaum kennt den Schritt schon."
			if model.choose_helper(true) == null:
				line = "Deine Helfer brauchen eine Pause."
		help = "Zum Bauen Karte schließen."
		if showing: help = "Schau genau hin …"
		elif caption: help = caption
		primary = "Noch mal zeigen" if showing or caption else "Vormachen"
		secondary = "Weiter spielen"
		book.tag(small_button(0),"Fortsetzen" if model.paused else "Bau pausieren",false)
		book.tag(small_button(1),"Flaum rufen",false)
	ui.label(title,p,17,ui.PINE,true,true)
	ui.label(line,p+Vector2(0,24),14,ui.MOSS,false,true)
	if not model.ready():
		part(ui.ui,1,p+Vector2(-108,52),39)
		ui.label("%d Holz da  ·  noch %d nötig" % [game.house.wood,4-model.stage],p+Vector2(20,57),14,ui.PINE,true,true)
		for i in 4:
			var r := Rect2(p+Vector2(-133+68*i,70),Vector2(63,21))
			ui.box(r,8,ui.MOSS if i < model.stage else (ui.GOLD if i == model.stage else Color("f1e4c3")))
			ui.label(["Balken","Seile","Sitz","Blüten"][i],r.get_center()+Vector2(0,4),12,ui.CREAM if i < model.stage else ui.PINE,true,true)
	ui.label(help,p+Vector2(0,112),13,ui.MOSS,true,true)
	book.tag(book.action(0),secondary,false)
	book.tag(book.action(1),primary)

func click(p: Vector2) -> void:
	if model.planned and not model.ready():
		if small_button(0).has_point(p):
			model.toggle_pause()
			caption = ""
			return
		if small_button(1).has_point(p):
			caption = game.call_for_help()
			return
	if book.action(0).has_point(p):
		if model.ready():
			var id: int = game.life.cards.find_custom(func(c): return c.kind == "build")
			book.show_card(id)
		else: book.close()
	elif book.action(1).has_point(p):
		if model.ready():
			if game.here().is_empty():
				caption = game.call_for_help()
				return
			book.close()
			model.push(75)
		elif not model.planned:
			if model.confirm(): reset()
		else:
			elapsed = 0
			showing = true
			caption = ""
