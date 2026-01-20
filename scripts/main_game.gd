extends Node3D

@onready var camera = $CameraRig/Camera3D
@onready var camera_rig = $CameraRig
@onready var selection_box = $UI/GameUI/SelectionBox

var unit_scene = preload("res://scenes/unit_base.tscn")
var selected_units: Array = []
var is_selecting: bool = false
var selection_start: Vector2 = Vector2.ZERO

# 相机控制变量
var camera_target_height: float = 30.0
var camera_move_speed: float = 20.0

func _ready():
	print("=== 3D军团战争游戏初始化 ===")
	print("")
	print("🎮 队伍颜色区分:")
	print("   🔵 蓝色胶囊体 - 玩家队伍 (左侧)")
	print("   🔴 红色立方体 - 敌人队伍 (右侧)")
	print("")
	print("🎮 控制说明:")
	print("   WASD - 移动相机")
	print("   Q/E - 升高/降低相机")
	print("   鼠标左键拖拽 - 框选蓝色玩家单位")
	print("   鼠标右键 - 命令选中单位移动")
	print("   F1 - 显示调试信息")
	print("   F2 - 创建新的蓝色玩家单位")
	print("   F3 - 重置所有单位位置")
	print("   F5 - 切换相机跟随模式")
	print("")
	print("======================================")
	
	# 确保地面有碰撞
	ensure_ground_collision()
	
	# 创建测试单位
	create_test_units()
	
	print("✅ 游戏初始化完成！")
	print("   左侧蓝色单位为您控制的部队")
	print("   右侧红色单位为敌人部队")

func ensure_ground_collision():
	# 检查地面是否有碰撞形状
	var ground = get_node_or_null("Ground")
	if not ground:
		print("❌ 错误：找不到Ground节点")
		return
	
	var collision_shape = ground.get_node_or_null("CollisionShape3D")
	if not collision_shape:
		print("⚠️ 警告：地面没有碰撞形状，正在添加...")
		
		# 创建碰撞形状
		collision_shape = CollisionShape3D.new()
		collision_shape.name = "CollisionShape3D"
		
		# 创建盒子形状（覆盖整个地面）
		var shape = BoxShape3D.new()
		shape.size = Vector3(100, 0.1, 100)  # 100x100的地面
		
		collision_shape.shape = shape
		ground.add_child(collision_shape)
		
		# 将地面添加到碰撞体组
		ground.add_to_group("ground_collider")
		
		print("✅ 地面碰撞形状添加完成")
	else:
		print("✅ 地面已有碰撞形状")

func create_test_units():
	print("🤖 创建测试单位...")
	
	# 创建蓝色单位（玩家队伍 - 左侧）
	var player_positions = [
		Vector3(-8, 1, -4),
		Vector3(-6, 1, 0),
		Vector3(-8, 1, 4),
		Vector3(-10, 1, -2),
		Vector3(-10, 1, 2)
	]
	
	var player_types = ["warrior", "warrior", "archer", "mage", "warrior"]
	
	for i in range(5):
		var unit = create_unit_at_position(player_positions[i], 0, player_types[i])
		if unit:
			unit.name = "玩家_" + player_types[i] + "_" + str(i + 1)
	
	# 创建红色单位（敌人队伍 - 右侧）
	var enemy_positions = [
		Vector3(8, 1, -4),
		Vector3(6, 1, 0),
		Vector3(8, 1, 4),
		Vector3(10, 1, -2),
		Vector3(10, 1, 2)
	]
	
	var enemy_types = ["warrior", "warrior", "archer", "mage", "warrior"]
	
	for i in range(5):
		var unit = create_unit_at_position(enemy_positions[i], 1, enemy_types[i])
		if unit:
			unit.name = "敌人_" + enemy_types[i] + "_" + str(i + 1)
	print("✅ 单位创建完成：5个🔵蓝色玩家单位，5个🔴红色敌人单位")
	print("   单位会自动寻找并攻击敌方单位")
func update_battle_stats(attacker_team: int, damage: float, target_team: int):
	battle_stats["total_damage_dealt"] += damage
	battle_stats["total_damage_taken"] += damage
func create_unit_at_position(position: Vector3, team_id: int, unit_type: String):
	var unit = unit_scene.instantiate()
	unit.position = position
	add_child(unit)
	
	# 根据队伍和单位类型设置不同的属性
	var base_health = 100.0
	var base_damage = 15.0
	var attack_range = 2.0
	var attack_speed = 1.0
	
	match unit_type:
		"warrior":
			base_health = 120.0
			base_damage = 18.0
			attack_range = 2.0
			attack_speed = 1.0
		"archer":
			base_health = 80.0
			base_damage = 25.0
			attack_range = 15.0  # 远程单位
			attack_speed = 0.8
		"mage":
			base_health = 70.0
			base_damage = 30.0
			attack_range = 10.0
			attack_speed = 1.5
	
	# 敌人单位属性调整
	if team_id == 1:
		base_health *= 0.8  # 敌人血量少一些
		base_damage *= 0.9  # 敌人伤害低一些
	
	# 单位数据
	var unit_data = {
		"unit_type": unit_type,
		"team_id": team_id,
		"max_health": base_health,
		"damage": base_damage,
		"move_speed": 5.0,
		"attack_range": attack_range,
		"attack_speed": attack_speed
	}
	
	# 单位配置
	var config = {
		"base_health": base_health,
		"base_damage": base_damage,
		"move_speed": 5.0,
		"attack_speed": attack_speed,
		"attack_range": attack_range,
		"collision_radius": 0.5,
		"collision_height": 1.8,
		"scale": 1.0
	}
	
	# 初始化单位
	if unit.has_method("init"):
		unit.call("init", unit_data, config)
	
	return unit

func _process(delta):
	# 相机控制
	handle_camera_movement(delta)
	
	# 选择框更新
	if is_selecting:
		update_selection_box()
	
	# 平滑相机高度
	smooth_camera_height(delta)

func _input(event):
	# 鼠标左键开始选择
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			start_selection(event.position)
		else:
			end_selection(event.position)
	
	# 鼠标右键命令移动
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if not selected_units.is_empty():
			command_move_to_mouse(event.position)
	
	# 鼠标滚轮缩放
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_target_height = max(10, camera_target_height - 3)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_target_height = min(50, camera_target_height + 3)
	
	# 键盘调试功能
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_F1:
				print_debug_info()
			KEY_F2:
				create_test_unit_at_camera()
			KEY_F3:
				reset_unit_positions()
			KEY_F4:
				toggle_all_unit_debug()
			KEY_F5:
				toggle_camera_follow()
			KEY_F6:  # 新添加：强制所有单位攻击最近的敌人
				force_all_units_to_attack()
			KEY_F7:  # 新添加：显示单位攻击范围
				show_attack_ranges()
			KEY_F8:  # 新添加：治疗所有玩家单位
				heal_all_player_units()
func force_all_units_to_attack():
	var all_units = get_tree().get_nodes_in_group("units")
	var attack_count = 0
	
	for unit in all_units:
		if is_instance_valid(unit):
			if unit.has_method("find_nearest_enemy"):
				unit.call("find_nearest_enemy")
				attack_count += 1
	
	print("⚔️ 已命令 " + str(attack_count) + " 个单位寻找并攻击最近的敌人")

func show_attack_ranges():
	var all_units = get_tree().get_nodes_in_group("units")
	
	for unit in all_units:
		if is_instance_valid(unit) and unit.has_method("show_attack_range"):
			unit.call("show_attack_range")
	
	print("🎯 显示所有单位的攻击范围（持续3秒）")

func heal_all_player_units():
	var all_units = get_tree().get_nodes_in_group("units")
	var heal_count = 0
	
	for unit in all_units:
		if is_instance_valid(unit) and unit.has_method("get_team_id"):
			var team_id = unit.call("get_team_id")
			if team_id == 0:  # 玩家单位
				if unit.has_method("heal"):
					unit.call("heal", 50)
					heal_count += 1
	
	print("❤️ 已治疗 " + str(heal_count) + " 个玩家单位，每个恢复50点生命值")
func start_selection(mouse_pos: Vector2):
	selection_start = mouse_pos
	is_selecting = true
	if selection_box:
		selection_box.visible = true
		selection_box.position = mouse_pos
		selection_box.size = Vector2.ZERO
	print("🎯 开始选择，起始位置: " + str(mouse_pos))

func end_selection(mouse_pos: Vector2):
	is_selecting = false
	if selection_box:
		selection_box.visible = false
	
	finish_selection(mouse_pos)

func update_selection_box():
	if not selection_box:
		return
	
	var current_mouse_pos = get_viewport().get_mouse_position()
	var selection_size = current_mouse_pos - selection_start
	
	selection_box.position = Vector2(
		min(selection_start.x, current_mouse_pos.x),
		min(selection_start.y, current_mouse_pos.y)
	)
	selection_box.size = Vector2(
		abs(selection_size.x),
		abs(selection_size.y)
	)

func finish_selection(end_pos: Vector2):
	print("🎯 结束选择，起始: " + str(selection_start) + " 结束: " + str(end_pos))
	
	# 清除之前的选择
	clear_selection()
	
	# 计算选择框大小
	var selection_size = end_pos - selection_start
	var box_width = abs(selection_size.x)
	var box_height = abs(selection_size.y)
	
	# 判断是点选还是框选
	if box_width < 5 or box_height < 5:
		select_single_unit(end_pos)
	else:
		select_multiple_units(selection_start, end_pos)
	
	# 输出选择结果
	if selected_units.is_empty():
		print("❌ 没有选中任何单位")
	else:
		print("✅ 成功选中 " + str(selected_units.size()) + " 个单位")

func select_single_unit(mouse_pos: Vector2):
	print("🎯 尝试点选单位...")
	
	var space_state = get_world_3d().direct_space_state
	var from = camera.project_ray_origin(mouse_pos)
	var to = from + camera.project_ray_normal(mouse_pos) * 1000
	
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.collide_with_bodies = true
	
	var result = space_state.intersect_ray(query)
	
	if result and result.collider:
		var collider = result.collider
		if collider.is_in_group("units"):
			if collider.has_method("get_team_id"):
				var team_id = collider.call("get_team_id")
				if team_id == 0:  # 只选择玩家单位
					select_unit(collider)
					print("✅ 点选到单位: " + collider.name)
					return
		print("⚠️ 点击的不是玩家单位")
	else:
		print("⚠️ 没有点击到任何物体")

func select_multiple_units(start_pos: Vector2, end_pos: Vector2):
	print("🎯 进行框选...")
	
	# 创建选择矩形
	var selection_rect = Rect2(
		min(start_pos.x, end_pos.x),
		min(start_pos.y, end_pos.y),
		abs(end_pos.x - start_pos.x),
		abs(end_pos.y - start_pos.y)
	)
	
	# 获取所有单位
	var all_units = get_tree().get_nodes_in_group("units")
	print("🎯 场景中共有 " + str(all_units.size()) + " 个单位")
	
	var selected_count = 0
	for unit in all_units:
		if is_instance_valid(unit) and unit.has_method("get_team_id"):
			var team_id = unit.call("get_team_id")
			
			# 只选择玩家单位（队伍0）
			if team_id == 0:
				# 将单位位置投影到屏幕
				var screen_pos = camera.unproject_position(unit.global_position)
				
				# 检查是否在选择框内
				if selection_rect.has_point(screen_pos):
					select_unit(unit)
					selected_count += 1
	
	print("🎯 框选到 " + str(selected_count) + " 个玩家单位")

func select_unit(unit):
	if is_instance_valid(unit) and unit.has_method("set_selected"):
		unit.call("set_selected", true)
		selected_units.append(unit)
		
		print("✅ 选中: " + unit.name + " (队伍: " + 
			  ("玩家" if unit.call("get_team_id") == 0 else "敌人") + ")")

func clear_selection():
	for unit in selected_units:
		if is_instance_valid(unit) and unit.has_method("set_selected"):
			unit.call("set_selected", false)
	
	selected_units.clear()
	print("🗑️ 清除所有选择")

func command_move_to_mouse(mouse_pos: Vector2):
	if selected_units.is_empty():
		return
	
	print("🚀 向选中单位发送移动命令...")
	
	# 获取地面位置
	var ground_pos = get_ground_position(mouse_pos)
	print("📍 移动目标位置: " + str(ground_pos))
	
	# 显示移动标记
	show_move_marker(ground_pos)
	
	# 命令所有选中单位移动
	for unit in selected_units:
		if is_instance_valid(unit):
			if unit.has_method("move_to"):
				unit.call("move_to", ground_pos)
				print("   ▶️ 命令 " + unit.name + " 移动到目标位置")
	
	print("✅ 移动命令已发送给 " + str(selected_units.size()) + " 个单位")

func get_ground_position(mouse_pos: Vector2) -> Vector3:
	var ground_height = 0.0
	var camera_pos = camera.global_position
	var mouse_dir = camera.project_ray_normal(mouse_pos)
	
	# 计算射线与地面的交点
	if mouse_dir.y != 0:
		var t = (ground_height - camera_pos.y) / mouse_dir.y
		if t > 0:
			var hit_point = camera_pos + mouse_dir * t
			return hit_point
	
	# 备用方案：使用相机前方的位置
	var default_pos = camera_pos + (-camera.global_transform.basis.z * 15)
	default_pos.y = ground_height
	return default_pos

func show_move_marker(position: Vector3):
	# 创建绿色球体作为移动标记
	var marker = MeshInstance3D.new()
	marker.mesh = SphereMesh.new()
	marker.mesh.radius = 0.4
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0, 1, 0, 0.7)
	material.emission_enabled = true
	material.emission = Color(0, 1, 0, 0.3)
	marker.material_override = material
	
	marker.position = position
	marker.position.y = 0.5  # 稍微高于地面
	add_child(marker)
	
	# 2秒后删除标记
	var timer = get_tree().create_timer(2.0)
	timer.timeout.connect(func(): 
		if is_instance_valid(marker):
			marker.queue_free()
	)

func handle_camera_movement(delta):
	var move_input = Vector3.ZERO
	
	# 键盘控制
	if Input.is_key_pressed(KEY_A):
		move_input.x -= 1
	if Input.is_key_pressed(KEY_D):
		move_input.x += 1
	if Input.is_key_pressed(KEY_W):
		move_input.z -= 1
	if Input.is_key_pressed(KEY_S):
		move_input.z += 1
	
	if move_input.length() > 0:
		move_input = move_input.normalized()
		
		# 根据相机当前朝向计算移动方向
		var forward = -camera.global_transform.basis.z
		forward.y = 0
		forward = forward.normalized()
		
		var right = camera.global_transform.basis.x
		right.y = 0
		right = right.normalized()
		
		var move_direction = (forward * move_input.z + right * move_input.x)
		camera_rig.global_position += move_direction * camera_move_speed * delta
	
	# 高度控制
	if Input.is_key_pressed(KEY_Q):
		camera_target_height = max(10, camera_target_height - camera_move_speed * delta)
	if Input.is_key_pressed(KEY_E):
		camera_target_height = min(50, camera_target_height + camera_move_speed * delta)

func smooth_camera_height(delta):
	if abs(camera_rig.position.y - camera_target_height) > 0.1:
		camera_rig.position.y = lerp(camera_rig.position.y, camera_target_height, delta * 5.0)

# 切换相机跟随功能（默认关闭）
func toggle_camera_follow():
	print("📷 注意：当前版本已移除相机跟随功能")
	print("   选中单位后，相机不会自动跟随移动")
	print("   请使用 WASD 手动控制相机")

func print_debug_info():
	print("🔍 调试信息 - 帧号: " + str(Engine.get_frames_drawn()))
	print("📷 相机信息:")
	print("  位置: " + str(camera.global_position))
	print("  高度: " + str(camera_rig.position.y))
	print("")
	print("🎯 选择信息:")
	print("  选中单位数: " + str(selected_units.size()))
	for i in range(selected_units.size()):
		var unit = selected_units[i]
		if is_instance_valid(unit):
			var team_name = "玩家(🔵)" if unit.call("get_team_id") == 0 else "敌人(🔴)"
			print("  [" + str(i) + "] " + unit.name + 
				  " | " + team_name + 
				  " | 位置: " + str(unit.position.round()))
	print("")
	print("🤖 单位统计:")
	var all_units = get_tree().get_nodes_in_group("units")
	print("  总单位数: " + str(all_units.size()))
	
	var player_count = 0
	var enemy_count = 0
	for unit in all_units:
		if is_instance_valid(unit) and unit.has_method("get_team_id"):
			var team_id = unit.call("get_team_id")
			if team_id == 0:
				player_count += 1
			else:
				enemy_count += 1
	
	print("  🔵 玩家单位: " + str(player_count))
	print("  🔴 敌人单位: " + str(enemy_count))

func create_test_unit_at_camera():
	var unit = create_unit_at_position(
		camera.global_position + (-camera.global_transform.basis.z * 8),
		0,
        "warrior"
	)
	if unit:
		unit.name = "测试_玩家单位_" + str(Time.get_ticks_msec() % 1000)
		print("🤖 创建调试单位: " + unit.name + " (🔵 蓝色玩家单位)")

func reset_unit_positions():
	var all_units = get_tree().get_nodes_in_group("units")
	for unit in all_units:
		if is_instance_valid(unit):
			if unit.has_method("get_team_id"):
				var team_id = unit.call("get_team_id")
				if team_id == 0:
					# 玩家单位放在左侧
					unit.position = Vector3(randf_range(-12, -6), 1, randf_range(-6, 6))
				else:
					# 敌人单位放在右侧
					unit.position = Vector3(randf_range(6, 12), 1, randf_range(-6, 6))
	
	print("🔄 已重置所有单位位置")
	print("   🔵 玩家单位重置到左侧区域")
	print("   🔴 敌人单位重置到右侧区域")

func toggle_all_unit_debug():
	var all_units = get_tree().get_nodes_in_group("units")
	var debug_enabled = false
	
	for unit in all_units:
		if is_instance_valid(unit):
			if unit.has_method("toggle_debug_display"):
				unit.call("toggle_debug_display")
				debug_enabled = true
	
	if debug_enabled:
		print("🔧 切换单位调试显示 - 现在可以看到单位详细信息")
	else:
		print("🔧 切换单位调试显示 - 已关闭调试信息")
var battle_stats = {
	"player_kills": 0,
	"enemy_kills": 0,
	"total_damage_dealt": 0,
	"total_damage_taken": 0
}

func print_battle_stats():
	print("📊 战斗统计")
	print("🔵 玩家击杀数: " + str(battle_stats["player_kills"]))
	print("🔴 敌人击杀数: " + str(battle_stats["enemy_kills"]))
	print("⚔️ 总造成伤害: " + str(battle_stats["total_damage_dealt"]))
	print("🛡️ 总承受伤害: " + str(battle_stats["total_damage_taken"]))
	
	var all_units = get_tree().get_nodes_in_group("units")
	var player_alive = 0
	var enemy_alive = 0
	
	for unit in all_units:
		if is_instance_valid(unit) and unit.has_method("get_team_id"):
			var team_id = unit.call("get_team_id")
			if team_id == 0:
				player_alive += 1
			else:
				enemy_alive += 1
	
	print("")
	print("🤖 存活单位:")
	print("  🔵 玩家单位: " + str(player_alive))
	print("  🔴 敌人单位: " + str(enemy_alive))
