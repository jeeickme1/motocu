extends SceneTree

const Scene = preload("res://veranda.tscn")
const Lumi = preload("res://moosflaum.gd")
var taps := 0

func _initialize() -> void:
	call_deferred("test")

func test() -> void:
	seed(143)
	var scene := Scene.instantiate()
	root.add_child(scene)
	var states := [{},{}]
	for actor in [scene.lio,scene.pip]:
		actor.tap.connect(func(): taps += 1)
	for tick in 5400:
		scene._process(1.0/30)
		for actor in [scene.lio,scene.pip]:
			if not actor.moving:
				states[int(actor.child)][actor.mood] = true
			if not Rect2(Vector2.ZERO,scene.size).has_point(actor.position):
				push_error("Outside stage at tick %d" % tick)
				quit(1)
				return
	var before: float = scene.time
	scene.frozen = true
	scene._process(0.1)
	print("180 seconds, states ", states, ", taps ",taps)
	for seen in states:
		if seen.size() != Lumi.Mood.size() or scene.time != before or taps == 0:
			quit(1)
			return
	quit(0)
