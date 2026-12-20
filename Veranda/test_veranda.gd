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
	test_family()
	test_household()
	test_generation()
	test_feelings()
	test_update()
	test_daylight()
	test_kitchen_and_messes()
	test_life_and_gifts()
	test_tradition()
	test_building()
	test_solo_build()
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
	restored.butterfly = restored.size*Vector2(0.5,0.41)
	check(restored.to_global(restored.butterfly).y/ui.factor > ui.daily_button().end.y, "Butterfly below HUD")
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
	for value in [0,2,4,6,7,5,3,1]:
		ui.click(ui.panel_rect(2,value).get_center())
	check(scene.weather == 0 and teacher.performer == lio and teacher.witness == pip, "Lesson starts")
	teacher.slip = -1
	check(not teacher.praise(lio) and pip.skills.is_empty(), "No premature credit")
	advance(scene,5)
	check(lio.skills[0].count == 1 and lio.skills[0].notes == [0,2,4,6,7,5,3,1], "Play demonstrated rhythm")
	check(pip.skills[0].source == "Lio" and pip.skills[0].count == 0, "Observe before trying")
	ui.click(ui.praise_rect(lio).get_center())
	check(not teacher.praise(lio) and lio.skills[0].praise == 1, "One praise per performance")
	advance(scene,8)
	check(pip.skills[0].count == 1 and pip.praise_time > 0, "Pip imitates Lio")
	# Skip ordinary activities while checking the second lesson and interrupted observation.
	pip.start(Lumi.Mood.WATCH,pip.position,3.0)
	lio.start(Lumi.Mood.WATCH,lio.position,3.0)
	check(teacher.teach(pip,1,[0,1,2,3,4,5,6,7],[0.65,0.4,0.45,0.5,0.35,0.4,0.35]), "Teach dance")
	lio.affection = 0.5 # A prior spontaneous wave may already have filled this need.
	check(scene.offer(Lumi.Need.LOVE,lio), "Interrupt observer")
	advance(scene,6)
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
	check(restored.lio.skills[0].praise == 1 and restored.pip.skills[1].delays == [0.65,0.4,0.45,0.5,0.35,0.4,0.35], "Remember rhythm, tempo and praise")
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
	check(scene.growth < 0.4,"Garden grows gradually")
	advance(scene,31)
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

func test_family() -> void:
	const Family = preload("res://family.gd")
	seed(234)
	var colors := {}
	for i in 4096:
		var genes := Family.inherit(Family.PARENTS[0],Family.PARENTS[1])
		check(genes[1][1] == "g","Gold from Miri")
		var key := Family.fur(genes)+Family.ears(genes)
		colors[key] = colors.get(key,0)+1
	print("Inheritance ",colors)
	check(colors.size() == 4 and abs(colors.get("KastanieGold",0)-512) < 90,"Independent inheritance")
	var data := ConfigFile.new()
	data.set_value("home","hugs",2)
	data.set_value("home","garden",[1,0.2,false])
	data.save(save_path)
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	var ui = scene.controls
	check(scene.family.close_to(scene.lio,scene.pip) == 2, "Import old bonds")
	ui.click(ui.tool_rect(2).get_center())
	ui.click(ui.page_tab(2).get_center())
	ui.click(ui.family_action().get_center())
	var miri = scene.member("Miri")
	check(miri != null and miri.visible and scene.residents.size() == 3, "Invite Miri")
	ui.click(ui.tool_rect(2).get_center())
	ui.click(ui.page_tab(2).get_center())
	ui.click(ui.family_action().get_center())
	check(scene.berries == 0 and scene.family.growing() and scene.room == 1, "Plant capsule")
	advance(scene,5)
	scene.save_game()
	var genes: Array = scene.family.genes.Juna.duplicate()
	scene.free()
	var home := Scene.instantiate()
	home.save_path = save_path
	root.add_child(home)
	check(home.family.genes.Juna == genes and home.family.progress > 4 and not home.family.start_seed(), "Seed survives reopening")
	home.grow_family()
	check(home.member("Juna") == null, "Cannot hatch early")
	advance(home,26)
	check(home.family.progress < home.family.GROW_TIME,"Capsule still growing after the original half minute")
	home.family.nurture(home.family.GROW_TIME-30)
	home.grow_family()
	var juna = home.member("Juna")
	check(juna != null and juna.visible and home.residents.size() == 4, "Juna joins")
	check(juna.chestnut == (genes[0] == "kk"), "Fur matches genes")
	var visits := {}
	for i in 5400:
		home._process(1.0/30)
		for animal in home.residents:
			if animal.partner != null:
				check(animal.partner.room == animal.room and animal.partner.side != animal.side,"Separate positions")
			check(home.occupants(animal.room).size() <= 2,"Room capacity")
			if animal == juna:
				visits[animal.room] = true
	check(visits.size() >= 2, "Juna travels independently")
	for animal in home.residents:
		home.controls.click(home.controls.avatar(animal).get_center())
		check(home.controls.selected == animal and home.room == animal.room,"Find each resident")
		home.controls.open_profile(null)
	home.save_game()
	home.free()
	var saved := Scene.instantiate()
	saved.save_path = save_path
	root.add_child(saved)
	check(saved.residents.size() == 4 and saved.family.genes.Juna == genes and saved.family.born,"No duplicate or reroll after hatching")
	saved.free()
	print("Family tests passed" if not failed else "Errors found")

func test_household() -> void:
	var initial := ConfigFile.new()
	initial.set_value("home","garden",[4,1.0,false])
	initial.save(save_path)
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	var ui = scene.controls
	var house = scene.house
	var lio = scene.lio
	var pip = scene.pip
	for pixels in [Vector2(360,780),Vector2(730,368)]:
		ui.layout(pixels)
		for place in [1,2,3,0]:
			ui.click(ui.tool_rect(2).get_center())
			check(ui.card_rect().encloses(ui.panel_rect(place)), "Four destinations fit")
			ui.click(ui.panel_rect(place).get_center())
			check(scene.room == place and lio.room == 0,"Visit without moving anyone")
		ui.click(ui.back_button().get_center())
		check(scene.room == 3,"Return to last scene")
		ui.click(ui.back_button().get_center())
		ui.click(ui.daily_button().get_center())
		check(ui.panel == ui.Page.DAILY and ui.card_rect().encloses(ui.daily.submit(true)),"Task menu fits")
		ui.open_profile(null)
	ui.layout(root.get_visible_rect().size)
	var start_x: float = lio.position.x
	check(scene.cross_floor(lio),"Begin crossing")
	check(lio.waypoint.y > pip.waypoint.y,"Use different lanes")
	advance(scene,3)
	check(lio.position.x > pip.position.x and pip.position.x < start_x,"Cross the centre")
	check(lio.z_index > scene.furniture.z_index and pip.z_index < scene.furniture.z_index,"Foreground and background")
	ui.click(ui.daily_button().get_center())
	ui.click(ui.daily.submit(false).get_center())
	check(house.beds[0].built and house.wood == 0,"Build once")
	ui.click(ui.daily_button().get_center())
	ui.click(ui.daily.opt(1,3).get_center())
	ui.click(ui.daily.submit(false).get_center())
	advance(scene,3)
	check(house.beds[0].crop == 1 and house.dirt[0] == 1 and house.cleanliness(1) == 100,"Plant carrots, local dirt")
	check(lio.practice(3) > 0 and pip.practice(3) > 0,"Watch sowing")
	house.start(0,house.WATER,0)
	scene.visit(3)
	house.start(3,house.GATHER,0)
	house.start(3,house.GATHER,0)
	check(house.wood == 2,"Forage cooldown")
	house.next_try = 9999
	advance(scene,16)
	check(house.bed_action(0) == -1, "Bed takes longer than the old twelve seconds")
	advance(scene,48)
	check(house.bed_action(0) == house.HARVEST and scene.room == 3,"Water and grow off screen")
	house.start(0,house.HARVEST,0)
	house.start(0,house.HARVEST,0)
	advance(scene,3)
	check(house.carrots == 2 and house.beds[0].crop == -1,"Harvest exactly once")
	house.start(0,house.BUILD,1)
	house.start(0,house.SOW,1,2)
	scene.set_weather(0)
	advance(scene,64)
	house.start(0,house.HARVEST,1)
	advance(scene,3)
	check(house.herbs == 2,"Rain waters second planter")
	for actor in scene.residents:
		actor.next_trip = 9999
		actor.start(Lumi.Mood.WATCH,actor.position,20)
		actor.hunger = 0.45
		actor.energy = 0.95
		actor.affection = 1.0
		actor.room = 0
	scene.place_actor(lio,1)
	scene.refresh_rooms()
	scene.visit(1)
	house.start(1,house.COOK,2)
	check(not scene.offer(Lumi.Need.LOVE,lio),"No simultaneous care and lesson")
	scene.visit(0)
	advance(scene,6)
	check(lio.practice(7) > 0 and pip.practice(7) == 0,"Recipes require local observation")
	check(house.herbs == 1 and house.carrots == 1 and house.pantry[2] == 1 and lio.hunger < 0.1,"Soup consumed once")
	check(house.cleanliness(1) == 30,"Dishes and crumbs")
	house.start(1,house.CLEAN_UP,1)
	advance(scene,3)
	check(house.cleanliness(1) == 70 and lio.practice(4) > 0,"Learn to wash dishes")
	lio.energy = 0.15
	house.request(lio,house.CLEAN_UP,2,0)
	house.request(lio,house.CLEAN_UP,2,0)
	check(not lio.pending.is_empty() and not house.jobs.has(1),"Tired helper postpones")
	lio.energy = 0.8
	lio.start(Lumi.Mood.WATCH,lio.position,20)
	house.try_help(lio)
	advance(scene,6)
	check(lio.pending.is_empty() and house.cleanliness(1) == 100,"Resumes after rest")
	lio.learn(4,"Dir",4)
	lio.start(Lumi.Mood.WATCH,lio.position,20)
	house.mess(1,1)
	seed(143)
	for i in 5: house.try_help(lio)
	check(house.jobs.has(1) and house.jobs[1].worker == lio,"Self-directed cleaning")
	advance(scene,6)
	check(house.cleanliness(1) == 100,"Finishes cleaning")
	lio.practice_log[4].idle = 600
	var soup: float = lio.practice(7)
	lio.fade(590)
	check(lio.confidence(4) == "Aus der Übung" and lio.practice_log[4].source == "Dir","Practice fades, memory remains")
	lio.learn(7,"Dir",2)
	check(lio.practice(7) > soup and lio.practice(4) < 0.5,"Skills independent")
	ui.daily.open(ui,3,lio)
	ui.click(ui.daily.opt(3,4).get_center())
	ui.click(ui.daily.submit(false).get_center())
	check(lio.outfit == [-1,15],"Wear scarf")
	scene.visit(3)
	var dirt_before: Array = house.dirt.duplicate()
	scene.save_game()
	scene.free()
	var restored := Scene.instantiate()
	restored.save_path = save_path
	root.add_child(restored)
	check(restored.room == 3 and restored.lio.outfit == [-1,15] and restored.lio.practice(7) > soup,"Save knowledge, outfit and glade")
	check(restored.house.herbs == 1 and restored.house.beds[1].built and restored.house.dirt == dirt_before and dirt_before[0] & 1 != 0,"Garden, stock and dirt persist")
	check(restored.here().is_empty(),"Keep an empty viewpoint after loading")
	restored.lio.energy = 0.9
	restored.lio.hunger = 0.2
	restored.call_for_help()
	check(restored.here() == [restored.lio],"Call a rested learner")
	restored.lio.energy = 0.2
	restored.lio.fitness = 0.3
	var exercises: int = restored.lio.workouts
	restored.lio.start(Lumi.Mood.WATCH,restored.lio.position,0.2)
	check(not restored.offer(Lumi.Need.SPORT,restored.lio) and restored.lio.train_later,"Postpone sport")
	advance(restored,16)
	check(restored.lio.workouts == exercises+1 and not restored.lio.train_later,"Exercise after sleep")
	restored.lio.start(Lumi.Mood.WATCH,restored.lio.position,2)
	restored.lio.next_trip = 0
	restored.travel(restored.lio)
	check(restored.here().is_empty() and restored.room == 3,"Last departure leaves the camera in place")
	restored.free()
	print("Household tests passed" if not failed else "Household tests failed")

func swipe(ui, start: Vector2, end: Vector2) -> void:
	for pressed in [true,false]:
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = pressed
		mouse.position = (start if pressed else end)*ui.factor
		ui._input(mouse)

func test_generation() -> void:
	const Menu = preload("res://main.tscn")
	const Slots = preload("res://slots.gd")
	var menu := Menu.instantiate()
	menu.paths = [save_path,save_path+"2",save_path+"3"]
	root.add_child(menu)
	check(menu.last == 0 and menu.slots[0].pictures == [3,7],"Old family occupies first slot")
	menu.click(menu.entry_rect(1).get_center())
	menu.name_field.text = "Nuri"
	menu.click(menu.choice(1).get_center())
	menu.click(menu.choice(2).get_center())
	menu.click(menu.button(1).get_center())
	var scene = menu.game
	var ui = scene.controls
	var diary = scene.diary
	var actor = scene.lio
	var h = scene.house
	check(scene.residents.size() == 1 and actor.genes == ["kk","Gg"] and actor.chestnut,"One custom founder with chosen genes")
	check(not diary.begin(scene) and diary.egg.is_empty(),"Cannot spend missing points")
	check(Slots.create(menu.paths[1],"Ria",false,true) == ERR_ALREADY_EXISTS,"No accidental overwrite")
	for size in [Vector2(390,844),Vector2(730,368)]:
		ui.layout(size)
		var center: Vector2 = ui.screen*0.5
		swipe(ui,center,center-Vector2(120,12))
		check(scene.room == 1 and actor.room == 0 and not ui.modal_open(),"Swipe changes view, no tap")
		swipe(ui,center,center+Vector2(80,115))
		check(scene.room == 1,"Vertical scroll is not a swipe")
		swipe(ui,center,center+Vector2(120,12))
		check(scene.room == 0,"Swipe right")
		ui.click(ui.daily_button().get_center())
		ui.click(ui.book_button().get_center())
		check(ui.book.topic == 3,"Context help on bed")
		ui.click(ui.book.action(1).get_center())
		ui.book.tick(0.5)
		swipe(ui,center,center-Vector2(120,0))
		advance(scene,2)
		check(scene.room == 0 and scene.time == 0 and h.wood == 2 and ui.book.demo > 0,"Help is a non-destructive preview")
		ui.book.close()
		check(ui.panel == ui.Page.DAILY,"Back to original task")
		ui.open_profile(null)
	ui.layout(root.get_visible_rect().size)
	check(scene.offer(Lumi.Need.FOOD,actor),"Feed single founder")
	advance(scene,6)
	check(diary.points == 1 and actor.hearts == 1,"Care gives a separate point")
	scene.visit(2)
	scene.tend()
	scene.visit(0)
	h.start(0,h.BUILD,0)
	h.start(0,h.SOW,0,1)
	advance(scene,3)
	check(diary.points == 4 and actor.practice(3)>0,"First harvest, construction and teaching")
	h.start(0,h.CLEAN_UP,0)
	advance(scene,3)
	check(diary.points == 5,"First egg reachable alone")
	ui.click(ui.nest_button().get_center())
	ui.click(ui.book.action(1).get_center())
	check(diary.points == 0 and not diary.egg.is_empty() and actor.hearts == 1,"One purchase without spending hearts")
	var saved: Array = diary.egg.genes.duplicate()
	diary.points = 5
	check(not diary.begin(scene) and diary.points == 5,"Occupied nest keeps points")
	advance(scene,10)
	var age: float = diary.egg.age
	ui.click(ui.book_button().get_center())
	advance(scene,10)
	check(diary.egg.age == age,"Reading pauses incubation")
	ui.book.close()
	menu.show_menu()
	check(menu.last == 1 and menu.slots[1].title == "Nuri","Continue most recent family")
	menu.play(0)
	check(menu.game.diary.egg.is_empty() and menu.game.house.herbs == 1,"Other family unaffected")
	advance(menu.game,15)
	menu.show_menu()
	menu.play(1)
	scene = menu.game
	diary = scene.diary
	check(is_equal_approx(diary.egg.age,age) and diary.egg.genes == saved and diary.seen.has(0),"Per-slot incubation and tutorial memory")
	advance(scene,36)
	check(scene.residents.size() == 1 and not diary.egg.is_empty(),"Still incubating after the previous 45-second duration")
	var before_day: float = scene.daylight.seconds
	for i in 9000: scene._process(0.1)
	check(is_equal_approx(before_day,scene.daylight.seconds),"Simulation advances one cycle in 15 minutes")
	var earned: int = diary.points
	check(earned >= 6,"Retain existing points and earn the harvest bonus")
	check(scene.residents.size()==2 and scene.residents[1].genes == saved and diary.egg.is_empty(),"Hatches once after active time")
	menu.show_menu()
	menu.play(1)
	scene = menu.game
	diary = scene.diary
	check(diary.rewards.has("crop/1"),"Gardener earned first carrot harvest during incubation")
	check(scene.residents.size()==2 and diary.points == earned and diary.egg.is_empty(),"No duplication after restart")
	check(diary.events.any(func(e): return "geschlüpft" in e),"Hatch recorded")
	var partner: Dictionary = diary.invite()
	scene.add_relative(partner,false)
	scene.berries = 1
	check(diary.begin(scene,true) and scene.berries==0 and diary.egg.genes[0][0]=="k","Founder passes chestnut to capsule")
	diary.tick(scene,diary.DURATION)
	check(scene.residents.size()==4 and diary.egg.is_empty(),"Capsule also works in new family")
	for i in 2:
		diary.points = 5
		check(diary.begin(scene),"Another nest")
		diary.tick(scene,diary.DURATION)
	check(diary.full() and scene.residents.size()==6 and not diary.begin(scene),"Maximum household")
	for member in scene.residents:
		check(scene.occupants(member.room).size()<=2 and scene.member(member.display_name)==member,"Unique residents and safe capacity")
	menu.show_menu()
	menu.play(1)
	check(menu.game.residents.size()==6,"Large household survives restart")
	menu.show_menu()
	menu.click(menu.entry_rect(2).get_center())
	menu.click(menu.button(1).get_center())
	menu.show_menu()
	menu.click(menu.button(1).get_center())
	menu.click(menu.entry_rect(1).get_center())
	check(menu.page == menu.View.CONFIRM,"Replacement requires confirmation")
	menu.click(menu.button(0).get_center())
	check(menu.slots[1].pictures.size() == 6,"Cancellation keeps family")
	for path in menu.paths.slice(1): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	menu.free()
	print("Generation and save tests passed" if not failed else "Generation tests failed")

func test_feelings() -> void:
	var scene := Scene.instantiate()
	scene.save_path = save_path+"-feelings"
	root.add_child(scene)
	var a = scene.lio
	var b = scene.pip
	var h = scene.house
	h.mess(0,0)
	a.next_cross = 100
	b.next_cross = 100
	a.hygiene = 1.0
	b.hygiene = 0.25
	a.affection = 0.8
	b.affection = 0.8
	for actor in scene.residents: actor.start(Lumi.Mood.WATCH,actor.position,10)
	advance(scene,9)
	check(a.feeling()==1 and b.feeling()==-1 and a.frame==13,"Different responses to same mess")
	a.push_back()
	a.push_back()
	check(a.feeling()==2 and a.refusal>0,"Repeated pressure triggers anger")
	h.dirt[0] = 0
	advance(scene,10)
	check(a.angry == 0 and a.frustration<0.1,"Frustration fades in clean room")
	a.affection = 0.09
	a.start(Lumi.Mood.WATCH,a.position,10)
	advance(scene,1)
	check(a.feeling()==0 and a.frame==12,"Sad expression when lonely")
	for actor in scene.residents:
		actor.start(Lumi.Mood.WATCH,actor.position,10)
		actor.affection = 0.8
		actor.joy = 0.8
		actor.hunger = 0.3
	h.mess(0,0)
	h.start(0,h.CLEAN_UP,0,0,a)
	advance(scene,6)
	check(a.hunger>b.hunger and a.joy<b.joy and a.affection<b.affection,"Only working resident incurs extra costs")
	check(b.practice_log[4].source==a.display_name and scene.diary.events.any(func(e): return "Pip lernt von Lio" in e),"Teaching appears in family album")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scene.save_path))
	scene.free()
	print("Emotion tests passed" if not failed else "Emotion tests failed")

func test_update() -> void:
	var old := ConfigFile.new()
	var plot := {"built":true,"crop":-1,"water":0.0,"growth":0.0}
	old.set_value("household","beds",[plot,plot.duplicate()])
	old.set_value("household","wood",4)
	var legacy := {"notes":[0,1,1,0,1],"delays":[0.4,0.5,0.5,0.4],"source":"Dir","count":1,"solo":0,"praise":0}
	old.set_value("Lio","skills",{0:legacy,1:legacy.duplicate(true)})
	old.save(save_path)
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	var ui = scene.controls
	var h = scene.house
	var lio = scene.lio
	var pip = scene.pip
	var song = scene.rituals
	song.next_example = 9999
	h.next_try = 9999
	scene.next_weather = 9999
	scene.next_call = 9999
	for actor in scene.residents:
		actor.next_trip = 9999
		actor.hunger = 0.1
		actor.energy = 1.0
		actor.start(Lumi.Mood.WATCH,actor.position,90)
	check(h.beds.size() == 4 and h.beds[1].built and not h.beds[2].built,"Two old beds plus two new sites")
	for pixels in [Vector2(390,844),Vector2(730,368)]:
		ui.layout(pixels)
		var bar: Rect2 = ui.stock_button()
		check(Rect2(Vector2.ZERO,ui.screen).encloses(bar) and not bar.intersects(ui.nest_button()) and not bar.intersects(ui.daily_button()),"Stock fits")
		ui.click(bar.get_center())
		check(ui.book.view == ui.book.View.STOCK,"Tap stock for totals")
		ui.click(ui.book.action(1).get_center())
		check(ui.panel == ui.Page.DAILY and ui.daily.tab == 0,"Direct access to beds")
		var slot := 3 if ui.wide else 2
		if slot == 2: h.start(0,h.SOW,0,1)
		ui.click(ui.daily.bed_rect(slot).get_center())
		ui.click(ui.daily.submit(false).get_center())
		h.start(0,h.BUILD,slot)
		check(h.jobs[0].action == h.SOW and h.beds[slot].built and h.wood == (3-slot)*2,"Build during work, charge once")
		ui.open_tool(0)
		for lesson in 2:
			ui.click(ui.panel_rect(1,lesson).get_center())
			for i in 8:
				var pad: Rect2 = ui.panel_rect(2,i)
				check(ui.card_rect().encloses(pad),"All eight pads fit")
				for j in i: check(not pad.intersects(ui.panel_rect(2,j)),"No pad overlap")
		ui.open_profile(null)
	ui.layout(root.get_visible_rect().size)
	advance(scene,3)
	check(h.beds[0].crop == 1 and h.seeds[1] == 0,"Building preserves pending sowing")
	scene.arrive(pip,2)
	scene.visit(3)
	h.look_after_home()
	check(h.jobs[0].worker == lio and pip in h.jobs[0].watchers and scene.room == 3,"Older gardener brings a young observer without moving camera")
	advance(scene,7)
	check(h.beds[0].water > 0 and pip.practice(3) >= 1 and scene.diary.rewards.has("watch/Pip/Lio/Anbau"),"Young gardener learns from watering")
	h.beds[0].growth = 1.0
	for actor in scene.residents: actor.start(Lumi.Mood.WATCH,actor.position,40)
	h.look_after_home()
	check(h.jobs[0].worker == pip and h.jobs[0].action == h.HARVEST,"Pupil takes the next turn")
	advance(scene,7)
	h.look_after_home()
	check(h.carrots == 2 and h.jobs.is_empty(),"Time to change crops after harvest")
	h.beds[0].rest = 0.0
	h.look_after_home()
	check(h.jobs[0].action == h.SOW and h.jobs[0].crop == 1,"Repeat a previously chosen crop")
	advance(scene,7)
	for actor in scene.residents:
		actor.start(Lumi.Mood.WATCH,actor.position,40)
		actor.hunger = 0.1
	scene.diary.points = 5
	check(scene.diary.begin(scene),"Create egg")
	scene.diary.egg.age = 2.0
	h.look_after_home()
	check(h.jobs[0].action == h.WARM and h.jobs[0].worker == lio,"Prioritize nest")
	advance(scene,7)
	check(scene.diary.egg.get("visits",0)==1 and is_equal_approx(scene.diary.egg.age,24.0) and scene.diary.egg.carer == "Lio","One visit adds fifteen seconds")
	scene.free()
	var restored := Scene.instantiate()
	restored.save_path = save_path
	root.add_child(restored)
	check(restored.diary.egg.get("visits",0)==1 and restored.house.beds[3].built,"Save care and new beds")
	restored.visit(0)
	restored.house.next_try = 999
	restored.next_weather = 999
	song = restored.rituals
	lio = restored.lio
	pip = restored.pip
	ui = restored.controls
	for actor in restored.residents:
		actor.hunger = 0.1
		actor.energy = 1
		actor.start(Lumi.Mood.WATCH,actor.position,30)
	check(not song.teach(lio,1,legacy.notes,legacy.delays),"New dances require eight steps")
	song.begin(lio,1,false)
	song.slip = 1
	advance(restored,5)
	check(lio.skills[1].notes == legacy.notes and lio.skills[1].last_slip == 1 and not pip.skills.has(1),"Old five-step dance still plays")
	lio.praise_time = 0
	song.encore_at = 0
	song.next_example = 0
	for actor in restored.residents: actor.start(Lumi.Mood.WATCH,actor.position,30)
	advance(restored,1)
	check(song.performer == lio and song.witness == pip and song.solo,"Older Flaum demonstrates without a player prompt")
	song.slip = -1
	advance(restored,4)
	check(pip.skills[song.kind].notes == legacy.notes,"Preserve old five-beat example")
	ui.open_tool(0)
	ui.click(ui.panel_rect(1,1).get_center())
	for i in 8: ui.click(ui.panel_rect(2,i).get_center())
	check(song.performer == lio and lio.skills[1].notes == [0,1,2,3,4,5,6,7] and lio.skills[1].delays.size() == 7,"Teach all eight dance steps by touch")
	song.slip = 7
	advance(restored,5)
	check(song.last_note == 0 and lio.skills[1].last_slip == 7 and not pip.skills.has(1),"Last step can fail safely and is not copied")
	check(song.praise(lio),"Retry the dance")
	song.slip = -1
	advance(restored,5)
	check(pip.skills[1].notes == lio.skills[1].notes and pip.skills[1].source == "Lio","Young Flaum copies full dance")
	restored.free()
	print("Update tests passed" if not failed else "Update tests failed")

func test_daylight() -> void:
	var old := ConfigFile.new()
	old.set_value("diary","egg",{"age":22.5,"capsule":false,"who":"Fini","genes":["Ak","gg"]})
	old.set_value("family","invited",true)
	old.set_value("family","seed",["Ak","gg"])
	old.set_value("family","progress",15.0)
	old.save(save_path)
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	var light = scene.daylight
	check(scene.diary.remaining()=="7:30" and scene.family.progress==450.0,"Preserve half-grown egg and capsule")
	check(light.clock_text()=="08:00","Old saves open in the morning")
	var egg_test = scene.Diary.new()
	egg_test.egg = {"age":0.0}
	check(egg_test.remaining()=="15:00","New egg starts at fifteen minutes")
	egg_test.tick(scene,899.0)
	check(egg_test.remaining()=="0:01","Egg without visits takes a full day")
	var actor = scene.lio
	actor.hunger = 0.2
	actor.start(Lumi.Mood.WATCH,actor.position,20)
	actor.update_life(1,scene)
	check(actor.hunger>0.2 and actor.hunger<0.205,"Passive hunger grows slowly")
	light.tick(150)
	check(light.clock_text()=="12:00" and light.night==0,"Midday")
	light.tick(225)
	check(light.clock_text()=="18:00" and light.dusk > 0.8,"Warm sunset")
	light.tick(225)
	check(light.clock_text()=="00:00" and light.night==1,"Midnight wraps")
	actor.energy = 0.4
	actor.choose(scene)
	check(actor.mood==Lumi.Mood.SLEEP and actor.remaining>=17,"Flaums settle earlier and rest longer at night")
	scene.visit(2)
	scene.set_weather(0)
	advance(scene,3)
	check(light.night==1 and scene.rain==1,"Rain and room changes respect the clock")
	scene.frozen = true
	var night_time: float = light.seconds
	advance(scene,3)
	scene.frozen = false
	scene.controls.book.show_help()
	advance(scene,3)
	check(light.seconds==night_time,"Pause and book freeze the sky")
	scene.controls.book.close()
	scene.save_game()
	scene.free()
	var loaded := Scene.instantiate()
	loaded.save_path = save_path
	root.add_child(loaded)
	check(is_equal_approx(loaded.daylight.seconds,night_time) and loaded.daylight.night==1 and loaded.room==2,"Reload rainy night")
	check(loaded.diary.remaining()=="7:27" and loaded.family.progress < 455,"Time migration only runs once")
	loaded.daylight.tick(225-night_time)
	check(loaded.daylight.dawn>0.8 and loaded.daylight.clock_text()=="06:00","Sunrise")
	loaded.daylight.tick(75)
	check(loaded.daylight.clock_text()=="08:00","Full day lasts exactly 900 active seconds")
	loaded.free()
	print("Daylight tests passed" if not failed else "Errors found")

func test_kitchen_and_messes() -> void:
	var old := ConfigFile.new()
	old.set_value("household","dirt",[0,7,0,0])
	old.save(save_path)
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	var h = scene.house
	var ui = scene.controls
	h.placement.seed = 896
	h.next_try = 9999
	scene.visit(1)
	var stove: Rect2 = scene.kitchen_rect()
	check(stove.end.y < scene.size.y*0.65,"Stove sits at back wall")
	check(not stove.grow(80*scene.unit).has_point(scene.seed_position()),"Seed capsule leaves stove accessible")
	for recipe in h.RECIPES.size():
		check(is_equal_approx(scene.station(1,h.COOK,recipe).y,stove.end.y),"Every recipe uses one stove")
	ui.click(scene.to_global(stove.get_center())/ui.factor)
	check(ui.panel == ui.Page.DAILY and ui.daily.tab == 1,"Tap stove at new location")
	ui.open_profile(null)
	var seen := []
	for kind in h.MESSES.size():
		var at: Vector2 = scene.station(1,h.CLEAN_UP,kind)
		check(not stove.has_point(at) and not seen.has(at),"Independent positions for old dirt flags")
		seen.append(at)
		h.mess(1,kind)
		check(at==scene.station(1,h.CLEAN_UP,kind),"Existing spill stays put")
		ui.click(scene.to_global(at)/ui.factor)
		check(ui.panel == ui.Page.DAILY and ui.daily.tab == 2 and ui.daily.choice == kind,"Tap selects matching cleaning action")
		ui.open_profile(null)
	scene.save_game()
	scene.free()
	var loaded := Scene.instantiate()
	loaded.save_path = save_path
	root.add_child(loaded)
	h = loaded.house
	h.next_try = 9999
	loaded.visit(0)
	loaded.visit(1)
	for kind in seen.size():
		check(seen[kind]==loaded.station(1,h.CLEAN_UP,kind),"Persist dirt position after reload and travel")
	var helper = loaded.lio
	loaded.arrive(helper,1)
	helper.next_trip = 9999
	helper.hunger = 0.1
	helper.energy = 1.0
	for kind in [1,2,0]:
		var expected: Vector2 = loaded.work_spot(helper,h.CLEAN_UP,kind)
		h.start(1,h.CLEAN_UP,kind,0,helper)
		check(helper.destination==expected and helper.destination.distance_to(seen[kind]) < helper.height,"Walk to the selected mess")
		advance(loaded,6)
		check(h.dirt[1]==(7 & ~(1<<kind)),"Clean only one kind")
		h.mess(1,kind)
		var fresh: Vector2 = loaded.station(1,h.CLEAN_UP,kind)
		check(not seen.has(fresh),"New spill avoids previous and occupied places")
		seen[kind] = fresh
	check(h.dirt == [0,7,0,0],"Messes stay in their own room")
	loaded.free()
	print("Kitchen and cleanup tests passed" if not failed else "Errors found")

func test_life_and_gifts() -> void:
	const Slots = preload("res://slots.gd")
	check(Slots.create(save_path,"Nuri",true,true,true)==OK,"Set up one founder")
	var world := Scene.instantiate()
	world.save_path = save_path
	root.add_child(world)
	var actor = world.lio
	var life = world.life
	var book = world.controls.book
	actor.affection = 0.1
	check(world.offer(Lumi.Need.LOVE,actor),"Pet founder")
	advance(world,10)
	check(actor.gift >= 0 and world.controls.has_gift(actor),"Flaum brings a drawing")
	var first: int = actor.gift
	world.controls.click(world.controls.gift_button(actor).get_center())
	check(book.view == book.View.MOMENTS and book.entries[book.current] == first,"Gift opens its story")
	world.controls.click(book.option(1,3).get_center())
	check(actor.gift < 0 and life.shelf == first,"Exhibit a drawing")
	book.close()
	actor.cooldown = 0
	world.house.pantry[2] = 2
	check(life.offer(actor,2,"Suppe") and world.house.pantry[2] == 1,"Reserve a portion")
	var second: int = actor.gift
	life.deliver(actor)
	actor.hunger = 1
	life.respond(second,2)
	life.respond(second,0)
	check(actor.hunger < 0.5 and world.house.pantry[2] == 1 and life.cards[second].status == "geteilt","Share once")
	world.diary.points = 0
	world.house.wood = 7
	world.decor[0] = true
	actor.lived = life.ELDER-0.05
	world.frozen = true
	advance(world,1)
	check(actor.stage == 2,"Paused family does not age")
	world.frozen = false
	world._process(0.1)
	check(actor.stage == 3 and not actor.child,"Senior stage")
	actor.lived = life.GOODBYE-0.05
	world._process(0.1)
	check(book.active() and life.cards.back().kind == "farewell","Last day is announced")
	book.click(book.option(0,1).get_center())
	check(life.cards.back().group.size() == 1,"Spend time together before goodbye")
	var remaining: float = actor.lived
	advance(world,2)
	check(actor.lived == remaining,"Time stops during farewell")
	book.close()
	actor.lived = life.END-0.05
	world._process(0.1)
	check(world.residents.is_empty() and world.diary.egg.free and world.diary.points == 0,"Free egg at zero points")
	world.controls.click(book.option(0,2).get_center())
	check(life.flower >= 0 and life.cards[life.flower].who == "Nuri","Plant memorial flower")
	world.free()
	world = Scene.instantiate()
	world.save_path = save_path
	root.add_child(world)
	life = world.life
	book = world.controls.book
	check(world.residents.is_empty() and world.lio == null and world.diary.egg.free,"No resurrection on reload")
	check(life.shelf == first and life.flower >= 0 and life.cards[second].status == "geteilt","Permanent display and memories")
	check(world.total_hearts() == 1 and world.house.wood == 7 and world.decor[0],"House and hearts remain")
	world.set_weather(0)
	advance(world,32)
	book.open(book.View.NEST)
	world.controls.click(book.action(0).get_center())
	check(world.residents.size()==1 and world.residents[0].stage==0 and world.diary.egg.is_empty(),"Instant hatch without helpers")
	actor = world.residents[0]
	actor.lived = life.YOUTH-0.05
	world._process(0.1)
	check(actor.stage==1 and actor.child,"Hatchling grows up")
	actor.lived = life.ADULT-0.05
	world._process(0.1)
	check(actor.stage==2 and not actor.child,"Adult successor")
	world.diary.points = 5
	check(world.diary.begin(world),"Buy egg in next generation")
	world.diary.egg.age = 272.0
	actor.lived = life.END-0.05
	life.apply_age(actor)
	world._process(0.1)
	check(world.residents.is_empty() and absf(world.diary.egg.age-272.1)<0.01 and not world.diary.egg.has("free"),"Existing egg kept with progress")
	world.free()
	print("Life and gift tests passed" if not failed else "Errors found")

func perform(world, actor, mistake: int) -> void:
	for a in world.residents:
		a.start(Lumi.Mood.WATCH,a.position,20)
		a.angry = 0
	world.rituals.begin(actor,0,true)
	world.rituals.slip = mistake
	actor.moving = false
	for i in 9: world.rituals.tick(2.0)

func test_tradition() -> void:
	var old := ConfigFile.new()
	old.save(save_path)
	var world := Scene.instantiate()
	world.save_path = save_path
	root.add_child(world)
	var tune := [0,1,2,3,4,5,6,7]
	var tempo := [0.4,0.5,0.5,0.4,0.6,0.4,0.5]
	var teacher = world.lio
	var student = world.pip
	teacher.skills[0] = world.rituals.memory(tune,tempo,"Dir")
	perform(world,teacher,-1)
	check(student.skills[0].source == "Lio" and student.skills[0].notes == tune,"Young learns all eight notes")
	perform(world,student,-1)
	perform(world,student,-1)
	perform(world,student,7)
	check(student.skills[0].notes == tune and not student.skills[0].has("original"),"Wrong ending is not a tradition")
	perform(world,student,-1)
	var variant: Array = student.skills[0].notes
	check(variant != tune and student.skills[0].original == tune and teacher.skills[0].notes == tune,"Successful variation leaves source intact")
	var book = world.controls.book
	book.show_card(-1,"Pip")
	for i in 2:
		book.click(book.option(i,2).get_center())
		book.tick(0.1)
		check(book.beat == 1 and book.song == (tune if i==0 else variant),"Replay both versions")
	book.close()
	teacher.lived = world.life.END-0.05
	world.life.apply_age(teacher)
	world._process(0.1)
	check(world.member("Lio")==null and world.diary.egg.is_empty() and student.affection < 0.28,"Grief with a survivor")
	world.free()
	world = Scene.instantiate()
	world.save_path = save_path
	root.add_child(world)
	student = world.pip
	check(world.lio == null and student.skills[0].original == tune and world.life.cards.any(func(c): return c.who=="Lio" and c.kind=="song"),"Song archive survives farewell")
	student.lived = world.life.ADULT-0.05
	world._process(0.1)
	world.diary.points = 5
	check(world.diary.begin(world),"Third generation")
	world.diary.tick(world,world.diary.DURATION)
	var baby = world.residents.back()
	perform(world,student,-1)
	check(baby.skills[0].notes==variant and baby.skills[0].source=="Pip" and baby.skills[0].delays==tempo,"Pass down the new ending")
	world.free()
	print("Tradition tests passed" if not failed else "Errors found")

func builders():
	var scene := Scene.instantiate()
	scene.save_path = save_path
	root.add_child(scene)
	scene.house.next_try = 9999
	scene.next_call = 9999
	scene.next_weather = 9999
	for a in scene.residents:
		if a == scene.swing.courier: continue
		a.next_trip = 9999
		a.next_cross = 9999
		a.energy = 1
		a.hunger = 0.1
		a.affection = 0.9
		a.start(a.Mood.WATCH,a.position,80)
	return scene

func test_building() -> void:
	ConfigFile.new().save(save_path)
	var scene = builders()
	var s = scene.swing
	var ui = scene.controls
	var b = ui.book
	for screen in [Vector2(390,844),Vector2(730,368)]:
		ui.layout(screen)
		ui.open_tool(2)
		ui.click(ui.site_button().get_center())
		check(b.view == b.View.BUILD and not s.planned,"Site accessible on map")
		check(ui.card_rect().encloses(b.workshop.small_button(1)),"Workshop fits both formats")
		b.close()
	ui.layout(root.get_visible_rect().size)
	ui.click(scene.to_global(s.anchor())/ui.factor)
	check(b.view == b.View.BUILD,"Marker opens plan")
	ui.click(b.action(1).get_center())
	check(s.planned and scene.house.wood==2,"Planning reserves no materials")
	b.close()
	advance(scene,2)
	check(s.stage==0 and s.worker==null,"Untrained family waits for a demonstration")
	b.open(b.View.BUILD)
	for i in 2:
		ui.click(b.action(1).get_center())
		b.tick(3)
		advance(scene,6)
	check(s.shown.size()==2 and s.stage==0 and s.work==0 and scene.house.wood==2,"Two previews teach without spending or building")
	b.close()
	advance(scene,2)
	check(s.worker==scene.lio and s.work>0,"A real helper starts building")
	s.toggle_pause()
	var progress: float = s.work
	advance(scene,5)
	check(s.work==progress and s.stage==0 and scene.house.wood==2,"Work pause")
	s.toggle_pause()
	advance(scene,1)
	scene.lio.hunger = 0.96
	advance(scene,1)
	check(scene.lio.mood==Lumi.Mood.SNACK and s.worker==null,"Hungry builder stops for a snack")
	scene.save_game()
	scene.free()
	scene = builders()
	s = scene.swing
	scene.lio.start(Lumi.Mood.SLEEP,scene.lio.position,20)
	check(s.work>=progress and s.stage==0 and s.shown.has("Pip"),"Partial work and lesson survive reload")
	advance(scene,6)
	check(s.stage==1 and scene.house.wood==1 and s.makers.has("Pip"),"Another helper finishes a board, charged once")
	scene.lio.start(Lumi.Mood.WATCH,scene.lio.position,50)
	scene.house.wood = 3
	for i in 3:
		s.teach()
		advance(scene,7)
	check(s.ready() and scene.house.wood==0 and s.makers.size()==2,"Shared construction")
	check(s.riders.size()==2 and scene.life.cards.back().builders.size()==2,"Opening ride and both builders in album")
	ui = scene.controls
	var p: Vector2 = scene.to_global(s.seat())/ui.factor
	swipe(ui,p,p+Vector2(115,0))
	check(scene.room==0 and s.speed>0 and scene.pip.practice(9)>0,"Seat gesture pushes and teaches")
	advance(scene,1)
	check(absf(s.angle)>0.001 and absf(s.angle)<0.6,"Bounded pendulum")
	var floor_point: Vector2 = ui.screen*Vector2(0.65,0.65)
	swipe(ui,floor_point,floor_point-Vector2(110,0))
	check(scene.room==1,"Floor swipe still changes rooms")
	advance(scene,15)
	check(s.riders.is_empty() and scene.lio.rotation==0 and scene.pip.rotation==0,"Dismount outside camera")
	scene.save_game()
	scene.free()
	scene = builders()
	check(scene.swing.ready() and scene.swing.makers.size()==2 and scene.house.wood==0,"Finished swing persists")
	b = scene.controls.book
	b.open(b.View.BUILD)
	b.click(b.action(0).get_center())
	check(b.view == b.View.MOMENTS and scene.life.cards[b.entries[b.current]].kind=="build","Album link points to the opening")
	b.close()
	scene.lio.joy = 0.5
	scene.swing.next_ride = 0
	advance(scene,1)
	check(scene.swing.riders.size()==2,"Experienced rider invites a friend")
	scene.free()
	print("Construction tests passed" if not failed else "Errors found")

func test_solo_build() -> void:
	const Slots = preload("res://slots.gd")
	Slots.create(save_path,"Ria",false,true,true)
	var scene = builders()
	var s = scene.swing
	s.confirm()
	for i in 2:
		check(s.teach()==1,"Solo lesson")
		advance(scene,7)
	check(s.stage==2 and scene.house.wood==0,"Two boards placed")
	var rooms := [0]
	var reloaded := false
	for i in 2200:
		scene._process(0.05)
		if s.courier != null:
			if s.courier.room != rooms.back(): rooms.append(s.courier.room)
			if not reloaded and s.route.leg == 5 and s.courier.position.x < scene.size.x*0.68:
				var pos: Vector2 = s.courier.position
				scene.save_game()
				scene.free()
				scene = builders()
				s = scene.swing
				reloaded = true
				check(s.route.leg==5 and s.courier.position.distance_to(pos)<1 and s.courier.facing<0,"Reload with timber on return route")
		if s.ready(): break
	check(reloaded and rooms==[0,1,2,3,2,1,0] and scene.room==0,"Every neighbouring room visited and camera stays")
	check(s.ready() and s.makers.Ria.steps==4 and scene.house.wood==0,"Solo builder completes last steps independently")
	scene.free()
	print("Solo and transport tests passed" if not failed else "Errors found")
