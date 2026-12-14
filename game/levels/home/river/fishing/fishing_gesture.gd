extends RefCounted
## Pure choreography for the fishing props and silhouette. Timings are wall-clock seconds.
const CAST_LENGTH := .80
const REEL_LENGTH := 1.08
var launch := CAST_LENGTH
var reel := REEL_LENGTH
var reeling := false

func start_cast() -> void:
	launch = 0.0
	reel = REEL_LENGTH
	reeling = false

func start_reel() -> void:
	reel = 0.0
	reeling = true
	launch = CAST_LENGTH

func advance(delta: float) -> bool:
	launch = minf(CAST_LENGTH, launch + delta)
	if not reeling:
		return false
	reel = minf(REEL_LENGTH, reel + delta)
	if reel < REEL_LENGTH:
		return false
	reeling = false
	return true

func clear() -> void:
	launch = CAST_LENGTH
	reel = REEL_LENGTH
	reeling = false

func cast_sample(grip: Vector3, direction: Vector3, landing: Vector3) -> Dictionary:
	var t := launch / CAST_LENGTH
	var wind := sin(PI * clampf(t / .49, 0.0, 1.0))
	var flick := sin(PI * clampf((t - .39) / .32, 0.0, 1.0))
	var angle := lerpf(1.13, .48, smoothstep(.34, .71, t)) + wind * .75 - flick * .25
	var rod := (direction * cos(angle) + Vector3.UP * sin(angle)).normalized()
	var tip := grip + rod * 1.35
	var fly := clampf((t - .42) / .58, 0.0, 1.0)
	var bob := tip if t < .42 else (grip + direction * .27 + Vector3.UP * 1.18).lerp(landing, fly) + Vector3.UP * 1.04 * sin(PI * fly)
	return {"rod": rod, "bob": bob, "wind": wind, "flick": flick, "airborne": fly < 1.0}

func reel_sample(grip: Vector3, direction: Vector3, landing: Vector3) -> Dictionary:
	var t := reel / REEL_LENGTH
	var pull := .17 + .54 * sin(t * PI) + .36 * smoothstep(.46, 1.0, t)
	var rod := (direction * cos(pull) + Vector3.UP * sin(pull)).normalized()
	var travel := smoothstep(.07, .96, t)
	var bob := landing.lerp(grip + direction * .18, travel) + Vector3.UP * (.92 * sin(PI * travel))
	return {"rod": rod, "bob": bob, "fish": t > .17 and t < .96, "travel": travel}
