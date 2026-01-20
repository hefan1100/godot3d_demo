extends CharacterBody3D

class_name UnitScene

# 节点引用
@onready var mesh_instance: MeshInstance3D = $UnitMesh
@onready var selection_indicator: MeshInstance3D = $SelectionRing

# 单位属性
var unit_type: String = "warrior"
var team_id: int = 0
var max_health: float = 100.0
var current_health: float = 100.0
var damage: float = 10.0
var move_speed: float = 5.0
var attack_range: float = 2.0
var attack_speed: float = 1.0
var team_color: Color = Color.BLUE  # 默认蓝色（玩家）

# 状态
var is_selected: bool = false
var is_moving: bool = false
var is_attacking: bool = false
var current_target: UnitScene = null
var target_position: Vector3 = Vector3.ZERO
var path: Array = []
var current_path_index: int = 0

# 计时器
var attack_timer: float = 0.0
var find_target_timer: float = 0.0
# 调试
var show_debug: bool = false
var debug_label: Label3D = null
var team_marker: MeshInstance3D = null

func _ready():
	# 添加到单位组
	add_to_group("units")
	
	# 初始化视觉
	initialize_visuals()
	
	# 根据队伍设置不同的名称前缀
	if team_id == 0:
		name = "玩家_" + name
	elif team_id == 1:
		name = "敌人_" + name
		
	print("单位创建: " + name + ", 队伍: " + str(team_id)+ ", 伤害: " + str(damage))

func init(data, config: Dictionary):
	# 设置基本属性
	if data is Dictionary:
		unit_type = data.get("unit_type", "warrior")
		team_id = data.get("team_id", 0)
		max_health = data.get("max_health", 100.0)
		current_health = max_health
		damage = data.get("damage", 10.0)
		move_speed = data.get("move_speed", 5.0)
		attack_range = data.get("attack_range", 2.0)
		attack_speed = data.get("attack_speed", 1.0)
		
		# 根据队伍设置颜色
		match team_id:
			0:  # 玩家队伍 - 蓝色
				team_color = Color(0.2, 0.4, 1.0)  # 鲜艳的蓝色
			1:  # 敌方队伍 - 红色
				team_color = Color(1.0, 0.3, 0.3)  # 鲜艳的红色
			2:  # 盟友队伍 - 绿色
				team_color = Color(0.3, 1.0, 0.3)
			3:  # 中立队伍 - 黄色
				team_color = Color(1.0, 1.0, 0.3)
			_:  # 其他 - 白色
				team_color = Color(1.0, 1.0, 1.0)
	
	# 应用配置
	if config.has("move_speed"):
		move_speed = config["move_speed"]
	if config.has("attack_speed"):
		attack_speed = config["attack_speed"]
	if config.has("attack_range"):
		attack_range = config["attack_range"]
	if config.has("scale"):
		scale = Vector3.ONE * config["scale"]
	
	# 更新视觉
	update_visuals()
	
	# 添加队伍标记
	add_team_marker()

func initialize_visuals():
	# 确保有网格实例
	if not mesh_instance:
		mesh_instance = MeshInstance3D.new()
		mesh_instance.name = "UnitMesh"
		
		var capsule = CapsuleMesh.new()
		capsule.radius = 0.5
		capsule.height = 2.0
		mesh_instance.mesh = capsule
		
		add_child(mesh_instance)
		mesh_instance.owner = get_tree().edited_scene_root
	
	# 确保有选择指示器
	if not selection_indicator:
		selection_indicator = MeshInstance3D.new()
		selection_indicator.name = "SelectionRing"
		
		var ring = CylinderMesh.new()
		ring.top_radius = 0.7
		ring.bottom_radius = 0.7
		ring.height = 0.05
		selection_indicator.mesh = ring
		
		var material = StandardMaterial3D.new()
		material.albedo_color = Color(1, 1, 0, 0.8)
		material.emission_enabled = true
		material.emission = Color(1, 1, 0.3, 0.5)
		material.transparency = 1
		selection_indicator.material_override = material
		
		selection_indicator.visible = false
		add_child(selection_indicator)
		selection_indicator.owner = get_tree().edited_scene_root
	
	# 创建调试标签
	create_debug_label()

func update_visuals():
	# 创建不同形状的模型（根据队伍）
	create_different_shapes()
	
	# 更新队伍颜色和材质
	if mesh_instance:
		var material = mesh_instance.get_surface_override_material(0)
		if material == null:
			material = StandardMaterial3D.new()
		
		# 根据队伍设置不同的材质效果
		match team_id:
			0:  # 玩家单位 - 蓝色系
				material.albedo_color = Color(0.2, 0.4, 1.0)  # 鲜艳的蓝色
				material.emission_enabled = true
				material.emission = Color(0.1, 0.2, 0.5, 0.2)  # 轻微蓝色发光
				material.metallic = 0.3
				material.roughness = 0.6
				
			1:  # 敌方单位 - 红色系
				material.albedo_color = Color(1.0, 0.3, 0.3)  # 鲜艳的红色
				material.emission_enabled = false  # 敌方不发光
				material.metallic = 0.1
				material.roughness = 0.8
				
			_:  # 其他队伍
				material.albedo_color = team_color
				material.roughness = 0.7
				material.metallic = 0.1
		
		mesh_instance.set_surface_override_material(0, material)
	
	# 更新选择指示器位置
	if selection_indicator:
		selection_indicator.position = Vector3(0, 0.1, 0)
		
		# 选择指示器保持黄色
		var indicator_material = selection_indicator.material_override
		if indicator_material:
			indicator_material.albedo_color = Color(1, 1, 0, 0.8)
			indicator_material.emission = Color(1, 1, 0.3, 0.5)

func create_different_shapes():
	if mesh_instance:
		match team_id:
			0:  # 玩家 - 使用胶囊体（蓝色）
				var capsule = CapsuleMesh.new()
				capsule.radius = 0.5
				capsule.height = 2.0
				mesh_instance.mesh = capsule
				
			1:  # 敌人 - 使用立方体（红色）
				var cube = BoxMesh.new()
				cube.size = Vector3(1.0, 2.0, 1.0)
				mesh_instance.mesh = cube
				
			_:  # 其他 - 使用圆柱体
				var cylinder = CylinderMesh.new()
				cylinder.top_radius = 0.5
				cylinder.bottom_radius = 0.5
				cylinder.height = 2.0
				mesh_instance.mesh = cylinder

func add_team_marker():
	# 如果已经有标记，先移除
	if team_marker:
		team_marker.queue_free()
	
	# 创建队伍标志（头顶的小三角形）
	team_marker = MeshInstance3D.new()
	team_marker.name = "TeamMarker"
	
	# 创建三角形网格
	var triangle_mesh = PlaneMesh.new()
	triangle_mesh.size = Vector2(0.5, 0.5)
	team_marker.mesh = triangle_mesh
	
	# 设置位置和朝向
	team_marker.position = Vector3(0, 2.3, 0)  # 在单位头顶
	
	# 设置始终面向相机（使用正确的枚举值）
	var material = StandardMaterial3D.new()
	
	# 根据队伍设置颜色
	match team_id:
		0:  # 玩家 - 蓝色三角
			material.albedo_color = Color(0.2, 0.5, 1.0)
		_:  # 敌人和其他 - 红色三角
			material.albedo_color = Color(1.0, 0.3, 0.3)
	
	material.transparency = 0.8
	team_marker.material_override = material
	
	add_child(team_marker)
	
	# 创建额外的 Sprite3D 节点来显示队伍标记（更好的面向相机方案）
	add_billboard_marker()

func add_billboard_marker():
	# 使用 Sprite3D 作为始终面向相机的标记
	var sprite = Sprite3D.new()
	sprite.name = "BillboardMarker"
	
	# 根据队伍设置不同的图标
	var texture = create_team_icon_texture()
	sprite.texture = texture
	sprite.pixel_size = 0.02
	sprite.position = Vector3(0, 2.3, 0)
	
	# 设置始终面向相机
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	
	add_child(sprite)

func create_team_icon_texture() -> Texture2D:
	# 创建简单的队伍图标纹理
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))  # 透明背景
	
	# 绘制简单的三角形图标
	var center_x = 32
	var center_y = 32
	var size = 20
	
	# 根据队伍设置颜色
	var icon_color: Color
	if team_id == 0:  # 玩家 - 蓝色
		icon_color = Color(0.2, 0.5, 1.0)
	else:  # 敌人 - 红色
		icon_color = Color(1.0, 0.3, 0.3)
	
	# 绘制三角形
	for i in range(size):
		for j in range(size):
			if i + j < size and i < size and j < size:
				var x = center_x - size/2 + i
				var y = center_y - size/2 + j
				if x >= 0 and x < 64 and y >= 0 and y < 64:
					image.set_pixel(x, y, icon_color)
	
	return ImageTexture.create_from_image(image)
	
func create_debug_label():
	if debug_label:
		debug_label.queue_free()
	
	debug_label = Label3D.new()
	debug_label.text = name
	debug_label.font_size = 32
	debug_label.pixel_size = 0.01
	debug_label.billboard = 1
	debug_label.position = Vector3(0, 2.5, 0)
	debug_label.visible = show_debug
	
	# 根据队伍设置标签颜色
	if team_id == 0:  # 玩家 - 蓝色文字
		debug_label.modulate = Color(0.5, 0.8, 1.0)
	elif team_id == 1:  # 敌人 - 红色文字
		debug_label.modulate = Color(1.0, 0.5, 0.5)
	else:  # 其他 - 白色文字
		debug_label.modulate = Color.WHITE
	
	add_child(debug_label)

func _physics_process(delta):
	# 状态更新
	update_timers(delta)
	
	# 状态机
	if is_attacking and current_target:
		attack_state(delta)
	elif is_moving:
		move_state(delta)
	else:
		idle_state(delta)
	# 移动逻辑
	if is_moving:
		move_to_target(delta)
	
	# 更新调试信息
	if show_debug and debug_label:
		update_debug_label()
func update_timers(delta):
	# 攻击计时器
	if attack_timer > 0:
		attack_timer -= delta
	
	# 寻找目标计时器
	if find_target_timer > 0:
		find_target_timer -= delta

func idle_state(delta):
	# 空闲状态：寻找敌人
	if find_target_timer <= 0:
		find_target_timer = 1.0  # 每秒寻找一次目标
		find_nearest_enemy()

func move_state(delta):
	if path.is_empty() or current_path_index >= path.size():
		is_moving = false
		velocity = Vector3.ZERO
		return
	
	var target_pos = path[current_path_index]
	var direction = (target_pos - position).normalized()
	var distance = position.distance_to(target_pos)
	
	if distance > 0.5:
		# 计算移动
		velocity = direction * move_speed
		velocity.y = -9.8  # 重力
		
		# 确保不陷入地面
		if position.y < 0.5:
			velocity.y = 0
			position.y = 0.5
		
		# 执行移动
		move_and_slide()
		
		# 面向移动方向
		if velocity.length() > 0.1:
			var horizontal_velocity = Vector3(velocity.x, 0, velocity.z)
			if horizontal_velocity.length() > 0:
				look_at(position + horizontal_velocity, Vector3.UP)
		
		# 寻找附近的敌人
		if find_target_timer <= 0:
			find_target_timer = 0.5
			check_for_nearby_enemies()
	else:
		# 到达当前路径点，前往下一个
		current_path_index += 1
		
		if current_path_index >= path.size():
			is_moving = false
			velocity = Vector3.ZERO
			print(name + " 到达最终目标位置")

func attack_state(delta):
	if not current_target or not is_instance_valid(current_target):
		is_attacking = false
		current_target = null
		return
	
	# 检查目标是否死亡
	if current_target.has_method("is_alive"):
		if not current_target.call("is_alive"):
			is_attacking = false
			current_target = null
			return
	
	var distance_to_target = position.distance_to(current_target.position)
	
	# 如果目标在攻击范围内，停止移动进行攻击
	if distance_to_target <= attack_range:
		# 停止移动
		is_moving = false
		velocity = Vector3.ZERO
		
		# 面向目标
		look_at(current_target.position, Vector3.UP)
		
		# 攻击
		if attack_timer <= 0:
			perform_attack()
			attack_timer = 1.0 / attack_speed  # 根据攻击速度设置冷却时间
	else:
		# 目标在攻击范围外，移动到攻击范围
		move_to_attack_position()

func find_nearest_enemy():
	if team_id == -1:  # 中立单位不攻击
		return
	
	var nearest_enemy = null
	var nearest_distance = INF
	
	# 获取所有单位
	var all_units = get_tree().get_nodes_in_group("units")
	
	for unit in all_units:
		if is_instance_valid(unit) and unit != self:
			if unit.has_method("get_team_id"):
				var enemy_team_id = unit.call("get_team_id")
				
				# 检查是否是敌人（队伍不同）
				if enemy_team_id != team_id:
					var distance = position.distance_to(unit.position)
					if distance < nearest_distance and distance <= 20.0:  # 视野范围
						nearest_enemy = unit
						nearest_distance = distance
	
	if nearest_enemy:
		set_target(nearest_enemy)
		print(name + " 发现敌人: " + nearest_enemy.name + ", 距离: " + str(nearest_distance))

func check_for_nearby_enemies():
	if team_id == -1:  # 中立单位不攻击
		return
	
	# 检查周围是否有敌人进入攻击范围
	var all_units = get_tree().get_nodes_in_group("units")
	
	for unit in all_units:
		if is_instance_valid(unit) and unit != self:
			if unit.has_method("get_team_id"):
				var enemy_team_id = unit.call("get_team_id")
				
				# 检查是否是敌人
				if enemy_team_id != team_id:
					var distance = position.distance_to(unit.position)
					if distance <= attack_range:
						set_target(unit)
						print(name + " 发现附近敌人: " + unit.name)
						return

func set_target(target):
	if target and is_instance_valid(target):
		current_target = target
		is_attacking = true
		is_moving = false
		print(name + " 锁定目标: " + target.name)

func move_to_attack_position():
	if not current_target:
		return
	
	# 计算攻击位置（目标位置 - 攻击方向 * 攻击范围）
	var direction_to_target = (current_target.position - position).normalized()
	var attack_position = current_target.position - direction_to_target * (attack_range * 0.8)
	attack_position.y = 0
	
	# 移动到攻击位置
	move_to(attack_position)

func perform_attack():
	if not current_target or not is_instance_valid(current_target):
		return
	
	print("⚔️ " + name + " 攻击 " + current_target.name)
	
	# 播放攻击动画效果
	play_attack_effect()
	
	# 对目标造成伤害
	if current_target.has_method("take_damage"):
		var target_died = current_target.call("take_damage", damage)
		
		if target_died:
			print("💀 " + name + " 击败了 " + current_target.name)
			is_attacking = false
			current_target = null
			
			# 获得经验值
			gain_experience(50)

func play_attack_effect():
	# 创建攻击特效
	var effect = MeshInstance3D.new()
	effect.mesh = SphereMesh.new()
	effect.mesh.radius = 0.3
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(1, 0.5, 0, 0.8)  # 橙色
	material.emission_enabled = true
	material.emission = Color(1, 0.3, 0, 0.5)
	material.transparency = 1
	effect.material_override = material
	
	effect.position = position + Vector3(0, 1, 0)
	get_parent().add_child(effect)
	
	# 0.2秒后删除特效
	var timer = get_tree().create_timer(0.2)
	timer.timeout.connect(func(): 
		if is_instance_valid(effect):
			effect.queue_free()
	)


# 检查是否存活
func is_alive() -> bool:
	return current_health > 0

# 获得经验值
func gain_experience(amount: int):
	# 这里可以添加经验值系统
	print(name + " 获得 " + str(amount) + " 经验值")
func move_to_target(delta):
	if path.is_empty() or current_path_index >= path.size():
		is_moving = false
		velocity = Vector3.ZERO
		return
	
	var target_pos = path[current_path_index]
	var direction = (target_pos - position).normalized()
	var distance = position.distance_to(target_pos)
	
	if distance > 0.5:
		# 计算移动
		velocity = direction * move_speed
		velocity.y = -9.8  # 重力
		
		# 确保不陷入地面
		if position.y < 0.5:
			velocity.y = 0
			position.y = 0.5
		
		# 执行移动
		move_and_slide()
		
		# 面向移动方向
		if velocity.length() > 0.1:
			var horizontal_velocity = Vector3(velocity.x, 0, velocity.z)
			if horizontal_velocity.length() > 0:
				look_at(position + horizontal_velocity, Vector3.UP)
		
		# 输出移动状态（每60帧一次）
		if Engine.get_frames_drawn() % 60 == 0:
			print(name + " 移动中，距离目标: " + str(distance) + " 米")
	else:
		# 到达当前路径点，前往下一个
		current_path_index += 1
		
		if current_path_index >= path.size():
			is_moving = false
			velocity = Vector3.ZERO
			print(name + " 到达最终目标位置")
func show_attack_range():
	# 显示攻击范围圆圈
	var range_circle = MeshInstance3D.new()
	range_circle.name = "AttackRangeCircle"
	
	# 创建圆形网格
	var circle_mesh = CylinderMesh.new()
	circle_mesh.top_radius = attack_range
	circle_mesh.bottom_radius = attack_range
	circle_mesh.height = 0.05
	range_circle.mesh = circle_mesh
	
	range_circle.position = Vector3(0, 0.1, 0)
	
	# 根据队伍设置颜色
	var material = StandardMaterial3D.new()
	if team_id == 0:  # 玩家 - 蓝色半透明
		material.albedo_color = Color(0.2, 0.4, 1.0, 0.3)
	else:  # 敌人 - 红色半透明
		material.albedo_color = Color(1.0, 0.3, 0.3, 0.3)
	
	material.transparency = 1
	range_circle.material_override = material
	
	add_child(range_circle)
	
	# 3秒后删除
	var timer = get_tree().create_timer(3.0)
	timer.timeout.connect(func(): 
		if is_instance_valid(range_circle):
			range_circle.queue_free()
	)
	
# 移动命令
func move_to(position: Vector3):
	print(name + " 收到移动命令: " + str(position))
	
	# 清除攻击状态
	is_attacking = false
	current_target = null
	
	# 设置目标位置
	target_position = position
	target_position.y = 0  # 确保在地面上
	
	# 创建简单路径（直接前往）
	path = [target_position]
	current_path_index = 0
	is_moving = true

# 简单移动方法（使用Tween动画）
func move_to_simple(position: Vector3):
	print(name + " 使用简单移动到: " + str(position))
	
	# 停止物理移动
	is_moving = false
	velocity = Vector3.ZERO
	
	# 使用Tween动画
	var tween = create_tween()
	var distance = global_position.distance_to(position)
	var duration = distance / move_speed
	
	tween.tween_property(self, "global_position", position, duration)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	
	# 面向目标
	look_at(position, Vector3.UP)

# 选中状态
func set_selected(selected: bool):
	is_selected = selected
	
	# 更新选择指示器
	if selection_indicator:
		selection_indicator.visible = selected
	
	# 更新材质发光效果
	if mesh_instance:
		var material = mesh_instance.get_surface_override_material(0)
		if material:
			material.emission_enabled = selected or (team_id == 0)  # 玩家单位一直有轻微发光
			if selected:
				material.emission = Color(1, 1, 0.5, 0.3)  # 选中时黄色发光
			elif team_id == 0:
				material.emission = Color(0.1, 0.2, 0.5, 0.2)  # 玩家单位蓝色发光
			else:
				material.emission = Color(0, 0, 0, 0)  # 敌人单位无发光
	
	if selected:
		print(name + " 被选中")
	else:
		print(name + " 取消选中")

# 获取队伍ID
func get_team_id() -> int:
	return team_id

# 获取单位类型
func get_unit_type() -> String:
	return unit_type

# 获取生命值
func get_health() -> Array:
	return [current_health, max_health]

# 获取等级
func get_level() -> int:
	return 1

# 受到伤害
func take_damage(amount: float, attacker_team: int) -> bool:
	current_health -= amount
	
	# 更新统计
	var main_game = get_node("/root/MainGame")
	if main_game and main_game.has_method("update_battle_stats"):
		main_game.call("update_battle_stats", attacker_team, amount, team_id)
	
	if current_health <= 0:
		die()
		return true
	
	print(name + " 受到 " + str(amount) + " 伤害，剩余血量: " + str(current_health))
	return false

# 死亡
func die():
	print(name + " 死亡")
	
	# 播放死亡效果
	var timer = get_tree().create_timer(0.5)
	timer.timeout.connect(func():
		if is_instance_valid(self):
			queue_free()
	)

# 治疗
func heal(amount: float):
	current_health = min(current_health + amount, max_health)
	print(name + " 恢复 " + str(amount) + " 血量，当前: " + str(current_health))

# 升级
func upgrade():
	max_health *= 1.2
	damage *= 1.15
	move_speed *= 1.05
	current_health = max_health
	
	print(name + " 升级！新属性 - 血量: " + str(max_health) + ", 伤害: " + str(damage))

# 调试功能
func toggle_debug_display():
	show_debug = !show_debug
	if debug_label:
		debug_label.visible = show_debug

func update_debug_label():
	if debug_label:
		# 根据队伍设置标签颜色
		var label_color = Color.WHITE
		if team_id == 0:  # 玩家 - 蓝色文字
			label_color = Color(0.5, 0.8, 1.0)
		elif team_id == 1:  # 敌人 - 红色文字
			label_color = Color(1.0, 0.5, 0.5)
		
		debug_label.modulate = label_color
		
		debug_label.text = name + "\n" + \
						  "HP: " + str(int(current_health)) + "/" + str(int(max_health)) + "\n" + \
						  "队伍: " + ("玩家" if team_id == 0 else "敌人") + "\n" + \
						  (">移动中" if is_moving else "待机")

# 序列化
func serialize() -> Dictionary:
	return {
		"name": name,
		"unit_type": unit_type,
		"team_id": team_id,
		"position": position,
		"health": current_health,
		"max_health": max_health,
		"is_moving": is_moving
	}
