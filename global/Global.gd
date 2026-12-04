extends Node

# Où sont stockées les fiches "officielles"
const dir_fiches: String = "res://data/fiches/";
# Où sont stockées les fiches "custom"
const dir_custom_fiches: String = "user://custom_fiches/";
# Où sont stockées les discussions
const dir_discussions: String = "res://data/discussions/";

# Dans quel sens le quiz se fait
const QUIZ_SENS_DST_SRC: int = 0;
const QUIZ_SENS_SRC_DST: int = 1;
const QUIZ_SENS_BOTH: int = 2;

# Quel type de quiz c'est
const QUIZ_TYPE_CARTES: int = 0;
const QUIZ_TYPE_INPUT: int = 1;

# Importance neutre d'un élément quand aucune valeur n'est fournie
const DEFAULT_IMPORTANCE: float = 0.5;

# Fichier de préférences utilisateur (langues, options de quiz)
const SETTINGS_PATH: String = "user://settings.json";

# Fichier CSV des traductions de l'interface
const TRANSLATIONS_PATH: String = "res://res/i18n/ui.csv";
# Ressources Translation importées depuis le CSV (incluses dans les exports)
const TRANSLATION_RESOURCES: Array[String] = [
	"res://res/i18n/ui.fr.translation",
	"res://res/i18n/ui.en.translation",
	"res://res/i18n/ui.cn.translation",
	"res://res/i18n/ui.jp.translation",
	"res://res/i18n/ui.es.translation",
	"res://res/i18n/ui.de.translation",
	"res://res/i18n/ui.kr.translation",
];

# Nombre de questions proposés dans le quiz
const VALID_QUIZ_TOT_QUESTIONS = [5, 10, 20];

# Langues d'interface proposées
const SUPPORTED_UI_LOCALES = ["fr", "en", "cn", "jp", "es", "de", "kr"];

#
var ouverture_fiche: String = "";
var ouverture_fiche_readonly: bool = true;

#
var ouverture_discussion: String = "";

# Paramètres du quiz actuel
var quiz_selected_fiches: Array[String] = []; # list of "paths"
var quiz_sens: int = QUIZ_SENS_SRC_DST; 
var quiz_type: int = QUIZ_TYPE_INPUT;
var quiz_tot_questions: int = 10;
var quiz_score: float = 0;
var quiz_nb_current_questions: int = 0;
var quiz_nb_answers: int = 0;
var quiz_all_elements: Dictionary = {}; # "<sheet_id>:<element_id>" -> element dict
var current_quiz_element: String = "";
var current_quiz_question_sens: int = QUIZ_SENS_SRC_DST;
var current_quiz_allow_repetitions: bool = false;
var current_quiz_done_elements: Dictionary = {}; # element key -> score
var current_quiz_availables_elements: Array[String] = [];
var quiz_all_element_refs: Dictionary = {}; # element key -> {"sheet": ..., "element": ...}
var current_quiz_question_start_ms: int = 0;

# Exercice de cours en cours (écran ExerciceSession)
var exercise_lesson_id: String = "";
var exercise_course_path: String = "";
var exercise_title: String = "";
var course_return_path: String = "";

# Charger ici les fiches
const MAX_LOADED_FICHES: int = 100;
var loaded_fiches: Dictionary = {}; # "path" -> fiche dict
var fiches_uses: Dictionary = {}; # "path" -> Nb access

# Charger ici les discussions
const MAX_LOADED_DISCUSSIONS: int = 100;
var loaded_discussions: Dictionary = {}; # "path" -> fiche dict
var discussions_uses: Dictionary = {}; # "path" -> Nb access


# Langues actuelles
var current_lang_src: String = "fr";
var current_lang_dst: String = "es";

# Langue de l'interface (fr / en / cn / jp / es / de / kr)
var ui_locale: String = "fr";

#
var rng: RandomNumberGenerator = RandomNumberGenerator.new();

#
const LANGUAGES_NAMES: Dictionary = {
	"fr": "Français",
	"cn": "Chinois / Mandarin",
	"jp": "Japonais",
	"es": "Espagnol",
	"en": "Anglais",
	"de": "Allemand",
	# "ru": "Russe",
	"kr": "Coréen"
};

# Crée le dossier des fiches utilisateur au démarrage et restaure les préférences
func _ready() -> void:
	if not DirAccess.dir_exists_absolute(dir_custom_fiches):
		DirAccess.make_dir_recursive_absolute(dir_custom_fiches);
	#
	rng.randomize();
	_load_settings();
	_load_translations();
	TranslationServer.set_locale(ui_locale);

# Charge les traductions depuis les ressources importées, avec repli sur le CSV brut.
func _load_translations() -> void:
	var loaded_translation: bool = false;
	for path in TRANSLATION_RESOURCES:
		if ResourceLoader.exists(path):
			var resource: Resource = load(path);
			if resource is Translation:
				TranslationServer.add_translation(resource);
				loaded_translation = true;
	if loaded_translation:
		return;
	#
	# Repli : lecture directe du CSV (éditeur, builds incluant le fichier brut).
	var f: FileAccess = FileAccess.open(TRANSLATIONS_PATH, FileAccess.READ);
	if f == null:
		push_error("Global: impossible de lire " + TRANSLATIONS_PATH);
		return;
	#
	var header: PackedStringArray = f.get_csv_line();
	if header.size() < 2:
		f.close();
		return;
	#
	var translations: Array[Translation] = [];
	for i in range(1, header.size()):
		var t: Translation = Translation.new();
		t.locale = header[i];
		translations.append(t);
	#
	while not f.eof_reached():
		var line: PackedStringArray = f.get_csv_line();
		if line.size() < 2:
			continue;
		var key: String = line[0];
		for i in range(1, mini(line.size(), header.size())):
			translations[i - 1].add_message(key, line[i]);
	f.close();
	#
	for t in translations:
		TranslationServer.add_translation(t);

# Charge les préférences utilisateur (langues, options de quiz)
func _load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return;
	#
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS_PATH));
	if typeof(parsed) != TYPE_DICTIONARY:
		return;
	#
	var src: String = str(parsed.get("lang_src", current_lang_src));
	var dst: String = str(parsed.get("lang_dst", current_lang_dst));
	if src in LANGUAGES_NAMES:
		current_lang_src = src;
	if dst in LANGUAGES_NAMES and dst != current_lang_src:
		current_lang_dst = dst;
	#
	# On s'assure que les deux langues restent différentes.
	if current_lang_src == current_lang_dst:
		for lang in LANGUAGES_NAMES.keys():
			if lang != current_lang_src:
				current_lang_dst = lang;
				break;
	#
	var locale: String = str(parsed.get("ui_locale", ui_locale));
	if locale in SUPPORTED_UI_LOCALES:
		ui_locale = locale;
	#
	quiz_sens = clampi(int(parsed.get("quiz_sens", quiz_sens)), QUIZ_SENS_DST_SRC, QUIZ_SENS_BOTH);
	quiz_type = clampi(int(parsed.get("quiz_type", quiz_type)), QUIZ_TYPE_CARTES, QUIZ_TYPE_INPUT);
	var nb_questions: int = int(parsed.get("quiz_tot_questions", quiz_tot_questions));
	if nb_questions in VALID_QUIZ_TOT_QUESTIONS:
		quiz_tot_questions = nb_questions;

# Enregistre les préférences utilisateur
func save_settings() -> void:
	var data: Dictionary = {
		"lang_src": current_lang_src,
		"lang_dst": current_lang_dst,
		"ui_locale": ui_locale,
		"quiz_sens": quiz_sens,
		"quiz_type": quiz_type,
		"quiz_tot_questions": quiz_tot_questions,
	};
	#
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE);
	if f == null:
		push_error("Global: impossible d'écrire " + SETTINGS_PATH);
		return;
	#
	f.store_string(JSON.stringify(data, "\t"));
	f.close();

# Change la langue de l'interface et enregistre le choix
func set_ui_locale(locale: String) -> void:
	if not locale in SUPPORTED_UI_LOCALES:
		return;
	ui_locale = locale;
	TranslationServer.set_locale(locale);
	save_settings();
