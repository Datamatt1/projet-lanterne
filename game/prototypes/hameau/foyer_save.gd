extends RefCounted
## Format pilote Hameau v1, volontairement distinct de la future sauvegarde du jeu.
const Model = preload("res://prototypes/premiere_soiree/foyer_state.gd")
const VERSION := 1
const MAX_BYTES := 16384
const ALL_SITES := [&"branche_1", &"branche_2", &"branche_3", &"pierre"]
var path: String

func _init(file_path: String) -> void:
	path = file_path

func snapshot(state: RefCounted) -> Dictionary:
	var ids: Array[String] = []
	for id in ALL_SITES:
		if state.harvested.has(id):
			ids.append(String(id))
	return {"version":VERSION,"wood":state.wood,"stone":state.stone,"lanterns":state.lanterns,
		"lantern_placed":state.lantern_placed,"extended":state.extended,"harvested":ids}

func is_whole(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)==floorf(float(value))

func encode_checked(d: Variant) -> Dictionary:
	if not d is Dictionary:
		return {}
	for k in ["version","wood","stone","lanterns"]:
		if not is_whole(d.get(k)):
			return {}
	if int(d.version)!=VERSION or not d.get("lantern_placed") is bool or not d.get("extended") is bool or not d.get("harvested") is Array:
		return {}
	if d.harvested.size()>ALL_SITES.size() or int(d.wood)<0 or int(d.stone)<0 or int(d.lanterns) not in [0,1]:
		return {}
	var taken: Dictionary={}
	var supplied_wood:=0
	var supplied_stone:=0
	for raw in d.harvested:
		if not raw is String:
			return {}
		var id:=StringName(raw)
		if id not in ALL_SITES or taken.has(id):
			return {}
		taken[id]=true
		if id==&"pierre":
			supplied_stone+=2
		else:
			supplied_wood+=2
	if (d.extended and not d.lantern_placed) or (d.lantern_placed and int(d.lanterns)>0):
		return {}
	var made := bool(d.lantern_placed) or int(d.lanterns)==1
	var spent_wood := (2 if made else 0)+(3 if d.extended else 0)
	var spent_stone := (1 if made else 0)+(1 if d.extended else 0)
	if int(d.wood)!=supplied_wood-spent_wood or int(d.stone)!=supplied_stone-spent_stone:
		return {}
	return {"wood":int(d.wood),"stone":int(d.stone),"lanterns":int(d.lanterns),
		"harvested":taken,"lantern_placed":bool(d.lantern_placed),"extended":bool(d.extended)}

func read_valid(file_name: String) -> Dictionary:
	var f:=FileAccess.open(file_name,FileAccess.READ)
	if not f or f.get_length()>MAX_BYTES:
		return {}
	var decoder:=JSON.new()
	if decoder.parse(f.get_as_text())!=OK:
		return {}
	return encode_checked(decoder.data)

func load_into(state: RefCounted) -> String:
	for entry in [[path,"main"],[path+".bak","backup"],[path+".tmp","staged"]]:
		var data:=read_valid(entry[0])
		if not data.is_empty():
			state.wood=data.wood
			state.stone=data.stone
			state.lanterns=data.lanterns
			state.harvested=data.harvested
			state.lantern_placed=data.lantern_placed
			state.extended=data.extended
			return entry[1]
	if FileAccess.file_exists(path) or FileAccess.file_exists(path+".bak") or FileAccess.file_exists(path+".tmp"):
		return "invalid"
	return "new"

func write(state: RefCounted) -> Error:
	var abs_path:=ProjectSettings.globalize_path(path)
	var dir:=abs_path.get_base_dir()
	var err:=DirAccess.make_dir_recursive_absolute(dir)
	if err!=OK:
		return err
	var json:=JSON.stringify(snapshot(state))
	if encode_checked(JSON.parse_string(json)).is_empty():
		return ERR_INVALID_DATA
	var tmp:=abs_path+".tmp"
	var previous:=abs_path+".bak"
	# En cas d’interruption le fichier principal ou la sauvegarde précédente
	# reste disponible ; un premier fichier temporaire complet peut aussi être repris.
	if FileAccess.file_exists(tmp) and read_valid(abs_path).is_empty() and read_valid(previous).is_empty() and not read_valid(tmp).is_empty():
		err=DirAccess.rename_absolute(tmp,previous)
		if err!=OK:
			return err
	var f:=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:
		return FileAccess.get_open_error()
	f.store_string(json)
	f.flush()
	f.close()
	if read_valid(tmp).is_empty():
		return ERR_FILE_CORRUPT
	if FileAccess.file_exists(abs_path):
		if read_valid(abs_path).is_empty():
			# Ne remplace jamais un secours par un fichier invalide.
			err=DirAccess.rename_absolute(abs_path,abs_path+".illisible_"+str(Time.get_ticks_usec())+"_"+str(randi()))
		else:
			if FileAccess.file_exists(previous):
				err=DirAccess.remove_absolute(previous)
				if err!=OK:
					return err
			err=DirAccess.rename_absolute(abs_path,previous)
		if err!=OK:
			return err
	return DirAccess.rename_absolute(tmp,abs_path)
