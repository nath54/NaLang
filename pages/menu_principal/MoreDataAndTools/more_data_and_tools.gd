extends Control


func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_discussions_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Discussions/ListeDiscussions.tscn");


func _on_bt_dictionary_pressed() -> void:
	pass # Replace with function body.


func _on_bt_stats_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/Statistiques/Stats.tscn"
	);
