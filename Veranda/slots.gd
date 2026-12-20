extends RefCounted

# Slot zero retains its pre-0.8 path so an Android update opens the old family.
const PATHS := ["user://friendship.cfg","user://family2.cfg","user://family3.cfg"]
const Family = preload("res://family.gd")

static func write(data: ConfigFile, path: String) -> Error:
	var temp := path+".new"
	var error := data.save(temp)
	if error != OK: return error
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path))

static func create(path: String, who: String, dark: bool, gold: bool, replace := false) -> Error:
	if not replace and FileAccess.file_exists(path): return ERR_ALREADY_EXISTS
	var pattern := RegEx.create_from_string("^[A-Za-zÄÖÜäöüß]{1,6}$")
	if not pattern.search(who) or who.to_lower() in ["dir","home","family","diary","slots"]: return ERR_INVALID_PARAMETER
	var data := ConfigFile.new()
	data.set_value("diary","founder",who)
	data.set_value("diary","colors",["kk" if dark else "Ak","gg" if gold else "Gg"])
	data.set_value("diary","time",Time.get_unix_time_from_system())
	return write(data,path)

static func summary(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var data := ConfigFile.new()
	if data.load(path) != OK: return {"broken":true}
	var who: String = data.get_value("diary","founder","")
	var legacy := who.is_empty()
	var genes: Array = Family.PARENTS[0] if legacy else data.get_value("diary","colors",[])
	if genes.size() != 2: return {"broken":true}
	var past: Dictionary = data.get_value("diary","departed",{})
	var pictures := [] if past.has("Lio" if legacy else who) else [Family.face(genes)]
	if legacy:
		if not past.has("Pip"): pictures.append(7)
		if not past.has("Miri") and data.get_value("family","invited",false): pictures.append(4)
		if not past.has("Juna") and data.get_value("family","born",false): pictures.append(Family.face(data.get_value("family","seed",[])))
	for child in data.get_value("diary","members",[]):
		if not past.has(child.who): pictures.append(Family.face(child.genes))
	return {"title":"Lio & Pip" if legacy else who, "pictures":pictures,
		"time":data.get_value("diary","time",FileAccess.get_modified_time(path))}
