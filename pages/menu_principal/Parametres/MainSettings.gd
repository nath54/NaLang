extends Control

const UI_LOCALES: Array[String] = ["fr", "en", "cn", "jp", "es", "de", "kr"];
const UI_LOCALE_LABELS: Array[String] = [
	"Français",
	"English",
	"中文（普通话）",
	"日本語",
	"Español",
	"Deutsch",
	"한국어",
];
const THEME_NAMES: Array[String] = ["light", "dark"];
const THEME_LABELS: Array[String] = ["Clair", "Sombre"];

var _pending_import_path: String = "";


func _ready() -> void:
	_refresh_texts();
	_populate_ui_locales();
	_populate_themes();
	%OptUiLocale.item_selected.connect(_on_ui_locale_selected);
	%OptTheme.item_selected.connect(_on_theme_selected);
	%ConfirmReset.confirmed.connect(_on_confirm_reset_confirmed);
	%ConfirmImport.confirmed.connect(_on_confirm_import_confirmed);
	%ExportDialog.file_selected.connect(_on_export_file_selected);
	%ImportDialog.file_selected.connect(_on_import_file_selected);
	_update_status("");


func _populate_ui_locales() -> void:
	%OptUiLocale.clear();
	for i in range(UI_LOCALES.size()):
		%OptUiLocale.add_item(UI_LOCALE_LABELS[i], i);
	var index: int = UI_LOCALES.find(Global.ui_locale);
	if index < 0:
		index = 0;
	%OptUiLocale.select(index);


func _populate_themes() -> void:
	%OptTheme.clear();
	for i in range(THEME_NAMES.size()):
		%OptTheme.add_item(THEME_LABELS[i], i);
	_refresh_theme_labels();
	var index: int = THEME_NAMES.find(Global.ui_theme);
	if index < 0:
		index = 0;
	%OptTheme.select(index);


func _refresh_texts() -> void:
	%Titre.text = tr("Paramètres");
	%BackLabel.text = tr("Retour");
	%SaveLabel.text = tr("Enregistrer");
	%LabelUiLocale.text = tr("Langue de l'application :");
	%LabelTheme.text = tr("Thème de l'application :");
	%LabelData.text = tr("Données utilisateur");
	%Bt_Export.text = tr("Exporter les données");
	%Bt_Import.text = tr("Importer les données");
	%Bt_Reset.text = tr("Réinitialiser les données");
	#
	%ConfirmReset.title = tr("Réinitialiser les données");
	%ConfirmReset.dialog_text = tr("Réinitialiser toutes les données utilisateur ? Cette action est irréversible.");
	%ConfirmReset.ok_button_text = tr("Confirmer");
	%ConfirmReset.cancel_button_text = tr("Annuler");
	%ConfirmImport.title = tr("Importer les données");
	%ConfirmImport.dialog_text = tr("Importer ce fichier ? Les données utilisateur actuelles seront remplacées.");
	%ConfirmImport.ok_button_text = tr("Confirmer");
	%ConfirmImport.cancel_button_text = tr("Annuler");
	%ExportDialog.title = tr("Exporter les données");
	%ImportDialog.title = tr("Importer les données");


func _refresh_theme_labels() -> void:
	for i in range(THEME_NAMES.size()):
		%OptTheme.set_item_text(i, tr(THEME_LABELS[i]));


func _update_status(message: String, is_error: bool = false) -> void:
	%StatusLabel.text = message;
	%StatusLabel.visible = not message.is_empty();
	var color: Color = Color(0.75, 0.1, 0.1) if is_error else Color(0.1, 0.45, 0.15);
	%StatusLabel.add_theme_color_override("font_color", color);


func _on_ui_locale_selected(index: int) -> void:
	if index < 0 or index >= UI_LOCALES.size():
		return;
	#
	var locale: String = UI_LOCALES[index];
	if SettingsLib.set_app_lang(locale):
		_refresh_texts();
		_refresh_theme_labels();
		_update_status(tr("Langue de l'application mise à jour."));
	else:
		_update_status(tr("Impossible de changer la langue de l'application."), true);


func _on_theme_selected(index: int) -> void:
	if index < 0 or index >= THEME_NAMES.size():
		return;
	#
	var theme_name: String = THEME_NAMES[index];
	if SettingsLib.set_ui_theme(theme_name):
		_update_status(tr("Thème appliqué."));
	else:
		_update_status(tr("Impossible d'appliquer ce thème."), true);


func _on_bt_retour_pressed() -> void:
	# Ne pas sauvegarder : les sélecteurs enregistrent déjà leurs changements.
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_save_pressed() -> void:
	SettingsLib.save_settings();
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_reset_pressed() -> void:
	%ConfirmReset.popup_centered();


func _on_confirm_reset_confirmed() -> void:
	SettingsLib.reset_user_data_and_quit();


func _on_bt_export_pressed() -> void:
	%ExportDialog.current_file = "NaLang-backup.zip";
	%ExportDialog.popup_centered();


func _on_export_file_selected(path: String) -> void:
	var result: Dictionary = BackupLib.export_user_data(path);
	if bool(result.get("ok", false)):
		_update_status(tr("Sauvegarde créée."));
	else:
		_update_status(
			tr("Échec de l'export : %s") % str(result.get("error", "?")),
			true
		);


func _on_bt_import_pressed() -> void:
	%ImportDialog.popup_centered();


func _on_import_file_selected(path: String) -> void:
	_pending_import_path = path;
	%ConfirmImport.popup_centered();


func _on_confirm_import_confirmed() -> void:
	if _pending_import_path.is_empty():
		return;
	#
	var result: Dictionary = BackupLib.import_user_data(_pending_import_path);
	_pending_import_path = "";
	if bool(result.get("ok", false)):
		get_tree().reload_current_scene();
	else:
		_update_status(
			tr("Échec de l'import : %s") % str(result.get("error", "?")),
			true
		);
