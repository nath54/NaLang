class_name SettingsLib
extends RefCounted

# User settings: source language, target language and app/UI language.
# The settings file also stores the quiz preferences for compatibility with
# the existing Global state.

const SETTINGS_PATH: String = "user://settings.json";

const VALID_QUIZ_TOT_QUESTIONS = [5, 10, 20];
const SUPPORTED_UI_LOCALES: Array[String] = ["fr", "en", "cn", "jp", "es", "de", "kr"];
const SUPPORTED_UI_THEMES: Array[String] = ["light", "dark"];
const THEME_PATHS: Dictionary = {
	"light": "res://res/AppTheme.tres",
	"dark": "res://res/DarkAppTheme.tres",
};

const SETTING_KEYS: Array[String] = ["lang_src", "lang_dst", "ui_locale", "ui_theme"];

const DEFAULT_SRC_LANG: String = "fr";
const DEFAULT_DST_LANG: String = "es";
const DEFAULT_UI_LOCALE: String = "fr";
const DEFAULT_UI_THEME: String = "light";

# Charge les préférences utilisateur (langues, options de quiz)
static func load_settings() -> void:
	if not FileAccess.file_exists(SettingsLib.SETTINGS_PATH):
		return;
	#
	var txt: String = FileAccess.get_file_as_string(SettingsLib.SETTINGS_PATH);
	if txt.strip_edges().is_empty():
		return;
	var parser: JSON = JSON.new();
	if parser.parse(txt) != OK:
		return;
	var parsed: Variant = parser.data;
	if typeof(parsed) != TYPE_DICTIONARY:
		return;
	#
	var src: String = str(parsed.get("lang_src", Global.current_lang_src));
	var dst: String = str(parsed.get("lang_dst", Global.current_lang_dst));
	if src in Global.LANGUAGES_NAMES:
		Global.current_lang_src = src;
	if dst in Global.LANGUAGES_NAMES and dst != Global.current_lang_src:
		Global.current_lang_dst = dst;
	#
	# On s'assure que les deux langues restent différentes.
	if Global.current_lang_src == Global.current_lang_dst:
		for lang in Global.LANGUAGES_NAMES.keys():
			if lang != Global.current_lang_src:
				Global.current_lang_dst = lang;
				break;
	#
	var locale: String = str(parsed.get("ui_locale", Global.ui_locale));
	if locale in SettingsLib.SUPPORTED_UI_LOCALES:
		Global.ui_locale = locale;
	#
	var theme_name: String = str(parsed.get("ui_theme", Global.ui_theme));
	if theme_name in SettingsLib.SUPPORTED_UI_THEMES:
		Global.ui_theme = theme_name;
	var raw_dev_mode: Variant = parsed.get("dev_mode", false);
	Global.dev_mode = (
		bool(raw_dev_mode) if typeof(raw_dev_mode) == TYPE_BOOL else false
	);
	SettingsLib.apply_ui_theme();
	#
	var course_view: Variant = parsed.get("course_view", {});
	if typeof(course_view) == TYPE_DICTIONARY:
		Global.course_view = course_view.duplicate(true);
	#
	Global.quiz_sens = clampi(
		int(parsed.get("quiz_sens", Global.quiz_sens)),
		Global.QUIZ_SENS_DST_SRC,
		Global.QUIZ_SENS_BOTH
	);
	Global.quiz_type = clampi(
		int(parsed.get("quiz_type", Global.quiz_type)),
		Global.QUIZ_TYPE_CARTES,
		Global.QUIZ_TYPE_INPUT
	);
	var nb_questions: int = int(parsed.get("quiz_tot_questions", Global.quiz_tot_questions));
	if nb_questions in SettingsLib.VALID_QUIZ_TOT_QUESTIONS:
		Global.quiz_tot_questions = nb_questions;
	#
	var raw_selected: Variant = parsed.get("quiz_selected_fiches", []);
	if typeof(raw_selected) == TYPE_ARRAY:
		Global.quiz_selected_fiches = QuizLib.sanitize_selected_fiches(
			raw_selected,
			Global.current_lang_src,
			Global.current_lang_dst
		);
	else:
		Global.quiz_selected_fiches = [];
	#
	var raw_repetitions: Variant = parsed.get(
		"current_quiz_allow_repetitions",
		Global.current_quiz_allow_repetitions
	);
	if typeof(raw_repetitions) == TYPE_BOOL:
		Global.current_quiz_allow_repetitions = raw_repetitions;

# Enregistre les préférences utilisateur
static func save_settings() -> void:
	Global.quiz_selected_fiches = QuizLib.sanitize_selected_fiches(
		Global.quiz_selected_fiches,
		Global.current_lang_src,
		Global.current_lang_dst
	);
	var data: Dictionary = {
		"lang_src": Global.current_lang_src,
		"lang_dst": Global.current_lang_dst,
		"ui_locale": Global.ui_locale,
		"ui_theme": Global.ui_theme,
		"dev_mode": Global.dev_mode,
		"quiz_sens": Global.quiz_sens,
		"quiz_type": Global.quiz_type,
		"quiz_tot_questions": Global.quiz_tot_questions,
		"current_quiz_allow_repetitions": Global.current_quiz_allow_repetitions,
		"quiz_selected_fiches": Global.quiz_selected_fiches,
		"course_view": Global.course_view,
	};
	#
	var f: FileAccess = FileAccess.open(SettingsLib.SETTINGS_PATH, FileAccess.WRITE);
	if f == null:
		push_error("SettingsLib: impossible d'écrire " + SettingsLib.SETTINGS_PATH);
		return;
	#
	f.store_string(JSON.stringify(data, "\t"));
	f.close();

# Vérifie qu'une clé de réglage est connue et, si une valeur est fournie,
# qu'elle est valide pour cette clé.
static func check_setting(key: String, value: Variant = null) -> bool:
	if not key in SettingsLib.SETTING_KEYS:
		return false;
	#
	var candidate: Variant = value if value != null else SettingsLib.get_setting(key);
	match key:
		"lang_src", "lang_dst":
			return str(candidate) in Global.LANGUAGES_NAMES;
		"ui_locale":
			return str(candidate) in SettingsLib.SUPPORTED_UI_LOCALES;
		"ui_theme":
			return str(candidate) in SettingsLib.SUPPORTED_UI_THEMES;
	return false;

# Retourne la valeur courante d'un réglage.
static func get_setting(key: String) -> Variant:
	match key:
		"lang_src":
			return Global.current_lang_src;
		"lang_dst":
			return Global.current_lang_dst;
		"ui_locale":
			return Global.ui_locale;
		"ui_theme":
			return Global.ui_theme;
	return null;

# Modifie un réglage, le valide et l'enregistre.
static func set_setting(key: String, value: Variant) -> bool:
	if value == null or not SettingsLib.check_setting(key, value):
		return false;
	#
	var value_str: String = str(value);
	match key:
		"lang_src":
			if value_str == Global.current_lang_dst:
				return false;
			Global.current_lang_src = value_str;
		"lang_dst":
			if value_str == Global.current_lang_src:
				return false;
			Global.current_lang_dst = value_str;
		"ui_locale":
			Global.ui_locale = value_str;
			TranslationServer.set_locale(value_str);
			Global.translate_current_scene();
		"ui_theme":
			Global.ui_theme = value_str;
			SettingsLib.apply_ui_theme();
	#
	SettingsLib.save_settings();
	return true;

static func get_src_lang() -> String:
	return Global.current_lang_src;

static func get_dst_lang() -> String:
	return Global.current_lang_dst;

static func get_app_lang() -> String:
	return Global.ui_locale;

static func set_src_lang(lang: String) -> bool:
	return SettingsLib.set_setting("lang_src", lang);

static func set_dst_lang(lang: String) -> bool:
	return SettingsLib.set_setting("lang_dst", lang);

static func set_app_lang(locale: String) -> bool:
	return SettingsLib.set_setting("ui_locale", locale);

static func get_ui_theme() -> String:
	return Global.ui_theme;

static func set_ui_theme(theme_name: String) -> bool:
	return SettingsLib.set_setting("ui_theme", theme_name);

# Applique le thème courant à la racine de l'arbre de scène.
static func apply_ui_theme() -> void:
	if Global.get_tree() == null:
		return;
	#
	var fallback: String = SettingsLib.THEME_PATHS[SettingsLib.DEFAULT_UI_THEME];
	var path: String = str(SettingsLib.THEME_PATHS.get(Global.ui_theme, fallback));
	var theme: Theme = load(path);
	if theme != null:
		Global.get_tree().root.theme = theme;

# Supprime les données utilisateur (réglages, fiches personnalisées, suivi),
# remet les réglages par défaut en mémoire et quitte l'application.
static func reset_user_data_and_quit() -> void:
	SettingsLib._delete_file(SettingsLib.SETTINGS_PATH);
	SettingsLib._delete_dir_recursive(Global.dir_custom_fiches);
	SettingsLib._delete_dir_recursive("user://tracking");
	SettingsLib._delete_dir_recursive("user://assessment");
	#
	Global.current_lang_src = SettingsLib.DEFAULT_SRC_LANG;
	Global.current_lang_dst = SettingsLib.DEFAULT_DST_LANG;
	Global.ui_locale = SettingsLib.DEFAULT_UI_LOCALE;
	Global.ui_theme = SettingsLib.DEFAULT_UI_THEME;
	Global.dev_mode = false;
	Global.course_view = Global.DEFAULT_COURSE_VIEW.duplicate(true);
	TranslationServer.set_locale(Global.ui_locale);
	SettingsLib.apply_ui_theme();
	Global.loaded_fiches.clear();
	Global.loaded_discussions.clear();
	#
	Global.get_tree().quit();

static func _delete_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path);

static func _delete_dir_recursive(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path);
	if dir == null:
		return;
	#
	dir.list_dir_begin();
	var name: String = dir.get_next();
	while name != "":
		if name != "." and name != "..":
			var child_path: String = path.path_join(name);
			if dir.current_is_dir():
				SettingsLib._delete_dir_recursive(child_path);
			else:
				DirAccess.remove_absolute(child_path);
		name = dir.get_next();
	dir.list_dir_end();
	DirAccess.remove_absolute(path);
