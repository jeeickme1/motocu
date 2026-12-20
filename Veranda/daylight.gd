extends Node2D

# One local day per family. Only the active simulation advances this clock.
const CYCLE := 900.0
const MORNING := CYCLE / 3.0
const SKY = preload("res://daylight.gdshader")
var seconds := MORNING
var night := 0.0
var dusk := 0.0
var dawn := 0.0
var hour := 8.0
var scene
var area: Rect2
var lamps := []
var sky: Vector2
var orb: Vector2
var background: Texture2D

func _ready() -> void:
	scene = get_parent()
	show_behind_parent = true
	material = ShaderMaterial.new()
	material.shader = SKY
	seconds = scene.saved_game.get_value("home","daytime",MORNING)
	tick(0)

func tick(dt: float) -> void:
	seconds = fposmod(seconds+dt,CYCLE)
	hour = 24.0*seconds/CYCLE
	var noon_distance := absf(hour-12)
	night = smoothstep(4.5,8.0,noon_distance)
	var warm := smoothstep(3,5.75,noon_distance)*(1-smoothstep(5.75,8,noon_distance))
	dawn = warm if hour < 12 else 0.0
	dusk = warm if hour >= 12 else 0.0
	material.set_shader_parameter("light_phase",Vector3(dawn,dusk,night))
	# Keep faces and useful items brighter than distant scenery.
	var tint := Color.WHITE.lerp(Color("ffcfad"),warm).lerp(Color("acbbef"),night)
	for actor in scene.residents: actor.modulate = tint
	for layer in [scene.rear,scene.front,scene.furniture,scene.fruit]: layer.modulate = tint
	scene.self_modulate = tint
	update_orb()

func clock_text() -> String:
	var minutes := floori(seconds*1440.0/CYCLE+0.000001)%1440
	return "%02d:%02d" % [minutes/60,minutes%60]

func layout() -> void:
	var size: Vector2 = scene.size
	var art: Texture2D = scene.PORTRAIT if scene.tall else scene.LANDSCAPE
	var width := clampf(size.y*art.get_size().aspect(),size.x,size.x*1.29)
	var left := (size.x-width)*0.32

	lamps = [Vector2(0.347,0.182),Vector2(0.879,0.175)] if scene.tall else [Vector2(0.314,0.159),Vector2(0.863,0.166)]
	sky = Vector2(0.64,0.26) if scene.tall else Vector2(0.685,0.225)
	if scene.room != 0:
		art = scene.GLADE if scene.room == 3 else scene.ROOMS
		width = maxf(size.x,size.y*(art.get_size().aspect() if scene.room == 3 else 2.0))
		left = (size.x-width)*0.5

		match scene.room:
			1:
				lamps = [Vector2(0.19,0.2),Vector2(0.405,0.1),Vector2(0.71,0.24),Vector2(0.76,0.15),Vector2(0.91,0.34)]
				sky = Vector2(0.558,0.333)
			2:
				lamps = [Vector2(0.41,0.14),Vector2(0.835,0.14)]
				sky = Vector2(0.51 if scene.tall else 0.565,0.24)
			3:
				lamps = [Vector2(0.28,0.225),Vector2(0.9,0.16)]
				sky = Vector2(0.536 if scene.tall else 0.58,0.245)
	var extent := Vector2(width,size.y)
	var origin := Vector2(left,0)
	area = Rect2(origin,extent)
	background = art
	# Keep the sky visible below the controls on short screens.
	if scene.room != 1:
		var ui = scene.controls
		sky.y = maxf(sky.y,ui.daily_button().end.y/ui.screen.y+0.044)
	material.set_shader_parameter("indoors",scene.room == 1)
	material.set_shader_parameter("veranda",scene.room == 0)
	material.set_shader_parameter("stage",Vector3(left,width,size.y))
	update_orb()
	queue_redraw()

func update_orb() -> void:
	material.set_shader_parameter("rain",scene.rain)
	# Move in a small arc within the opening between the trees.
	var arc := clampf((hour-12 if night < 0.5 else fposmod(hour+12,24)-12)/6.0,-1,1)
	orb = sky+Vector2(arc*0.04,arc*arc*0.022) if scene.room != 1 else sky
	material.set_shader_parameter("orb",orb)

func paint_lights() -> void:
	var size: Vector2 = scene.size
	var origin := area.position
	var extent := area.size
	for p in lamps:
		var lamp: Vector2 = origin+p*extent
		var strength: float = 0.22+night*0.45+0.06*sin(scene.time*1.8+p.x*6)
		scene.glow(lamp,Vector2.ONE*size.y*0.22,Color(1,0.66,0.16,strength))
	if night > 0.01 and scene.room != 1:
		for i in 35:
			var star := origin+sky*extent+Vector2(sin(i*12.7)*0.154,cos(i*13.9)*0.089)*size.y
			if star.distance_to(origin+orb*extent) < 0.038*size.y: continue
			var alpha: float = night*(1.0-scene.rain)*(0.58+0.36*sin(scene.time*1.3+i))
			var radius := 1.1+0.52*(i%4)
			scene.draw_circle(star,radius,Color(0.88,0.95,1,alpha))
			if i%5 == 0:
				scene.glow(star,Vector2(7,22),Color(0.89,0.98,1,alpha))
				scene.glow(star,Vector2(19,6),Color(0.89,0.98,1,alpha))

func _draw() -> void:
	if scene.room in [1,2]:
		draw_texture_rect_region(background,area,Rect2(0,1+627*(scene.room-1),1254,625))
	else:
		draw_texture_rect(background,area,false)
