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

#
var ouverture_discussion: String = "";

# Paramètres du quiz actuel
var quiz_selected_fiches: Array[String] = []; # list of "paths"
var quiz_sens: int = QUIZ_SENS_SRC_DST; 
var quiz_type: int = QUIZ_TYPE_INPUT;
var quiz_tot_questions: int = 10;
var quiz_score: float = 0;
var quiz_nb_current_questions: int = 0;
var quiz_all_elements: Dictionary = {}; # "<sheet_id>:<element_id>" -> element dict
var current_quiz_element: String = "";
var current_quiz_question_sens: int = QUIZ_SENS_SRC_DST;
var current_quiz_allow_repetitions: bool = false;
var current_quiz_done_elements: Dictionary = {}; # element key -> score
var current_quiz_availables_elements: Array[String] = [];
var quiz_all_element_refs: Dictionary = {}; # element key -> {"sheet": ..., "element": ...}
var current_quiz_question_start_ms: int = 0;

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

# Crée le dossier des fiches utilisateur au démarrage
func _ready() -> void:
	if not DirAccess.dir_exists_absolute(dir_custom_fiches):
		DirAccess.make_dir_recursive_absolute(dir_custom_fiches);
