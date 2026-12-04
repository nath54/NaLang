extends Control


func _ready():
	var text_path_src = "res://res/Flags/"+Global.current_lang_src+".svg";
	var text_path_dst = "res://res/Flags/"+Global.current_lang_dst+".svg";
	%Lang1.texture = load(text_path_src);
	%Lang2.texture = load(text_path_dst);
	#
	var grid: GridContainer = $CenterContainer/VBoxContainer/GridContainer;
	var hint: Label = Lib.make_hint_label(tr("Tip: practice a sheet in Quiz, then follow the Roadmap to unlock lessons."));
	grid.get_parent().add_child(hint);
	grid.get_parent().move_child(hint, grid.get_index() + 1);


func _on_bt_quitter_pressed() -> void:
	Tracking.flush();
	get_tree().quit();


func _on_bt_parametres_pressed() -> void:
	pass # Replace with function body.


func _on_bt_notions_importantes_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/NotionsImportantes/Cours.tscn");


func _on_bt_fiches_customs_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/ListeFiches.tscn");


func _on_bt_quiz_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/PrepareQuiz.tscn");


func _on_bt_change_lang_pressed():
	get_tree().change_scene_to_file("res://pages/menu_principal/Parametres/Change_Languages_To_Learn.tscn");


func _on_bt_discussions_pressed():
	get_tree().change_scene_to_file("res://pages/menu_principal/Discussions/ListeDiscussions.tscn");
