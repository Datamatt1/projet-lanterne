extends RefCounted
enum State { IDLE, FIGHT, WON, LOST }
const LOW := .34
const HIGH := .66
const STEP := 1.0 / 120.0
const TARGET := 6.0
const TIMEOUT := 17.0
const DANGER_LIMIT := .85
var state := State.IDLE
var tension := .5
var progress := 0.0
var danger := 0.0
var time := 0.0
var carry := 0.0
var phase := 0.0
var streak := 0.0

func begin(variation: int = 0) -> bool:
	if state == State.FIGHT:
		return false
	state = State.FIGHT
	tension = .5
	progress = 0.0
	time = 0.0
	danger = 0.0
	carry = 0.0
	streak = 0.0
	phase = float(posmod(variation, 32)) * .2
	return true

func cancel() -> void:
	if state == State.FIGHT:
		state = State.LOST

func target_middle() -> float:
	var strain := smoothstep(TARGET * .50, TARGET * .83, progress)
	return .5 + sin(time * (1.04 + .36 * strain) + phase) * (.018 + .026 * strain)

func low() -> float:
	return target_middle() - .16

func high() -> float:
	return target_middle() + .16

func guidance() -> String:
	if tension < target_middle() - .07:
		return "MAINTIENS F"
	if tension > target_middle() + .07:
		return "RELACHE F"
	return "FIL STABLE"

func _surge_phase() -> float:
	return fposmod(time + phase * .68, 3.2)

func surge_warning() -> bool:
	var beat := _surge_phase()
	return beat >= 1.55 and beat < 2.03

func surge_strength() -> float:
	var beat := clampf((_surge_phase() - 2.03) / .64, 0., 1.)
	return (.115 + .042 * smoothstep(3.1, 5.2, progress)) * sin(PI * beat)

func _tick(held: bool) -> void:
	time += STEP
	var pull := .06 * sin(time * 2.4 + phase) + .035 * sin(time * 4.1 + phase * .4) + surge_strength()
	tension = clampf(tension + ((.22 if held else -.29) + pull) * STEP, 0.0, 1.0)
	var safe_zone := tension >= low() and tension <= high()
	var poised := absf(tension - target_middle()) < .079
	streak = clampf(streak + (STEP if poised else -STEP * 2.0), 0.0, 1.35)
	var tailwind := .25 * smoothstep(.5, 1.25, streak)
	progress = clampf(progress + (1.0 + tailwind if safe_zone else -.32) * STEP, 0.0, TARGET)
	var critical := tension < .15 or tension > .85
	danger = clampf(danger + (1.0 if critical else -1.7) * STEP, 0.0, DANGER_LIMIT)
	if danger >= DANGER_LIMIT or time >= TIMEOUT:
		state = State.LOST
	elif progress >= TARGET:
		state = State.WON

func advance(delta: float, held: bool) -> int:
	if state != State.FIGHT or not is_finite(delta) or delta <= 0.0:
		return state
	carry += minf(delta, .25)
	while carry >= STEP and state == State.FIGHT:
		carry -= STEP
		_tick(held)
	return state