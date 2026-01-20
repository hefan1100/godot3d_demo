extends Node

# 这个脚本确保所有必要的资源都被正确创建
func _ready():
	create_missing_resources()
	
func create_missing_resources():
	# 创建地面材质
	if not ResourceLoader.exists("res://materials/ground_material.tres"):
		var ground_mat = StandardMaterial3D.new()
		ground_mat.albedo_color = Color(0.2, 0.6, 0.2, 1)
		ground_mat.roughness = 0.8
		ground_mat.metallic = 0.0
		ResourceSaver.save(ground_mat, "res://materials/ground_material.tres")
	
	# 创建选择材质
	if not ResourceLoader.exists("res://materials/selection_material.tres"):
		var selection_mat = StandardMaterial3D.new()
		selection_mat.albedo_color = Color(1, 1, 0, 0.3)
		selection_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		selection_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ResourceSaver.save(selection_mat, "res://materials/selection_material.tres")
	
	# 创建胶囊体网格
	if not ResourceLoader.exists("res://meshes/unit_capsule.tres"):
		var capsule = CapsuleMesh.new()
		capsule.radius = 0.5
		capsule.height = 1.8
		ResourceSaver.save(capsule, "res://meshes/unit_capsule.tres")
	
	# 创建选择环网格
	if not ResourceLoader.exists("res://meshes/selection_ring.tres"):
		var cylinder = CylinderMesh.new()
		cylinder.top_radius = 0.6
		cylinder.bottom_radius = 0.6
		cylinder.height = 0.1
		ResourceSaver.save(cylinder, "res://meshes/selection_ring.tres")
	
	# 创建配置文件
	if not ResourceLoader.exists("res://configs/unit_configs.json"):
		create_default_config()
	
	print("所有必要资源已创建完成！")

func create_default_config():
	var config = {
		"unit_types": {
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
				"collision_height": 1.8,
				"upgrade_paths": ["elite_warrior"],
				"abilities": ["charge"],
				"model_path": "",
				"icon": ""
			}
		},
		"upgrades": {
			"elite_warrior": {
				"name": "精英战士",
				"health_multiplier": 1.5,
				"damage_multiplier": 1.5,
				"new_abilities": [],
				"model_path": ""
			}
		},
		"abilities": {
			"charge": {
				"name": "冲锋",
				"description": "快速冲向敌人",
				"cooldown": 10.0,
				"range": 8.0,
				"damage_multiplier": 1.5
			}
		}
	}
	
	var file = FileAccess.open("res://configs/unit_configs.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(config, "\t"))
	file.close()
