extends Control

const UI_LOCALES: Array[String] = [
	"en",
	"fr",
	"de",
	"es",
	"jp",
	"cn",
	"kr"
]

# Conserve l'étape du welcome lors du reload nécessaire au changement de langue.
static var _current_page: int = 0


func _ready() -> void:
	_setup_src_selector()
	_setup_dst_selector()
	_show_page(_current_page)


func _setup_src_selector() -> void:
	var index: int = UI_LOCALES.find(Global.current_lang_src)
	if index < 0:
		index = 0
	%SrcLanguage.select(index)


func _setup_dst_selector() -> void:
	var index: int = UI_LOCALES.find(Global.current_lang_dst)
	if index < 0:
		index = 0
	%DstLanguage.select(index)
	_update_dst_disabled_items()


func _show_page(page: int) -> void:
	%WelcomePage1.visible = page == 0
	%WelcomePage2.visible = page == 1
	%WelcomePage2.get_node("HBoxContainer/Bt_Valider").visible = page == 1


func _update_dst_disabled_items() -> void:
	var src_index: int = UI_LOCALES.find(Global.current_lang_src)
	for i in range(UI_LOCALES.size()):
		%DstLanguage.set_item_disabled(i, i == src_index)


func _on_src_language_item_selected(index: int) -> void:
	if index < 0 or index >= UI_LOCALES.size():
		return
	#
	var lang: String = UI_LOCALES[index]
	var old_src: String = Global.current_lang_src
	Global.current_lang_src = lang
	# La langue cible doit rester différente de la langue source.
	if Global.current_lang_dst == lang:
		Global.current_lang_dst = old_src
	#
	Global.set_ui_locale(lang)
	_current_page = 0
	get_tree().reload_current_scene()


func _on_bt_next_pressed() -> void:
	_current_page = 1
	_show_page(_current_page)
	_update_dst_disabled_items()


func _on_dst_language_item_selected(index: int) -> void:
	if index < 0 or index >= UI_LOCALES.size():
		return
	#
	var lang: String = UI_LOCALES[index]
	if lang == Global.current_lang_src:
		return
	Global.current_lang_dst = lang
	SettingsLib.save_settings()
	%WelcomePage2.get_node("HBoxContainer/Bt_Valider").visible = true


func _on_bt_valider_pressed() -> void:
	if Global.current_lang_src == Global.current_lang_dst:
		return
	SettingsLib.save_settings()
	_current_page = 0
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn")
