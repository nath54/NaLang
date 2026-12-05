extends Control

const LANG_SELECTION_SRC: int = 0;
const LANG_SELECTION_DST: int = 1;
const LANG_ITEM_SCENE: PackedScene = preload("res://pages/menu_principal/Parametres/Element_Item_Lang.tscn");
const UI_LOCALES: Array[String] = ["fr", "en", "cn", "jp", "es", "de", "kr"];
const UI_LOCALE_LABELS: Array[String] = [
	"Français", "English", "中文（普通话）", "日本語", "Español", "Deutsch", "한국어"
];

var lang_selection: int = LANG_SELECTION_DST;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#
	for lang in Global.LANGUAGES_NAMES.keys():
		#
		var item: Element_Item_Lang = LANG_ITEM_SCENE.instantiate();
		item.set_lang(lang);
		item.lang_selected.connect(on_lang_selected);
		%Lang_Selection_Items.add_child(item);
	#
	%UiLocaleLabel.text = tr("Langue de l'interface :");
	%OptUiLocale.clear();
	for i in range(UI_LOCALES.size()):
		%OptUiLocale.add_item(UI_LOCALE_LABELS[i], i);
	var locale_index: int = UI_LOCALES.find(Global.ui_locale);
	if locale_index < 0:
		locale_index = 0;
	%OptUiLocale.select(locale_index);
	#
	_update_flags();


func _update_flags() -> void:
	%Lang1.texture = load("res://res/Flags/" + Global.current_lang_src + ".svg");
	%Lang2.texture = load("res://res/Flags/" + Global.current_lang_dst + ".svg");


func on_lang_selected(lang: String) -> void:
	var other_lang: String = Global.current_lang_dst if lang_selection == LANG_SELECTION_SRC else Global.current_lang_src;
	# On ne peut pas apprendre une langue identique à la langue des cours.
	if lang == other_lang:
		%PopUp_Select_Language.visible = false;
		return;
	#
	if lang_selection == LANG_SELECTION_SRC:
		Global.current_lang_src = lang;
	else:
		Global.current_lang_dst = lang;
	#
	Global.save_settings();
	_update_flags();
	%PopUp_Select_Language.visible = false;


func _on_bt_lang_1_pressed() -> void:
	lang_selection = LANG_SELECTION_SRC;
	%PopUp_Select_Language.visible = true;


func _on_bt_lang_2_pressed() -> void:
	lang_selection = LANG_SELECTION_DST;
	%PopUp_Select_Language.visible = true;


func _on_bt_retour_pressed() -> void:
	Global.save_settings();
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_opt_ui_locale_item_selected(index: int) -> void:
	if index < 0 or index >= UI_LOCALES.size():
		return;
	Global.set_ui_locale(UI_LOCALES[index]);
	%UiLocaleLabel.text = tr("Langue de l'interface :");


func _on_bt_cancel_pressed():
	%PopUp_Select_Language.hide();
