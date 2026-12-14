extends RefCounted
## Pure session rules: no input polling, random source, UI, or persistent writes.
signal changed(phase: int)
signal catch_awarded(total: int)
enum Phase { IDLE, WAITING, BITE, CAUGHT, ESCAPED, FIGHT }
const DEFAULT_WAIT := 2.2
const DEFAULT_WINDOW := 1.65
var phase: Phase = Phase.IDLE
var fish_count := 0
var remaining := 0.0
var bite_window := DEFAULT_WINDOW

func interact(in_range: bool, wait_seconds: float = DEFAULT_WAIT, window_seconds: float = DEFAULT_WINDOW) -> bool:
	if not in_range:
		return false
	match phase:
		Phase.IDLE, Phase.CAUGHT, Phase.ESCAPED:
			bite_window = clampf(window_seconds, 0.5, 5.0)
			remaining = clampf(wait_seconds, 0.5, 8.0)
			_change(Phase.WAITING)
		Phase.WAITING:
			_finish(Phase.ESCAPED)
		Phase.BITE:
			_change(Phase.FIGHT)
	return true

func resolve_fight(won: bool) -> void:
	if phase != Phase.FIGHT:
		return
	if won:
		fish_count += 1
		_finish(Phase.CAUGHT)
		catch_awarded.emit(fish_count)
	else:
		_finish(Phase.ESCAPED)

func advance(delta: float, in_range: bool) -> void:
	if not in_range:
		cancel()
		return
	if phase != Phase.WAITING and phase != Phase.BITE:
		return
	remaining -= maxf(0.0, delta)
	if phase == Phase.WAITING and remaining <= 0.000001:
		remaining = bite_window + minf(0.0, remaining)
		_change(Phase.BITE)
	if phase == Phase.BITE and remaining <= 0.000001:
		_finish(Phase.ESCAPED)

func cancel() -> void:
	if phase != Phase.IDLE:
		_finish(Phase.IDLE)

func _finish(next: Phase) -> void:
	remaining = 0.0
	_change(next)

func _change(next: Phase) -> void:
	phase = next
	changed.emit(phase)
