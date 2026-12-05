extends Node

# Poids minimal pour éviter les divisions par zéro dans la sélection
const QUIZ_WEIGHT_EPSILON: float = 0.0001;

# Données de parcours et d'exercices
const CURRICULUM_DIR: String = "res://data/curriculum/";
const EXERCISES_DIR: String = "res://data/exercises/";

var _curriculum_cache: Dictionary = {};
var _exercise_cache: Dictionary = {};

# Liste les fichiers et dossiers qui sont dans au path demandé
func list_files_in_directory(path: String) -> Array[String]:
	var dir_elts: Array[String] = [];
	var dir: DirAccess = DirAccess.open(path);
	if dir == null:
		return [];
	#
	dir.list_dir_begin();
	#
	while true:
		var dir_elt: String = dir.get_next();
		if dir_elt == "":
			break
		elif not dir_elt.begins_with("."):
			dir_elts.append(path+dir_elt);
	#
	dir.list_dir_end();
	#
	return dir_elts;

# On charge un fichier texte
func load_text_file(path: String) -> String:
	var txt: String = FileAccess.get_file_as_string(path);
	return txt;

# On charge un fichier json
# Retourne un dictionnaire vide si le fichier est absent ou invalide.
func load_file(path: String) -> Dictionary:
	var txt: String = FileAccess.get_file_as_string(path);
	if txt.is_empty():
		return {};
	#
	var data: Variant = JSON.parse_string(txt);
	if typeof(data) != TYPE_DICTIONARY:
		return {};
	#
	return data;

# Vrai si le chemin pointe vers un fichier de discussion.
func is_discussion_path(path: String) -> bool:
	return path.begins_with(Global.dir_discussions) and path.ends_with(".json");

# Retourne true si la fiche a bien été chargée.
# Les discussions sont exposées au quiz comme des fiches virtuelles :
# chaque réplique devient un élément à traduire.
func charge_fiche(path: String) -> bool:
	if path in Global.loaded_fiches:
		return true;
	#
	if not FileAccess.file_exists(path):
		return false;
	#
	var fiche: Dictionary
	if is_discussion_path(path):
		fiche = _discussion_to_fiche(path)
	else:
		fiche = load_file(path)
		if not fiche.is_empty():
			_normalize_fiche(fiche)
	#
	if fiche.is_empty():
		push_error("Fiche invalide : " + path);
		return false;
	#
	Global.loaded_fiches[path] = fiche;
	#
	return true;

# Convertit une ancienne fiche (elements = Array) vers le schéma v2 (elements = Dictionary)
func _normalize_fiche(fiche: Dictionary) -> void:
	if not fiche.has("elements"):
		return;
	#
	if typeof(fiche["elements"]) != TYPE_ARRAY:
		return;
	#
	var elements: Dictionary = {};
	var i: int = 0;
	for elt in fiche["elements"]:
		elements["legacy_%d" % i] = elt;
		i += 1;
	#
	fiche["elements"] = elements;

# Convertit une discussion en fiche virtuelle pour le quiz.
func _discussion_to_fiche(path: String) -> Dictionary:
	if not charge_discussion(path):
		return {};
	#
	var discussion: Dictionary = Global.loaded_discussions[path];
	var langs: Array[String] = [];
	var raw_langs: Variant = discussion.get("langs", []);
	if typeof(raw_langs) == TYPE_ARRAY:
		for lang in raw_langs:
			langs.append(str(lang));
	#
	var names: Dictionary = {};
	var raw_names: Variant = discussion.get("name", {});
	if typeof(raw_names) == TYPE_DICTIONARY:
		names = raw_names.duplicate(true);
	#
	var raw_lines: Variant = discussion.get("discussion", {});
	if typeof(raw_lines) != TYPE_DICTIONARY:
		return {};
	#
	var max_lines: int = 0;
	for lang in langs:
		var lines: Variant = raw_lines.get(lang, []);
		if typeof(lines) == TYPE_ARRAY:
			max_lines = maxi(max_lines, lines.size());
	#
	var elements: Dictionary = {};
	for i in range(max_lines):
		var element: Dictionary = {};
		for lang in langs:
			var lines: Variant = raw_lines.get(lang, []);
			if typeof(lines) != TYPE_ARRAY or i >= lines.size():
				continue;
			var text: String = str(lines[i]);
			if text.is_empty():
				continue;
			element[lang] = [text];
		if not element.is_empty():
			elements["line_%d" % i] = element;
	#
	return {
		"schema": 2,
		"id": "discussion_" + path.get_file().get_basename(),
		"name": names,
		"langs": langs,
		"elements": elements,
		"is_discussion": true,
	};

# Récupère la liste des chemins des fiches (officielles + utilisateur)
func get_fiches() -> Array[String]:
	var result: Array[String] = [];
	for path in list_files_in_directory(Global.dir_fiches) + list_files_in_directory(Global.dir_custom_fiches):
		if path.ends_with(".json"):
			result.append(path);
	return result;

# Réupère la liste des chemins des fiches disponibles pour le couple de langue sélectionné
func get_fiches_availables_for_theses_langs() -> Array[String]:
	#
	var result: Array[String] = [];
	#
	for fiche_path in get_fiches():
		#
		var fiche_lang: Array[String] = get_fiche_langs(fiche_path);
		#
		if (Global.current_lang_src in fiche_lang) and (Global.current_lang_dst in fiche_lang):
			result.append(fiche_path);
	#
	for discussion_path in get_discussions_availables_for_theses_langs():
		result.append(discussion_path);
	#
	return result;

# Libellé à afficher dans le sélecteur de quiz.
func get_quiz_source_label(path: String) -> String:
	var name: String = get_fiche_nom(path);
	if is_discussion_path(path):
		return tr("Discussion: %s") % name;
	return name;

# Récupère le nom d'une fiche avec son path
func get_fiche_nom(fiche_path: String) -> String:
	# On s'assure que la fiche soit bien chargée
	if not charge_fiche(fiche_path):
		return fiche_path.get_file().get_basename();
	#
	var names: Variant = Global.loaded_fiches[fiche_path].get("name", {});
	if typeof(names) != TYPE_DICTIONARY or names.is_empty():
		return fiche_path.get_file().get_basename();
	#
	if Global.current_lang_src in names:
		return str(names[Global.current_lang_src]);
	return str(names.values()[0]);

# Récupère les langues d'une fiche avec son path
func get_fiche_langs(fiche_path: String) -> Array[String]:
	var langs: Array[String] = [];
	# On s'assure que la fiche soit bien chargée
	if not charge_fiche(fiche_path):
		return langs;
	#
	var raw: Variant = Global.loaded_fiches[fiche_path].get("langs", []);
	if typeof(raw) == TYPE_ARRAY:
		for lang in raw:
			langs.append(str(lang));
	return langs;

# Récupère les éléments d'une fiche avec son path
# (Dictionary : "<element_id>" -> element dict)
func get_fiche_elements(fiche_path: String) -> Dictionary:
	# On s'assure que la fiche soit bien chargée
	if not charge_fiche(fiche_path):
		return {};
	#
	var elements: Variant = Global.loaded_fiches[fiche_path].get("elements", {});
	if typeof(elements) != TYPE_DICTIONARY:
		return {};
	return elements;

# Récupère l'identifiant stable d'une fiche (champ "id", sinon son chemin)
func get_fiche_id(fiche_path: String) -> String:
	if not charge_fiche(fiche_path):
		return fiche_path;
	#
	var fiche: Dictionary = Global.loaded_fiches[fiche_path];
	if fiche.has("id"):
		return str(fiche["id"]);
	return fiche_path;

# Vrai si la fiche est une fiche utilisateur (dans user://custom_fiches/)
func is_custom_fiche(path: String) -> bool:
	return path.begins_with(Global.dir_custom_fiches);

# Oublie une fiche du cache (après modification/suppression)
func forget_fiche(path: String) -> void:
	Global.loaded_fiches.erase(path);

# Génère un UUID (32 caractères hexadécimaux)
func generate_uuid() -> String:
	var crypto := Crypto.new();
	var bytes: PackedByteArray = crypto.generate_random_bytes(16);
	var hex := "";
	for b in bytes:
		hex += "%02x" % b;
	return hex;

# Génère un identifiant de fiche lisible et unique
func make_sheet_id(title: String) -> String:
	var slug := "";
	for c in title.to_lower():
		var code: int = c.unicode_at(0);
		if (code >= 97 and code <= 122) or (code >= 48 and code <= 57):
			slug += c;
		elif code == 32 or code == 45 or code == 95:
			if not slug.ends_with("_"):
				slug += "_";
	while slug.ends_with("_"):
		slug = slug.substr(0, slug.length() - 1);
	if slug.is_empty():
		slug = "fiche";
	var id := "%s_%s" % [slug, generate_uuid().substr(0, 6)];
	while FileAccess.file_exists(Global.dir_custom_fiches + id + ".json"):
		id = "%s_%s" % [slug, generate_uuid().substr(0, 6)];
	return id;

# Écrit un dictionnaire au format JSON
func save_json_file(path: String, data: Dictionary) -> int:
	var dir_path := path.get_base_dir();
	if not DirAccess.dir_exists_absolute(dir_path):
		var err := DirAccess.make_dir_recursive_absolute(dir_path);
		if err != OK:
			return err;
	var f := FileAccess.open(path, FileAccess.WRITE);
	if f == null:
		return FileAccess.get_open_error();
	f.store_string(JSON.stringify(data, "\t", false, true));
	f.close();
	return OK;

# Supprime une fiche utilisateur
func delete_custom_fiche(path: String) -> bool:
	if not is_custom_fiche(path):
		return false;
	forget_fiche(path);
	return DirAccess.remove_absolute(path) == OK;

# Clé globale d'un élément : "<id de fiche>:<id d'élément>"
func get_element_key(fiche_id: String, element_id: String) -> String:
	return "%s:%s" % [fiche_id, element_id];

# Importance d'un élément pour une langue donnée.
# "importance" peut être :
#   - absent          -> Global.DEFAULT_IMPORTANCE
#   - un nombre       -> utilisé pour toutes les langues
#   - un dictionnaire -> { "default": 0.5, "es": 0.9, ... }
func get_element_importance(element: Dictionary, lang: String) -> float:
	if not element.has("importance"):
		return Global.DEFAULT_IMPORTANCE;
	#
	var importance: Variant = element["importance"];
	#
	if typeof(importance) == TYPE_DICTIONARY:
		if importance.has(lang):
			return float(importance[lang]);
		if importance.has("default"):
			return float(importance["default"]);
		return Global.DEFAULT_IMPORTANCE;
	elif typeof(importance) == TYPE_INT or typeof(importance) == TYPE_FLOAT:
		return float(importance);
	#
	return Global.DEFAULT_IMPORTANCE;

# Maîtrise globale d'une fiche pour la paire src>dst.
# Seuls les éléments disponibles dans les deux langues sont pris en compte.
# mastery = moyenne des scores * couverture (les éléments non travaillés comptent 0).
func get_sheet_mastery(fiche_path: String, src: String, dst: String) -> Dictionary:
	var elements: Dictionary = get_fiche_elements(fiche_path);
	var sheet_id: String = get_fiche_id(fiche_path);
	#
	var total: int = 0;
	var attempted: int = 0;
	var score_sum: float = 0.0;
	var attempted_score_sum: float = 0.0;
	#
	for element_key in elements.keys():
		var element_id: String = str(element_key);
		var element: Dictionary = elements[element_key];
		var words_src: Array = element.get(src, []);
		var words_dst: Array = element.get(dst, []);
		if words_src.is_empty() or words_dst.is_empty():
			continue;
		#
		total += 1;
		var tries: int = Tracking.get_tries(sheet_id, element_id, src, dst);
		if tries > 0:
			attempted += 1;
			var item_score: float = Tracking.get_score(sheet_id, element_id, src, dst);
			score_sum += item_score;
			attempted_score_sum += item_score;
	#
	var mastery: float = 0.0;
	var coverage: float = 0.0;
	var average_attempted: float = 0.0;
	if total > 0:
		mastery = score_sum / float(total);
		coverage = float(attempted) / float(total);
	if attempted > 0:
		average_attempted = attempted_score_sum / float(attempted);
	#
	return {
		"score": clampf(mastery, 0.0, 1.0),
		"coverage": clampf(coverage, 0.0, 1.0),
		"average": clampf(average_attempted, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": attempted > 0,
	};


# ---------------------------------------------------------------------------
# Parcours de cours et exercices
# ---------------------------------------------------------------------------

func load_curriculum(src: String, dst: String) -> Dictionary:
	var key: String = "%s_%s" % [src, dst];
	if _curriculum_cache.has(key):
		return _curriculum_cache[key];
	#
	var path: String = CURRICULUM_DIR + key + ".json";
	var data: Dictionary = {};
	if FileAccess.file_exists(path):
		data = load_file(path);
	_curriculum_cache[key] = data;
	return data;


func get_curriculum_lessons(curriculum: Dictionary) -> Array[Dictionary]:
	var lessons: Array[Dictionary] = [];
	var units: Variant = curriculum.get("units", []);
	if typeof(units) != TYPE_ARRAY:
		return lessons;
	#
	for raw_unit in units:
		if typeof(raw_unit) != TYPE_DICTIONARY:
			continue;
		var unit: Dictionary = raw_unit;
		var raw_lessons: Variant = unit.get("lessons", []);
		if typeof(raw_lessons) != TYPE_ARRAY:
			continue;
		for raw_lesson in raw_lessons:
			if typeof(raw_lesson) == TYPE_DICTIONARY:
				lessons.append(raw_lesson);
	return lessons;


func find_lesson(curriculum: Dictionary, lesson_id: String) -> Dictionary:
	for lesson in get_curriculum_lessons(curriculum):
		if str(lesson.get("id", "")) == lesson_id:
			return lesson;
	return {};


func find_lesson_by_course(curriculum: Dictionary, course_path: String, src: String, dst: String) -> Dictionary:
	var prefix: String = "res://data/cours/%s_%s/" % [src, dst];
	if not course_path.begins_with(prefix):
		return {};
	var relative_path: String = course_path.substr(prefix.length());
	#
	for lesson in get_curriculum_lessons(curriculum):
		if str(lesson.get("course", "")) == relative_path:
			return lesson;
	return {};


func get_next_lesson(curriculum: Dictionary, lesson_id: String) -> Dictionary:
	var lessons: Array[Dictionary] = get_curriculum_lessons(curriculum);
	for i in range(lessons.size() - 1):
		if str(lessons[i].get("id", "")) == lesson_id:
			return lessons[i + 1];
	return {};


func load_exercise_data(lesson: Dictionary, src: String, dst: String) -> Dictionary:
	var relative_path: String = str(lesson.get("exercises", ""));
	if relative_path.is_empty():
		return {};
	#
	var path: String = EXERCISES_DIR + "%s_%s/" % [src, dst] + relative_path;
	if _exercise_cache.has(path):
		return _exercise_cache[path];
	#
	var data: Dictionary = {};
	if FileAccess.file_exists(path):
		data = load_file(path);
	_exercise_cache[path] = data;
	return data;


func _empty_mastery() -> Dictionary:
	return {
		"score": 0.0,
		"coverage": 0.0,
		"average": 0.0,
		"attempted": 0,
		"total": 0,
		"has_data": false,
	};


func get_course_mastery(course_path: String, src: String, dst: String) -> Dictionary:
	var curriculum: Dictionary = load_curriculum(src, dst);
	if curriculum.is_empty():
		return _empty_mastery();
	#
	var lesson: Dictionary = find_lesson_by_course(curriculum, course_path, src, dst);
	if lesson.is_empty():
		return _empty_mastery();
	#
	var exercise_data: Dictionary = load_exercise_data(lesson, src, dst);
	if exercise_data.is_empty():
		return _empty_mastery();
	#
	var subtopics: Variant = exercise_data.get("subtopics", []);
	if typeof(subtopics) != TYPE_ARRAY:
		return _empty_mastery();
	#
	var lesson_id: String = str(lesson.get("id", ""));
	if lesson_id.is_empty():
		return _empty_mastery();
	#
	return CourseProgress.get_lesson_mastery(lesson_id, src, dst, subtopics);


func get_directory_mastery(dir_path: String, src: String, dst: String) -> Dictionary:
	var curriculum: Dictionary = load_curriculum(src, dst);
	if curriculum.is_empty():
		return _empty_mastery();
	#
	var prefix: String = "res://data/cours/%s_%s/" % [src, dst];
	var relative_dir: String = "";
	if dir_path.begins_with(prefix):
		relative_dir = dir_path.substr(prefix.length()).trim_suffix("/");
	#
	var score_sum: float = 0.0;
	var coverage_sum: float = 0.0;
	var attempted: int = 0;
	var total: int = 0;
	var count: int = 0;
	var has_data: bool = false;
	#
	for lesson in get_curriculum_lessons(curriculum):
		var course: String = str(lesson.get("course", ""));
		if not relative_dir.is_empty() and not course.begins_with(relative_dir + "/"):
			continue;
		#
		var mastery: Dictionary = get_course_mastery(prefix + course, src, dst);
		if int(mastery.get("total", 0)) == 0:
			continue;
		#
		count += 1;
		score_sum += float(mastery.get("score", 0.0));
		coverage_sum += float(mastery.get("coverage", 0.0));
		attempted += int(mastery.get("attempted", 0));
		total += int(mastery.get("total", 0));
		has_data = has_data or bool(mastery.get("has_data", false));
	#
	if count == 0:
		return _empty_mastery();
	#
	var score: float = score_sum / float(count);
	return {
		"score": clampf(score, 0.0, 1.0),
		"coverage": clampf(coverage_sum / float(count), 0.0, 1.0),
		"average": clampf(score, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": has_data,
	};


# Renvoie [src, dst] selon le sens de la question courante
func get_current_quiz_pair() -> Array[String]:
	var pair: Array[String] = [];
	if Global.current_quiz_question_sens == Global.QUIZ_SENS_DST_SRC:
		pair.append(Global.current_lang_dst);
		pair.append(Global.current_lang_src);
	else:
		pair.append(Global.current_lang_src);
		pair.append(Global.current_lang_dst);
	return pair;

# Enregistre la réponse courante dans l'historique et l'état
func record_current_quiz_answer(score_value: float, quiz_type: String) -> void:
	var ref: Dictionary = Global.quiz_all_element_refs.get(Global.current_quiz_element, {});
	if ref.is_empty():
		return;
	#
	Global.quiz_nb_answers += 1;
	#
	var pair: Array[String] = get_current_quiz_pair();
	var elapsed_ms: int = 0;
	if Global.current_quiz_question_start_ms > 0:
		elapsed_ms = Time.get_ticks_msec() - Global.current_quiz_question_start_ms;
	Tracking.record_answer(
		ref["sheet"],
		ref["element"],
		pair[0],
		pair[1],
		quiz_type,
		clampf(score_value, 0.0, 1.0),
		elapsed_ms
	);

# Poids d'un élément pour la sélection de la prochaine question.
# Plus l'importance est haute et plus la connaissance est basse, plus le poids est grand.
func get_quiz_weight(element_key: String) -> float:
	var ref: Dictionary = Global.quiz_all_element_refs.get(element_key, {});
	if ref.is_empty() or not Global.quiz_all_elements.has(element_key):
		return 1.0;
	var pair: Array[String] = get_current_quiz_pair();
	var element: Dictionary = Global.quiz_all_elements[element_key];
	var importance: float = get_element_importance(element, pair[1]);
	var knowledge: float = Tracking.get_score(ref["sheet"], ref["element"], pair[0], pair[1]);
	var selection: Dictionary = Tracking.get_config()["selection"];
	var alpha: float = float(selection.get("alpha", 1.0));
	var beta: float = float(selection.get("beta", 1.0));
	var explore: float = float(selection.get("explore", 0.1));
	var weight: float = pow(maxf(importance, QUIZ_WEIGHT_EPSILON), alpha);
	weight *= pow(maxf(1.0 - knowledge, QUIZ_WEIGHT_EPSILON), beta);
	weight *= 1.0 + explore * Global.rng.randf();
	return maxf(weight, QUIZ_WEIGHT_EPSILON);

# Tirage pondéré sans remise
func _weighted_pick(keys: Array) -> String:
	if keys.is_empty():
		return "";
	var total: float = 0.0;
	var weights: Array[float] = [];
	for key in keys:
		var weight: float = get_quiz_weight(str(key));
		weights.append(weight);
		total += weight;
	if total <= 0.0:
		return str(keys[Global.rng.randi_range(0, keys.size() - 1)]);
	var r: float = Global.rng.randf() * total;
	var acc: float = 0.0;
	for i in range(keys.size()):
		acc += weights[i];
		if r <= acc:
			return str(keys[i]);
	return str(keys[keys.size() - 1]);

# Retourne true si la discussion a bien été chargée
func charge_discussion(path: String) -> bool:
	if path in Global.loaded_discussions:
		return true;
	#
	if not FileAccess.file_exists(path):
		return false;
	#
	var discussion: Dictionary = load_file(path);
	if discussion.is_empty():
		push_error("Discussion invalide : " + path);
		return false;
	#
	Global.loaded_discussions[path] = discussion;
	#
	return true;

# Réupère la liste des chemins des discussions
func get_discussions() -> Array[String]:
	var result: Array[String] = [];
	for path in list_files_in_directory(Global.dir_discussions):
		if path.ends_with(".json"):
			result.append(path);
	return result;

# Réupère la liste des discussions disponibles pour le couple de langues sélectionné
func get_discussions_availables_for_theses_langs() -> Array[String]:
	#
	var result: Array[String] = [];
	#
	for path in get_discussions():
		#
		var discussion_langs: Array[String] = get_discussion_langs(path);
		#
		if (Global.current_lang_src in discussion_langs) and (Global.current_lang_dst in discussion_langs):
			result.append(path);
	#
	return result;

# Récupère le nom d'une discussion avec son path
# Si "lang" est vide, on utilise la langue source courante.
func get_discussion_nom(path: String, lang: String = "") -> String:
	if lang.is_empty():
		lang = Global.current_lang_src;
	#
	# On s'assure que la discussion soit bien chargée
	if not charge_discussion(path):
		return path.get_file().get_basename();
	#
	var names: Variant = Global.loaded_discussions[path].get("name", {});
	if typeof(names) != TYPE_DICTIONARY or names.is_empty():
		return path.get_file().get_basename();
	#
	if lang in names:
		return str(names[lang]);
	return str(names.values()[0]);

# Récupère les langues d'une discussion avec son path
func get_discussion_langs(path: String) -> Array[String]:
	var langs: Array[String] = [];
	# On s'assure que la discussion soit bien chargée
	if not charge_discussion(path):
		return langs;
	#
	var raw: Variant = Global.loaded_discussions[path].get("langs", []);
	if typeof(raw) == TYPE_ARRAY:
		for lang in raw:
			langs.append(str(lang));
	return langs;

# Récupère les répliques d'une discussion pour une langue
func get_discussion_discussions(path: String, lang: String) -> Array:
	# On s'assure que la discussion soit bien chargée
	if not charge_discussion(path):
		return [];
	#
	var discussion: Variant = Global.loaded_discussions[path].get("discussion", {});
	if typeof(discussion) != TYPE_DICTIONARY:
		return [];
	#
	var lines: Variant = discussion.get(lang, []);
	if typeof(lines) != TYPE_ARRAY:
		return [];
	return lines;

# Function to calculate the Levenshtein distance between two strings
func levenshtein_distance(str1: String, str2: String) -> int:
	#
	var len1: int = str1.length()
	var len2: int = str2.length()

	#
	if len1 == 0:
		return len2
	if len2 == 0:
		return len1

	#
	var matrix: Array = [];

	# Initialize the matrix
	for i in range(len1 + 1):
		matrix.append([i])
	#
	for j in range(1, len2 + 1):
		matrix[0].append(j)

	#
	var cost: int;

	# Populate the matrix
	for i in range(1, len1 + 1):
		for j in range(1, len2 + 1):
			#
			if str1[i - 1] == str2[j - 1]:
				cost = 0;
			else:
				cost = 1;
			#
			matrix[i].append(
				min(
					matrix[i - 1][j] + 1,      # Deletion
					matrix[i][j - 1] + 1,      # Insertion
					matrix[i - 1][j - 1] + cost  # Substitution
				)
			)
	return matrix[len1][len2];

# Returns a value between 0 and 1, normalized by the
func normalized_levenshtein_distance(str1: String, str2: String) -> float:
	#
	var len1: int = len(str1);
	var len2: int = len(str2);

	#
	if len1 == 0 or len2 == 0:
		return 1.0;

	#
	return float(levenshtein_distance(str1, str2)) / float(max(len1, len2));

#
const traite_txt_chars_replacement: Dictionary = {
	"á": "a",
	"à": "a",
	"ȧ": "a",
	"â": "a",
	"ä": "a",
	"ǎ": "a",
	"ă": "a",
	"ā": "a",
	"ḃ": "b",
	"ƀ": "b",
	"ɓ": "b",
	"ḅ": "b",
	"ḇ": "b",
	"ć": "c",
	"ċ": "c",
	"ĉ": "c",
	"č": "c",
	"ç": "c",
	"ȼ": "c",
	"ḉ": "c",
	"ḋ": "d",
	"ď": "d",
	"ḑ": "d",
	"đ": "d",
	"ƌ": "d",
	"ɗ": "d",
	"ḍ": "d",
	"ḓ": "d",
	"ḏ": "d",
	"é": "e",
	"è": "e",
	"ė": "e",
	"ê": "e",
	"ë": "e",
	"ě": "e",
	"ĕ": "e",
	"ē": "e",
	"ẽ": "e",
	"ę": "e",
	"ȩ": "e",
	"ɇ": "e",
	"ế": "e",
	"ề": "e",
	"ḗ": "e",
	"ḕ": "e",
	"ễ": "e",
	"ḝ": "e",
	"ḟ": "f",
	"ƒ": "f",
	"ǵ": "g",
	"ġ": "g",
	"ĝ": "g",
	"ǧ": "g",
	"ğ": "g",
	"ḡ": "g",
	"ģ": "g",
	"ǥ": "g",
	"ḣ": "h",
	"ĥ": "h",
	"ḧ": "h",
	"ȟ": "h",
	"ḩ": "h",
	"ħ": "h",
	"ḥ": "h",
	"ḫ": "h",
	"ⱨ": "h",
	"í": "i",
	"ì": "i",
	"ı": "i",
	"î": "i",
	"ï": "i",
	"ǐ": "i",
	"ĭ": "i",
	"ī": "i",
	"ĩ": "i",
	"į": "i",
	"ɨ": "i",
	"ḯ": "i",
	"ỉ": "i",
	"ĵ": "j",
	"ǰ": "j",
	"ḱ": "k",
	"ǩ": "k",
	"ķ": "k",
	"ƙ": "k",
	"ḳ": "k",
	"ĺ": "l",
	"ŀ": "l",
	"ľ": "l",
	"ⱡ": "l",
	"ļ": "l",
	"ƚ": "l",
	"ł": "l",
	"ḷ": "l",
	"ḽ": "l",
	"ḿ": "m",
	"ṁ": "m",
	"ṃ": "m",
	"ń": "n",
	"ǹ": "n",
	"ṅ": "n",
	"ň": "n",
	"ñ": "n",
	"ņ": "n",
	"ɲ": "n",
	"ƞ": "n",
	"ṇ": "n",
	"ṋ": "n",
	"ó": "o",
	"ò": "o",
	"ȯ": "o",
	"ô": "o",
	"ö": "o",
	"ǒ": "o",
	"ŏ": "o",
	"ō": "o",
	"õ": "o",
	"ǫ": "o",
	"ő": "o",
	"ố": "o",
	"ồ": "o",
	"ø": "o",
	"ṓ": "o",
	"ṑ": "o",
	"ȱ": "o",
	"ṍ": "o",
	"ṕ": "p",
	"ṗ": "p",
	"ᵽ": "p",
	"ƥ": "p",
	"q": "q",
	"ŕ": "r",
	"ṙ": "r",
	"ř": "r",
	"ŗ": "r",
	"ɍ": "r",
	"ɽ": "r",
	"ȑ": "r",
	"ȓ": "r",
	"ṛ": "r",
	"ś": "s",
	"ṡ": "s",
	"ŝ": "s",
	"š": "s",
	"ş": "s",
	"ṥ": "s",
	"ṧ": "s",
	"ṣ": "s",
	"ș": "s",
	"ṫ": "t",
	"ẗ": "t",
	"ť": "t",
	"ţ": "t",
	"ƭ": "t",
	"ṭ": "t",
	"ʈ": "t",
	"ț": "t",
	"ṱ": "t",
	"ṯ": "t",
	"ⱦ": "t",
	"ú": "u",
	"ù": "u",
	"û": "u",
	"ü": "u",
	"ǔ": "u",
	"ŭ": "u",
	"ū": "u",
	"ũ": "u",
	"ů": "u",
	"ų": "u",
	"ű": "u",
	"ʉ": "u",
	"ǘ": "u",
	"ǜ": "u",
	"ǚ": "u",
	"ṹ": "u",
	"ǖ": "u",
	"ṻ": "u",
	"ủ": "u",
	"ȕ": "u",
	"ȗ": "u",
	"ư": "u",
	"ṽ": "v",
	"ṿ": "v",
	"ʋ": "v",
	"ẃ": "w",
	"ẁ": "w",
	"ẇ": "w",
	"ŵ": "w",
	"ẅ": "w",
	"ẘ": "w",
	"ẋ": "x",
	"ẍ": "x",
	"ý": "y",
	"ỳ": "y",
	"ẏ": "y",
	"ŷ": "y",
	"ÿ": "y",
	"ȳ": "y",
	"ỹ": "y",
	"ẙ": "y",
	"ɏ": "y",
	"ỷ": "y",
	"ź": "z",
	"ż": "z",
	"ẑ": "z",
	"ž": "z",
	"ƶ": "z",
	"ȥ": "z",
	"ẓ": "z"
};

const traite_txt_chars_to_remove: String = " ,?;.:/!§*µ%$£^<>&~\"'{}()[]-|`_\\^@°=+€";

#
func traite_txt(str: String) -> String:
	str = str.to_lower();
	#
	for l in traite_txt_chars_replacement.keys():
		str = str.replace(l, traite_txt_chars_replacement[l]);
	#
	for l in traite_txt_chars_to_remove:
		str = str.replace(l, "");
	#
	return str;

# Pas d'élément suivant si retourne ""
func select_quiz_next_question() -> String:
	if Global.current_quiz_allow_repetitions:
		return _weighted_pick(Global.quiz_all_elements.keys());
	else:
		if Global.current_quiz_availables_elements.is_empty():
			return "";
		#
		var element_key: String = _weighted_pick(Global.current_quiz_availables_elements);
		Global.current_quiz_availables_elements.erase(element_key);
		#
		return element_key;

#
func init_quiz_variables() -> void:
	# On va charger tous les éléments de toutes les fiches sélectionnées
	Global.quiz_all_elements = {};
	Global.quiz_all_element_refs = {};
	for fp in Global.quiz_selected_fiches:
		var fiche_id: String = get_fiche_id(fp);
		var elements: Dictionary = get_fiche_elements(fp);
		for element_id in elements.keys():
			var element: Dictionary = elements[element_id];
			# On ignore les éléments qui n'ont pas les deux langues du quiz.
			if not element.has(Global.current_lang_src) or not element.has(Global.current_lang_dst):
				continue;
			var src_words: Array = element[Global.current_lang_src];
			var dst_words: Array = element[Global.current_lang_dst];
			if src_words.is_empty() or dst_words.is_empty():
				continue;
			var element_key: String = get_element_key(fiche_id, element_id);
			Global.quiz_all_elements[element_key] = element;
			Global.quiz_all_element_refs[element_key] = {
				"sheet": fiche_id,
				"element": element_id,
			};
	#
	if not Global.current_quiz_allow_repetitions:
		Global.current_quiz_availables_elements = [];
		Global.current_quiz_availables_elements.assign(Global.quiz_all_elements.keys());
	#
	Global.current_quiz_element = "";
	Global.quiz_nb_current_questions = 0;
	Global.quiz_nb_answers = 0;
	Global.quiz_score = 0;
	Global.current_quiz_done_elements = {};
