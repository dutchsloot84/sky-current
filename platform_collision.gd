extends RefCounted

# Body-only platform collision; balloon sprites remain nonblocking.
var platforms: Array

func _init(p_platforms: Array) -> void:
	platforms = p_platforms

func floor_y(old: Vector2, next: Vector2) -> float:
	for r in platforms:
		if next.y >= old.y and old.y+14 <= r.position.y and next.y+14 >= r.position.y and next.x > r.position.x-12 and next.x < r.end.x+12:
			return r.position.y-14
	return 999.0
func solid_edges(old: Vector2, target: Vector2) -> Vector2:
	var result := target
	for r in platforms:
		if old.y + 14.0 > r.position.y and old.y - 14.0 < r.end.y:
			if old.x + 12.0 <= r.position.x and result.x + 12.0 >= r.position.x:
				result.x = r.position.x - 12.0
			elif old.x - 12.0 >= r.end.x and result.x - 12.0 <= r.end.x:
				result.x = r.end.x + 12.0
		if result.x + 12.0 > r.position.x and result.x - 12.0 < r.end.x:
			if old.y - 14.0 >= r.end.y and result.y - 14.0 <= r.end.y:
				result.y = r.end.y + 14.0
	return result
