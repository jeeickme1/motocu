extends RefCounted

const ART := preload("res://art/family.png")
const NAMES := ["Lio","Miri","Pip","Juna"]
const PARENTS := [["Ak","Gg"],["Ak","gg"]]
const GROW_TIME := 900.0
const ALLELES := {"A":"Apricot","k":"Kastanie","G":"Grün","g":"Gold"}
var invited := false
var born := false
var genes := {"Lio":PARENTS[0], "Miri":PARENTS[1], "Pip":["kk","gg"]}
var progress := 0.0
var bonds := {}

# Store the paternal allele first, including recessive alleles.
static func inherit(left: Array, right: Array) -> Array:
	var result := []
	for i in 2:
		result.append(left[i][randi_range(0,1)] + right[i][randi_range(0,1)])
	return result

static func fur(pair: Array) -> String:
	return "Apricot" if "A" in pair[0] else "Kastanie"

static func ears(pair: Array) -> String:
	return "Grün" if "G" in pair[1] else "Gold"

func start_seed() -> bool:
	if not invited or genes.has("Juna"):
		return false
	genes.Juna = inherit(genes.Lio,genes.Miri)
	progress = 0.0
	return true

func growing() -> bool:
	return genes.has("Juna") and not born

func nurture(seconds: float) -> bool:
	if not growing() or progress >= GROW_TIME:
		return false
	progress = minf(GROW_TIME,progress+seconds)
	return progress >= GROW_TIME

func picture(who: String) -> int:
	if who == "Miri":
		return 0
	if not born:
		return 1 if progress < GROW_TIME else 2
	return 3 + (3 if fur(genes.Juna) == "Kastanie" else 0) + int(ears(genes.Juna) == "Gold")

func key(a, b) -> String:
	var names := [a.display_name,b.display_name]
	names.sort()
	return "+".join(names)

func close_to(a, b) -> int:
	return bonds.get(key(a,b),0)

func bond(a,b) -> void:
	bonds[key(a,b)] = close_to(a,b)+1

func hugs_for(actor) -> int:
	var count := 0
	for k in bonds:
		if actor.display_name in k.split("+"):
			count += bonds[k]
	return count

func restore(data: ConfigFile, previous_hugs: int) -> void:
	invited = data.get_value("family","invited",false)
	bonds = data.get_value("family","bonds",{"Lio+Pip":previous_hugs})
	if invited and data.has_section_key("family","seed"):
		genes.Juna = data.get_value("family","seed",[])
		progress = data.get_value("family","progress",0.0)
		progress *= GROW_TIME/data.get_value("family","duration",30.0)
		born = data.get_value("family","born",false)

func save(data: ConfigFile) -> void:
	data.set_value("family","invited",invited)
	data.set_value("family","bonds",bonds)
	if genes.has("Juna"):
		data.set_value("family","seed",genes.Juna)
		data.set_value("family","progress",progress)
		data.set_value("family","duration",GROW_TIME)
		data.set_value("family","born",born)

static func face(pair: Array) -> int:
	return 3 + (3 if fur(pair) == "Kastanie" else 0) + int(ears(pair) == "Gold")
