extends Control

const UI_LOCALES: Array[String] = [
	"en",
	"fr",
	"de",
	"es",
	"jp",
	"cn",
	"kr"
];


func _on_src_language_item_selected(index: int) -> void:
	if index < 0 or index >= UI_LOCALES.size():
		return;

	# TODO: set source language to the selected language

	Global.set_ui_locale(UI_LOCALES[index]);
	get_tree().reload_current_scene();


func _on_bt_next_pressed() -> void:
	%WelcomePage1.visible = false;
	%WelcomePage2.visible = true;
	
	for item_id in range(len(UI_LOCALES)):
		var is_disabled = (item_id==%SrcLanguage.selected);
		%DstLanguage.set_item_disabled(item_id, is_disabled);


func _on_dst_language_item_selected(index: int) -> void:
	
	if index < 0 or index >= UI_LOCALES.size():
		return;

	# TODO: set dst language to this new value


func _on_bt_valider_pressed() -> void:
	
	# TODO: Save settings
	
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");
