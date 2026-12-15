extends RefCounted
## Contrat isolé du prototype. Le jeu reste seul responsable de la sauvegarde et du stock.
const ID := "pli_du_soir"
const STATES := ["a_proposer", "confie", "livre"]
var _state: String = STATES[0]
var _committing := false

func state() -> String:
	return _state

func snapshot() -> Dictionary:
	return {"id": ID, "state": _state}

func restore(data: Dictionary) -> bool:
	if _committing or data.get("id") != ID or data.get("state") not in STATES:
		return false
	_state = data.state
	return true

func attempt(actor: String, action: String, commit: Callable) -> bool:
	if _committing or not commit.is_valid():
		return false
	var next := ""
	if _state == "a_proposer" and actor == "tao" and action == "accepter_pli":
		next = "confie"
	elif _state == "confie" and actor == "mina" and action == "remettre_pli":
		next = "livre"
	if next.is_empty():
		return false
	# Le port doit valider ou refuser les deux changements ensemble. Aucun effet
	# local en cas de refus, et une répétition réentrante n'est jamais créditée.
	_committing = true
	var committed: Variant = commit.call({"id": ID, "state": next}, next == "livre")
	_committing = false
	if committed != true:
		return false
	_state = next
	return true
