extends Control

# Statistics page controller.
# All aggregation lives in StatsLib; this script only translates labels and
# feeds reusable scene templates from the current filter selection.

const STATS_WORD_ROW_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Statistiques/StatsWordRow.tscn"
);
const PERIOD_OPTIONS: Array[int] = [0, 7, 30];
const QUIZ_TYPE_OPTIONS: Array[String] = ["all", "input", "cards"];
const DIRECTION_OPTIONS: Array[String] = ["all", "src_dst", "dst_src"];

@onready var _opt_pair: OptionButton = %OptPair;
@onready var _opt_period: OptionButton = %OptPeriod;
@onready var _opt_quiz_type: OptionButton = %OptQuizType;
@onready var _opt_direction: OptionButton = %OptDirection;
@onready var _back_button_label: Label = %BackButtonLabel;
@onready var _page_title: Label = %PageTitle;
@onready var _overview_title: Label = %OverviewTitle;
@onready var _lessons_title: Label = %LessonsTitle;
@onready var _exercise_curve_title: Label = %ExerciseCurveTitle;
@onready var _direction_title: Label = %DirectionTitle;
@onready var _progression_title: Label = %ProgressionTitle;
@onready var _mastered_curve_title: Label = %MasteredCurveTitle;
@onready var _rates_curve_title: Label = %RatesCurveTitle;
@onready var _level_curve_title: Label = %LevelCurveTitle;
@onready var _half_mastered_title: Label = %HalfMasteredTitle;
@onready var _half_mastered_hint: Label = %HalfMasteredHint;
@onready var _hardest_title: Label = %HardestTitle;
@onready var _mastered_title: Label = %MasteredTitle;
@onready var _fun_facts_title: Label = %FunFactsTitle;
@onready var _no_data_hint: Label = %NoDataHint;
@onready var _half_mastered_list: VBoxContainer = %HalfMasteredList;
@onready var _half_mastered_empty: Label = %HalfMasteredEmpty;
@onready var _hardest_list: VBoxContainer = %HardestList;
@onready var _hardest_empty: Label = %HardestEmpty;
@onready var _mastered_list: VBoxContainer = %MasteredList;
@onready var _mastered_empty: Label = %MasteredEmpty;
@onready var _fun_fact_pair: Label = %FunFactPair;
@onready var _fun_fact_best_day: Label = %FunFactBestDay;
@onready var _fun_fact_week: Label = %FunFactWeekProgress;
@onready var _fun_fact_last: Label = %FunFactLastActivity;
@onready var _card_mastered: StatsCard = %CardMastered;
@onready var _card_in_progress: StatsCard = %CardInProgress;
@onready var _card_to_review: StatsCard = %CardToReview;
@onready var _card_never_worked: StatsCard = %CardNeverWorked;
@onready var _card_average_mastery: StatsCard = %CardAverageMastery;
@onready var _card_success_rate: StatsCard = %CardSuccessRate;
@onready var _card_answers: StatsCard = %CardAnswers;
@onready var _card_study_time: StatsCard = %CardStudyTime;
@onready var _card_active_days: StatsCard = %CardActiveDays;
@onready var _card_current_streak: StatsCard = %CardCurrentStreak;
@onready var _card_custom_sheets: StatsCard = %CardCustomSheets;
@onready var _card_mastered_week: StatsCard = %CardMasteredWeek;
@onready var _card_lessons_mastered: StatsCard = %CardLessonsMastered;
@onready var _card_lessons_in_progress: StatsCard = %CardLessonsInProgress;
@onready var _card_lesson_mastery: StatsCard = %CardLessonMastery;
@onready var _card_lesson_sheets: StatsCard = %CardLessonSheets;
@onready var _card_exercise_mastery: StatsCard = %CardExerciseMastery;
@onready var _card_exercise_coverage: StatsCard = %CardExerciseCoverage;
@onready var _card_exercise_answers: StatsCard = %CardExerciseAnswers;
@onready var _card_exercise_time: StatsCard = %CardExerciseTime;
@onready var _card_recall: StatsCard = %CardRecall;
@onready var _card_recognition: StatsCard = %CardRecognition;
@onready var _mastered_curve: StatsCurve = %StatsCurve;
@onready var _rates_curve: StatsCurve = %RatesCurve;
@onready var _exercise_curve: StatsCurve = %ExerciseCurve;
@onready var _level_curve: StatsCurve = %LevelCurve;


func _ready() -> void:
	_refresh_texts();
	_reload_stats();


func _refresh_texts() -> void:
	_back_button_label.text = tr("Back");
	_page_title.text = tr("Statistics");
	_overview_title.text = tr("Overview");
	_lessons_title.text = tr("Lessons and exercises");
	_exercise_curve_title.text = tr("Exercise success rate over time");
	_direction_title.text = tr("Direction breakdown");
	_progression_title.text = tr("Progression");
	_mastered_curve_title.text = tr("Mastered words over time");
	_rates_curve_title.text = tr("Success rate and mastery over time");
	_level_curve_title.text = tr("Difficulty level over time");
	_half_mastered_title.text = tr("Half-mastered words");
	_half_mastered_hint.text = tr(
		"Practice a sheet in Quiz to improve its mastery."
	);
	_hardest_title.text = tr("Words to review");
	_mastered_title.text = tr("Mastered words");
	_fun_facts_title.text = tr("Fun facts");
	_no_data_hint.text = tr(
		"No quiz or exercise answers yet. Complete a quiz or lesson exercises to see your statistics."
	);
	_half_mastered_empty.text = tr("No half-mastered words yet.");
	_hardest_empty.text = tr("No words to review yet.");
	_mastered_empty.text = tr("No mastered words yet.");
	_opt_pair.set_item_text(0, tr("Current language pair"));
	_opt_pair.set_item_text(1, tr("All language pairs"));
	_opt_period.set_item_text(0, tr("All time"));
	_opt_period.set_item_text(1, tr("Last 7 days"));
	_opt_period.set_item_text(2, tr("Last 30 days"));
	_opt_quiz_type.set_item_text(0, tr("All quiz types"));
	_opt_quiz_type.set_item_text(1, tr("Typing"));
	_opt_quiz_type.set_item_text(2, tr("Cards"));
	_opt_direction.set_item_text(0, tr("Both directions"));
	_opt_direction.set_item_text(1, tr("Recall (src → dst)"));
	_opt_direction.set_item_text(2, tr("Recognition (dst → src)"));


func _current_filters() -> Dictionary:
	var pair: String = "all" if _opt_pair.selected == 1 else "current";
	var period: int = PERIOD_OPTIONS[clampi(
		_opt_period.selected,
		0,
		PERIOD_OPTIONS.size() - 1
	)];
	var quiz_type: String = QUIZ_TYPE_OPTIONS[clampi(
		_opt_quiz_type.selected,
		0,
		QUIZ_TYPE_OPTIONS.size() - 1
	)];
	var direction: String = DIRECTION_OPTIONS[clampi(
		_opt_direction.selected,
		0,
		DIRECTION_OPTIONS.size() - 1
	)];
	return {
		"pair": pair,
		"period_days": period,
		"quiz_type": quiz_type,
		"direction": direction,
	};


func _reload_stats() -> void:
	var stats: Dictionary = Lib.build_stats(
		Global.current_lang_src,
		Global.current_lang_dst,
		_current_filters()
	);
	_apply_stats(stats);


func _apply_stats(stats: Dictionary) -> void:
	var overview: Dictionary = stats.get("overview", {});
	var direction: Dictionary = stats.get("direction", {});
	var seen_words: int = int(overview.get("seen_words", 0));
	var total_words: int = int(overview.get("total_words", 0));
	var answers: int = int(overview.get("answers", 0));
	var lesson_stats: Dictionary = stats.get("lesson_stats", {});
	_no_data_hint.visible = (
		answers == 0 and int(lesson_stats.get("exercise_answers", 0)) == 0
	);
	_card_mastered.setup_value(
		str(int(overview.get("mastered", 0))),
		tr("Coverage: %d %%") % _percent(overview.get("coverage", 0.0))
	);
	_card_in_progress.setup_value(
		str(int(overview.get("in_progress", 0))),
		tr("Seen: %d") % seen_words
	);
	_card_to_review.setup_value(
		str(int(overview.get("needs_review", 0))),
		tr("Seen: %d") % seen_words
	);
	_card_never_worked.setup_value(
		str(int(overview.get("never_worked", 0))),
		tr("Available: %d") % total_words
	);
	_card_average_mastery.setup_value(
		_format_percent(overview.get("average_mastery", 0.0)),
		tr("Success rate: %d %%") % _percent(overview.get("success_rate", 0.0))
	);
	_card_success_rate.setup_value(
		_format_percent(overview.get("success_rate", 0.0)),
		tr("Perfect answers: %d") % int(overview.get("perfect_answers", 0))
	);
	_card_answers.setup_value(
		str(answers),
		tr("Sessions: %d") % int(overview.get("sessions", 0))
	);
	_card_study_time.setup_value(
		_format_duration(int(overview.get("study_ms", 0))),
		tr("Average: %s") % _format_duration(
			int(round(float(overview.get("average_ms", 0.0))))
		)
	);
	_card_active_days.setup_value(
		str(int(overview.get("active_days", 0))),
		tr("Best streak: %d days") % int(overview.get("best_streak", 0))
	);
	_card_current_streak.setup_value(
		str(int(overview.get("current_streak", 0))),
		tr("Best: %d days") % int(overview.get("best_streak", 0))
	);
	_card_custom_sheets.setup_value(
		str(int(overview.get("custom_sheets", 0))),
		tr("Lessons attempted: %d / %d") % [
			int(overview.get("lessons_attempted", 0)),
			int(overview.get("lessons_total", 0)),
		]
	);
	_card_mastered_week.setup_value(
		"+%d" % int(overview.get("mastered_this_week", 0)),
		tr("Last activity: %s") % _or_dash(
			str(overview.get("last_activity_date", ""))
		)
	);
	var lessons_total: int = int(lesson_stats.get("lessons_total", 0));
	var lessons_attempted: int = int(lesson_stats.get("lessons_attempted", 0));
	_card_lessons_mastered.setup_value(
		"%d / %d" % [
			int(lesson_stats.get("lessons_mastered", 0)),
			lessons_total,
		],
		tr("Attempted: %d") % lessons_attempted
	);
	_card_lessons_in_progress.setup_value(
		str(int(lesson_stats.get("lessons_in_progress", 0))),
		tr("Not started: %d") % int(lesson_stats.get("lessons_not_started", 0))
	);
	_card_lesson_mastery.setup_value(
		_format_percent(lesson_stats.get("lesson_mastery", 0.0)),
		tr("Exercises + lesson sheets")
	);
	_card_lesson_sheets.setup_value(
		"%d / %d" % [
			int(lesson_stats.get("sheets_validated", 0)),
			int(lesson_stats.get("sheets_total", 0)),
		],
		tr("Practiced: %d") % int(lesson_stats.get("sheets_practiced", 0))
	);
	var exercises_total: int = int(lesson_stats.get("exercises_total", 0));
	var exercises_attempted: int = int(lesson_stats.get("exercises_attempted", 0));
	_card_exercise_mastery.setup_value(
		_format_percent(lesson_stats.get("exercise_mastery", 0.0)),
		tr("Attempted: %d / %d") % [exercises_attempted, exercises_total]
	);
	_card_exercise_coverage.setup_value(
		_format_percent(lesson_stats.get("exercise_coverage", 0.0)),
		tr("Exercises: %d / %d") % [exercises_attempted, exercises_total]
	);
	_card_exercise_answers.setup_value(
		str(int(lesson_stats.get("exercise_answers", 0))),
		tr("Perfect answers: %d") % int(
			lesson_stats.get("exercise_perfect_answers", 0)
		)
	);
	_card_exercise_time.setup_value(
		_format_duration(int(lesson_stats.get("exercise_study_ms", 0))),
		tr("Average: %s") % _format_duration(
			int(round(float(lesson_stats.get("exercise_average_ms", 0.0))))
		)
	);
	var recall: Dictionary = direction.get("recall", {});
	var recognition: Dictionary = direction.get("recognition", {});
	_card_recall.setup_value(
		_format_percent(recall.get("score", 0.0)),
		tr("Words: %d - Answers: %d") % [
			int(recall.get("items", 0)),
			int(recall.get("answers", 0)),
		]
	);
	_card_recognition.setup_value(
		_format_percent(recognition.get("score", 0.0)),
		tr("Words: %d - Answers: %d") % [
			int(recognition.get("items", 0)),
			int(recognition.get("answers", 0)),
		]
	);
	var curve: Array = stats.get("curve", []);
	var mastered_max: int = 1;
	for raw_point in curve:
		if typeof(raw_point) != TYPE_DICTIONARY:
			continue;
		var point: Dictionary = raw_point;
		mastered_max = maxi(mastered_max, int(point.get("mastered", 0)));
	_mastered_curve.set_curve(curve, mastered_max);
	_rates_curve.set_curve(curve, 0);
	_exercise_curve.set_curve(lesson_stats.get("exercise_curve", []), 0);
	_level_curve.set_curve(stats.get("level_curve", []), 0);
	_populate_half_mastered(stats.get("half_mastered", []));
	_populate_hardest(stats.get("hardest", []));
	_populate_mastered(stats.get("mastered_words", []));
	_apply_fun_facts(overview);
	_configure_scroll_touch();


func _configure_scroll_touch() -> void:
	var scroll: ScrollContainer = $MarginContainer/ScrollContainer;
	for child in scroll.get_children():
		_set_decorative_mouse_filter(child)


func _set_decorative_mouse_filter(node: Node) -> void:
	if node is Control:
		var control: Control = node;
		if not (
			control is BaseButton
			or control is LineEdit
			or control is TextEdit
		):
			control.mouse_filter = Control.MOUSE_FILTER_IGNORE;
	for child in node.get_children():
		_set_decorative_mouse_filter(child)


func _populate_half_mastered(entries: Array) -> void:
	_clear_rows(_half_mastered_list);
	_half_mastered_empty.visible = entries.is_empty();
	for raw_entry in entries:
		if typeof(raw_entry) != TYPE_DICTIONARY:
			continue;
		var entry: Dictionary = raw_entry;
		var score: float = float(entry.get("score", 0.0));
		var detail: String = tr("Recall: %d %% - Recognition: %d %%") % [
			_percent(entry.get("recall", 0.0)),
			_percent(entry.get("recognition", 0.0)),
		];
		_add_word_row(
			_half_mastered_list,
			str(entry.get("word", "")),
			detail,
			score
		);


func _populate_hardest(entries: Array) -> void:
	_clear_rows(_hardest_list);
	_hardest_empty.visible = entries.is_empty();
	for raw_entry in entries:
		if typeof(raw_entry) != TYPE_DICTIONARY:
			continue;
		var entry: Dictionary = raw_entry;
		var detail: String = tr("%d tries - %d failures - average %s") % [
			int(entry.get("tries", 0)),
			int(entry.get("low_count", 0)),
			_format_duration(int(round(float(entry.get("average_ms", 0.0))))),
		];
		_add_word_row(
			_hardest_list,
			str(entry.get("word", "")),
			detail,
			float(entry.get("score", 0.0))
		);


func _populate_mastered(entries: Array) -> void:
	_clear_rows(_mastered_list);
	_mastered_empty.visible = entries.is_empty();
	for raw_entry in entries:
		if typeof(raw_entry) != TYPE_DICTIONARY:
			continue;
		var entry: Dictionary = raw_entry;
		var detail: String = tr("%d tries - average %s") % [
			int(entry.get("tries", 0)),
			_format_duration(int(round(float(entry.get("average_ms", 0.0))))),
		];
		_add_word_row(
			_mastered_list,
			str(entry.get("word", "")),
			detail,
			float(entry.get("score", 0.0))
		);


func _add_word_row(
	container: VBoxContainer,
	word_text: String,
	detail_text: String,
	score: float
) -> void:
	var row: StatsWordRow = STATS_WORD_ROW_SCENE.instantiate() as StatsWordRow;
	if row == null:
		return;
	row.setup(
		word_text,
		detail_text,
		score,
		_format_percent(score),
		true
	);
	container.add_child(row);


func _apply_fun_facts(overview: Dictionary) -> void:
	var most_practiced: String = str(
		overview.get("most_practiced_pair", "")
	);
	if most_practiced.is_empty():
		_fun_fact_pair.text = tr("Most practiced pair: no activity yet");
	else:
		_fun_fact_pair.text = tr("Most practiced pair: %s") % most_practiced;
	var best_day_answers: int = int(overview.get("best_day_answers", 0));
	if best_day_answers > 0:
		_fun_fact_best_day.text = tr("Best day: %s (%d answers)") % [
			str(overview.get("best_day_date", "")),
			best_day_answers,
		]
	else:
		_fun_fact_best_day.text = tr("Best day: no activity yet");
	_fun_fact_week.text = tr("Mastered this week: +%d") % int(
		overview.get("mastered_this_week", 0)
	);
	var last_date: String = str(overview.get("last_activity_date", ""));
	if last_date.is_empty():
		_fun_fact_last.text = tr("No activity yet");
	else:
		_fun_fact_last.text = tr("Last activity: %s") % last_date;


func _clear_rows(container: VBoxContainer) -> void:
	for child in container.get_children():
		container.remove_child(child);
		child.queue_free();


func _format_percent(value: Variant) -> String:
	return "%d %%" % _percent(value);


func _percent(value: Variant) -> int:
	return int(round(clampf(float(value), 0.0, 1.0) * 100.0));


func _format_duration(milliseconds: int) -> String:
	var total_seconds: int = int(round(float(maxi(milliseconds, 0)) / 1000.0));
	var minutes: int = total_seconds / 60;
	var seconds: int = total_seconds % 60;
	if minutes > 0:
		return tr("%d min %d s") % [minutes, seconds];
	return tr("%d s") % seconds;


func _or_dash(value: String) -> String:
	if value.is_empty():
		return "—";
	return value;


func _on_opt_pair_item_selected(_index: int) -> void:
	_reload_stats();


func _on_opt_period_item_selected(_index: int) -> void:
	_reload_stats();


func _on_opt_quiz_type_item_selected(_index: int) -> void:
	_reload_stats();


func _on_opt_direction_item_selected(_index: int) -> void:
	_reload_stats();


func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/MoreDataAndTools/MoreDataAndTools.tscn"
	);
