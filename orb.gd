extends Node2D

const TRAIL_MAX := 22

var _time := 0.0
var _center := Vector2.ZERO
var _trail: Array[Vector2] = []


func _ready() -> void:
	_center = get_viewport_rect().size * 0.5
	_update()


func _process(delta: float) -> void:
	_time += delta
	_update()


func _path(t: float) -> Vector2:
	var x := sin(t * 1.05) * 230.0 + sin(t * 1.9) * 22.0
	var y := sin(t * 1.4 + 0.8) * 115.0 + sin(t * 0.7) * 18.0
	return Vector2(x, y - 30.0)


func _update() -> void:
	var offset := _path(_time)
	position = _center + offset
	_trail.push_front(offset)
	if _trail.size() > TRAIL_MAX:
		_trail.resize(TRAIL_MAX)
	queue_redraw()


func _draw() -> void:
	var current := _path(_time)

	for i in range(_trail.size() - 1, 0, -1):
		var k := float(i) / float(TRAIL_MAX)
		var local := _trail[i] - current
		var radius := 4.0 + 17.0 * (1.0 - k)
		draw_circle(local, radius, Color(0.35, 0.78, 1.0, 0.17 * (1.0 - k)))

	for i in range(18, 0, -1):
		var f := float(i) / 18.0
		draw_circle(Vector2.ZERO, 12.0 + 88.0 * f, Color(0.32, 0.66, 1.0, 0.014 + 0.026 * (1.0 - f)))

	var a := _time * 1.6
	draw_arc(Vector2.ZERO, 50.0, a, a + 2.2, 48, Color(0.55, 0.95, 1.0, 0.9), 3.0, true)
	draw_arc(Vector2.ZERO, 50.0, a + PI, a + PI + 1.4, 40, Color(1.0, 0.45, 0.78, 0.85), 3.0, true)
	draw_arc(Vector2.ZERO, 38.0, -a * 0.7, -a * 0.7 + 1.0, 32, Color(0.72, 0.62, 1.0, 0.7), 2.0, true)
	draw_arc(Vector2.ZERO, 68.0, 0.0, TAU, 72, Color(0.5, 0.8, 1.0, 0.12), 1.5, true)

	draw_circle(Vector2.ZERO, 27.0, Color(0.38, 0.78, 1.0, 1.0))
	draw_circle(Vector2.ZERO, 21.0, Color(0.72, 0.93, 1.0, 1.0))
	draw_circle(Vector2(-7.0, -7.0), 9.0, Color(1.0, 1.0, 1.0, 0.95))

	for i in range(3):
		var ang := _time * (1.2 + 0.35 * i) + i * TAU / 3.0
		var rad := 58.0 + 6.0 * sin(_time * 2.0 + i)
		var p := Vector2(cos(ang), sin(ang)) * rad
		var col := Color(0.6, 0.95, 1.0, 0.9)
		if i % 2 == 1:
			col = Color(1.0, 0.55, 0.85, 0.85)
		draw_circle(p, 6.5, Color(col.r, col.g, col.b, 0.15))
		draw_circle(p, 3.2, col)