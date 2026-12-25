class_name TextLib
extends RefCounted

# Text normalization and Levenshtein distance.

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
	"ß": "ss",
	"ẞ": "ss",
	"ſ": "s",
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

const LEADING_ARTICLES: Array[String] = [
	"le", "la", "les", "un", "une", "des", "du", "au", "aux", "de",
	"the", "a", "an",
	"der", "die", "das", "den", "dem", "ein", "eine", "einen", "einem", "einer", "eines",
	"el", "los", "las", "unos", "unas",
	"il", "lo", "i", "gli",
	"uno",
];


static func levenshtein_distance(str1: String, str2: String) -> int:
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

static func normalized_levenshtein_distance(str1: String, str2: String) -> float:
	#
	var len1: int = len(str1);
	var len2: int = len(str2);

	#
	if len1 == 0 or len2 == 0:
		return 1.0;

	#
	return float(TextLib.levenshtein_distance(str1, str2)) / float(max(len1, len2));

static func strip_parentheses(str: String) -> String:
	# Remove parenthesised context hints, including nested parentheses.
	var result: String = "";
	var depth: int = 0;
	for i in range(str.length()):
		var c: String = str[i];
		if c == "(":
			depth += 1;
		elif c == ")":
			if depth > 0:
				depth -= 1;
			else:
				result += c;
		elif depth == 0:
			result += c;
	return result;

static func strip_leading_article(raw: String) -> String:
	var cleaned: String = TextLib.strip_parentheses(raw).strip_edges();
	if cleaned.is_empty():
		return "";
	var lower: String = cleaned.to_lower();
	for elision in ["l'", "l’", "d'", "d’"]:
		if lower.begins_with(elision):
			var remainder: String = cleaned.substr(elision.length()).strip_edges();
			if remainder.is_empty():
				return "";
			return TextLib.traite_txt(remainder);
	var split_index: int = -1;
	for i in range(cleaned.length()):
		var c: String = cleaned[i];
		if c == " " or c == "\t" or c == "\n" or c == "\r":
			split_index = i;
			break;
	if split_index < 0:
		return "";
	var article: String = TextLib.traite_txt(cleaned.substr(0, split_index));
	if not TextLib.LEADING_ARTICLES.has(article):
		return "";
	var remainder_text: String = cleaned.substr(split_index + 1).strip_edges();
	if remainder_text.is_empty():
		return "";
	return TextLib.traite_txt(remainder_text);


static func optional_article_score(user_input: String, solution: String) -> float:
	# Only discount an article added by the learner when the expected answer
	# itself does not start with an article.
	if not TextLib.strip_leading_article(solution).is_empty():
		return -1.0;
	var stripped_input: String = TextLib.strip_leading_article(user_input);
	if stripped_input.is_empty():
		return -1.0;
	var normalized_solution: String = TextLib.traite_txt(solution);
	if normalized_solution.is_empty():
		return -1.0;
	return 1.0 - TextLib.normalized_levenshtein_distance(
		stripped_input,
		normalized_solution
	);


static func traite_txt(str: String) -> String:
	str = TextLib.strip_parentheses(str);
	str = str.to_lower();
	#
	for l in traite_txt_chars_replacement.keys():
		str = str.replace(l, traite_txt_chars_replacement[l]);
	#
	for l in traite_txt_chars_to_remove:
		str = str.replace(l, "");
	#
	return str;


static func make_search_key(text: String) -> String:
	# Builds a normalized search key padded with spaces so callers can match
	# whole normalized words. Arrows and dashes are removed because they are
	# common in sheet titles but not typed by users when searching.
	var parts: Array[String] = [];
	for word in text.split(" ", false):
		var part: String = TextLib.traite_txt(word);
		part = part.replace("→", "").replace("←", "");
		part = part.replace("—", "").replace("–", "").replace("−", "");
		if not part.is_empty():
			parts.append(part);
	if parts.is_empty():
		return "";
	return " " + " ".join(parts) + " ";
