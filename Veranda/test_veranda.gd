extends SceneTree

const Scene = preload("res://veranda.tscn")
const Lumi = preload("res://moosflaum.gd")
var taps := 0
var failed := false
var save_path := "user://test-friendship-%d.cfg" % Time.get_ticks_usec()

func _initialize() -> void:
	call_deferred("test")

func test() -> void:
	seed(143)
	var scene := Scene.instantiate()
	scene.save_path = save_path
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
	scene.free()
	test_care()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	quit(1 if failed else 0)

func check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)

func advance(scene, seconds: int) -> void:
	for tick in seconds*30:
		scene._process(1.0/30)

func test_care() -> void:
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	var ui = scene.controls
	var lio = scene.lio
	var pip = scene.pip
	check(lio.wish() == Lumi.Need.FOOD and pip.wish() == Lumi.Need.LOVE, "Initial requests")
	ui.click(scene.to_global(lio.position - Vector2(0,lio.height/2))/ui.factor)
	advance(scene,2)
	check(ui.selected == lio and scene.time == 0, "Opening Lio pauses time")
	for pixels in [Vector2(320,568),Vector2(844,390),Vector2(768,1024)]:
		ui.layout(pixels)
		check(Rect2(Vector2.ZERO,ui.screen).encloses(ui.card_rect()), "Card fits screen")
		for i in 4:
			check(ui.card_rect().encloses(ui.row_rect(i)), "Action fits card")
	ui.layout(root.get_visible_rect().size)
	ui.click(ui.row_rect(Lumi.Need.FOOD).get_center())
	check(ui.selected == null and lio.care == Lumi.Need.FOOD, "Feeding from profile")
	check(not scene.offer(Lumi.Need.REST,lio), "Cannot interrupt care")
	ui.click(ui.thought(pip))
	check(ui.selected == pip, "Tapping wish selects Pip")
	ui.click(ui.row_rect(Lumi.Need.LOVE).get_center())
	check(scene.total_hearts() == 0, "No rewards before completion")
	advance(scene,3)
	check(pip.hearts == 1 and pip.affection > 0.96, "Stroking Pip")
	check(not scene.offer(Lumi.Need.LOVE,pip), "No duplicate action at full level")
	advance(scene,3)
	check(lio.hearts == 1 and lio.hunger < 0.05, "Lio ate the berry")
	for need in [Lumi.Need.REST,Lumi.Need.PLAY]:
		if need == Lumi.Need.REST:
			lio.energy = 0.08
		else:
			lio.joy = 0.05
		var previous: int = scene.total_hearts()
		ui.click(ui.avatar(lio).get_center())
		check(ui.selected == lio and lio.wish() == need, "Profile shows active wish")
		ui.click(ui.row_rect(need).get_center())
		advance(scene,8 if need == Lumi.Need.REST else 6)
		check(lio.levels()[need] > 0.94 and scene.total_hearts() == previous+1, "Wish fulfilled once")
	check(scene.offer(Lumi.Need.LOVE,lio), "Optional care")
	advance(scene,3)
	check(lio.affection > 0.95 and scene.total_hearts() == 4, "No bonus for unrelated action")
	scene.free()

	var restored := Scene.instantiate()
	restored.save_path = save_path
	root.add_child(restored)
	check(restored.lio.hearts == 3 and restored.pip.hearts == 1, "Friendship survives restart")
	ui = restored.controls
	ui.click(restored.to_global(restored.basket-Vector2(0,63)*restored.unit)/ui.factor)
	check(restored.lio.care == Lumi.Need.FOOD, "Basket targets hungriest")
	ui.click(restored.to_global(restored.bowl-Vector2(0,40)*restored.unit)/ui.factor)
	check(restored.hit == 0 and restored.pip.invited, "Bowl invites Pip")
	restored.butterfly = restored.size*Vector2(0.5,0.3)
	ui.click(restored.to_global(restored.butterfly)/ui.factor)
	check(restored.pip.care == Lumi.Need.PLAY, "Butterfly invites eligible creature")
	restored.free()
	print("Care tests passed" if not failed else "Care tests failed")
