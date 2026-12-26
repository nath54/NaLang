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

#
var ouverture_fiche: String = "";
var ouverture_fiche_readonly: bool = true;
var ouverture_fiche_page: int = -1;
var fiche_return_scene: String = "";

# Page de progression locale (leçon, fiche ou mot)
var progression_target: Dictionary = {};
var progression_return_scene: String = "";
var progression_back_target: Dictionary = {};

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
# Évaluation de niveau : le quiz d'évaluation réutilise le quiz de saisie.
var quiz_is_level_assessment: bool = false;
var quiz_assessment_questions: Array[Dictionary] = [];
var quiz_assessment_directions: Dictionary = {};
var quiz_level_assessment_seed: int = 0;
var quiz_prior_knowledge: Dictionary = {}; # element_key -> prior directional score/tries

# Exercice de cours en cours (écran ExerciceSession)
var exercise_lesson_id: String = "";
var exercise_course_path: String = "";
var exercise_title: String = "";
var course_return_path: String = "";

# Validation de la fiche d'une leçon après les exercices
var lesson_validation_active: bool = false;
var lesson_validation_lesson_id: String = "";
var lesson_validation_sheet_path: String = "";
var lesson_validation_course_path: String = "";
var lesson_validation_title: String = "";

# Dernier état de la page Cours : mode, dossier courant et positions de scroll.
const DEFAULT_COURSE_VIEW: Dictionary = {
	"mode": "roadmap",
	"path": [],
	"scroll": {"lesson": 0, "explorer": 0, "roadmap": 0},
}
var course_view: Dictionary = DEFAULT_COURSE_VIEW.duplicate(true);

# Charger ici les fiches
const MAX_LOADED_FICHES: int = 100;
var loaded_fiches: Dictionary = {}; # "path" -> fiche dict

# Charger ici les discussions
const MAX_LOADED_DISCUSSIONS: int = 100;
var loaded_discussions: Dictionary = {}; # "path" -> fiche dict


# Langues actuelles
var current_lang_src: String = "fr";
var current_lang_dst: String = "es";

# Langue de l'interface (fr / en / cn / jp / es / de / kr)
var ui_locale: String = "fr";

# Thème de l'interface ("light" / "dark")
var ui_theme: String = "light";

# Mode développeur (débloqué en touchant la version 5 fois en 3 secondes)
var dev_mode: bool = false;



#
var rng: RandomNumberGenerator = RandomNumberGenerator.new();

#
const LANGUAGES_NAMES: Dictionary = {
	"fr": "French",
	"cn": "Chinese / Mandarin",
	"jp": "Japanese",
	"es": "Spanish",
	"en": "English",
	"de": "German",
	"kr": "Korean",
	"it": "Italian"
};

# Crée le dossier des fiches utilisateur au démarrage et restaure les préférences
func _ready() -> void:
	if not DirAccess.dir_exists_absolute(dir_custom_fiches):
		DirAccess.make_dir_recursive_absolute(dir_custom_fiches);
	#
	FicheLib.refresh_fiche_index();
	rng.randomize();
	_load_settings();
	_load_translations();
	TranslationServer.set_locale(ui_locale);
	get_tree().node_added.connect(_on_node_added);

# Traduit une nouvelle scène dès que sa racine est ajoutée à l'arbre.
func _on_node_added(node: Node) -> void:
	if node.get_parent() == get_tree().root:
		translate_ui.call_deferred(node);

# Traduit récursivement les textes statiques d'une scène.
# Les nouveaux écrans doivent déclarer des clés traduisibles dans leurs scènes
# (ou utiliser tr()) ; ce passage reste le filet de sécurité pour l'existant.
func translate_ui(root: Node = null) -> void:
	if root == null:
		root = get_tree().current_scene;
	if root == null:
		return;
	_translate_node(root);

func translate_current_scene() -> void:
	translate_ui();

func _translate_node(node: Node) -> void:
	if node is Label:
		var label: Label = node;
		if not label.text.is_empty():
			label.text = tr(label.text);
	elif node is OptionButton:
		var option: OptionButton = node;
		for i in range(option.item_count):
			var item_text: String = option.get_item_text(i);
			if not item_text.is_empty():
				option.set_item_text(i, tr(item_text));
	elif node is Button:
		var button: Button = node;
		if not button.text.is_empty():
			button.text = tr(button.text);
	elif node is RichTextLabel:
		var rich_label: RichTextLabel = node;
		if not rich_label.text.is_empty():
			rich_label.text = tr(rich_label.text);
	elif node is LineEdit:
		var line_edit: LineEdit = node;
		if not line_edit.placeholder_text.is_empty():
			line_edit.placeholder_text = tr(line_edit.placeholder_text);
	#
	for child in node.get_children():
		_translate_node(child);

# Charge les traductions depuis les ressources importées, avec repli sur le CSV brut.
func _load_translations() -> void:
	I18nLib.load_translations();

# Charge les préférences utilisateur (langues, options de quiz)
func _load_settings() -> void:
	SettingsLib.load_settings();

# Enregistre les préférences utilisateur
func save_settings() -> void:
	SettingsLib.save_settings();

# Change la langue de l'interface et enregistre le choix
func set_ui_locale(locale: String) -> void:
	SettingsLib.set_app_lang(locale);
