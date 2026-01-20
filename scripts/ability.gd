class_name Ability

var name: String
var description: String
var cooldown: float
var current_cooldown: float = 0.0
var is_active: bool = false
var duration: float = 0.0
var active_time: float = 0.0

# 效果属性
var damage_multiplier: float = 1.0
var range_multiplier: float = 1.0
var speed_multiplier: float = 1.0

func init(config: Dictionary, ability_name: String):
	name = ability_name
	description = config.get("description", "")
	cooldown = config.get("cooldown", 10.0)
	duration = config.get("duration", 0.0)
	damage_multiplier = config.get("damage_multiplier", 1.0)
	range_multiplier = config.get("range_multiplier", 1.0)
	speed_multiplier = config.get("speed_multiplier", 1.0)

func update(delta: float):
	if current_cooldown > 0:
		current_cooldown = max(0, current_cooldown - delta)
	
	if is_active and duration > 0:
		active_time += delta
		if active_time >= duration:
			deactivate()

func is_ready() -> bool:
	return current_cooldown <= 0 and not is_active

func use():
	if is_ready():
		is_active = true
		active_time = 0.0
		current_cooldown = cooldown
		return true
	return false

func deactivate():
	is_active = false
	active_time = 0.0

func get_remaining_cooldown() -> float:
	return current_cooldown

func get_remaining_duration() -> float:
	if is_active and duration > 0:
		return duration - active_time
	return 0.0
