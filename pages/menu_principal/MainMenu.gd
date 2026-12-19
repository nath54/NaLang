extends Control


func _ready() -> void:
	# Premier lancement : aucune sauvegarde utilisateur -> page de bienvenue.
	if not FileAccess.file_exists(SettingsLib.SETTINGS_PATH):
		get_tree().change_scene_to_file("res://pages/menu_principal/Welcoming/Welcoming.tscn");
		return;
	#
	var text_path_src: String = "res://res/Flags/" + Global.current_lang_src + ".svg";
	var text_path_dst: String = "res://res/Flags/" + Global.current_lang_dst + ".svg";
	%Lang1.texture = load(text_path_src);
	%Lang2.texture = load(text_path_dst);
	%HintLabel.text = tr(
		"Tip: practice a sheet in Quiz, then explore the Roadmap at your own pace."
	);


func _on_bt_quitter_pressed() -> void:
	Tracking.flush();
	get_tree().quit();


func _on_bt_parametres_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Parametres/MainSettings.tscn");


func _on_bt_notions_importantes_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/NotionsImportantes/Cours.tscn");


func _on_bt_fiches_customs_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/ListeFiches.tscn");


func _on_bt_quiz_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/PrepareQuiz.tscn");


func _on_bt_change_lang_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Parametres/Change_Languages_To_Learn.tscn");


func _on_bt_more_data_and_tools_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/MoreDataAndTools/MoreDataAndTools.tscn");
