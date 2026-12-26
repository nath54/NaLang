extends Control

const PRIVACY_URL: String = "https://nath54.github.io/NaLang/privacy.html";

var _pending_import_path: String = "";
var _ui_locale_item_keys: Array[String] = [];
var _theme_item_keys: Array[String] = [];


func _ready() -> void:
	_capture_option_keys(%OptUiLocale, _ui_locale_item_keys);
	_capture_option_keys(%OptTheme, _theme_item_keys);
	_refresh_texts();
	_sync_ui_locale();
	_sync_theme();
	%OptUiLocale.item_selected.connect(_on_ui_locale_selected);
	%OptTheme.item_selected.connect(_on_theme_selected);
	%ConfirmReset.confirmed.connect(_on_confirm_reset_confirmed);
	%ConfirmForgetLevel.confirmed.connect(_on_confirm_forget_level_confirmed);
	%ConfirmImport.confirmed.connect(_on_confirm_import_confirmed);
	%ExportDialog.file_selected.connect(_on_export_file_selected);
	%ImportDialog.file_selected.connect(_on_import_file_selected);
	_update_status("");


func _capture_option_keys(option: OptionButton, target: Array[String]) -> void:
	target.clear();
	for i in range(option.item_count):
		target.append(option.get_item_text(i));


func _sync_ui_locale() -> void:
	var index: int = SettingsLib.SUPPORTED_UI_LOCALES.find(Global.ui_locale);
	if index < 0:
		index = 0;
	%OptUiLocale.select(index);


func _sync_theme() -> void:
	var index: int = SettingsLib.SUPPORTED_UI_THEMES.find(Global.ui_theme);
	if index < 0:
		index = 0;
	%OptTheme.select(index);


func _refresh_texts() -> void:
	_refresh_option_texts();
	%Titre.text = tr("Settings");
	%BackLabel.text = tr("Back");
	%SaveLabel.text = tr("Save");
	%LabelUiLocale.text = tr("Application language:");
	%LabelTheme.text = tr("Application theme:");
	%LabelData.text = tr("User data");
	%Bt_Export.text = tr("Export data");
	%Bt_Import.text = tr("Import data");
	%Bt_Reset.text = tr("Reset data");
	%Bt_ForgetLevel.text = tr("Forget difficulty level");
	%Bt_Privacy.text = tr("Privacy policy");
	%Bt_Licenses.text = tr("Licenses");
	#
	%ConfirmReset.title = tr("Reset data");
	%ConfirmReset.dialog_text = tr("Reset all user data? This cannot be undone.");
	%ConfirmReset.ok_button_text = tr("Confirm");
	%ConfirmReset.cancel_button_text = tr("Cancel");
	%ConfirmForgetLevel.title = tr("Forget difficulty level");
	%ConfirmForgetLevel.dialog_text = tr(
		"Forget your current difficulty level for this language pair? Your vocabulary progress is kept."
	);
	%ConfirmForgetLevel.ok_button_text = tr("Confirm");
	%ConfirmForgetLevel.cancel_button_text = tr("Cancel");
	%ConfirmImport.title = tr("Import data");
	%ConfirmImport.dialog_text = tr("Import this file? Current user data will be replaced.");
	%ConfirmImport.ok_button_text = tr("Confirm");
	%ConfirmImport.cancel_button_text = tr("Cancel");
	%ExportDialog.title = tr("Export data");
	%ImportDialog.title = tr("Import data");


func _refresh_option_texts() -> void:
	_apply_option_texts(%OptUiLocale, _ui_locale_item_keys);
	_apply_option_texts(%OptTheme, _theme_item_keys);


func _apply_option_texts(option: OptionButton, keys: Array[String]) -> void:
	for i in range(mini(option.item_count, keys.size())):
		option.set_item_text(i, tr(keys[i]));


func _update_status(message: String, is_error: bool = false) -> void:
	%StatusLabel.text = message;
	%StatusLabel.visible = not message.is_empty();
	var color: Color = Color(0.75, 0.1, 0.1) if is_error else Color(0.1, 0.45, 0.15);
	%StatusLabel.add_theme_color_override("font_color", color);


func _on_ui_locale_selected(index: int) -> void:
	if index < 0 or index >= SettingsLib.SUPPORTED_UI_LOCALES.size():
		return;
	#
	var locale: String = SettingsLib.SUPPORTED_UI_LOCALES[index];
	if SettingsLib.set_app_lang(locale):
		_refresh_texts();
		_update_status(tr("Application language updated."));
	else:
		_update_status(tr("Could not change the application language."), true);


func _on_theme_selected(index: int) -> void:
	if index < 0 or index >= SettingsLib.SUPPORTED_UI_THEMES.size():
		return;
	#
	var theme_name: String = SettingsLib.SUPPORTED_UI_THEMES[index];
	if SettingsLib.set_ui_theme(theme_name):
		_update_status(tr("Theme applied."));
	else:
		_update_status(tr("Could not apply this theme."), true);


func _on_bt_retour_pressed() -> void:
	# Ne pas sauvegarder : les sélecteurs enregistrent déjà leurs changements.
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_save_pressed() -> void:
	SettingsLib.save_settings();
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_reset_pressed() -> void:
	%ConfirmReset.popup_centered();


func _on_bt_forget_level_pressed() -> void:
	%ConfirmForgetLevel.popup_centered();


func _on_confirm_forget_level_confirmed() -> void:
	if AssessmentLib.forget_user_score(
		Global.current_lang_src,
		Global.current_lang_dst
	):
		_update_status(tr("Difficulty level forgotten for the current language pair."));
	else:
		_update_status(tr("No difficulty level to forget for the current language pair."));


func _on_bt_privacy_pressed() -> void:
	OS.shell_open(PRIVACY_URL);


func _on_bt_licenses_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Parametres/LicensePage.tscn");


func _on_confirm_reset_confirmed() -> void:
	SettingsLib.reset_user_data_and_quit();


func _on_bt_export_pressed() -> void:
	%ExportDialog.current_file = "NaLang-backup.zip";
	%ExportDialog.popup_centered();


func _on_export_file_selected(path: String) -> void:
	var result: Dictionary = BackupLib.export_user_data(path);
	if bool(result.get("ok", false)):
		_update_status(tr("Backup created."));
	else:
		_update_status(
			tr("Export failed: %s") % str(result.get("error", "?")),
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
			tr("Import failed: %s") % str(result.get("error", "?")),
			true
		);
