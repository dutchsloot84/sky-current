extends RefCounted
func advance(e: Dictionary, dt: float, p: Vector2, collision) -> Dictionary:
	var ep: Vector2 = e.p
	var ev: Vector2 = e.v
	var old_ep = ep
	e.cool = maxf(0.0, e.cool - dt)
	e.flap_time = maxf(0.0, e.get("flap_time", 0.0) - dt)
	if e.mode == 0:
		ev.x = move_toward(ev.x, signf(p.x - ep.x) * 75.0, 100.0 * dt)
		ev.y = minf(ev.y + 135.0 * dt, 130.0)
		e.timer -= dt
		if e.timer <= 0.0 and ep.y > clampf(p.y - 35.0, 105.0, 360.0) and ev.y > -20.0:
			ev.y = -105.0
			e.flap_time = 0.45
			e.timer = 0.7 + randf() * 0.4
		ep += ev * dt
		var attempted_ep: Vector2 = ep
		ep = collision.solid_edges(old_ep, ep)
		if ep.x != attempted_ep.x:
			ev.x = -ev.x * 0.25
		if ep.y != attempted_ep.y:
			ev.y = maxf(0.0, ev.y)
		
		ep.x = wrapf(ep.x, -20.0, 980.0)
		if ep.y < 75.0:
			ep.y = 75.0
			ev.y = maxf(ev.y, 0.0)
		var landing_y = collision.floor_y(old_ep, ep)
		if landing_y < 999.0:
			ep.y = landing_y
			ev.y = -100.0
	elif e.mode == 1:
		ep.y += 58.0 * dt
		var landing_y = collision.floor_y(old_ep, ep)
		if landing_y < 999.0:
			ep.y = landing_y
			ev = Vector2.ZERO
			e.mode = 2
			e.timer = 0.0
		elif ep.y > 600.0:
			return {}
	elif e.mode == 2:
		e.timer += dt
		if e.timer >= 2.5:
			e.mode = 0
			e.timer = 0.8
			e.cool = 0.6
			ev.y = -120.0
			e.flap_time = 0.45
	else:
		ev.y += 260.0 * dt
		ep += ev * dt
		if ep.y > 600.0:
			return {}
	return {"p": ep, "v": ev}
