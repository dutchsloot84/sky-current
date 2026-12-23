extends RefCounted
var fish_timer = -1.0
var fish_cooldown = 0.0
var fish_x = 480.0
var fish_capture = ""
var fish_hold = 0.0
var fish_start = 0.0
var fish_enemy = null
var splash_time = 0.0

func reset() -> void:
	fish_timer = -1.0
	fish_cooldown = 0.0
	fish_capture = ""
	fish_hold = 0.0
	fish_enemy = null
	splash_time = 0.0
func fish_pos() -> Vector2:
	return Vector2(fish_x, 536.0 - 115.0 * sin(PI * fish_timer / 1.25)) if fish_timer >= 0.0 else Vector2(fish_x, 600.0)
func update(dt: float, player_pos: Vector2, invincible: float, enemies: Array) -> Dictionary:
	var result = {"player_pos": player_pos, "lose_life": false, "caught": false}
	fish_cooldown = maxf(0.0, fish_cooldown - dt)
	splash_time = maxf(0.0, splash_time - dt)
	if fish_capture != "":
		fish_hold += dt
		if fish_hold > 0.45:
			fish_timer = lerpf(fish_start, 1.25, clampf((fish_hold - 0.45) / 0.65, 0.0, 1.0))
		var victim_pos = fish_pos() + Vector2(0, -40.0 + minf(fish_hold * 60.0, 30.0))
		if fish_capture == "player":
			result.player_pos = victim_pos
		else:
			fish_enemy.p = victim_pos
		if fish_hold >= 1.1:
			result.lose_life = fish_capture == "player"
			fish_capture = ""
			fish_enemy = null
			fish_timer = -1.0
			splash_time = 0.6
			fish_cooldown = 2.5
		return result
	if fish_timer >= 0.0:
		fish_timer += dt
		if fish_timer > 1.25:
			fish_timer = -1.0
			splash_time = 0.6
		else:
			if player_pos.distance_to(fish_pos()) < 30.0 and invincible <= 0.0:
				fish_capture = "player"
			else:
				for e in enemies.duplicate():
					var ep: Vector2 = e.p
					if e.mode != 3 and ep.distance_to(fish_pos()) < 30.0:
						fish_capture = "enemy"
						fish_enemy = e
						enemies.erase(e)
						break
			if fish_capture != "":
				fish_start = fish_timer
				fish_hold = 0.0
				result.caught = true
		return result
	if fish_cooldown > 0.0:
		return result
	var target_x = -1.0
	if player_pos.y > 420.0 and player_pos.x > 230.0 and player_pos.x < 730.0 and invincible <= 0.0:
		target_x = player_pos.x
	else:
		for e in enemies:
			var ep: Vector2 = e.p
			if e.mode != 3 and ep.y > 420.0 and ep.x > 230.0 and ep.x < 730.0:
				target_x = ep.x
				break
	if target_x >= 0.0:
		fish_x = target_x
		fish_timer = 0.0
		fish_cooldown = 2.5
	return result
