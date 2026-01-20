extends Node

signal unit_spawned(unit)

var unit_configs: Dictionary = {}
var teams: Dictionary = {}
var units_by_id: Dictionary = {}
var next_unit_id: int = 0

func _ready():
	load_configs()

func load_configs():
	# 如果配置文件存在则加载，否则使用默认配置
	var config_file = FileAccess.open("res://configs/unit_configs.json", FileAccess.READ)
	if config_file:
		var json = JSON.new()
		var error = json.parse(config_file.get_as_text())
		if error == OK:
			var data = json.get_data()
			unit_configs = data.get("unit_types", {})
		else:
			print("Error parsing config file: ", error)
			create_default_configs()
		config_file.close()
	else:
		print("Config file not found, using default configs")
		create_default_configs()
	
	print("Loaded unit types: ", unit_configs.keys())

func create_default_configs():
	unit_configs = {
		"warrior": {
			"name": "战士",
			"description": "基础近战单位",
			"base_health": 100,
			"base_damage": 15,
			"attack_speed": 1.0,
			"move_speed": 5.0,
			"attack_range": 2.0,
			"color": "#FF0000",
			"scale": 1.0,
			"collision_radius": 0.5,
			"collision_height": 1.8
		},
		"archer": {
			"name": "弓箭手",
			"description": "远程攻击单位",
			"base_health": 70,
			"base_damage": 20,
			"attack_speed": 1.5,
			"move_speed": 4.5,
			"attack_range": 15.0,
			"color": "#00FF00",
			"scale": 0.9,
			"collision_radius": 0.4,
			"collision_height": 1.7
		},
		"mage": {
			"name": "法师",
			"description": "魔法攻击单位",
			"base_health": 60,
			"base_damage": 25,
			"attack_speed": 2.0,
			"move_speed": 4.0,
			"attack_range": 10.0,
			"color": "#0000FF",
			"scale": 0.9,
			"collision_radius": 0.4,
			"collision_height": 1.7
		}
	}

func create_unit(unit_type: String, position: Vector3, team_id: int, level: int = 1):
	if not unit_configs.has(unit_type):
		print("Unknown unit type: ", unit_type)
		return null
	
	var config = unit_configs[unit_type].duplicate(true)
	
	# 加载单位场景
	var unit_scene = preload("res://scenes/unit_base.tscn").instantiate()
	
	# 设置单位数据
	var unit_data = {
		"unit_id": next_unit_id,
		"unit_type": unit_type,
		"team_id": team_id,
		"level": level,
		"max_health": config.get("base_health", 100) * (1.0 + (level - 1) * 0.1),
		"damage": config.get("base_damage", 10) * (1.0 + (level - 1) * 0.1),
		"move_speed": config.get("move_speed", 5.0),
		"attack_speed": config.get("attack_speed", 1.0),
		"attack_range": config.get("attack_range", 2.0)
	}
	
	# 设置队伍颜色
	var team_color: Color
	match team_id:
		0: team_color = Color.RED
		1: team_color = Color.BLUE
		2: team_color = Color.GREEN
		3: team_color = Color.YELLOW
		_: team_color = Color.WHITE
	
	unit_data["team_color"] = team_color
	
	next_unit_id += 1
	
	# 先设置位置，再添加到场景树
	unit_scene.position = position  # 使用 position 而不是 global_position
	
	# 添加到场景
	get_parent().add_child(unit_scene)
	
	# 现在可以初始化单位
	if unit_scene.has_method("init"):
		unit_scene.call("init", unit_data, config)
	
	# 设置单位名称
	unit_scene.name = "%s_%s_%d" % [unit_type, "Team" if team_id == 0 else "Enemy", unit_data["unit_id"]]
	
	# 注册到管理器
	if not teams.has(team_id):
		teams[team_id] = []
	teams[team_id].append(unit_scene)
	units_by_id[unit_data["unit_id"]] = unit_scene
	
	emit_signal("unit_spawned", unit_scene)
	
	print("创建单位: %s (ID: %d, 队伍: %d, 位置: %s)" % [
		unit_type, unit_data["unit_id"], team_id, str(position)
	])
	
	return unit_scene

func remove_unit(unit):
	if not unit:
		return
		
	# 获取队伍ID
	var team_id = -1
	if unit.has_method("get_team_id"):
		team_id = unit.call("get_team_id")
	
	# 从队伍中移除
	if team_id != -1 and teams.has(team_id):
		teams[team_id].erase(unit)
	
	# 从字典中移除
	for unit_id in units_by_id.keys():
		if units_by_id[unit_id] == unit:
			units_by_id.erase(unit_id)
			break
	
	# 安全地删除单位
	if is_instance_valid(unit):
		unit.queue_free()

func get_units_in_radius(position: Vector3, radius: float, exclude_team: int = -1) -> Array:
	var units_in_range = []
	
	for team_id in teams:
		if team_id == exclude_team:
			continue
			
		for unit in teams[team_id]:
			if is_instance_valid(unit) and unit.global_position.distance_to(position) <= radius:
				units_in_range.append(unit)
	
	return units_in_range

func get_units_by_team(team_id: int) -> Array:
	if teams.has(team_id):
		return teams[team_id].duplicate()
	return []

func get_unit_by_id(unit_id: int):
	return units_by_id.get(unit_id)

func get_all_units() -> Array:
	var all_units = []
	for team_id in teams:
		for unit in teams[team_id]:
			if is_instance_valid(unit):
				all_units.append(unit)
	return all_units

func clear_all_units():
	for team_id in teams:
		for unit in teams[team_id]:
			if is_instance_valid(unit):
				unit.queue_free()
	teams.clear()
	units_by_id.clear()
	next_unit_id = 0
	print("清除所有单位")

func upgrade_unit(unit_id: int, upgrade_type: String) -> bool:
	if not units_by_id.has(unit_id):
		return false
	
	var unit = units_by_id[unit_id]
	if not is_instance_valid(unit):
		return false
	
	if unit.has_method("add_upgrade"):
		unit.call("add_upgrade", upgrade_type)
		return true
	
	return false

func heal_unit(unit_id: int, amount: float) -> bool:
	if not units_by_id.has(unit_id):
		return false
	
	var unit = units_by_id[unit_id]
	if not is_instance_valid(unit):
		return false
	
	if unit.has_method("heal"):
		unit.call("heal", amount)
		return true
	
	return false

func get_unit_stats(unit_id: int) -> Dictionary:
	if not units_by_id.has(unit_id):
		return {}
	
	var unit = units_by_id[unit_id]
	if not is_instance_valid(unit):
		return {}
	
	var stats = {
		"type": unit.get_unit_type() if unit.has_method("get_unit_type") else "unknown",
		"team": unit.get_team_id() if unit.has_method("get_team_id") else -1,
		"level": unit.get_level() if unit.has_method("get_level") else 1
	}
	
	if unit.has_method("get_health"):
		var health = unit.call("get_health")
		if health is Array and health.size() >= 2:
			stats["health"] = health[0]
			stats["max_health"] = health[1]
	
	return stats

func get_team_stats(team_id: int) -> Dictionary:
	if not teams.has(team_id):
		return {"count": 0, "alive": 0, "total_health": 0}
	
	var count = 0
	var alive = 0
	var total_health = 0.0
	
	for unit in teams[team_id]:
		if is_instance_valid(unit):
			count += 1
			if unit.has_method("get_health"):
				var health = unit.call("get_health")
				if health is Array and health.size() >= 2:
					if health[0] > 0:
						alive += 1
						total_health += health[0]
	
	return {
		"count": count,
		"alive": alive,
		"total_health": total_health
	}

func save_game():
	var save_data = []
	
	for unit_id in units_by_id:
		var unit = units_by_id[unit_id]
		if is_instance_valid(unit) and unit.has_method("serialize"):
			var data = unit.call("serialize")
			data["unit_id"] = unit_id
			save_data.append(data)
	
	return save_data

func load_game(data: Array):
	clear_all_units()
	
	for unit_data in data:
		if unit_data.has("unit_type") and unit_data.has("position") and unit_data.has("team_id"):
			var unit = create_unit(
				unit_data["unit_type"],
				unit_data["position"],
				unit_data["team_id"],
				unit_data.get("level", 1)
			)
			
			if unit and unit.has_method("deserialize"):
				unit.call("deserialize", unit_data)
