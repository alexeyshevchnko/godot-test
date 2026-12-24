extends Control

const AUTOTEST_DELAY := 1.5

@onready var score_label: Label = %ScoreLabel
@onready var start_button: Button = %StartButton
@onready var orb = $Orb
@onready var menu: VBoxContainer = $Menu
@onready var hint_label: Label = $Menu/Hint
@onready var game_hint: Label = $GameHint

var _autotest := false
var _playing := false
var _score := 0
var _screenshot_done := false


func _ready() -> void:
	_autotest = "--autotest" in OS.get_cmdline_user_args()
	_update_score()
	start_button.pressed.connect(_on_start_pressed)
	orb.collected.connect(_on_orb_collected)
	game_hint.visible = false
	if _autotest:
		hint_label.text = "Автотест: скриншот через 1.5 с — выход"
		get_tree().create_timer(AUTOTEST_DELAY, true, false, true).timeout.connect(_on_autotest_timeout)
	else:
		hint_label.text = "Нажми «СТАРТ» и собирай звёзды"


func _update_score() -> void:
	score_label.text = "ОЧКИ  %06d" % _score


func _on_start_pressed() -> void:
	if _playing:
		return
	_playing = true
	menu.visible = false
	game_hint.visible = true
	orb.start_gameplay()


func _on_orb_collected(points: int) -> void:
	_score += points
	_update_score()


func _on_autotest_timeout() -> void:
	if _screenshot_done:
		return
	_screenshot_done = true
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image == null:
		push_error("Autotest: viewport image is null")
		get_tree().quit(1)
		return
	var err := image.save_png("res://screenshot.png")
	if err != OK:
		push_error("Autotest: failed to save screenshot (error %d)" % err)
		get_tree().quit(1)
		return
	print("AUTOTEST: screenshot saved (%dx%d)" % [image.get_width(), image.get_height()])
	get_tree().quit()
