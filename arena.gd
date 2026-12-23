extends Node2D
const SPRITES = preload("res://arena_sprites.gd")
var player_flap_clock: float = 0.0
var player_flap_time: float = 0.0
var player_running = false
var player_run_clock: float = 0.0
@export var lightning_enabled = false
var effects = preload("res://effects.png")
var fish_sheet = preload("res://fish.png")
var fish = preload("res://fish_controller.gd").new()
var enemy_motion = preload("res://enemy_motion.gd").new()
var objects = preload("res://objects.png")
var backdrop = preload("res://backdrop.png")
var enemy_sheet = preload("res://enemy_handflap_upright.png")
var courier_sheet = preload("res://courier_handflap.png")
var courier_run_sheet = preload("res://courier_run_v1.png")
const PLATFORMS = [Rect2(0,475,230,20), Rect2(730,475,230,20), Rect2(335,352,290,18), Rect2(100,245,190,18), Rect2(670,245,190,18)]
var platform_collision = preload("res://platform_collision.gd").new(PLATFORMS)
var p = Vector2(180,440)
var velocity = Vector2.ZERO
var facing = 1.0
var balloons = 2
var balloon_side = 0.0
var lives = 3
var score = 0
var enemies = []
var bubble_field = preload("res://bubble_field.gd").new()
var elapsed = 0.0
var invincible = 0.0
var auto_flap = 0.0
var paused = false
var state = "play"
var flash = ""
var flash_time = 0.0
var font = ThemeDB.fallback_font
func _ready() -> void:
	reset_game()
func reset_game() -> void:
	p = Vector2(180,440)
	player_flap_time = 0.0
	player_flap_clock = 0.0
	player_running = false
	player_run_clock = 0.0
	fish.reset()
	velocity = Vector2.ZERO
	balloons = 2
	lives = 3
	score = 0
	elapsed = 0.0
	invincible = 1.5
	auto_flap = 0.0
	paused = false
	state = "play"
	flash = "POP FROM ABOVE"
	flash_time = 2.5
	bubble_field.reset()
	enemies = [{"p":Vector2(195,231),"v":Vector2.ZERO,"mode":2,"timer":0.0,"cool":0.0}, {"p":Vector2(480,338),"v":Vector2.ZERO,"mode":2,"timer":-0.4,"cool":0.0}, {"p":Vector2(765,231),"v":Vector2.ZERO,"mode":2,"timer":-0.8,"cool":0.0}]
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			reset_game()
		if event.keycode == KEY_P:
			paused = not paused
		if event.keycode == KEY_SPACE and state == "play" and not paused:
			flap()
func flap() -> void:
	velocity.y = maxf(velocity.y - (70.0 if balloons == 2 else 52.0), -210.0)
	if player_flap_time <= 0.0:
		player_flap_clock = 0.0
	player_flap_time = 0.45

func floor_y(old: Vector2, next: Vector2) -> float:
	return platform_collision.floor_y(old, next)

func solid_edges(old: Vector2, target: Vector2) -> Vector2:
	return platform_collision.solid_edges(old, target)

func lose_life() -> void:
	lives -= 1
	player_running = false
	player_run_clock = 0.0
	if lives <= 0:
		state = "over"
	else:
		p = Vector2(180,440)
		velocity = Vector2.ZERO
		balloons = 2
		invincible = 2.0
		flash = "TRY AGAIN"
		flash_time = 1.2
func _process(delta: float) -> void:
	queue_redraw()
	if paused or state != "play":
		return
	var dt = minf(delta, 0.05)
	elapsed += dt
	if player_flap_time > 0.0:
		player_flap_clock += dt
		player_flap_time = maxf(0.0, player_flap_time - dt)
	invincible = maxf(0.0, invincible - dt)
	update_fish(dt)
	flash_time = maxf(0.0, flash_time - dt)
	if fish.fish_capture == "player":
		player_running = false
		player_run_clock = 0.0
		update_enemies(dt)
		update_bubbles(dt)
		return
	var direction = 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction += 1.0
	if direction != 0.0:
		facing = direction
	velocity.x = move_toward(velocity.x, direction * 170.0, 420.0 * dt)
	velocity.y = minf(velocity.y + 250.0 * dt, 210.0)
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		auto_flap -= dt
		if auto_flap <= 0.0:
			flap()
			auto_flap = 0.16
	else:
		auto_flap = 0.0
	var old = p
	p += velocity * dt
	var attempted: Vector2 = p
	p = solid_edges(old, p)
	if p.x != attempted.x:
		velocity.x = -velocity.x * 0.25
	if p.y != attempted.y:
		velocity.y = maxf(0.0, velocity.y)
	
	p.x = wrapf(p.x, -20.0, 980.0)
	if p.y < 55.0:
		p.y = 55.0
		velocity.y = maxf(0.0, velocity.y)
	var ground = floor_y(old, p)
	player_running = ground < 999.0 and absf(velocity.x) > 5.0
	player_run_clock = player_run_clock + dt if player_running else 0.0
	if ground < 999.0:
		p.y = ground
		velocity.y = 0.0
	if p.y > 515.0:
		lose_life()
	update_enemies(dt)
	update_bubbles(dt)
	if lightning_enabled and fmod(elapsed, 12.0) > 11.55 and absf(p.x - 480.0) < 18.0 and p.y < 480.0 and invincible <= 0.0:
		hurt()
func hurt(surviving_side: float = 9.0) -> void:
	if balloons == 2:
		balloon_side = surviving_side
	balloons -= 1
	invincible = 1.4
	velocity.y = -100.0
	flash = "BALLOON LOST"
	flash_time = 1.0
	if balloons <= 0:
		lose_life()
func update_enemies(dt: float) -> void:
	for e in enemies.duplicate():
		var motion: Dictionary = enemy_motion.advance(e, dt, p, platform_collision)
		if motion.is_empty():
			enemies.erase(e)
			continue
		var ep: Vector2 = motion.p
		var ev: Vector2 = motion.v
		if fish.fish_capture != "player" and e.mode == 0 and e.cool <= 0.0:
			if p.y < ep.y - 8.0 and p.distance_to(ep + Vector2(0, -46)) < 30.0:
				e.mode = 1
				e.timer = 0.0
				ev = Vector2.ZERO
				velocity.y = -100.0
				score += 100
				flash = "POP +100"
				flash_time = 0.8
				e.cool = 0.8
			elif invincible <= 0.0 and ep.y < p.y - 8.0 and (ep.distance_to(p + Vector2(-9.0 if balloons == 2 else balloon_side, -41.0)) < 30.0 or (balloons == 2 and ep.distance_to(p + Vector2(9.0, -41.0)) < 30.0)):
				hurt(9.0 if ep.x < p.x else -9.0)
				e.cool = 0.8
				
		if fish.fish_capture != "player" and e.mode != 3 and p.distance_to(ep) < 34.0:
			var delta = p - ep
			var dist = delta.length()
			var n = delta.normalized() if dist > 0.01 else Vector2.RIGHT
			p += n * (34.0 - dist) * 0.5
			ep -= n * (34.0 - dist) * 0.5
			velocity += n * 70.0
			ev -= n * 70.0
			if e.cool <= 0.0:
				if e.mode == 1 or e.mode == 2:
					e.mode = 3
					ev = Vector2(-n.x * 65.0, -115.0)
					score += 200
					flash = "FINISHED +200"
					flash_time = 0.8
					e.cool = 0.8
		e.p = ep
		e.v = ev
	for i in range(enemies.size()):
		var a = enemies[i]
		if a.mode == 3:
			continue
		for j in range(i + 1, enemies.size()):
			var b = enemies[j]
			if b.mode == 3:
				continue
			var delta: Vector2 = b.p - a.p
			var dist = delta.length()
			if dist < 34.0:
				var n = delta.normalized() if dist > 0.01 else Vector2.RIGHT
				a.p -= n * (34.0 - dist) * 0.5
				b.p += n * (34.0 - dist) * 0.5
				a.v -= n * 55.0
				b.v += n * 55.0
	if enemies.is_empty() and fish.fish_capture == "":
		state = "clear"
func update_bubbles(dt: float) -> void:
	var collected: int = bubble_field.update(dt, elapsed, p)
	if collected > 0:
		score += 50 * collected
		flash = "BUBBLE +50"
		flash_time = 0.7
func pilot(at: Vector2, tint: Color, count: int, chute: bool, enemy_frame: int = 3) -> void:
	if chute:
		object_sprite(Vector2(1, 0), Rect2(at + Vector2(-42, -70), Vector2(84, 70)))
	else:
		for i in range(count):
			var bx = (-9.0 if i == 0 else 9.0) if count == 2 else (balloon_side if tint == Color("#6ce8e1") else 0.0)
			object_sprite(Vector2(0, 0), Rect2(at + Vector2(bx - 24, -71 if tint == Color("#6ce8e1") else -76), Vector2(48, 60)), tint)
	var art = courier_sheet if tint == Color("#6ce8e1") else enemy_sheet
	var frame = enemy_frame
	if tint == Color("#6ce8e1"):
		art = courier_run_sheet if player_running else art
		frame = int(player_run_clock * 8.0) % 4 if player_running else (int(player_flap_clock * 8.0) % 4 if player_flap_time > 0.0 else 3)
	var cell = art.get_size() / 2.0
	var source = Rect2(Vector2(float(frame % 2) * cell.x, float(floori(frame / 2.0)) * cell.y), cell)
	if tint == Color("#6ce8e1") and facing < 0.0:
		var view_scale = get_viewport_rect().size / Vector2(960, 540)
		draw_set_transform(at * view_scale, 0.0, Vector2(-view_scale.x, view_scale.y))
		draw_texture_rect_region(art, Rect2(Vector2(-32, -30), Vector2(64, 64)), source)
		draw_set_transform(Vector2.ZERO, 0.0, view_scale)
	else:
		draw_texture_rect_region(art, Rect2(at + Vector2(-32, -30), Vector2(64, 64)), source)
func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, get_viewport_rect().size / Vector2(960,540))
	draw_texture_rect(backdrop, Rect2(0, 0, 960, 540), false, Color(0.65, 0.70, 0.8))
	for r in PLATFORMS:
		var fx_cell = effects.get_size() / 2.0
		draw_texture_rect_region(effects, Rect2(r.position + Vector2(0, -6), Vector2(r.size.x, 26)), Rect2(Vector2(fx_cell.x * 0.08, fx_cell.y * 0.35), Vector2(fx_cell.x * 0.90, fx_cell.y * 0.24)))
	if lightning_enabled and fmod(elapsed,12.0) > 10.5:
		var hazard = Color("#ffdb81") if fmod(elapsed,12.0) > 11.55 else Color(1.0,0.75,0.3,0.25)
		var bolt_cell = effects.get_size() / 2.0
		draw_texture_rect_region(effects, Rect2(466, 50, 28, 445), Rect2(Vector2(bolt_cell.x * 1.32, 0), Vector2(bolt_cell.x * 0.27, bolt_cell.y * 0.9)), hazard)
	for b in bubble_field.items:
		object_sprite(Vector2(1, 1), Rect2(b - Vector2(18, 18), Vector2(36, 36)))
	for e in enemies:
		var enemy_frame: int = clampi(int((0.45 - float(e.get("flap_time", 0.0))) * 8.0), 0, 3) if e.mode == 0 and float(e.get("flap_time", 0.0)) > 0.0 else 3
		if e.mode == 2:
			pilot(e.p, Color("#ff8c77"), 0, false)
			var size = 8.0 + 40.0 * clampf(e.timer / 2.5, 0.0, 1.0)
			object_sprite(Vector2(0, 0), Rect2(e.p + Vector2(-size * 0.5, -16.0 - size * 1.25), Vector2(size, size * 1.25)), Color("#ff8c77"))
		elif e.mode == 3:
			tumble_enemy(e.p)
		else:
			pilot(e.p, Color("#ff8c77"), 1, e.mode == 1, enemy_frame)
	if invincible <= 0.0 or int(elapsed * 9.0) % 2 == 0:
		pilot(p, Color("#6ce8e1"), balloons, false)
	if fish.fish_capture == "enemy":
		pilot(fish.fish_enemy.p, Color("#ff8c77"), 0, false)
	if fish.fish_timer >= 0.0:
		var fish_frame = 0 if fish.fish_capture == "" else mini(3, int(fish.fish_hold / 0.25))
		var fish_cell = fish_sheet.get_size() / 2.0
		var fish_source = Rect2(Vector2(float(fish_frame % 2) * fish_cell.x, float(floori(fish_frame / 2.0)) * fish_cell.y), fish_cell)
		draw_texture_rect_region(fish_sheet, Rect2(fish.fish_pos() + Vector2(-70, -70), Vector2(140, 140)), fish_source)
	if fish.splash_time > 0.0:
		var splash_cell = effects.get_size() / 2.0
		var splash_x = 0.0 if fish.splash_time > 0.3 else splash_cell.x
		draw_texture_rect_region(effects, Rect2(fish.fish_x - 90, 440, 180, 100), Rect2(Vector2(splash_x, splash_cell.y), splash_cell))
	draw_rect(Rect2(0,0,960,48), Color(0.025,0.05,0.11,0.88))
	draw_string(font, Vector2(20,30), "SKY CURRENT", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#8beee1"))
	draw_string(font, Vector2(260,30), "SCORE  " + str(score), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#eefaff"))
	draw_string(font, Vector2(480,30), "LIVES  " + str(lives) + "     BALLOONS  " + str(balloons), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#eefaff"))
	draw_string(font, Vector2(18,532), "A/D or arrows: steer   SPACE: flap   W: rapid rise   P: pause   R: restart", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#d7fbff"))
	if flash_time > 0.0:
		draw_string(font, Vector2(360,75), flash, HORIZONTAL_ALIGNMENT_CENTER, 240, 18, Color("#fff4bc"))
	if paused or state != "play":
		draw_rect(Rect2(0,48,960,492), Color(0.01,0.025,0.06,0.72))
		var message = "PAUSED" if paused else ("SKY CLEAR!" if state == "clear" else "GAME OVER")
		draw_string(font, Vector2(280,260), message, HORIZONTAL_ALIGNMENT_CENTER, 400, 36, Color("#c8fff4"))
		draw_string(font, Vector2(280,295), "P to resume    •    R to restart" if paused else "R to restart", HORIZONTAL_ALIGNMENT_CENTER, 400, 18, Color("#ffffff"))
func update_fish(dt: float) -> void:
	var result: Dictionary = fish.update(dt, p, invincible, enemies)
	p = result.player_pos
	if result.lose_life:
		lose_life()
	if result.caught:
		flash = "EATEN!"
		flash_time = 1.0
func object_sprite(cell: Vector2, dest: Rect2, tint: Color = Color.WHITE) -> void:
	SPRITES.object_sprite(self, objects, cell, dest, tint)
func tumble_enemy(at: Vector2) -> void:
	SPRITES.tumble_enemy(self, enemy_sheet, at, elapsed)
