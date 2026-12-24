extends Node2D

signal collected(points: int)

const TRAIL_MAX := 22
const BALL_RADIUS := 27.0
const CONTROL_SPEED := 560.0
const CONTROL_ACCEL := 10.0
const PICKUP_RADIUS := 13.0
const PICKUP_COUNT := 4
const PICKUP_POINTS := 10
const EDGE_MARGIN := 44.0

var _time := 0.0
var _center := Vector2.ZERO
var _trail: Array[Vector2] = []
var _control_active := false
var _velocity := Vector2.ZERO
var _pickups: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_center = get_viewport_rect().size * 0.5
	_rng.randomize()
	position = _center + _path(_time)
	_trail.push_front(position)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _control_active:
		_update_control(delta)
		_update_pickups()
		_update_sparks(delta)
	else:
		position = _center + _path(_time)
	_push_trail()
	queue_redraw()


func start_gameplay() -> void:
	_control_active = true
	_velocity = Vector2.ZERO
	_trail.clear()
	_trail.push_front(position)
	_pickups.clear()
	_sparks.clear()
	for i in range(PICKUP_COUNT):
		_spawn_pickup()


func _path(t: float) -> Vector2:
	var x := sin(t * 1.05) * 230.0 + sin(t * 1.9) * 22.0
	var y := sin(t * 1.4 + 0.8) * 115.0 + sin(t * 0.7) * 18.0
	return Vector2(x, y - 30.0)


func _push_trail() -> void:
	if _trail.is_empty() or _trail[0].distance_to(position) > 1.0:
		_trail.push_front(position)
		if _trail.size() > TRAIL_MAX:
			_trail.resize(TRAIL_MAX)


func _input_direction() -> Vector2:
	var dir := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	if Input.is_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_W):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		dir.y += 1.0
	if dir.length() > 1.0:
		dir = dir.normalized()
	return dir


func _update_control(delta: float) -> void:
	var dir := _input_direction()
	var desired := Vector2.ZERO
	if dir != Vector2.ZERO:
		desired = dir * CONTROL_SPEED
	else:
		var to_mouse := get_global_mouse_position() - position
		if to_mouse.length() > 4.0:
			desired = to_mouse.normalized() * minf(CONTROL_SPEED, to_mouse.length() * 9.0)
	_velocity = _velocity.lerp(desired, clampf(CONTROL_ACCEL * delta, 0.0, 1.0))
	position += _velocity * delta
	var view := get_viewport_rect().size
	position.x = clampf(position.x, EDGE_MARGIN, view.x - EDGE_MARGIN)
	position.y = clampf(position.y, EDGE_MARGIN, view.y - EDGE_MARGIN)


func _spawn_pickup() -> void:
	var view := get_viewport_rect().size
	var pos := Vector2(view.x * 0.5, view.y * 0.5)
	for attempt in range(24):
		pos = Vector2(
			_rng.randf_range(EDGE_MARGIN, view.x - EDGE_MARGIN),
			_rng.randf_range(EDGE_MARGIN, view.y - EDGE_MARGIN)
		)
		if pos.distance_to(position) < 140.0:
			continue
		var is_clear := true
		for p in _pickups:
			var other: Vector2 = p["pos"]
			if pos.distance_to(other) < 90.0:
				is_clear = false
				break
		if is_clear:
			break
	_pickups.append({
		"pos": pos,
		"phase": _rng.randf_range(0.0, TAU),
		"spin": _rng.randf_range(-2.2, 2.2),
	})


func _update_pickups() -> void:
	for i in range(_pickups.size() - 1, -1, -1):
		var pickup_pos: Vector2 = _pickups[i]["pos"]
		if position.distance_to(pickup_pos) <= BALL_RADIUS + PICKUP_RADIUS:
			_spawn_sparks(pickup_pos)
			_pickups.remove_at(i)
			collected.emit(PICKUP_POINTS)
			_spawn_pickup()


func _spawn_sparks(at: Vector2) -> void:
	for i in range(10):
		var ang := TAU * float(i) / 10.0 + _rng.randf_range(-0.2, 0.2)
		var speed := _rng.randf_range(90.0, 260.0)
		_sparks.append({
			"pos": at,
			"vel": Vector2(cos(ang), sin(ang)) * speed,
			"life": 0.55,
			"max_life": 0.55,
		})


func _update_sparks(delta: float) -> void:
	for i in range(_sparks.size() - 1, -1, -1):
		var spark: Dictionary = _sparks[i]
		var life: float = spark["life"] - delta
		if life <= 0.0:
			_sparks.remove_at(i)
			continue
		spark["life"] = life
		var vel: Vector2 = spark["vel"]
		vel *= 1.0 - 2.5 * delta
		spark["vel"] = vel
		var pos: Vector2 = spark["pos"]
		spark["pos"] = pos + vel * delta


func _draw() -> void:
	for i in range(_trail.size() - 1, 0, -1):
		var k := float(i) / float(TRAIL_MAX)
		var local := _trail[i] - position
		var radius := 4.0 + 17.0 * (1.0 - k)
		draw_circle(local, radius, Color(0.35, 0.78, 1.0, 0.17 * (1.0 - k)))

	for i in range(18, 0, -1):
		var f := float(i) / 18.0
		draw_circle(Vector2.ZERO, 12.0 + 88.0 * f, Color(0.32, 0.66, 1.0, 0.014 + 0.026 * (1.0 - f)))

	_draw_pickups()
	_draw_sparks()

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


func _draw_pickups() -> void:
	for p in _pickups:
		var pos: Vector2 = p["pos"] - position
		var phase: float = p["phase"]
		var spin: float = p["spin"]
		var draw_pos := pos + Vector2(0.0, sin(_time * 2.4 + phase) * 4.0)
		var pulse := 0.75 + 0.25 * sin(_time * 3.2 + phase)
		draw_circle(draw_pos, 24.0 * pulse, Color(1.0, 0.86, 0.35, 0.08))
		draw_circle(draw_pos, 14.0, Color(1.0, 0.86, 0.35, 0.18))
		var r := 10.0 + 2.0 * sin(_time * 4.0 + phase)
		var rot := _time * spin + phase
		var points := PackedVector2Array()
		for j in range(8):
			var ang := rot + TAU * float(j) / 8.0
			var rad := r if j % 2 == 0 else r * 0.42
			points.append(draw_pos + Vector2(cos(ang), sin(ang)) * rad)
		draw_colored_polygon(points, Color(1.0, 0.9, 0.45, 0.95))
		draw_circle(draw_pos, 3.0, Color(1.0, 1.0, 0.92, 1.0))


func _draw_sparks() -> void:
	for s in _sparks:
		var k: float = s["life"] / s["max_life"]
		var pos: Vector2 = s["pos"] - position
		draw_circle(pos, 1.0 + 3.5 * k, Color(1.0, 0.9, 0.5, 0.85 * k))
