extends SceneTree
const Store = preload("res://save/profile_store.gd")
const Ledger = preload("res://levels/home/inventory/inventory_ledger.gd")
const SAVED := {"gx":-8,"gz":12,"turn":1}
var checks:=0
var failures:=0
func _initialize() -> void:
    call_deferred("_run")
func ck(p: bool,m: String) -> void:
    checks+=1
    if not p: failures+=1
    print(("PASS " if p else "FAIL ")+m)
func frames(n:=6) -> void:
    for i in n: await physics_frame
func _run() -> void:
    var temp:=OS.get_environment("LANTERNE_TEST_PROFILE_DIR")
    if not temp.is_absolute_path() or not temp.get_file().begins_with("lanterne-profile-test-") or not DirAccess.dir_exists_absolute(temp):
        quit(2)
        return
    var path:=temp.path_join("appentis-foyer")
    var world: Node3D=load("res://levels/home/first_evening.tscn").instantiate()
    root.add_child(world)
    var forage=world.get_node("Forage")
    var bag=forage.inventory
    var craft=world.get_node("CraftWorkbench")
    var decor=world.get_node("Decoration")
    var extension=world.get_node("ExpansionSession")
    var files:=Store.new(path,forage.pickup_ids(),world.get_node("WoodcutSession").allowed_tree_ids())
    var args:=OS.get_cmdline_user_args()
    if "--write" in args:
        var old := {"version":3,"bag":[],"chest":[],"equipped":"rod","collected":["home.wood.house"],"felled":[],"pending_wood":{},"pending_fish":false,"lantern":SAVED}
        old.bag.resize(12)
        old.chest.resize(16)
        old.bag[0]={"item":"wood","count":4}
        old.bag[2]={"item":"rod","count":1}
        old.chest[3]={"item":"gardon","count":2}
        ck(files.load_profile().status=="fresh" and files.save_profile(old).ok,"création du profil fictif V3")
        var before:=FileAccess.get_sha256(path.path_join(Store.MAIN))
        var profile=world.enable_profile(path)
        await frames()
        ck(profile.snapshot().version==3 and FileAccess.get_sha256(path.path_join(Store.MAIN))==before,"pas de migration à l'ouverture")
        ck(decor.save_position()==SAVED and not extension.built,"ancienne lampe restaurée sans appentis")
        world.player.global_position=craft.bench.global_position+Vector3(0,0.04,0.83)
        craft._open_if_near()
        ck(craft.panel.visible and craft.expansion_button.disabled,"coût couvert par la vraie interface")
        craft.expansion_button.pressed.emit()
        ck(bag.count(Ledger.Storage.BAG,&"wood")==4 and not extension.built,"refus n'enlève rien")
        bag.exchange({}, {&"wood":2})
        craft._refresh()
        ck(not craft.expansion_button.disabled,"recette accessible sans silex")
        craft.expansion_button.pressed.emit()
        ck(bag.count(Ledger.Storage.BAG,&"wood")==1 and extension.built,"coût de cinq bois une fois")
        ck(extension.get_child_count()==1 and not world.get_node("Plot/ExpansionPlot").visible and craft.expansion_button.disabled,"appentis visible, piquets retirés, bouton verrouillé")
        craft.expansion_button.pressed.emit()
        ck(bag.count(Ledger.Storage.BAG,&"wood")==1 and extension.get_child_count()==1,"double appui sans débit ni duplication")
        ck(profile.snapshot().version==4 and profile.snapshot().appentis and profile.snapshot().lantern==SAVED,"format V4 et lampe conservée")
        var persisted:=files.load_profile()
        ck(persisted.status=="main" and persisted.profile.appentis,"dépense et chantier écrits ensemble")
        ck(not world.get_node("PaperGarden/HerbesEmpriseAppentis").visible,"pas de plantes à travers le plancher")
    elif "--read" in args:
        var profile=world.enable_profile(path)
        await frames()
        ck(profile.snapshot().version==4 and extension.built and extension.get_child_count()==1,"appentis repris sur vrai deuxième processus")
        ck(decor.save_position()==SAVED and decor.placed.get_child(1).get_node("Halo").light_energy>0.0,"lampe et lumière intactes")
        ck(bag.count(Ledger.Storage.BAG,&"wood")==1 and bag.count(Ledger.Storage.CHEST,&"gardon")==2,"bois et coffre intacts")
        ck(bag.selected_tool()==&"rod","canne sélectionnée préservée")
        ck(forage.was_collected(&"home.wood.house") and not extension.can_build() and not profile.store.writes_locked,"ressource conserve son état et pas de duplication")
        var s:=files.load_profile()
        ck(s.status=="main" and s.profile.appentis,"profil V4 lisible, marqueur strict")
    elif "--accept-pli" in args:
        var profile=world.enable_profile(path)
        await frames()
        ck(profile.snapshot().version==4 and profile.pli_state()=="a_proposer","pas de migration V5 au chargement du V4")
        ck(profile.commit_pli({"id":"pli_du_soir","state":"confie"},false)=="ok","pli écrit depuis V4")
        ck(profile.snapshot().version==5 and profile.snapshot().appentis and profile.snapshot().lantern==SAVED,"appentis et lampe dans la photographie V5")
    elif "--read-pli" in args:
        var profile=world.enable_profile(path)
        await frames()
        ck(profile.snapshot().version==5 and profile.pli_state()=="confie","pli repris en V5 à la relance")
        ck(extension.built and extension.get_child_count()==1 and decor.save_position()==SAVED,"appentis et lampe repris après migration")
        ck(bag.selected_tool()==&"rod" and bag.count(Ledger.Storage.CHEST,&"gardon")==2,"outil et coffre intacts")
    elif "--deliver" in args:
        var profile = world.enable_profile(path)
        await frames()
        ck(profile.pli_state() == "confie" and extension.built and decor.save_position() == SAVED, "la remise part d'un foyer deja equipe")
        var vue = decor.facade_balise
        ck(not vue.balise_visible(), "appentis et lanterne ne debloquent pas la balise")
        ck(profile.commit_pli({"id":"pli_du_soir","state":"livre"}, true) == "ok", "remise sur foyer equipe")
        var hash := FileAccess.get_sha256(path.path_join(Store.MAIN))
        await frames()
        ck(vue.balise_visible() and vue.get_child_count() == 1, "une seule balise apres la remise")
        ck(extension.built and extension.get_child_count() == 1 and decor.save_position() == SAVED, "trois objets distincts sans duplication")
        ck(FileAccess.get_sha256(path.path_join(Store.MAIN)) == hash, "rendu de balise sans ecriture")
        ck(bag.count(Ledger.Storage.BAG, &"wood") == 2, "un seul bois gagne apres le cout de l'appentis")
    elif "--read-delivered" in args:
        var before := FileAccess.get_sha256(path.path_join(Store.MAIN))
        var profile = world.enable_profile(path)
        await frames()
        var vue = decor.facade_balise
        ck(profile.pli_state() == "livre" and profile.snapshot().version == 5, "profil livre relu en V5")
        ck(vue.balise_visible() and vue.get_child_count() == 1 and extension.get_child_count() == 1 and decor.save_position() == SAVED, "balise, appentis et lanterne repris ensemble")
        ck(decor.placed.get_child(1).get_node("Halo").light_energy > 0.0, "la vraie lanterne reste allumee")
        ck(vue.get_child(0).get_node("Reflet papier").light_energy > 0.0, "la balise a sa propre lumiere")
        ck(vue.get_child(0).global_position.distance_to(decor.placed.global_position) > 1.0, "les deux lampes occupent des emplacements distincts")
        ck(vue.get_child(0).global_position.distance_to(extension.get_child(0).global_position) > 1.0, "la balise reste hors de l'appentis")
        ck(bag.count(Ledger.Storage.BAG, &"wood") == 2 and bag.count(Ledger.Storage.CHEST, &"gardon") == 2 and bag.selected_tool() == &"rod", "bois, coffre et outil inchanges")
        ck(FileAccess.get_sha256(path.path_join(Store.MAIN)) == before and not profile.store.writes_locked, "aucune migration ni nouvelle ecriture au chargement")
    else:
        quit(2)
        return
    print("LANTERNE_BALISE_COEXISTENCE %d/%d"%[checks-failures,checks])
    quit(0 if failures==0 else 1)
