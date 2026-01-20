extends Control

@onready var selected_units_panel: VBoxContainer = $SelectedUnitsPanel
@onready var unit_info_panel: PanelContainer = $UnitInfoPanel
@onready var name_label: Label = $UnitInfoPanel/VBoxContainer/NameLabel
@onready var health_label: Label = $UnitInfoPanel/VBoxContainer/HealthLabel
@onready var level_label: Label = $UnitInfoPanel/VBoxContainer/LevelLabel
@onready var abilities_panel: HBoxContainer = $AbilitiesPanel
@onready var upgrade_panel: PanelContainer = $UpgradePanel
@onready var upgrade_container: VBoxContainer = $UpgradePanel/UpgradeContainer
@onready var minimap: TextureRect = $Minimap

var selected_units: Array = []

func _ready():
	# 初始化UI状态
	update_ui()
	
	# 创建测试用的能力按钮
	create_test_ability_buttons()
	
	# 创建测试用的升级按钮
	create_test_upgrade_buttons()
	
	# 创建最小地图纹理（测试用）
	create_test_minimap()

func update_ui():
	# 初始隐藏面板
	selected_units_panel.visible = false
	unit_info_panel.visible = false
	abilities_panel.visible = false
	upgrade_panel.visible = false

func update_selected_units(units: Array):
	selected_units = units
	
	if units.is_empty():
		# 没有选中单位时隐藏所有面板
		selected_units_panel.visible = false
		unit_info_panel.visible = false
		abilities_panel.visible = false
		upgrade_panel.visible = false
		return
	
	# 显示选中单位面板
	selected_units_panel.visible = true
	
	# 清除面板内容
	clear_panel_children(selected_units_panel)
	
	# 为每个选中单位添加显示
	for i in range(min(units.size(), 10)):  # 最多显示10个单位
		var unit = units[i]
		if is_instance_valid(unit):
			var unit_display = create_unit_display(unit, i + 1)
			selected_units_panel.add_child(unit_display)
	
	# 显示第一个单位的详细信息
	if units.size() > 0:
		update_unit_info(units[0])
		unit_info_panel.visible = true
		
		# 如果有选中单位，显示能力面板
		abilities_panel.visible = true
		
		# 显示升级面板
		upgrade_panel.visible = true

func clear_panel_children(panel: Control):
	for child in panel.get_children():
		child.queue_free()

func create_unit_display(unit, index: int) -> HBoxContainer:
	var container = HBoxContainer.new()
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	# 序号标签
	var index_label = Label.new()
	index_label.text = str(index) + "."
	index_label.custom_minimum_size.x = 30
	container.add_child(index_label)
	
	# 单位类型标签
	var type_label = Label.new()
	if unit.has_method("get_unit_type"):
		type_label.text = str(unit.call("get_unit_type"))
	else:
		type_label.text = "Unit"
	type_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_child(type_label)
	
	# 血量条
	var health_progress = ProgressBar.new()
	health_progress.custom_minimum_size.x = 80
	
	if unit.has_method("get_health"):
		var health_data = unit.call("get_health")
		if health_data is Array and health_data.size() >= 2:
			var current_health = health_data[0]
			var max_health = health_data[1]
			health_progress.max_value = max_health
			health_progress.value = current_health
			
			# 根据血量百分比设置颜色
			var health_percent = current_health / max_health
			if health_percent > 0.7:
				health_progress.add_theme_color_override("font_color", Color.GREEN)
			elif health_percent > 0.3:
				health_progress.add_theme_color_override("font_color", Color.YELLOW)
			else:
				health_progress.add_theme_color_override("font_color", Color.RED)
	
	container.add_child(health_progress)
	
	return container

func update_unit_info(unit):
	if not is_instance_valid(unit):
		return
	
	# 更新单位名称
	if unit.has_method("get_unit_type"):
		name_label.text = "单位: " + str(unit.call("get_unit_type"))
	else:
		name_label.text = "单位: 未知"
	
	# 更新血量信息
	if unit.has_method("get_health"):
		var health_data = unit.call("get_health")
		if health_data is Array and health_data.size() >= 2:
			var current_health = health_data[0]
			var max_health = health_data[1]
			health_label.text = "生命: %d/%d" % [current_health, max_health]
		else:
			health_label.text = "生命: --/--"
	else:
		health_label.text = "生命: --/--"
	
	# 更新等级信息
	if unit.has_method("get_level"):
		var level = unit.call("get_level")
		level_label.text = "等级: %d" % level
	else:
		level_label.text = "等级: --"

func create_test_ability_buttons():
	# 清除旧按钮
	for child in abilities_panel.get_children():
		child.queue_free()
	
	# 创建测试用的技能按钮
	var abilities = ["冲锋", "嘲讽", "治疗", "狂暴"]
	
	for ability_name in abilities:
		var button = Button.new()
		button.text = ability_name
		button.custom_minimum_size = Vector2(80, 40)
		button.pressed.connect(_on_ability_button_pressed.bind(ability_name))
		
		# 添加冷却时间显示
		var cooldown_label = Label.new()
		cooldown_label.name = "CooldownLabel"
		cooldown_label.text = ""
		cooldown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cooldown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		button.add_child(cooldown_label)
		
		abilities_panel.add_child(button)

func create_test_upgrade_buttons():
	# 清除旧按钮
	for child in upgrade_container.get_children():
		child.queue_free()
	
	# 创建测试用的升级按钮
	var upgrades = ["精英升级", "武器升级", "装甲升级", "技能升级"]
	
	for upgrade_name in upgrades:
		var button = Button.new()
		button.text = upgrade_name
		button.custom_minimum_size = Vector2(120, 40)
		button.pressed.connect(_on_upgrade_button_pressed.bind(upgrade_name))
		upgrade_container.add_child(button)

func create_test_minimap():
	# 创建测试用的最小地图纹理
	var image = Image.create(256, 256, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.1, 0.1, 0.2, 0.8))  # 深蓝色背景
	
	# 绘制网格
	for x in range(0, 256, 32):
		for y in range(0, 256, 32):
			if (x / 32 + y / 32) % 2 == 0:
				for i in range(32):
					for j in range(32):
						image.set_pixel(x + i, y + j, Color(0.2, 0.2, 0.3, 0.8))
	
	var texture = ImageTexture.create_from_image(image)
	minimap.texture = texture

func _on_ability_button_pressed(ability_name: String):
	print("使用技能: ", ability_name)
	
	# 通知主游戏脚本
	var main_game = get_parent().get_parent()
	if main_game and main_game.has_method("command_ability_by_name"):
		main_game.call("command_ability_by_name", ability_name)

func _on_upgrade_button_pressed(upgrade_name: String):
	print("升级: ", upgrade_name)
	
	# 通知主游戏脚本
	var main_game = get_parent().get_parent()
	if main_game and main_game.has_method("upgrade_selected_units"):
		main_game.call("upgrade_selected_units", upgrade_name)

func _process(delta):
	# 更新技能冷却时间显示
	update_ability_cooldowns()
	
	# 更新单位信息（如果只有一个单位选中）
	if selected_units.size() == 1:
		update_unit_info(selected_units[0])

func update_ability_cooldowns():
	for button in abilities_panel.get_children():
		var cooldown_label = button.get_node("CooldownLabel")
		if cooldown_label:
			# 这里应该根据实际技能冷却时间来更新
			# 暂时显示随机冷却时间作为示例
			if randi() % 100 == 0:  # 1%的几率更新
				var remaining = randi() % 10
				if remaining > 0:
					cooldown_label.text = str(remaining)
					cooldown_label.visible = true
					button.disabled = true
				else:
					cooldown_label.text = ""
					cooldown_label.visible = false
					button.disabled = false

# 添加主游戏脚本需要的方法到 main_game.gd

# 在 main_game.gd 中添加这个方法：
func command_ability_by_name(ability_name: String):
	for unit in selected_units:
		if is_instance_valid(unit) and unit.has_method("use_ability"):
			unit.call("use_ability", ability_name)
