extends Node3D
## Lot 10B : un abri fixe sur le terrain balisé, jamais un second objet portatif.
signal action_completed
const BUILD_COST := {&"wood":5}
const SHELTER := preload("res://levels/home/appentis/appentis_foyer.tscn")
var home: Node3D
var ledger
var built := false
var blocked := false
var _busy := false

func _ready() -> void:
    ledger=home.get_node("Forage").inventory

func can_build() -> bool:
    return not blocked and not built and not _busy and ledger.can_exchange(BUILD_COST, {})

func build() -> bool:
    if not can_build():
        return false
    _busy=true
    var shell := SHELTER.instantiate() as Node3D
    if shell == null or not ledger.exchange(BUILD_COST, {}):
        if shell != null: shell.free()
        _busy=false
        return false
    _place(shell)
    _busy=false
    action_completed.emit()
    return true

func restore_built() -> void:
    if not built:
        _place(SHELTER.instantiate() as Node3D)

func _place(shell: Node3D) -> void:
    var origin: Vector3 = home.get_node("Plot/Markers/ExpansionAnchor").global_position
    add_child(shell)
    shell.global_position=Vector3(origin.x,0.0,origin.z)
    home.get_node("Plot/ExpansionPlot").hide()
    var flora := home.get_node_or_null("PaperGarden/HerbesEmpriseAppentis")
    if is_instance_valid(flora): flora.hide()
    built=true
