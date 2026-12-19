extends Control

const WIKDICT_LICENSE_PATH: String = "res://res/licenses/CC-BY-SA-4.0.txt"
const LEIPZIG_LICENSE_PATH: String = "res://res/licenses/CC-BY-4.0.txt"
const NALANG_MIT_LICENSE: String = """MIT License

Copyright (c) 2026 Nathan Cerisara

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
"""


func _ready() -> void:
	%BackLabel.text = tr("Back")
	%TitleLabel.text = tr("Licenses and attribution")
	%LicenseText.meta_clicked.connect(_on_meta_clicked)
	%LicenseText.text = _build_license_text()


func _build_license_text() -> String:
	var wikdict_license_text: String = ""
	if FileAccess.file_exists(WIKDICT_LICENSE_PATH):
		wikdict_license_text = FileAccess.get_file_as_string(WIKDICT_LICENSE_PATH)
	var leipzig_license_text: String = ""
	if FileAccess.file_exists(LEIPZIG_LICENSE_PATH):
		leipzig_license_text = FileAccess.get_file_as_string(LEIPZIG_LICENSE_PATH)

	var intro: String = tr("license_intro").replace("\\n", "\n");

	var app_license: String = "\n\n[center][b]NaLang — MIT License[/b][/center]\n\n" + NALANG_MIT_LICENSE

	var full_licenses: String = ""
	if wikdict_license_text.is_empty():
		full_licenses += "\n\n" + tr("The full license text could not be loaded.")
	else:
		full_licenses += (
			"\n\n[center][b]CC BY-SA 4.0 — full license text[/b][/center]\n\n"
			+ wikdict_license_text
		)
	if not leipzig_license_text.is_empty():
		full_licenses += (
			"\n\n[center][b]CC BY 4.0 — full license text[/b][/center]\n\n"
			+ leipzig_license_text
		)

	return intro + app_license + full_licenses


func _on_meta_clicked(meta: Variant) -> void:
	var url: String = str(meta)
	if url.begins_with("http://") or url.begins_with("https://"):
		OS.shell_open(url)


func _on_bt_back_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Parametres/MainSettings.tscn")
