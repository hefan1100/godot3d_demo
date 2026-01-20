# scripts/unit.gd
class_name Unit
extends RefCounted  # 使用 RefCounted 而不是 Resource

var unit_id: int = 0
var unit_type: String = "warrior"
var team_id: int = 0
var level: int = 1
var experience: int = 0
var experience_to_next_level: int = 100

# 战斗属性
var max_health: float = 100.0
var current_health: float = 100.0
var damage: float = 10.0
var attack_speed: float = 1.0
var move_speed: float = 5.0
var attack_range: float = 2.0
var armor: float = 0.0

# 外观
var team_color: Color = Color.RED

# 升级和技能
var upgrades: Array = []
var abilities: Array = []

# 状态
var is_alive: bool = true
var is_moving: bool = false
var is_attacking: bool = false

# 初始化函数
func init(data: Dictionary):
	if data.has("unit_id"):
		unit_id = data["unit_id"]
	if data.has("unit_type"):
		unit_type = data["unit_type"]
	if data.has("team_id"):
		team_id = data["team_id"]
	if data.has("level"):
		level = data["level"]
	
	# 设置基础属性
	if data.has("max_health"):
		max_health = data["max_health"]
		current_health = max_health
	if data.has("damage"):
		damage = data["damage"]
	if data.has("move_speed"):
		move_speed = data["move_speed"]
	if data.has("attack_speed"):
		attack_speed = data["attack_speed"]
	if data.has("attack_range"):
		attack_range = data["attack_range"]
	if data.has("armor"):
		armor = data["armor"]
	
	# 设置颜色
	if data.has("team_color"):
		team_color = data["team_color"]
	
	# 设置升级和技能
	if data.has("upgrades"):
		upgrades = data["upgrades"]
	if data.has("abilities"):
		abilities = data["abilities"]

# 不要重写 get() 方法，而是使用自定义的获取方法
# 使用 get_property() 而不是 get() 来避免冲突
func get_property(property_name: StringName):
	# 提供属性的访问器
	match property_name:
		"unit_id":
			return unit_id
		"unit_type":
			return unit_type
		"team_id":
			return team_id
		"level":
			return level
		"max_health":
			return max_health
		"current_health":
			return current_health
		"damage":
			return damage
		"move_speed":
			return move_speed
		"attack_speed":
			return attack_speed
		"attack_range":
			return attack_range
		"armor":
			return armor
		"team_color":
			return team_color
		"upgrades":
			return upgrades
		"abilities":
			return abilities
		"is_alive":
			return is_alive
		"is_moving":
			return is_moving
		"is_attacking":
			return is_attacking
		"experience":
			return experience
		"experience_to_next_level":
			return experience_to_next_level
		_:
			return null

# 明确的getter方法
func get_team_id() -> int:
	return team_id

func get_unit_type() -> String:
	return unit_type

func get_max_health() -> float:
	return max_health

func get_current_health() -> float:
	return current_health

func get_damage() -> float:
	return damage

func get_move_speed() -> float:
	return move_speed

func get_attack_speed() -> float:
	return attack_speed

func get_attack_range() -> float:
	return attack_range

func get_level() -> int:
	return level

func get_team_color() -> Color:
	return team_color

func get_armor() -> float:
	return armor

func get_is_alive() -> bool:
	return is_alive

func get_upgrades() -> Array:
	return upgrades

func get_abilities() -> Array:
	return abilities

func get_experience() -> int:
	return experience

func get_experience_to_next_level() -> int:
	return experience_to_next_level

# 设置方法
func set_team_id(value: int):
	team_id = value

func set_unit_type(value: String):
	unit_type = value

func set_max_health(value: float):
	max_health = value

func set_current_health(value: float):
	current_health = value

func set_damage(value: float):
	damage = value

func set_move_speed(value: float):
	move_speed = value

func set_attack_speed(value: float):
	attack_speed = value

func set_attack_range(value: float):
	attack_range = value

func set_level(value: int):
	level = value

func set_team_color(value: Color):
	team_color = value

func set_armor(value: float):
	armor = value

func set_is_alive(value: bool):
	is_alive = value

# 战斗函数
func take_damage(amount: float) -> bool:
	var actual_damage = amount * (1.0 - armor / 100.0)
	current_health -= actual_damage
	
	if current_health <= 0:
		is_alive = false
		return true  # 单位死亡
	
	return false

func heal(amount: float):
	current_health = min(current_health + amount, max_health)

func gain_experience(amount: int):
	experience += amount
	while experience >= experience_to_next_level:
		experience -= experience_to_next_level
		level_up()

func level_up():
	level += 1
	experience_to_next_level = int(experience_to_next_level * 1.5)
	
	# 升级属性提升
	max_health *= 1.1
	damage *= 1.1
	move_speed *= 1.05
	attack_speed *= 1.05
	current_health = max_health  # 升级时回满血
	
	print("单位 %s 升级到等级 %d" % [unit_type, level])

func get_effective_damage() -> float:
	var multiplier = 1.0
	# 这里可以根据升级类型计算伤害加成
	for upgrade in upgrades:
		if upgrade == "weapon_upgrade":
			multiplier *= 1.2
		elif upgrade == "damage_upgrade":
			multiplier *= 1.3
	return damage * multiplier

func can_use_ability(ability_name: String) -> bool:
	for ability in abilities:
		if ability.name == ability_name and ability.is_ready():
			return true
	return false

func use_ability(ability_name: String) -> bool:
	for ability in abilities:
		if ability.name == ability_name and ability.is_ready():
			ability.use()
			return true
	return false

# 序列化/反序列化
func serialize() -> Dictionary:
	var data = {
		"unit_id": unit_id,
		"unit_type": unit_type,
		"team_id": team_id,
		"level": level,
		"experience": experience,
		"experience_to_next_level": experience_to_next_level,
		"max_health": max_health,
		"current_health": current_health,
		"damage": damage,
		"attack_speed": attack_speed,
		"move_speed": move_speed,
		"attack_range": attack_range,
		"armor": armor,
		"team_color": team_color.to_html(),
		"upgrades": upgrades.duplicate(),
		"abilities": abilities.duplicate(),
		"is_alive": is_alive,
		"is_moving": is_moving,
		"is_attacking": is_attacking
	}
	return data

func deserialize(data: Dictionary):
	if data.has("unit_id"):
		unit_id = data["unit_id"]
	if data.has("unit_type"):
		unit_type = data["unit_type"]
	if data.has("team_id"):
		team_id = data["team_id"]
	if data.has("level"):
		level = data["level"]
	if data.has("experience"):
		experience = data["experience"]
	if data.has("experience_to_next_level"):
		experience_to_next_level = data["experience_to_next_level"]
	if data.has("max_health"):
		max_health = data["max_health"]
	if data.has("current_health"):
		current_health = data["current_health"]
	if data.has("damage"):
		damage = data["damage"]
	if data.has("attack_speed"):
		attack_speed = data["attack_speed"]
	if data.has("move_speed"):
		move_speed = data["move_speed"]
	if data.has("attack_range"):
		attack_range = data["attack_range"]
	if data.has("armor"):
		armor = data["armor"]
	if data.has("team_color"):
		team_color = Color(data["team_color"])
	if data.has("upgrades"):
		upgrades = data["upgrades"]
	if data.has("abilities"):
		abilities = data["abilities"]
	if data.has("is_alive"):
		is_alive = data["is_alive"]
	if data.has("is_moving"):
		is_moving = data["is_moving"]
	if data.has("is_attacking"):
		is_attacking = data["is_attacking"]

# 使用 get_debug_string() 而不是重写 to_string()
func get_debug_string() -> String:
	return "Unit[%s:%d] Lv.%d HP:%.1f/%.1f Team:%d" % [
		unit_type, unit_id, level, current_health, max_health, team_id
	]

# 转换为字符串的简便方法
func to_string_simple() -> String:
	return get_debug_string()

# 获取简短描述
func get_description() -> String:
	return "%s (Lv.%d) - %.0f/%.0f HP" % [unit_type, level, current_health, max_health]

# 获取状态信息
func get_status_info() -> Dictionary:
	return {
		"type": unit_type,
		"id": unit_id,
		"level": level,
		"health": current_health,
		"max_health": max_health,
		"team": team_id,
		"alive": is_alive
	}

# 静态创建方法
static func create_default(unit_id: int, unit_type: String, team_id: int) -> Unit:
	var unit = Unit.new()
	var data = {
		"unit_id": unit_id,
		"unit_type": unit_type,
		"team_id": team_id,
		"level": 1,
		"max_health": 100.0,
		"damage": 10.0,
		"move_speed": 5.0,
		"attack_speed": 1.0,
		"attack_range": 2.0,
		"team_color": Color.RED if team_id == 0 else Color.BLUE
	}
	unit.init(data)
	return unit

# 根据类型创建单位
static func create_by_type(unit_id: int, unit_type: String, team_id: int, level: int = 1) -> Unit:
	var unit = Unit.new()
	
	# 根据单位类型设置基础属性
	var base_stats = get_base_stats_by_type(unit_type)
	
	var data = {
		"unit_id": unit_id,
		"unit_type": unit_type,
		"team_id": team_id,
		"level": level,
		"max_health": base_stats.health * (1.0 + (level - 1) * 0.1),
		"damage": base_stats.damage * (1.0 + (level - 1) * 0.1),
		"move_speed": base_stats.speed,
		"attack_speed": base_stats.attack_speed,
		"attack_range": base_stats.range,
		"team_color": get_team_color_by_id(team_id)
	}
	
	unit.init(data)
	return unit

# 获取队伍颜色
static func get_team_color_by_id(team_id: int) -> Color:
	match team_id:
		0: return Color.RED
		1: return Color.BLUE
		2: return Color.GREEN
		3: return Color.YELLOW
		_: return Color.WHITE

# 获取单位类型的基础属性
static func get_base_stats_by_type(unit_type: String) -> Dictionary:
	match unit_type:
		"warrior":
			return {
				"health": 100.0,
				"damage": 15.0,
				"speed": 5.0,
				"attack_speed": 1.0,
				"range": 2.0,
				"armor": 5.0
			}
		"archer":
			return {
				"health": 70.0,
				"damage": 20.0,
				"speed": 4.5,
				"attack_speed": 1.5,
				"range": 15.0,
				"armor": 2.0
			}
		"mage":
			return {
				"health": 60.0,
				"damage": 25.0,
				"speed": 4.0,
				"attack_speed": 2.0,
				"range": 10.0,
				"armor": 0.0
			}
		_:
			return {
				"health": 80.0,
				"damage": 10.0,
				"speed": 5.0,
				"attack_speed": 1.0,
				"range": 2.0,
				"armor": 0.0
			}
