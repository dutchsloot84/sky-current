extends RefCounted

# Owns the floating score pickups; the arena handles score and feedback.
var items: Array[Vector2] = []

func reset() -> void:
	items.clear()

func update(dt: float, elapsed: float, player_position: Vector2) -> int:
	if items.size() < 3 and fmod(elapsed, 4.0) < dt:
		items.append(Vector2(randf_range(260.0, 700.0), 505.0))
	var collected := 0
	for i in range(items.size() - 1, -1, -1):
		var b: Vector2 = items[i]
		b.y -= 24.0 * dt
		items[i] = b
		if b.distance_to(player_position) < 22.0:
			items.remove_at(i)
			collected += 1
		elif b.y < 70.0:
			items.remove_at(i)
	return collected
