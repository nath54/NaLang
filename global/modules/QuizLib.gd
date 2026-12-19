class_name QuizLib
extends RefCounted

# Quiz session setup, selection and answer recording.

const QUIZ_WEIGHT_EPSILON: float = 0.0001;

static func roll_question_direction() -> int:
	if Global.quiz_sens == Global.QUIZ_SENS_DST_SRC:
		return Global.QUIZ_SENS_DST_SRC;
	if Global.quiz_sens == Global.QUIZ_SENS_SRC_DST:
		return Global.QUIZ_SENS_SRC_DST;
	return Global.rng.randi_range(0, 1);

static func start_quiz_turn() -> bool:
	if Global.quiz_nb_current_questions >= Global.quiz_tot_questions:
		return false;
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
