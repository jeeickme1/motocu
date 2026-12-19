extends CanvasLayer

const INK := Color("fff7dc")
var panel := Node2D.new()
var timer := 5.0

func _ready() -> void:
	add_child(panel)
	panel.draw.connect(paint)

func layout(screen: Vector2) -> void:
	var factor := clampf(screen.x/670.0,1.0,1.25)
	panel.position = Vector2(screen.x-39*factor,41*factor)
	panel.scale = Vector2.ONE*factor

func _input(event: InputEvent) -> void:
	var scene := get_parent()
	var key := event as InputEventKey
	var mouse := event as InputEventMouseButton
	var pause := key and key.pressed and not key.echo and key.keycode == KEY_SPACE
	var sound := key and key.pressed and not key.echo and key.keycode == KEY_M
	if mouse and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
		var pos := panel.to_local(mouse.position)
		pause = panel.modulate.a > 0.3 and pos.length() < 24
		sound = panel.modulate.a > 0.3 and pos.distance_to(Vector2(-55,0)) < 24
	if event is InputEventMouseMotion or mouse or key:
		timer = 4
		panel.modulate.a = 1
	if pause:
		scene.frozen = not scene.frozen
	if sound:
		scene.sounds.enabled = not scene.sounds.enabled
		scene.sounds.play_note(1)
	if pause or sound:
		panel.queue_redraw()

func _process(dt: float) -> void:
	timer = maxf(0,timer-dt)
	panel.modulate.a = 1 if get_parent().frozen else smoothstep(0,0.8,timer)

func paint() -> void:
	for x in [0,-55]:
		panel.draw_circle(Vector2(x,2),21,Color("2a200a42"),true,-1,true)
		panel.draw_circle(Vector2(x,0),21,Color("1c3e33df"),true,-1,true)
		panel.draw_arc(Vector2(x,0),20,0,TAU,60,Color("ffe7ac99"),1.2,true)
	if get_parent().frozen:
		panel.draw_colored_polygon([Vector2(-5,-9),Vector2(9,0),Vector2(-5,9)],INK)
	else:
		for x in [-3.6,3.6]:
			panel.draw_line(Vector2(x,-7),Vector2(x,7),INK,4,true)
	panel.draw_colored_polygon([Vector2(-65,-3),Vector2(-61,-3),Vector2(-55,-8),Vector2(-55,8),Vector2(-61,3),Vector2(-65,3)],INK)
	if get_parent().sounds.enabled:
		for r in [6,10]:
			panel.draw_arc(Vector2(-55,0),r,-0.83,0.83,10,INK,2,true)
	else:
		panel.draw_line(Vector2(-51,-3),Vector2(-45,3),INK,2,true)
		panel.draw_line(Vector2(-51,3),Vector2(-45,-3),INK,2,true)
