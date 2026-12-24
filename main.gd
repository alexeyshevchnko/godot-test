extends Control

const AUTOTEST_DELAY := 1.5
const SCORE_RATE := 420.0

@onready var score_label: Label = %ScoreLabel
@onready var start_button: Button = %StartButton

var _elapsed := 0.0
var _bonus := 0
var _screenshot_done := false


func _ready() -> void:
	_update_score()
	start_button.pressed.connect(_on_start_pressed)
	get_tree().create_timer(AUTOTEST_DELAY, true, false, true).timeout.connect(_on_autotest_timeout)


func _process(delta: float) -> void:
	_elapsed += delta
	_update_score()


func _update_score() -> void:
	var score := int(_elapsed * SCORE_RATE) + _bonus
	score_label.text = "ОЧКИ  %06d" % score


func _on_start_pressed() -> void:
	_bonus += 500
	_update_score()
	start_button.text = "В ПУТЬ!"
	start_button.pivot_offset = start_button.size * 0.5
	var tween := create_tween()
	tween.tween_property(start_button, "scale", Vector2(0.94, 0.94), 0.07)
	tween.tween_property(start_button, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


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