class_name QuizLib
extends RefCounted

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");

# Quiz session setup, selection and answer recording.

const QUIZ_WEIGHT_EPSILON: float = 0.0001;
const CONFUSION_MATCH_THRESHOLD: float = 0.85;

static func sanitize_selected_fiches(
	paths: Array,
	src: String,
	dst: String
) -> Array[String]:
	var result: Array[String] = [];
	var allowed_prefixes: Array[String] = [
		Global.dir_fiches,
		Global.dir_custom_fiches,
		Global.dir_discussions,
	];
	for raw_path in paths:
		if typeof(raw_path) != TYPE_STRING:
			continue;
		#
		var path: String = str(raw_path);
		if path.is_empty() or path in result:
			continue;
		#
		var allowed: bool = false;
		for prefix in allowed_prefixes:
			if path.begins_with(prefix):
				allowed = true;
				break;
		if not allowed:
			continue;
		#
		var canonical_path: String = FicheLib.to_flat_fiche_path(path);
		var real_path: String = FicheLib.resolve_fiche_path(canonical_path);
		if not FileAccess.file_exists(real_path):
			continue;
		#
		var data: Dictionary = FileLib.load_file(real_path);
		var raw_langs: Variant = data.get("langs", []);
		if typeof(raw_langs) != TYPE_ARRAY:
			continue;
		#
		var langs: Array[String] = [];
		for lang in raw_langs:
			langs.append(str(lang));
		#
		if src in langs and dst in langs:
			if not canonical_path in result:
				result.append(canonical_path);
	return result;

static func get_status_snapshot() -> Dictionary:
	var total: int = maxi(Global.quiz_tot_questions, 0);
	var current: int = clampi(Global.quiz_nb_current_questions, 0, total);
	var answers: int = maxi(Global.quiz_nb_answers, 0);
	var ratio: float = 0.0;
	if answers > 0:
		ratio = clampf(QuizLib.get_quiz_result_ratio(), 0.0, 1.0);
	return {
		"current_question": current,
		"total_questions": total,
		"remaining_questions": maxi(total - current, 0),
		"answers": answers,
		"has_answers": answers > 0,
		"success_ratio": ratio,
	};

static func format_quiz_status(snapshot: Dictionary) -> String:
	var parts: PackedStringArray = [];
	parts.append(
		TranslationServer.translate("Question %d/%d") % [
			int(snapshot.get("current_question", 0)),
			int(snapshot.get("total_questions", 0)),
		]
	);
	parts.append(
		TranslationServer.translate("Remaining: %d") % int(
			snapshot.get("remaining_questions", 0)
		)
	);
	#
	var success_text: String = "—";
	if bool(snapshot.get("has_answers", false)):
		var percent: int = int(round(
			float(snapshot.get("success_ratio", 0.0)) * 100.0
		));
		success_text = "%d %%" % percent;
	parts.append(
		TranslationServer.translate("Success: %s") % success_text
	);
	return " · ".join(parts);

static func find_confused_element(
	user_input: String,
	current_element_key: String,
	ask_src: bool,
	answer_score: float
) -> Dictionary:
	var normalized_input: String = TextLib.traite_txt(user_input);
	if normalized_input.is_empty() or answer_score >= QuizLib.CONFUSION_MATCH_THRESHOLD:
		return {};
	#
	var answer_lang: String = (
		Global.current_lang_dst if ask_src else Global.current_lang_src
	);
	var question_lang: String = (
		Global.current_lang_src if ask_src else Global.current_lang_dst
	);
	var best_key: String = "";
	var best_score: float = 0.0;
	var best_answer: String = "";
	var best_word: String = "";
	#
	for raw_key in Global.quiz_all_elements.keys():
		var candidate_key: String = str(raw_key);
		if candidate_key == current_element_key:
			continue;
		#
		var candidate: Dictionary = Global.quiz_all_elements[candidate_key];
		var answers: Variant = candidate.get(answer_lang, []);
		if typeof(answers) != TYPE_ARRAY:
			continue;
		#
		for raw_answer in answers:
			var candidate_score: float = 1.0 - TextLib.normalized_levenshtein_distance(
				normalized_input,
				TextLib.traite_txt(str(raw_answer))
			);
			if candidate_score < QuizLib.CONFUSION_MATCH_THRESHOLD:
				continue;
			#
			var is_better: bool = candidate_score > best_score;
			var is_tie: bool = is_equal_approx(candidate_score, best_score);
			if is_better or (
				is_tie and (best_key.is_empty() or candidate_key < best_key)
			):
				best_score = candidate_score;
				best_key = candidate_key;
				best_answer = str(raw_answer);
				var question_words: Variant = candidate.get(question_lang, []);
				if typeof(question_words) == TYPE_ARRAY:
					best_word = "; ".join(PackedStringArray(question_words));
	#
	if best_key.is_empty():
		return {};
	#
	var ref: Dictionary = Global.quiz_all_element_refs.get(best_key, {});
	if ref.is_empty():
		return {};
	#
	return {
		"element_key": best_key,
		"sheet": str(ref.get("sheet", "")),
		"element_id": str(ref.get("element", "")),
		"word": best_word,
		"matched_word": best_answer,
		"score": best_score,
	};

static func record_confusion_penalty(
	confusion: Dictionary,
	quiz_type: String
) -> void:
	var sheet_id: String = str(confusion.get("sheet", ""));
	var element_id: String = str(confusion.get("element_id", ""));
	if sheet_id.is_empty() or element_id.is_empty():
		return;
	#
	var pair: Array[String] = QuizLib.get_current_quiz_pair();
	var extra: Dictionary = {};
	var current_ref: Dictionary = Global.quiz_all_element_refs.get(
		Global.current_quiz_element,
		{}
	);
	if not current_ref.is_empty():
		var current_element: Dictionary = Global.quiz_all_elements.get(
			Global.current_quiz_element,
			{}
		);
		extra["confusion"] = {
			"source_sheet": str(current_ref.get("sheet", "")),
			"source_element": str(current_ref.get("element", "")),
			"source_word": QuizLib._join_words(
				current_element,
				Global.current_lang_src
			),
			"matched_word": str(confusion.get("matched_word", "")),
		};
	Tracking.record_answer(
		sheet_id,
		element_id,
		pair[0],
		pair[1],
		quiz_type,
		0.0,
		0,
		extra
	);

static func _join_words(element: Dictionary, lang: String) -> String:
	var raw_words: Variant = element.get(lang, []);
	if typeof(raw_words) != TYPE_ARRAY:
		return "";
	var words: PackedStringArray = [];
	for raw_word in raw_words:
		var word: String = str(raw_word);
		if not word.is_empty():
			words.append(word);
	return "; ".join(words);

static func is_element_first_time(element_key: String) -> bool:
	var ref: Dictionary = Global.quiz_all_element_refs.get(element_key, {});
	if ref.is_empty():
		return false;
	var sheet_id: String = str(ref.get("sheet", ""));
	var element_id: String = str(ref.get("element", ""));
	if sheet_id.is_empty() or element_id.is_empty():
		return false;
	var src: String = Global.current_lang_src;
	var dst: String = Global.current_lang_dst;
	return (
		Tracking.get_tries(sheet_id, element_id, src, dst) == 0
		and Tracking.get_tries(sheet_id, element_id, dst, src) == 0
	);

static func roll_question_direction() -> int:
	if Global.quiz_sens == Global.QUIZ_SENS_DST_SRC:
		return Global.QUIZ_SENS_DST_SRC;
	if Global.quiz_sens == Global.QUIZ_SENS_SRC_DST:
		return Global.QUIZ_SENS_SRC_DST;
	return Global.rng.randi_range(0, 1);

static func start_quiz_turn() -> bool:
	if Global.quiz_nb_current_questions >= Global.quiz_tot_questions:
		return false;
	if Global.quiz_is_level_assessment:
		if Global.quiz_assessment_questions.is_empty():
			return false;
		var question: Dictionary = Global.quiz_assessment_questions.pop_front();
		var element_key: String = str(question.get("key", ""));
		if element_key.is_empty():
			return false;
		Global.current_quiz_element = element_key;
		Global.current_quiz_question_sens = int(
			question.get("sens", Global.QUIZ_SENS_SRC_DST)
		);
		Global.quiz_nb_current_questions += 1;
		return true;
	Global.current_quiz_question_sens = QuizLib.roll_question_direction();
	var element_key: String = QuizLib.select_quiz_next_question();
	if element_key.is_empty():
		return false;
	Global.current_quiz_element = element_key;
	Global.quiz_nb_current_questions += 1;
	return true;

static func get_current_quiz_pair() -> Array[String]:
	var pair: Array[String] = [];
	if Global.current_quiz_question_sens == Global.QUIZ_SENS_DST_SRC:
		pair.append(Global.current_lang_dst);
		pair.append(Global.current_lang_src);
	else:
		pair.append(Global.current_lang_src);
		pair.append(Global.current_lang_dst);
	return pair;

static func record_current_quiz_answer(score_value: float, quiz_type: String) -> void:
	var ref: Dictionary = Global.quiz_all_element_refs.get(Global.current_quiz_element, {});
	if ref.is_empty():
		return;
	#
	Global.quiz_nb_answers += 1;
	#
	var pair: Array[String] = QuizLib.get_current_quiz_pair();
	var elapsed_ms: int = 0;
	if Global.current_quiz_question_start_ms > 0:
		elapsed_ms = Time.get_ticks_msec() - Global.current_quiz_question_start_ms;
	if not Global.quiz_prior_knowledge.has(Global.current_quiz_element):
		Global.quiz_prior_knowledge[Global.current_quiz_element] = {
			"sheet": str(ref.get("sheet", "")),
			"element": str(ref.get("element", "")),
			"src": pair[0],
			"dst": pair[1],
			"score": Tracking.get_score(
				str(ref.get("sheet", "")),
				str(ref.get("element", "")),
				pair[0],
				pair[1]
			),
			"tries": Tracking.get_tries(
				str(ref.get("sheet", "")),
				str(ref.get("element", "")),
				pair[0],
				pair[1]
			),
		};
	Tracking.record_answer(
		ref["sheet"],
		ref["element"],
		pair[0],
		pair[1],
		quiz_type,
		clampf(score_value, 0.0, 1.0),
		elapsed_ms
	);

static func submit_quiz_answer(score_value: float, quiz_type: String) -> void:
	var clamped_score: float = clampf(score_value, 0.0, 1.0);
	Global.current_quiz_done_elements[Global.current_quiz_element] = clamped_score;
	Global.quiz_score += clamped_score;
	QuizLib.record_current_quiz_answer(clamped_score, quiz_type);

static func get_quiz_result_ratio() -> float:
	if Global.quiz_nb_answers <= 0:
		return 0.0;
	return Global.quiz_score / float(Global.quiz_nb_answers);

static func get_quiz_result_comment_key() -> String:
	if Global.quiz_nb_answers == 0:
		return "No question was answered.";
	var ratio: float = QuizLib.get_quiz_result_ratio();
	if ratio >= 1.0:
		return "Perfect score, well done!";
	if ratio >= 0.8:
		return "Almost perfect, just a little more effort!";
	if ratio >= 0.6:
		return "Good score, keep it up!";
	if ratio >= 0.5:
		return "More than half, keep going!";
	if ratio >= 0.3:
		return "Bad score, you need to practice!";
	return "Very bad score, you need to start practicing!";

static func score_input_answer(
	user_input: String,
	element: Dictionary,
	ask_src: bool
) -> float:
	var score: float = 0.0;
	var user_input_traited: String = TextLib.traite_txt(user_input);
	var words_src: Variant = element.get(Global.current_lang_src, []);
	var words_dst: Variant = element.get(Global.current_lang_dst, []);
	var solutions: Variant = words_dst if ask_src else words_src;
	if typeof(solutions) != TYPE_ARRAY:
		return score;
	for solution in solutions:
		var sol_score: float = 1.0 - TextLib.normalized_levenshtein_distance(
			user_input_traited,
			TextLib.traite_txt(str(solution))
		);
		var article_score: float = TextLib.optional_article_score(
			user_input,
			str(solution)
		);
		if article_score > sol_score:
			sol_score = article_score;
		if sol_score > score:
			score = sol_score;
	return clampf(score, 0.0, 1.0);

static func get_quiz_weight(element_key: String) -> float:
	var ref: Dictionary = Global.quiz_all_element_refs.get(element_key, {});
	if ref.is_empty() or not Global.quiz_all_elements.has(element_key):
		return 1.0;
	var pair: Array[String] = QuizLib.get_current_quiz_pair();
	var element: Dictionary = Global.quiz_all_elements[element_key];
	var importance: float = MasteryLib.get_element_importance(element, pair[1]);
	var knowledge: float = Tracking.get_score(ref["sheet"], ref["element"], pair[0], pair[1]);
	var selection: Dictionary = Tracking.get_config()["selection"];
	var alpha: float = float(selection.get("alpha", 1.0));
	var beta: float = float(selection.get("beta", 1.0));
	var explore: float = float(selection.get("explore", 0.1));
	var weight: float = pow(maxf(importance, QUIZ_WEIGHT_EPSILON), alpha);
	weight *= pow(maxf(1.0 - knowledge, QUIZ_WEIGHT_EPSILON), beta);
	weight *= 1.0 + explore * Global.rng.randf();
	var user_score: float = AssessmentLibScript.get_user_score(
		Global.current_lang_src,
		Global.current_lang_dst
	);
	var difficulty: int = AssessmentLibScript.get_element_difficulty(element);
	if user_score >= 0.0 and difficulty >= 0:
		var distance: float = float(difficulty) - user_score;
		var sigma: float = AssessmentLibScript.QUIZ_LEVEL_SIGMA;
		var gaussian: float = exp(-0.5 * (distance * distance) / (sigma * sigma));
		weight *= maxf(gaussian, QUIZ_WEIGHT_EPSILON);
	return maxf(weight, QUIZ_WEIGHT_EPSILON);

static func _weighted_pick(keys: Array) -> String:
	if keys.is_empty():
		return "";
	var total: float = 0.0;
	var weights: Array[float] = [];
	for key in keys:
		var weight: float = QuizLib.get_quiz_weight(str(key));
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

static func select_quiz_next_question() -> String:
	if Global.current_quiz_allow_repetitions:
		return QuizLib._weighted_pick(Global.quiz_all_elements.keys());
	else:
		if Global.current_quiz_availables_elements.is_empty():
			return "";
		#
		var element_key: String = QuizLib._weighted_pick(Global.current_quiz_availables_elements);
		Global.current_quiz_availables_elements.erase(element_key);
		#
		return element_key;

static func init_quiz_variables() -> void:
	# A normal quiz never reuses a prepared level-assessment session.
	Global.quiz_is_level_assessment = false;
	Global.quiz_assessment_questions.clear();
	Global.quiz_assessment_directions.clear();
	Global.quiz_level_assessment_seed = 0;
	# On va charger tous les éléments de toutes les fiches sélectionnées
	Global.quiz_all_elements = {};
	Global.quiz_all_element_refs = {};
	for fp in Global.quiz_selected_fiches:
		var fiche_id: String = FicheLib.get_fiche_id(fp);
		var elements: Dictionary = FicheLib.get_fiche_elements(fp);
		for element_id in elements.keys():
			var element: Dictionary = elements[element_id];
			# On ignore les éléments qui n'ont pas les deux langues du quiz.
			if not element.has(Global.current_lang_src) or not element.has(Global.current_lang_dst):
				continue;
			var src_words: Array = element[Global.current_lang_src];
			var dst_words: Array = element[Global.current_lang_dst];
			if src_words.is_empty() or dst_words.is_empty():
				continue;
			var element_key: String = FicheLib.get_element_key(fiche_id, element_id);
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
	Global.quiz_prior_knowledge = {};
