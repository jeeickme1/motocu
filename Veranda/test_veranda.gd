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
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	test_care()
	test_learning()
	test_sport()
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
	scene.save_game()
	var saved_levels: Array = lio.levels()
	scene.free()

	var restored := Scene.instantiate()
	restored.save_path = save_path
	root.add_child(restored)
	check(restored.lio.hearts == 3 and restored.pip.hearts == 1, "Friendship survives restart")
	for i in 4:
		check(is_equal_approx(restored.lio.levels()[i],saved_levels[i]), "Restore needs")
	restored.lio.hunger = 0.9
	restored.pip.hunger = 0.1
	restored.pip.joy = 0.3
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

func test_learning() -> void:
	var old := ConfigFile.new()
	old.set_value("friendship","Lio",2)
	old.save(save_path)
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	var ui = scene.controls
	var teacher = scene.rituals
	var lio = scene.lio
	var pip = scene.pip
	check(scene.total_hearts() == 2 and lio.skills.is_empty(), "Import 0.2.0 hearts")
	ui.click(ui.tool_rect(2).get_center())
	ui.click(ui.page_tab(1).get_center())
	for i in 2:
		ui.click(ui.panel_rect(i).get_center())
	check(scene.decor == [true,false], "Unlock cushions only")
	ui.open_profile(null)
	ui.click(ui.tool_rect(0).get_center())
	advance(scene,2)
	check(scene.time == 0, "Lesson pauses world")
	for value in [1,0,1,1,0]:
		ui.click(ui.panel_rect(2,value).get_center())
	check(scene.weather == 0 and teacher.performer == lio and teacher.witness == pip, "Lesson starts")
	teacher.slip = -1
	check(not teacher.praise(lio) and pip.skills.is_empty(), "No premature credit")
	advance(scene,4)
	check(lio.skills[0].count == 1 and lio.skills[0].notes == [1,0,1,1,0], "Play demonstrated rhythm")
	check(pip.skills[0].source == "Lio" and pip.skills[0].count == 0, "Observe before trying")
	ui.click(ui.praise_rect(lio).get_center())
	check(not teacher.praise(lio) and lio.skills[0].praise == 1, "One praise per performance")
	advance(scene,7)
	check(pip.skills[0].count == 1 and pip.praise_time > 0, "Pip imitates Lio")
	# Skip ordinary activities while checking the second lesson and interrupted observation.
	pip.start(Lumi.Mood.WATCH,pip.position,3.0)
	lio.start(Lumi.Mood.WATCH,lio.position,3.0)
	check(teacher.teach(pip,1,[0,1,1,1,0],[0.65,0.4,0.45,0.5]), "Teach dance")
	check(scene.offer(Lumi.Need.LOVE,lio), "Interrupt observer")
	advance(scene,5)
	check(not lio.skills.has(1) and pip.skills[1].count == 1, "Partial observation cannot teach")
	lio.hearts = 3
	scene.toggle_decor(1)
	scene.begin_hug()
	advance(scene,2)
	check(scene.cuddling and not lio.visible, "Shared embrace")
	advance(scene,5)
	check(scene.hugs == 1 and lio.visible and pip.visible, "End embrace")
	scene.save_game()
	scene.free()
	var restored := Scene.instantiate()
	restored.save_path = save_path
	root.add_child(restored)
	check(restored.hugs == 1 and restored.decor == [true,true], "Remember furniture and relationship")
	check(restored.lio.skills[0].praise == 1 and restored.pip.skills[1].delays == [0.65,0.4,0.45,0.5], "Remember rhythm, tempo and praise")
	check(restored.pip.skills[0].source == "Lio", "Remember teacher")
	restored.lio.hunger = 0.2
	restored.lio.energy = 0.9
	restored.pip.start(Lumi.Mood.SLEEP,restored.pip.position,9)
	seed(143)
	restored.set_weather(0)
	advance(restored,5)
	check(restored.lio.skills[0].solo == 1, "Rain prompts autonomous recall")
	restored.free()
	print("Learning tests passed" if not failed else "Learning tests failed")

func test_sport() -> void:
	var old := ConfigFile.new()
	old.set_value("Lio","needs",[0.9,0.9,0.8,0.8])
	old.set_value("Lio","likes",[0,0,0,1])
	old.set_value("Lio","skills",{0:{"notes":[0,1,0],"delays":[0.5,0.5],"source":"Dir","count":1,"solo":0,"praise":0}})
	old.save(save_path)
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	var lio = scene.lio
	var pip = scene.pip
	var song = scene.rituals
	song.begin(lio,0,false)
	song.slip = 1
	advance(scene,2)
	check(song.beat == 2 and song.last_note == 0, "Actually plays a wrong note")
	advance(scene,2)
	check(lio.skills[0].notes == [0,1,0] and not pip.skills.has(0), "Old song preserved, no teaching mistakes")
	check(song.praise(lio) and lio.skills[0].praise == 0, "Retry mistaken attempt")
	song.slip = -1
	advance(scene,4)
	check(pip.skills.has(0), "Learn after retry")
	lio.fitness = 0.24
	var energy: float = lio.energy
	check(scene.offer(Lumi.Need.SPORT,lio),"Start sport")
	advance(scene,7)
	check(lio.workouts == 1 and lio.energy < energy and lio.fitness > 0.95 and lio.hearts == 1,"Jump exercise and reward")
	lio.next_trip = 0
	lio.praise_time = 0
	lio.start(Lumi.Mood.WATCH,lio.position,1.0)
	scene.travel(lio)
	check(lio.room != pip.room and lio.partner == null and not lio.visible,"Independent rooms")
	scene.visit(2)
	scene.tend()
	scene.tend()
	advance(scene,15)
	scene.tend()
	scene.expand_garden()
	check(scene.expanded and scene.berries == 0, "Garden harvest and upgrade")
	scene.save_game()
	scene.free()
	var restored := Scene.instantiate()
	restored.save_path = save_path
	root.add_child(restored)
	check(restored.expanded and restored.lio.workouts == 1 and restored.room == 2, "Home and fitness saved")
	restored.free()
	print("Sport and home tests passed" if not failed else "Errors found")
