extends Node3D

const GUARD = preload("res://scripts/save_data_guard.gd")
const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const SHOP_INTERACTABLE_SCRIPT = preload("res://scripts/player_shop_interactable.gd")
const CAR_SCRIPT = preload("res://scripts/vehicle.gd")
const MOTORCYCLE_SCRIPT = preload("res://scripts/motorcycle.gd")
const TRUCK_SCRIPT = preload("res://scripts/truck.gd")
const FLEET_MANAGER_SCRIPT = preload("res://scripts/fleet_manager.gd")
const POLICE_SCRIPT = preload("res://scripts/police.gd")
const PEDESTRIAN_SCRIPT = preload("res://scripts/pedestrian.gd")
const MISSION_SCRIPT = preload("res://scripts/missions.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/traffic_car.gd")
const TRAFFIC_LIGHT_SCRIPT = preload("res://scripts/traffic_light.gd")
const TRAFFIC_DIRECTOR_SCRIPT = preload("res://scripts/traffic_director.gd")
const CASH_SCRIPT = preload("res://scripts/cash_pickup.gd")
const SIDE_JOBS_SCRIPT = preload("res://scripts/side_jobs.gd")
const BUSINESS_SCRIPT = preload("res://scripts/business_manager.gd")
const ACHIEVEMENTS_SCRIPT = preload("res://scripts/achievements.gd")
const PACKAGE_SCRIPT = preload("res://scripts/hidden_package.gd")
const POLICE_VEHICLE_SCRIPT = preload("res://scripts/police_vehicle.gd")
const ROADBLOCK_SCRIPT = preload("res://scripts/police_roadblock.gd")
const POLICE_DISPATCH_SCRIPT = preload("res://scripts/police_dispatch.gd")
const GPS_SCRIPT = preload("res://scripts/gps_navigation.gd")
const MENU_SCRIPT = preload("res://scripts/game_menu.gd")
const CITY_DECOR_SCRIPT = preload("res://scripts/city_decor.gd")
const WORLD_MAP_SCRIPT = preload("res://scripts/world_map.gd")
const REGIONAL_DISCOVERIES_SCRIPT = preload("res://scripts/regional_discoveries.gd")
const WORLD_ACTIVITIES_SCRIPT = preload("res://scripts/world_activities.gd")
const FACTION_SCRIPT = preload("res://scripts/faction_manager.gd")
const ENVIRONMENT_VISUALS_SCRIPT = preload("res://scripts/environment_visuals.gd")
const EXTRA_LOCATION_NAMES = ["Harborview Marina","Old Town Market","Crown Plaza","Riverside Promenade","Metro Central Station","Sunset Boulevard","Grand Library","Museum of Modern Art","City Art Gallery","Founders Square","Northgate Mall","Maplewood Estate","Cedar Grove","Pinecrest Gardens","Hillcrest Residences","Northline Bus Terminal","Oak Street Market","Northside Police Precinct","North Fire Depot","Meadowview School","Silver Sands Pier","Coral Bay Resort","Palm Coast Boardwalk","Seabreeze Hotel","Southport Fish Market","Lighthouse Point","Oceanfront Aquarium","Marina Yacht Club","Coastal Sports Arena","Sandstone Beach Club","Eastgate Business Park","Summit Tower","Greenfield Botanical Garden","Eastside Medical Centre","Tech Park One","Innovation Campus","Grand Exchange","Eastline Transit Hub","Ridgeview Estate","Skyline Convention Centre","West End Shopping Arcade","Old Foundry Works","Railway Goods Terminal","Westside Courthouse","Liberty Square","Canal Street Bazaar","Westgate Cinema","Portside Warehouse Row","Dockworkers Social Club","Anchor Point Plaza","University Research Park","Science Discovery Centre","Student Village","Campus Sports Ground","Knowledge Tower","Scholars Bookstore","Innovation Theatre","University Medical Clinic","Tech Founders Hub","Graduation Gardens","Kingsway Financial Centre","Diamond Row","Central Courthouse","City Hall Annex","Heritage Museum","Opera House","Grand Theatre","Civic Convention Hall","Royal Exchange Arcade","Clocktower Square","Redstone Industrial Estate","Steelworks Foundry","Power Station East","Water Treatment Plant","Freight Logistics Park","Container Depot Two","Vehicle Assembly Plant","Recycling Works","Construction Supply Yard","Rail Maintenance Depot","Green Valley Farm","Windmill Fields","Riverside Campground","Pioneer Ranch","Quarry Lookout","Mountain Trailhead","Eagle Rock Viewpoint","Lakeside Retreat","Forest Ranger Station","Waterfall Park","Southridge Stadium","Velocity Kart Track","Champions Tennis Club","Skatepark District","Community Swimming Centre","Boxing Academy","Grand Golf Club","Adventure Park","Festival Grounds","Sunrise Event Pavilion"]
const LOCATION_BLOCK_GRID = [-14,-12,-9,-7,-4,-2,1,3,8,13]
var player: CityPlayer
var car: CityVehicle
var fleet_manager: CityFleetManager
var time_label: Label
var police: CityPolice
var police_dispatch: CityPoliceDispatch
var missions: CityMissionManager
var mission_label: Label
var mission_progress_label: Label
var mission_retry_button: Button
var dialogue_panel: PanelContainer
var dialogue_speaker_label: Label
var dialogue_line_label: Label
var dialogue_continue_button: Button
var money_label: Label
var health_label: Label
var cash_total := 0
var saved_mission_index := 0
var saved_missions_complete := false
var saved_mission_attempts := 1
var saved_campaign_stats: Dictionary = {}
var saved_side_job_stats: Dictionary = {}
var saved_activity_career: Dictionary = {}
var saved_faction_data: Dictionary = {}
var world_activities: CityWorldActivities
var faction_manager: CityFactionManager
var faction_label: Label
var saved_ammo := 12
var saved_player_health := 100
var saved_player_stamina := 100.0
var saved_player_shield := 100.0
var saved_player_armor := 100.0
var player_xp := 0
var player_level := 1
var progression_label: Label
var saved_weapon_ammo: Array[int] = [12, 60, 8]
var saved_weapon_index := 0
var saved_weapon_reserve: Array[int] = [48, 180, 24]
var weapon_label: Label
var wanted_level := 0
var escape_time := 0.0
var wanted_label: Label
var vehicle_health_label: Label
var ammo_label: Label
var speed_label: Label
var transmission_label: Label
var district_label: Label
var stamina_label: Label
var combat_label: Label
var status_label: Label
var sun: DirectionalLight3D
var world_clock := 0.25
var service_message := ""
var service_timer := 0.0
var save_timer := 0.0
var save_writer
var garage_position := Vector3(0, 0, 40)
var paint_index := 0
var paint_colors: Array[Color] = [Color(0.85,0.035,0.025), Color(0.04,0.22,0.85), Color(0.95,0.68,0.04), Color(0.08,0.72,0.38), Color(0.12,0.12,0.15)]
var minimap: Control
var clock_hud: Label
var garage_hint: Label
var fuel_label: Label
var nitro_label: Label
var wanted_decay_timer := 0.0
var wanted_visual_lost_time := 0.0
var wanted_escalation_timer := 0.0
var jail_timer := 0.0
var jail_escape_progress := 0.0
var player_in_jail := false
var handcuff_visual: Node3D
var police_radio_text := ""
var police_radio_timer := 0.0
var jail_cell_position := Vector3(1480.0, 0.2, 1480.0)
var saved_fuel := 100.0
var saved_speed_upgrade := 0
var saved_handling_upgrade := 0
var world_environment: Environment
var sky_material: ProceduralSkyMaterial
var city_window_material: StandardMaterial3D
var asphalt_material: ShaderMaterial
var asphalt_weather_cache := -1
var rain_particles: CPUParticles3D
var weather_mode := 0
var weather_label: Label
var safehouse_position := Vector3(-40, 0, 40)
var bank_position := Vector3(40, 0, 40)
var bank_balance := 0
var bank_label: Label
var safehouse_hint: Label
var checkpoint_position := Vector3(-3, 0.2, 5)
var low_fuel_alerted := false
var low_health_alerted := false
var side_jobs: CitySideJobs
var business_manager
var business_label: Label
var business_touch_buttons: Dictionary = {}
var saved_business_portfolio: Dictionary = {}
var saved_player_appearance: Dictionary = {}
var interaction_prompt_label: Label
var saved_achievement_data: Dictionary = {}
var achievement_manager: CityAchievementManager
var achievement_label: Label
var last_achievement_position := Vector3.ZERO
var achievement_districts_seen: Array[String] = []
var saved_packages: Array[int] = []
var save_recovered_from_backup := false
var package_label: Label
var side_job_label: Label
var activity_label: Label
var active_roadblocks: Array[Node3D] = []
var gps: CityGPSNavigation
var gps_label: Label
var engine_label: Label
var overheat_alerted := false
var package_total := 12
var city_shops: Array[Dictionary] = []
var shop_prompt: Label
var interior_prompt: Label
var active_interior := ""
var interior_return_position := Vector3.ZERO
var safehouse_interior := Vector3(500, 0, 500)
var bank_interior := Vector3(530, 0, 500)
var regional_road_collision: StaticBody3D

func _process(delta: float) -> void:
	if save_writer:
		save_writer.poll()
	world_clock = fmod(world_clock + delta * 0.012, 1.0)
	if asphalt_material and asphalt_weather_cache != weather_mode:
		asphalt_weather_cache = weather_mode
		asphalt_material.set_shader_parameter("wetness", [0.0, 0.16, 0.82][clampi(weather_mode, 0, 2)])
	save_timer += delta
	if save_timer >= 30.0:
		save_timer = 0.0
		_save_game()
	if clock_hud:
		var hour := int(world_clock * 24.0)
		clock_hud.text = "TIME: %02d:%02d" % [hour, int(fposmod(world_clock * 1440.0, 60.0))]
	if player and achievement_manager:
		if last_achievement_position != Vector3.ZERO:
			var travelled := player.global_position.distance_to(last_achievement_position)
			if travelled < 20.0:
				achievement_manager.record("distance_m", int(travelled))
		last_achievement_position = player.global_position
		var current_district := _district_name(player.global_position)
		if not achievement_districts_seen.has(current_district):
			achievement_districts_seen.append(current_district)
			achievement_manager.set_stat("districts_seen", achievement_districts_seen.size())
		if achievement_label:
			achievement_label.text = achievement_manager.get_summary()
	if player and minimap:
		minimap.set("player_position", player.global_position)
		minimap.set("player_rotation", player.global_rotation.y)
		minimap.set("garage_position", garage_position)
		minimap.set("safehouse_position", safehouse_position)
		minimap.set("bank_position", bank_position)
	if player and rain_particles:
		rain_particles.global_position = player.global_position + Vector3(0, 24, 0)
	if package_label:
		package_label.text = "HIDDEN PACKAGES: %d / %d" % [saved_packages.size(), package_total]
	if shop_prompt:
		var nearby_shop := _nearest_city_shop()
		shop_prompt.text = "SHOP: %s — O TO BUY" % nearby_shop.name if not nearby_shop.is_empty() else ""
	if interior_prompt:
		interior_prompt.text = _interior_action_prompt()
	if progression_label:
		var xp_goal := player_level * 500
		progression_label.text = "LEVEL %d | XP %d / %d" % [player_level, player_xp, xp_goal]
	if business_label and business_manager:
		business_label.text = business_manager.get_summary() + " | B BUY / U UPGRADE / C COLLECT / H STAFF / O STOCK / K DELIVERY / P PROPERTY / R RENT / V IMPROVE"
		_update_business_touch_buttons()
	if side_job_label:
		if side_jobs and side_jobs.active:
			side_job_label.text = "JOB: %s | %ds" % [side_jobs.jobs[side_jobs.job_index]["name"], int(ceil(side_jobs.remaining))]
		else:
			side_job_label.text = "SIDE JOB: J AT GOLD MARKER"
	if activity_label and world_activities:
		activity_label.text = world_activities.get_summary()
	if faction_label and faction_manager and player:
		faction_label.text = faction_manager.get_current_summary(player.global_position)
	if gps_label:
		if gps and gps.has_target():
			var gps_distance_text := "NO ROAD ROUTE" if gps.route_points.is_empty() else "%dm" % int(gps.get_distance())
			gps_label.text = "GPS: %s | %s | %s | %s | ETA %ds" % [gps.target_name, gps_distance_text, gps.get_direction(), gps.get_next_instruction(), gps.get_eta_seconds()]
		else:
			gps_label.text = "GPS: P TO SELECT DESTINATION"
	if player and player.mobile_controls:
		var active_kind := "car"
		if player.vehicle is CityVehicle and player.vehicle.driver == player:
			active_kind = str(player.vehicle.vehicle_kind)
		player.mobile_controls.set_vehicle_kind(active_kind)
	if player and player.vehicle is CityVehicle and player.vehicle.driver == player:
		engine_label.text = "ENGINE: %d°C%s" % [int(player.vehicle.engine_temperature), " — OVERHEAT" if player.vehicle.overheating else ""]
		if player.vehicle.overheating and not overheat_alerted:
			overheat_alerted = true
			_notify("ENGINE OVERHEATING — RELEASE THE THROTTLE")
		elif player.vehicle.engine_temperature < 75.0:
			overheat_alerted = false
	elif engine_label:
		engine_label.text = "ENGINE: --"
	if weather_label:
		weather_label.text = ["WEATHER: CLEAR", "WEATHER: FOGGY", "WEATHER: RAIN"][weather_mode]
	if player and safehouse_hint:
		safehouse_hint.text = "SAFEHOUSE: T" if player.global_position.distance_to(safehouse_position) < 12.0 else ""
	if player and fuel_label and player.vehicle is CityVehicle:
		fuel_label.text = "FUEL: " + str(int(player.vehicle.fuel)) + "%"
		if player.vehicle.fuel < 15.0 and not low_fuel_alerted:
			low_fuel_alerted = true
			_notify("LOW FUEL — VISIT THE GARAGE")
		elif player.vehicle.fuel >= 15.0:
			low_fuel_alerted = false
	if player and player.health <= 25 and not low_health_alerted:
		low_health_alerted = true
		_notify("CRITICAL HEALTH — FIND A MEDKIT")
	elif player and player.health > 25:
		low_health_alerted = false
	if player and nitro_label and player.vehicle is CityVehicle and player.vehicle.driver == player:
		nitro_label.text = "NITRO: " + str(int(player.vehicle.nitro)) + "%"
	elif nitro_label:
		nitro_label.text = "NITRO: --"
	if player and garage_hint:
		garage_hint.text = "GARAGE: C MENU | 0 NEXT VEHICLE" if player.global_position.distance_to(garage_position) < 16.0 else ""
	if sun:
		var daylight := maxf(0.0, sin(world_clock * TAU))
		sun.rotation_degrees.x = -90.0 + world_clock * 360.0
		sun.light_energy = 0.18 + daylight * 1.05
		if world_environment:
			world_environment.ambient_light_energy = 0.25 + daylight * 0.65
		for vehicle_node in get_tree().get_nodes_in_group("drivable_vehicles"):
			if vehicle_node is CityVehicle and not vehicle_node.headlights_manual_override:
				vehicle_node.headlights_on = sun.light_energy < 0.45
				vehicle_node.set_headlights(vehicle_node.headlights_on)
	if service_timer > 0.0:
		service_timer -= delta
		if service_timer <= 0.0 and status_label:
			status_label.text = "C GARAGE | 1 SPEED | 2 HANDLING | 3 PAINT | 4 FUEL"
	if Input.is_action_just_pressed("shop_interact"):
		_use_city_shop()
	if Input.is_action_just_pressed("interior_toggle"):
		_toggle_city_interior()
	if Input.is_action_just_pressed("wanted"):
		_start_police_chase()
	if Input.is_action_just_pressed("gps_next") and gps:
		gps.cycle_target()
	if Input.is_action_just_pressed("weather"):
		_cycle_weather()
	if Input.is_action_just_pressed("safehouse"):
		_use_safehouse()
	if Input.is_action_just_pressed("bank_deposit"):
		_bank_deposit()
	if Input.is_action_just_pressed("bank_withdraw"):
		_bank_withdraw()
	if Input.is_action_just_pressed("heal"):
		_buy_health()
	if Input.is_action_just_pressed("buy_ammo"):
		_buy_ammo()
	if Input.is_action_just_pressed("garage"):
		_use_garage()
	if Input.is_action_just_pressed("garage_select"):
		_garage_select_next()
	if Input.is_action_just_pressed("upgrade_speed"):
		_garage_upgrade("speed")
	if Input.is_action_just_pressed("upgrade_handling"):
		_garage_upgrade("handling")
	if Input.is_action_just_pressed("paint_car"):
		_garage_paint()
	if Input.is_action_just_pressed("refuel"):
		_garage_refuel()
	if Input.is_action_just_pressed("repair") and cash_total >= 50:
		var repair_target: CityVehicle = player.vehicle if player and player.vehicle is CityVehicle else car
		if repair_target and repair_target.health < 100:
			cash_total -= 50
			repair_target.repair()
		if money_label:
			money_label.text = "CASH: $" + str(cash_total)
		_save_game()
	if player and speed_label:
		var speed_value := 0.0
		if player.vehicle is CityVehicle and player.vehicle.driver == player:
			speed_value = absf(player.vehicle.current_speed) * 3.6
		speed_label.text = "SPEED: " + str(int(speed_value)) + " km/h"
	if transmission_label:
		if player and player.vehicle is CityVehicle and player.vehicle.driver == player:
			transmission_label.text = "DRIVE: " + player.vehicle.get_driving_status()
		else:
			transmission_label.text = "DRIVE: --"
	if player and stamina_label:
		stamina_label.text = "STAMINA: " + str(int(player.stamina)) + "%"
	if player and combat_label:
		var reload_status := "RELOAD %d%%" % int(round(player.get_reload_ratio() * 100.0)) if player.is_reloading() else "RELOAD READY"
		combat_label.text = "SHIELD %d/%d | ARMOR %d | %s" % [int(player.shield), int(player.max_shield), int(player.armor_rating), reload_status]
	if player and district_label:
		district_label.text = _district_name(player.global_position)
	_update_police_pursuit(delta)
	_update_jail_state(delta)
	_update_police_radio(delta)

func _ready() -> void:
	# The scene root is still completing its child-setup phase while _ready runs.
	# Defer world construction so its many add_child() calls run after that phase.
	call_deferred("_initialize_world")


func _initialize_world() -> void:
	# Wait one full frame after the deferred callback so the scene tree has
	# completely finished its initial child-setup phase before bulk world nodes
	# are attached. This avoids intermittent parent-busy add_child() failures.
	await get_tree().process_frame
	save_writer = preload("res://scripts/async_save_writer.gd").new()
	_load_save()
	_build_environment()
	_build_city()
	_build_police_jail()
	_build_city_business_frontages()
	_build_road_markings()
	_build_city_bounds()
	_build_expansion_world()
	_build_landmark_districts()
	_build_city_shops()
	_build_traffic_lights()
	var traffic_director := TRAFFIC_DIRECTOR_SCRIPT.new()
	traffic_director.name = "TrafficDirector"
	add_child(traffic_director)
	var city_decor := CITY_DECOR_SCRIPT.new()
	city_decor.name = "CityStreetDecor"
	add_child(city_decor)
	var performance_manager := preload("res://scripts/mobile_performance.gd").new()
	performance_manager.name = "MobilePerformanceManager"
	add_child(performance_manager)
	_build_garage()
	_build_safehouse_and_bank()
	_build_city_interiors()
	_build_weather_system()
	var graphics_director := preload("res://scripts/graphics_director.gd").new()
	graphics_director.name = "GraphicsDirector"
	add_child(graphics_director)
	graphics_director.configure(self)
	fleet_manager = FLEET_MANAGER_SCRIPT.new() as CityFleetManager
	fleet_manager.name = "FleetManager"
	add_child(fleet_manager)
	_spawn_vehicle()
	fleet_manager.rebuild_registry()
	var live_fleet_audit: Dictionary = fleet_manager.audit()
	if not bool(live_fleet_audit.get("ok", false)):
		push_error("LIVE FLEET AUDIT FAILED: " + str(live_fleet_audit.get("errors", [])))
	else:
		print("LIVE FLEET AUDIT PASSED: " + str(live_fleet_audit.get("counts", {})))
	_spawn_world_pickup(Vector3(18, 0.8, -18), "health")
	_spawn_world_pickup(Vector3(-18, 0.8, -58), "ammo")
	_spawn_world_pickup(Vector3(78, 0.8, 18), "health")
	_spawn_world_pickup(Vector3(-78, 0.8, 78), "ammo")
	_spawn_player()
	var environment_visuals := ENVIRONMENT_VISUALS_SCRIPT.new()
	environment_visuals.name = "EnvironmentVisuals"
	add_child(environment_visuals)
	environment_visuals.configure(self)
	_start_businesses()
	_spawn_city_life()
	_spawn_traffic_and_cash()
	_spawn_hidden_packages()
	_build_hud()
	_start_achievements()
	_start_faction_system()
	_spawn_regional_faction_population()
	_build_world_map()
	_start_missions()
	_start_side_jobs()
	_start_world_activities()
	_start_gps()
	_build_game_menu()
	if save_recovered_from_backup:
		_save_game()


func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.32, 0.58)
	sky_mat.sky_horizon_color = Color(0.72, 0.82, 0.9)
	sky.sky_material = sky_mat
	env.sky = sky
	sky_material = sky_mat
	world_environment = env
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	add_child(sun)
	var ground := MeshInstance3D.new()
	ground.name = "WorldGround"
	var plane := PlaneMesh.new()
	plane.size = Vector2(3200, 3200)
	ground.mesh = plane
	ground.position.y = -0.12
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.16, 0.32, 0.19)
	ground.material_override = ground_mat
	add_child(ground)
	var ground_body := StaticBody3D.new()
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(3200, 0.2, 3200)
	ground_collision.shape = ground_shape
	ground_collision.position.y = -0.12
	ground_body.add_child(ground_collision)
	add_child(ground_body)

func _build_city() -> void:
	asphalt_material = ENVIRONMENT_VISUALS_SCRIPT.make_asphalt_material()
	var road_mat := asphalt_material
	var line_mat := _material(Color(0.92, 0.82, 0.35))
	# Expand the playable road grid from 9x9 to 15x15 intersections.
	for i in range(-15, 16):
		_box(Vector3(10, 0.04, 1220), Vector3(i * 40, 0.0, 0), road_mat)
		_box(Vector3(1220, 0.04, 10), Vector3(0, 0.0, i * 40), road_mat)
		_box(Vector3(0.18, 0.045, 1220), Vector3(i * 40, 0.035, 0), line_mat)
		_box(Vector3(1220, 0.045, 0.18), Vector3(0, 0.035, i * 40), line_mat)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261205
	# Fill the 14x14 city blocks with varied-height buildings.
	var building_colors := [
		Color(0.55, 0.57, 0.6), Color(0.72, 0.64, 0.52),
		Color(0.34, 0.43, 0.5), Color(0.62, 0.68, 0.67),
		Color(0.48, 0.39, 0.34), Color(0.42, 0.52, 0.48)
	]
	city_window_material = _material(Color(0.92, 0.68, 0.34))
	city_window_material.emission_enabled = true
	city_window_material.emission = Color(1.0, 0.48, 0.16)
	city_window_material.emission_energy_multiplier = 0.08
	for x in range(-15, 15):
		for z in range(-15, 15):
			if _is_special_city_plot(x, z):
				continue
			var center := Vector3(x * 40 + 20, 0, z * 40 + 20)
			var h := rng.randf_range(8.0, 34.0)
			var w := rng.randf_range(10.0, 17.0)
			var d := rng.randf_range(10.0, 17.0)
			var facade_material := _material(building_colors[rng.randi_range(0, building_colors.size() - 1)])
			facade_material.roughness = rng.randf_range(0.48, 0.88)
			facade_material.metallic = rng.randf_range(0.02, 0.2)
			var building := _box(Vector3(w, h, d), center + Vector3(0, h * 0.5, 0), facade_material)
			building.name = "CityBuilding"
			_box(Vector3(w + 0.35, 0.35, d + 0.35), center + Vector3(0, h + 0.18, 0), _material(Color(0.18, 0.2, 0.23)))
			for floor_i in range(1, int(h / 3.5)):
				for side in [-1, 1]:
					_box(Vector3(0.12, 1.1, 0.08), center + Vector3(side * (w * 0.5 + 0.07), floor_i * 3.3, 0), city_window_material)
	# Extend street lamps along the expanded avenues.
	for i in range(-15, 16):
		for side in [-1, 1]:
			var pole_x: float = float(i) * 40.0 + float(side) * 7.0
			_box(Vector3(0.18, 5.5, 0.18), Vector3(pole_x, 2.75, -15), _material(Color(0.16, 0.17, 0.18)))
			_box(Vector3(1.4, 0.18, 0.35), Vector3(pole_x + 0.55, 5.4, -15), _material(Color(0.95, 0.82, 0.55)))


func _build_road_markings() -> void:
	var sidewalk_mat := _material(Color(0.34, 0.35, 0.34))
	var curb_mat := _material(Color(0.56, 0.56, 0.52))
	var dash_transforms: Array[Transform3D] = []
	var rotated := Basis(Vector3.UP, PI * 0.5)
	for i in range(-15, 16):
		var road := float(i) * 40.0
		for side in [-1.0, 1.0]:
			_box(Vector3(1.7, 0.12, 1220), Vector3(road + side * 6.0, 0.02, 0), sidewalk_mat)
			_box(Vector3(0.18, 0.18, 1220), Vector3(road + side * 7.0, 0.08, 0), curb_mat)
			_box(Vector3(1220, 0.12, 1.7), Vector3(0, 0.02, road + side * 6.0), sidewalk_mat)
			_box(Vector3(1220, 0.18, 0.18), Vector3(0, 0.08, road + side * 7.0), curb_mat)
		for segment in range(-30, 31):
			var mark := float(segment) * 20.0
			if absf(mark - road) < 8.0:
				continue
			dash_transforms.append(Transform3D(Basis.IDENTITY, Vector3(road - 2.5, 0.06, mark)))
			dash_transforms.append(Transform3D(Basis.IDENTITY, Vector3(road + 2.5, 0.06, mark)))
			dash_transforms.append(Transform3D(rotated, Vector3(mark, 0.06, road - 2.5)))
			dash_transforms.append(Transform3D(rotated, Vector3(mark, 0.06, road + 2.5)))
	var dash_mesh := BoxMesh.new()
	dash_mesh.size = Vector3(0.14, 0.045, 5.0)
	var dash_multi := MultiMesh.new()
	dash_multi.transform_format = MultiMesh.TRANSFORM_3D
	dash_multi.mesh = dash_mesh
	dash_multi.instance_count = dash_transforms.size()
	for i in range(dash_transforms.size()):
		dash_multi.set_instance_transform(i, dash_transforms[i])
	var dash_node := MultiMeshInstance3D.new()
	dash_node.name = "CityLaneDashBatch"
	dash_node.multimesh = dash_multi
	dash_node.material_override = _material(Color(0.82, 0.83, 0.8))
	add_child(dash_node)
	# A continuous outer loop helps players recognize the city limits.
	var ring_mat := _material(Color(0.065, 0.075, 0.085))
	_box(Vector3(8, 0.08, 1220), Vector3(-600, 0.01, 0), ring_mat)
	_box(Vector3(8, 0.08, 1220), Vector3(600, 0.01, 0), ring_mat)
	_box(Vector3(1220, 0.08, 8), Vector3(0, 0.01, -600), ring_mat)
	_box(Vector3(1220, 0.08, 8), Vector3(0, 0.01, 600), ring_mat)


func _build_city_bounds() -> void:
	var wall_mat := _material(Color(0.24, 0.27, 0.29))
	for side in [-1.0, 1.0]:
		var vertical := StaticBody3D.new()
		vertical.position = Vector3(side * 1575.0, 2.0, 0)
		var vertical_shape := CollisionShape3D.new()
		var vertical_box := BoxShape3D.new()
		vertical_box.size = Vector3(2.0, 4.0, 3200.0)
		vertical_shape.shape = vertical_box
		vertical.add_child(vertical_shape)
		add_child(vertical)
		_box(Vector3(2.0, 4.0, 3200.0), vertical.position, wall_mat)
		var horizontal := StaticBody3D.new()
		horizontal.position = Vector3(0, 2.0, side * 1575.0)
		var horizontal_shape := CollisionShape3D.new()
		var horizontal_box := BoxShape3D.new()
		horizontal_box.size = Vector3(3200.0, 4.0, 2.0)
		horizontal_shape.shape = horizontal_box
		horizontal.add_child(horizontal_shape)
		add_child(horizontal)
		_box(Vector3(3200.0, 4.0, 2.0), horizontal.position, wall_mat)


func _is_special_city_plot(block_x: int, block_z: int) -> bool:
	# Reserve one complete city block in each outer district for a recognizable landmark.
	for location_x in LOCATION_BLOCK_GRID:
		if block_x == location_x:
			for location_z in LOCATION_BLOCK_GRID:
				if block_z == location_z:
					return true
	return (block_x == 4 and block_z == -6) or (block_x == -6 and block_z == -6) or (block_x == 4 and block_z == 4) or (block_x == -6 and block_z == 4) or (block_x == 5 and block_z == 5) or (block_x == 5 and block_z == 0) or (block_x == -6 and block_z == 5) or (block_x == -6 and block_z == 0) or (block_x == 0 and block_z == -11) or (block_x == 0 and block_z == 11) or (block_x == 11 and block_z == 0) or (block_x == -11 and block_z == 0) or (block_x == 11 and block_z == -11) or (block_x == 11 and block_z == 11) or (block_x == -11 and block_z == 11) or (block_x == -11 and block_z == -11)



func _build_expansion_world() -> void:
	regional_road_collision = StaticBody3D.new()
	regional_road_collision.name = "RegionalRoadCollisionNetwork"
	regional_road_collision.collision_layer = 1
	regional_road_collision.collision_mask = 1
	add_child(regional_road_collision)
	var highway_mat := _material(Color(0.055, 0.065, 0.075))
	var lane_mat := _material(Color(0.92, 0.78, 0.28))
	_box(Vector3(18, 0.09, 3000), Vector3(0, 0.015, 0), highway_mat)
	_box(Vector3(3000, 0.09, 18), Vector3(0, 0.015, 0), highway_mat)
	_box(Vector3(0.22, 0.045, 3000), Vector3(0, 0.075, 0), lane_mat)
	_box(Vector3(3000, 0.045, 0.22), Vector3(0, 0.075, 0), lane_mat)
	_add_regional_road_collision(Vector3(18, 0.3, 3000), Vector3(0, 0, 0))
	_add_regional_road_collision(Vector3(3000, 0.3, 18), Vector3(0, 0, 0))
	for side in [-1.0, 1.0]:
		_box(Vector3(14, 0.09, 2000), Vector3(side * 1000.0, 0.02, 0), highway_mat)
		_box(Vector3(2000, 0.09, 14), Vector3(0, 0.02, side * 1000.0), highway_mat)
		_add_regional_road_collision(Vector3(14, 0.3, 2000), Vector3(side * 1000.0, 0, 0))
		_add_regional_road_collision(Vector3(2000, 0.3, 14), Vector3(0, 0, side * 1000.0))
	_build_outer_region(Vector3(0, 0, -1250), "PINEWOOD NATIONAL FOREST", Color(0.12, 0.29, 0.16), 0)
	_build_outer_region(Vector3(1120, 0, -1120), "MIRROR LAKE COUNTRY", Color(0.18, 0.42, 0.52), 1)
	_build_outer_region(Vector3(1250, 0, 0), "REDSTONE MOUNTAIN RANGE", Color(0.39, 0.36, 0.29), 2)
	_build_outer_region(Vector3(1120, 0, 1120), "GRAND CANYONLAND", Color(0.55, 0.34, 0.2), 3)
	_build_outer_region(Vector3(0, 0, 1250), "SUNCOAST ISLANDS", Color(0.16, 0.43, 0.54), 4)
	_build_outer_region(Vector3(-1120, 0, 1120), "SILVERMIST WETLANDS", Color(0.23, 0.37, 0.27), 5)
	_build_outer_region(Vector3(-1250, 0, 0), "DUSTLAND DESERT", Color(0.58, 0.45, 0.28), 6)
	_build_outer_region(Vector3(-1120, 0, -1120), "GREENHAVEN FARMLANDS", Color(0.34, 0.48, 0.25), 7)
	_build_region_settlements()
	_build_regional_infrastructure()
	_build_regional_airfield_and_port()
	_build_regional_facility_access_roads()
	_build_regional_service_complexes()
	_build_regional_ring_roads()
	_build_regional_district_facilities()
	_build_regional_trade_districts()
	_build_regional_residential_estates()
	_build_regional_arterial_and_rail_network()
	var regional_discoveries := REGIONAL_DISCOVERIES_SCRIPT.new()
	regional_discoveries.name = "OneHundredRegionalDiscoveries"
	add_child(regional_discoveries)
	for region in [Vector3(0, 0, -1250), Vector3(1120, 0, -1120), Vector3(1250, 0, 0), Vector3(1120, 0, 1120), Vector3(0, 0, 1250), Vector3(-1120, 0, 1120), Vector3(-1250, 0, 0), Vector3(-1120, 0, -1120)]:
		var direction: Vector3 = region.normalized()
		var road := _box(Vector3(12, 0.08, 360), region - direction * 180.0 + Vector3(0, 0.02, 0), highway_mat)
		road.rotation.y = atan2(direction.x, direction.z)
		_add_regional_road_collision(Vector3(12, 0.3, 360), road.position, road.rotation.y)
	_build_region_hub_connectors()





func _build_region_hub_connectors() -> void:
	# Eight collidable roads close the final gap between each regional hub
	# and the perimeter highway. Their endpoints match the navigation graph.
	var centers := [
		Vector3(0, 0, -1250), Vector3(1120, 0, -1120),
		Vector3(1250, 0, 0), Vector3(1120, 0, 1120),
		Vector3(0, 0, 1250), Vector3(-1120, 0, 1120),
		Vector3(-1250, 0, 0), Vector3(-1120, 0, -1120)
	]
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(14.0, 0.12, 1.0)
	var shoulder_mesh := BoxMesh.new()
	shoulder_mesh.size = Vector3(0.9, 0.16, 1.0)
	var dash_mesh := BoxMesh.new()
	dash_mesh.size = Vector3(0.22, 0.04, 5.0)
	var reflector_mesh := BoxMesh.new()
	reflector_mesh.size = Vector3(0.3, 0.62, 0.3)
	var road_transforms: Array[Transform3D] = []
	var shoulder_transforms: Array[Transform3D] = []
	var dash_transforms: Array[Transform3D] = []
	var reflector_transforms: Array[Transform3D] = []
	for center in centers:
		var boundary := Vector3(
			clampf(center.x, -1000.0, 1000.0),
			0.0,
			clampf(center.z, -1000.0, 1000.0)
		)
		var delta: Vector3 = center - boundary
		var length: float = delta.length()
		if length < 1.0:
			continue
		var direction: Vector3 = delta / length
		var yaw := atan2(direction.x, direction.z)
		var basis := Basis(Vector3.UP, yaw)
		var midpoint: Vector3 = (center + boundary) * 0.5 + Vector3.UP * 0.09
		road_transforms.append(Transform3D(basis.scaled(Vector3(1.0, 1.0, length)), midpoint))
		for side in [-1.0, 1.0]:
			shoulder_transforms.append(Transform3D(
				basis.scaled(Vector3(1.0, 1.0, length)),
				midpoint + basis * Vector3(side * 7.45, 0.0, 0.0)
			))
		var dash_count := int(length / 16.0)
		for dash_index in range(dash_count):
			var offset: float = -length * 0.5 + 8.0 + float(dash_index) * 16.0
			dash_transforms.append(Transform3D(
				basis, midpoint + basis * Vector3(0.0, 0.09, offset)
			))
		var reflector_count := int(length / 28.0)
		for marker_index in range(reflector_count):
			var offset: float = -length * 0.5 + 14.0 + float(marker_index) * 28.0
			for side in [-1.0, 1.0]:
				reflector_transforms.append(Transform3D(
					basis, midpoint + basis * Vector3(side * 8.0, 0.34, offset)
				))
		_add_regional_road_collision(Vector3(14.0, 0.34, length), midpoint, yaw)
	_add_world_multimesh_batch("RegionalHubConnectorRoads8", road_mesh, road_transforms, Color(0.055, 0.065, 0.075))
	_add_world_multimesh_batch("RegionalHubConnectorShoulders16", shoulder_mesh, shoulder_transforms, Color(0.42, 0.41, 0.36))
	_add_world_multimesh_batch("RegionalHubConnectorLaneDashes", dash_mesh, dash_transforms, Color(0.92, 0.78, 0.28))
	_add_world_multimesh_batch("RegionalHubConnectorReflectors", reflector_mesh, reflector_transforms, Color(0.96, 0.76, 0.28))


func _add_world_multimesh_batch(node_name: String, mesh: Mesh, transforms: Array[Transform3D], tint: Color) -> void:
	if transforms.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for index in range(transforms.size()):
		multi.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multi
	instance.material_override = _material(tint)
	add_child(instance)


func _add_regional_road_collision(size: Vector3, position: Vector3, yaw: float = 0.0) -> void:
	if regional_road_collision == null:
		return
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = position + Vector3.UP * -0.025
	collision.rotation.y = yaw
	regional_road_collision.add_child(collision)


func _build_regional_infrastructure() -> void:
	var bridge_mat := _material(Color(0.24, 0.27, 0.29))
	var rail_mat := _material(Color(0.48, 0.53, 0.57))
	var support_mat := _material(Color(0.31, 0.34, 0.36))
	# Mirror Lake bridge: a raised, collidable crossing between the north-shore settlements.
	_box(Vector3(210, 0.7, 16), Vector3(1120, 0.55, -1120), bridge_mat)
	_add_regional_road_collision(Vector3(210, 0.3, 16), Vector3(1120, 0.55, -1120))
	for side in [-1.0, 1.0]:
		_box(Vector3(210, 1.0, 0.45), Vector3(1120, 1.25, -1120 + side * 8.0), rail_mat)
	for x_offset in [-85.0, -35.0, 35.0, 85.0]:
		_box(Vector3(3.0, 5.0, 3.0), Vector3(1120 + x_offset, -2.0, -1120), support_mat)
	# Short raised approaches meet the shoreline on both ends.
	for side in [-1.0, 1.0]:
		_box(Vector3(24, 0.45, 16), Vector3(1003.0 if side < 0.0 else 1237.0, 0.22, -1120), bridge_mat)
		_add_regional_road_collision(Vector3(24, 0.3, 16), Vector3(1003.0 if side < 0.0 else 1237.0, 0.22, -1120))
	# Suncoast causeway links the two island-side settlements across the lagoon.
	_box(Vector3(300, 0.65, 14), Vector3(0, 0.48, 1250), bridge_mat)
	_add_regional_road_collision(Vector3(300, 0.3, 14), Vector3(0, 0.48, 1250))
	for side in [-1.0, 1.0]:
		_box(Vector3(300, 0.9, 0.4), Vector3(0, 1.0, 1250 + side * 7.0), rail_mat)
	for x_offset in [-105.0, -55.0, 0.0, 55.0, 105.0]:
		_box(Vector3(2.8, 4.5, 2.8), Vector3(x_offset, -1.7, 1250), support_mat)
	# A stepped mountain pass road gives the Redstone region a distinct route.
	var mountain_road := _material(Color(0.12, 0.13, 0.14))
	var pass_points := [
		Vector3(1150, 0.08, -105), Vector3(1190, 0.08, -105),
		Vector3(1190, 0.08, -55), Vector3(1230, 0.08, -55),
		Vector3(1230, 0.08, 5), Vector3(1270, 0.08, 5),
		Vector3(1270, 0.08, 65), Vector3(1310, 0.08, 65),
		Vector3(1310, 0.08, 115)
	]
	for i in range(pass_points.size() - 1):
		var a: Vector3 = pass_points[i]
		var b: Vector3 = pass_points[i + 1]
		var midpoint := (a + b) * 0.5
		if absf(a.x - b.x) > 0.1:
			_box(Vector3(absf(a.x - b.x) + 12.0, 0.16, 10), midpoint, mountain_road)
		else:
			_box(Vector3(10, 0.16, absf(a.z - b.z) + 12.0), midpoint, mountain_road)
		_add_regional_road_collision(Vector3(absf(a.x - b.x) + 12.0 if absf(a.x - b.x) > 0.1 else 10.0, 0.3, absf(a.z - b.z) + 12.0 if absf(a.x - b.x) <= 0.1 else 10.0), midpoint)
	# A rural crossroad links the Greenhaven farm cluster to its access road.
	_box(Vector3(150, 0.16, 9), Vector3(-1120, 0.08, -1120), mountain_road)
	_box(Vector3(9, 0.16, 120), Vector3(-1120, 0.08, -1120), mountain_road)
	_add_regional_road_collision(Vector3(150, 0.3, 9), Vector3(-1120, 0.08, -1120))
	_add_regional_road_collision(Vector3(9, 0.3, 120), Vector3(-1120, 0.08, -1120))


func _build_regional_airfield_and_port() -> void:
	var asphalt := _material(Color(0.075, 0.085, 0.095))
	var concrete := _material(Color(0.43, 0.45, 0.45))
	var white := _material(Color(0.88, 0.89, 0.82))
	var yellow := _material(Color(0.95, 0.72, 0.18))
	var hangar := _material(Color(0.48, 0.53, 0.57))
	var glass := _material(Color(0.18, 0.36, 0.48))
	# Dustland Regional Airfield, positioned clear of the two desert settlements.
	_box(Vector3(230, 0.12, 34), Vector3(-1250, 0.08, -245), asphalt)
	_add_regional_road_collision(Vector3(230, 0.3, 34), Vector3(-1250, 0.08, -245))
	_box(Vector3(72, 0.1, 22), Vector3(-1125, 0.07, -205), asphalt)
	_add_regional_road_collision(Vector3(72, 0.3, 22), Vector3(-1125, 0.07, -205))
	_box(Vector3(44, 0.12, 36), Vector3(-1120, 0.08, -255), concrete)
	_add_regional_road_collision(Vector3(44, 0.3, 36), Vector3(-1120, 0.08, -255))
	for x_offset in range(-105, 106, 30):
		_box(Vector3(1.0, 0.035, 2.4), Vector3(-1250 + float(x_offset), 0.16, -245), white)
	_box(Vector3(34, 0.12, 24), Vector3(-1088, 0.08, -245), concrete)
	_box(Vector3(27, 9, 19), Vector3(-1088, 4.6, -245), hangar)
	_box(Vector3(18, 5.5, 0.35), Vector3(-1088, 3.0, -235.3), glass)
	_box(Vector3(8, 16, 8), Vector3(-1048, 8, -245), concrete)
	_box(Vector3(9, 0.7, 9), Vector3(-1048, 16.3, -245), yellow)
	# Taxiway edge lights and a small service apron.
	for x_offset in [-105.0, -70.0, 70.0, 105.0]:
		for side in [-1.0, 1.0]:
			_box(Vector3(0.7, 0.8, 0.7), Vector3(-1250 + x_offset, 0.4, -245 + side * 20.0), yellow)
	# Silvermist Harbour: two piers, a quay road and compact cargo facilities.
	_box(Vector3(180, 0.16, 12), Vector3(-1000, 0.1, 1280), asphalt)
	_add_regional_road_collision(Vector3(180, 0.3, 12), Vector3(-1000, 0.1, 1280))
	_box(Vector3(100, 0.55, 18), Vector3(-1015, 0.32, 1302), concrete)
	_add_regional_road_collision(Vector3(100, 0.3, 18), Vector3(-1015, 0.32, 1302))
	_box(Vector3(12, 0.55, 86), Vector3(-1060, 0.32, 1350), concrete)
	_box(Vector3(12, 0.55, 86), Vector3(-970, 0.32, 1350), concrete)
	_add_regional_road_collision(Vector3(12, 0.3, 86), Vector3(-1060, 0.32, 1350))
	_add_regional_road_collision(Vector3(12, 0.3, 86), Vector3(-970, 0.32, 1350))
	_box(Vector3(36, 7, 24), Vector3(-1015, 3.6, 1260), hangar)
	_box(Vector3(16, 5, 0.3), Vector3(-1015, 2.8, 1247.7), glass)
	for crane_x in [-1060.0, -970.0]:
		_box(Vector3(2.0, 17, 2.0), Vector3(crane_x, 8.5, 1320), yellow)
		_box(Vector3(18, 1.5, 2.0), Vector3(crane_x + 8.0, 16.5, 1320), yellow)
		_box(Vector3(0.7, 12, 0.7), Vector3(crane_x + 15.0, 9.0, 1320), yellow)
	for lamp_x in [-1080.0, -1035.0, -990.0, -945.0]:
		_box(Vector3(0.5, 7, 0.5), Vector3(lamp_x, 3.5, 1280), white)
	# A short coastal connector ties the harbour quay into the regional road.
	_box(Vector3(9, 0.14, 105), Vector3(-1000, 0.08, 1170), asphalt)
	_add_regional_road_collision(Vector3(9, 0.3, 105), Vector3(-1000, 0.08, 1170))



func _build_regional_facility_access_roads() -> void:
	# Give the airfield and harbour real collidable road links to their regional hubs.
	var road_mat := _material(Color(0.055, 0.065, 0.075))
	var shoulder_mat := _material(Color(0.43, 0.42, 0.37))
	var line_mat := _material(Color(0.92, 0.78, 0.28))
	var routes := [
		{"start":Vector3(-1250, 0.08, -225), "finish":Vector3(-1250, 0.08, 0), "width":10.0},
		{"start":Vector3(-1000, 0.08, 1275), "finish":Vector3(-1120, 0.08, 1120), "width":10.0}
	]
	for route in routes:
		var start: Vector3 = route.start
		var finish: Vector3 = route.finish
		var delta := finish - start
		var length := delta.length()
		var yaw := atan2(delta.x, delta.z)
		var basis := Basis(Vector3.UP, yaw)
		var midpoint := (start + finish) * 0.5
		var road_width: float = route.width
		var road := _box(Vector3(road_width, 0.12, length), midpoint, road_mat)
		road.rotation.y = yaw
		_add_regional_road_collision(Vector3(road_width, 0.34, length), midpoint, yaw)
		for side in [-1.0, 1.0]:
			var shoulder := _box(Vector3(0.9, 0.08, length), midpoint + basis * Vector3(side * (road_width * 0.5 + 0.45), 0.015, 0.0), shoulder_mat)
			shoulder.rotation.y = yaw
		for dash_index in range(int(length / 18.0)):
			var offset := -length * 0.5 + 9.0 + float(dash_index) * 18.0
			var dash := _box(Vector3(0.18, 0.045, 5.0), midpoint + basis * Vector3(0.0, 0.09, offset), line_mat)
			dash.rotation.y = yaw


func _build_regional_ring_roads() -> void:
	# Eight connected regional distributor loops: 16 road sections and four
	# hub access spurs per region. All road surfaces have matching collision.
	var centers := [
		Vector3(0,0,-1250), Vector3(1120,0,-1120),
		Vector3(1250,0,0), Vector3(1120,0,1120),
		Vector3(0,0,1250), Vector3(-1120,0,1120),
		Vector3(-1250,0,0), Vector3(-1120,0,-1120)
	]
	var road_mat := _material(Color(0.075,0.085,0.095))
	var edge_mat := _material(Color(0.78,0.72,0.48))
	for region_index in range(centers.size()):
		var center: Vector3 = centers[region_index]
		var ring_points: Array[Vector3] = []
		for point_index in range(16):
			var angle := float(point_index) * TAU / 16.0
			ring_points.append(center + Vector3(cos(angle) * 270.0, 0.0, sin(angle) * 270.0))
		for point_index in range(16):
			var start: Vector3 = ring_points[point_index]
			var finish: Vector3 = ring_points[(point_index + 1) % 16]
			var delta := finish - start
			var length := delta.length()
			var yaw := atan2(delta.x, delta.z)
			var midpoint := (start + finish) * 0.5
			var road := _box(Vector3(10.0,0.14,length + 1.0), midpoint + Vector3.UP * 0.035, road_mat)
			road.rotation.y = yaw
			_add_regional_road_collision(Vector3(10.0,0.3,length + 1.0), midpoint, yaw)
			var edge := _box(Vector3(0.16,0.045,length), midpoint + Vector3.UP * 0.12, edge_mat)
			edge.rotation.y = yaw
		# Four direct distributor links make each loop reachable from its hub.
		for spoke_index in [0,4,8,12]:
			var endpoint: Vector3 = ring_points[spoke_index]
			var delta := endpoint - center
			var yaw := atan2(delta.x, delta.z)
			var midpoint := (center + endpoint) * 0.5
			var road := _box(Vector3(10.0,0.14,delta.length() + 1.0), midpoint + Vector3.UP * 0.035, road_mat)
			road.rotation.y = yaw
			_add_regional_road_collision(Vector3(10.0,0.3,delta.length() + 1.0), midpoint, yaw)
			for side in [-1.0,1.0]:
				var shoulder := _box(Vector3(0.35,0.08,delta.length()), midpoint + Basis(Vector3.UP,yaw) * Vector3(side * 5.2,0.02,0), edge_mat)
				shoulder.rotation.y = yaw




func _build_regional_service_complexes() -> void:
	var sites := [
		{"name":"PINEWOOD RANGER STATION","hub":Vector3(0,0,-1250),"position":Vector3(0,0,-1535),"color":Color(0.28,0.43,0.25),"type":"RANGER"},
		{"name":"MIRROR LAKE SERVICE LODGE","hub":Vector3(1120,0,-1120),"position":Vector3(1405,0,-1120),"color":Color(0.25,0.48,0.57),"type":"LAKE"},
		{"name":"REDSTONE MOUNTAIN RESCUE","hub":Vector3(1250,0,0),"position":Vector3(1535,0,0),"color":Color(0.52,0.39,0.29),"type":"RESCUE"},
		{"name":"GRAND CANYON VISITOR CENTRE","hub":Vector3(1120,0,1120),"position":Vector3(1405,0,1120),"color":Color(0.62,0.43,0.27),"type":"VISITOR"},
		{"name":"SUNCOAST FERRY TERMINAL","hub":Vector3(0,0,1250),"position":Vector3(0,0,1535),"color":Color(0.24,0.48,0.59),"type":"FERRY"},
		{"name":"SILVERMIST RESEARCH STATION","hub":Vector3(-1120,0,1120),"position":Vector3(-1405,0,1120),"color":Color(0.31,0.45,0.34),"type":"RESEARCH"},
		{"name":"DUSTLAND TRUCK STOP","hub":Vector3(-1250,0,0),"position":Vector3(-1535,0,0),"color":Color(0.58,0.46,0.30),"type":"TRUCK"},
		{"name":"GREENHAVEN FARM CO-OP","hub":Vector3(-1120,0,-1120),"position":Vector3(-1405,0,-1120),"color":Color(0.38,0.52,0.30),"type":"FARM"}
	]
	var road_mat := _material(Color(0.065,0.075,0.085))
	var lot_mat := _material(Color(0.35,0.37,0.36))
	var trim_mat := _material(Color(0.16,0.19,0.2))
	var glass_mat := _material(Color(0.16,0.36,0.46))
	var line_mat := _material(Color(0.9,0.82,0.58))
	for site in sites:
		var hub: Vector3 = site.hub
		var position: Vector3 = site.position
		var delta := position - hub
		var length := delta.length()
		var yaw := atan2(delta.x, delta.z)
		var basis := Basis(Vector3.UP, yaw)
		var midpoint := (hub + position) * 0.5 + Vector3(0,0.04,0)
		var access_road := _box(Vector3(14,0.12,length), midpoint, road_mat)
		access_road.rotation.y = yaw
		_add_regional_road_collision(Vector3(14,0.34,length), midpoint, yaw)
		_box(Vector3(58,0.16,48), position + Vector3(0,0.12,0), lot_mat)
		_add_regional_road_collision(Vector3(58,0.3,48), position + Vector3(0,0.12,0))
		for bay in range(6):
			var bay_x := -22.0 + float(bay) * 8.8
			_box(Vector3(0.22,0.045,15), position + Vector3(bay_x,0.23,-12), line_mat)
		var building_tint: Color = site.color
		var main_building := _box(Vector3(25,8,16), position + basis * Vector3(17,4.2,-3), _material(building_tint))
		main_building.rotation.y = yaw
		var roof := _box(Vector3(27,0.8,18), position + basis * Vector3(17,8.6,-3), _material(building_tint.darkened(0.32)))
		roof.rotation.y = yaw
		var front_glass := _box(Vector3(15,3.2,0.25), position + basis * Vector3(17,4.0,5.1), glass_mat)
		front_glass.rotation.y = yaw
		var garage := _box(Vector3(13,5.5,12), position + basis * Vector3(-17,2.9,-3), trim_mat)
		garage.rotation.y = yaw
		var canopy := _box(Vector3(17,0.65,13), position + basis * Vector3(0,5.0,15), _material(Color(0.82,0.72,0.48)))
		canopy.rotation.y = yaw
		for post_x in [-7.0,7.0]:
			_box(Vector3(0.55,4.8,0.55), position + basis * Vector3(post_x,2.55,11), trim_mat)
			_box(Vector3(0.55,4.8,0.55), position + basis * Vector3(post_x,2.55,19), trim_mat)
		var sign_board := _box(Vector3(15,2.2,0.45), position + basis * Vector3(-26,5.4,22), _material(Color(0.08,0.22,0.24)))
		sign_board.rotation.y = yaw
		var label := Label3D.new()
		label.text = str(site.name)
		label.font_size = 20
		label.outline_size = 5
		label.pixel_size = 0.009
		label.modulate = Color(1.0,0.92,0.72)
		label.position = position + basis * Vector3(-26,5.5,22.3)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(label)
		var category_label := Label3D.new()
		category_label.text = str(site.type) + " SERVICES"
		category_label.font_size = 15
		category_label.outline_size = 4
		category_label.position = position + basis * Vector3(17,2.2,5.25)
		category_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(category_label)

func _build_region_settlements() -> void:
	# Sixteen new named settlements, positioned inside the eight existing outer regions.
	# Names are deliberately checked against the existing 100-city list and region names.
	var settlements := [
		{"name":"TRAILWATCH VILLAGE","pos":Vector3(-82, 0, -1230),"tint":Color(0.35,0.48,0.29),"style":0},
		{"name":"TIMBERLINE CAMP","pos":Vector3(82, 0, -1270),"tint":Color(0.42,0.36,0.27),"style":1},
		{"name":"BLUEWATER HAMLET","pos":Vector3(1060, 0, -1150),"tint":Color(0.28,0.48,0.54),"style":2},
		{"name":"NORTHSHORE MARINA","pos":Vector3(1175, 0, -1050),"tint":Color(0.30,0.52,0.60),"style":3},
		{"name":"QUARRYSIDE TOWN","pos":Vector3(1190, 0, -70),"tint":Color(0.47,0.42,0.34),"style":1},
		{"name":"SUMMIT PASS OUTPOST","pos":Vector3(1310, 0, 70),"tint":Color(0.39,0.43,0.39),"style":0},
		{"name":"CANYON GATE","pos":Vector3(1050, 0, 1110),"tint":Color(0.58,0.39,0.25),"style":2},
		{"name":"MESA CROSSING","pos":Vector3(1180, 0, 1180),"tint":Color(0.62,0.45,0.29),"style":1},
		{"name":"PELICAN KEY","pos":Vector3(-75, 0, 1200),"tint":Color(0.22,0.48,0.56),"style":3},
		{"name":"CORAL POINT","pos":Vector3(80, 0, 1300),"tint":Color(0.26,0.52,0.58),"style":2},
		{"name":"REEDWATER VILLAGE","pos":Vector3(-1150, 0, 1050),"tint":Color(0.31,0.43,0.31),"style":0},
		{"name":"MARSHLIGHT DOCK","pos":Vector3(-1050, 0, 1180),"tint":Color(0.30,0.46,0.43),"style":3},
		{"name":"SANDRIFT JUNCTION","pos":Vector3(-1300, 0, -70),"tint":Color(0.60,0.48,0.32),"style":1},
		{"name":"CACTUS WELLS","pos":Vector3(-1190, 0, 75),"tint":Color(0.55,0.43,0.29),"style":0},
		{"name":"MILLBROOK FARMS","pos":Vector3(-1190, 0, -1180),"tint":Color(0.42,0.52,0.31),"style":2},
		{"name":"ORCHARD BEND","pos":Vector3(-1040, 0, -1080),"tint":Color(0.45,0.55,0.34),"style":1}
	]
	for settlement in settlements:
		_build_region_settlement(settlement.pos, settlement.name, settlement.tint, settlement.style)

func _build_region_settlement(center: Vector3, settlement_name: String, tint: Color, style: int) -> void:
	var road_mat := _material(Color(0.09, 0.10, 0.10))
	var shoulder_mat := _material(Color(0.48, 0.45, 0.37))
	var building_mat := _material(tint)
	# Connect the settlement to its nearest regional highway hub.
	var region_centers: Array[Vector3] = [
		Vector3(0,0,-1250), Vector3(1120,0,-1120), Vector3(1250,0,0), Vector3(1120,0,1120),
		Vector3(0,0,1250), Vector3(-1120,0,1120), Vector3(-1250,0,0), Vector3(-1120,0,-1120)
	]
	var nearest_hub: Vector3 = region_centers[0]
	var nearest_distance: float = center.distance_to(nearest_hub)
	for candidate in region_centers:
		var candidate_position: Vector3 = candidate
		var candidate_distance: float = center.distance_to(candidate_position)
		if candidate_distance < nearest_distance:
			nearest_hub = candidate_position
			nearest_distance = candidate_distance
	if nearest_distance > 1.0:
		var connector_direction: Vector3 = center - nearest_hub
		var connector := _box(Vector3(9, 0.08, nearest_distance), (center + nearest_hub) * 0.5 + Vector3(0, 0.035, 0), road_mat)
		connector.rotation.y = atan2(connector_direction.x, connector_direction.z)
		_add_regional_road_collision(Vector3(9, 0.3, nearest_distance), connector.position, connector.rotation.y)
	# A compact two-street village layout joins the regional access road.
	_box(Vector3(8, 0.08, 150), center + Vector3(0, 0.035, 0), road_mat)
	_box(Vector3(92, 0.08, 7), center + Vector3(0, 0.04, 0), road_mat)
	_add_regional_road_collision(Vector3(8, 0.3, 150), center + Vector3(0, 0.035, 0))
	_add_regional_road_collision(Vector3(92, 0.3, 7), center + Vector3(0, 0.04, 0))
	_box(Vector3(10, 0.06, 154), center + Vector3(0, 0.01, 0), shoulder_mat)
	_box(Vector3(96, 0.06, 9), center + Vector3(0, 0.015, 0), shoulder_mat)
	for side in [-1.0, 1.0]:
		for row in range(2):
			var building_pos := center + Vector3(side * (18.0 + float(row) * 27.0), 0, -30.0 + float(row) * 60.0)
			var height := 5.0 + float((row + style) % 3) * 2.0
			_box(Vector3(13, height, 12), building_pos + Vector3(0, height * 0.5, 0), building_mat)
			_box(Vector3(14, 0.5, 13), building_pos + Vector3(0, height + 0.25, 0), _material(tint.darkened(0.3)))
			_box(Vector3(2.2, 2.5, 0.16), building_pos + Vector3(0, 1.8, -6.1), _material(Color(0.24,0.42,0.55)))
	# Give each settlement a recognisable focal prop without duplicating the existing city landmarks.
	match style:
		0:
			_box(Vector3(3, 13, 3), center + Vector3(0, 6.5, -55), _material(Color(0.35,0.38,0.34)))
			_box(Vector3(8, 1, 8), center + Vector3(0, 13.5, -55), _material(Color(0.72,0.72,0.62)))
		1:
			_box(Vector3(8, 7, 8), center + Vector3(0, 3.5, 55), _material(Color(0.56,0.48,0.35)))
			_box(Vector3(10, 0.7, 10), center + Vector3(0, 7.35, 55), _material(Color(0.22,0.25,0.25)))
		2:
			_box(Vector3(12, 1, 12), center + Vector3(0, 0.55, 55), _material(Color(0.18,0.40,0.30)))
			_box(Vector3(1, 6, 1), center + Vector3(0, 3.5, 55), _material(Color(0.72,0.72,0.62)))
		3:
			_box(Vector3(18, 0.7, 8), center + Vector3(0, 0.5, 55), _material(Color(0.48,0.38,0.25)))
			_box(Vector3(2, 4, 2), center + Vector3(0, 2.5, 55), _material(Color(0.68,0.72,0.73)))

	# Extend every outer settlement with a collidable perimeter street loop.
	# The loop sits beyond the existing houses and connects to all four street arms.
	var loop_points: Array[Vector3] = [
		center + Vector3(0, 0, -95), center + Vector3(70, 0, -95),
		center + Vector3(70, 0, 0), center + Vector3(70, 0, 95),
		center + Vector3(0, 0, 95), center + Vector3(-70, 0, 95),
		center + Vector3(-70, 0, 0), center + Vector3(-70, 0, -95)
	]
	var loop_road_mat := _material(Color(0.075, 0.085, 0.09))
	for segment_index in range(loop_points.size()):
		var start_point: Vector3 = loop_points[segment_index]
		var end_point: Vector3 = loop_points[(segment_index + 1) % loop_points.size()]
		var segment_delta := end_point - start_point
		var segment_length := segment_delta.length()
		var segment_yaw := atan2(segment_delta.x, segment_delta.z)
		var segment_midpoint := (start_point + end_point) * 0.5 + Vector3(0, 0.035, 0)
		_box(Vector3(7.0, 0.08, segment_length), segment_midpoint, loop_road_mat).rotation.y = segment_yaw
		_add_regional_road_collision(Vector3(7.0, 0.3, segment_length), segment_midpoint, segment_yaw)
	# Four short links join the old cross streets to the new perimeter loop.
	var loop_connectors := [
		[center + Vector3(0, 0, -75), center + Vector3(0, 0, -95)],
		[center + Vector3(0, 0, 75), center + Vector3(0, 0, 95)],
		[center + Vector3(-46, 0, 0), center + Vector3(-70, 0, 0)],
		[center + Vector3(46, 0, 0), center + Vector3(70, 0, 0)]
	]
	for connector in loop_connectors:
		var connector_start: Vector3 = connector[0]
		var connector_end: Vector3 = connector[1]
		var connector_delta := connector_end - connector_start
		var connector_length := connector_delta.length()
		var connector_yaw := atan2(connector_delta.x, connector_delta.z)
		var connector_midpoint := (connector_start + connector_end) * 0.5 + Vector3(0, 0.035, 0)
		_box(Vector3(7.0, 0.08, connector_length), connector_midpoint, loop_road_mat).rotation.y = connector_yaw
		_add_regional_road_collision(Vector3(7.0, 0.3, connector_length), connector_midpoint, connector_yaw)
	# Add marked pedestrian-safe edge crossings at the four street connections.
	var crossing_mat := _material(Color(0.88, 0.86, 0.74))
	for crossing_index in range(4):
		var crossing_center: Vector3 = [
			center + Vector3(0, 0.12, -84),
			center + Vector3(0, 0.12, 84),
			center + Vector3(-58, 0.12, 0),
			center + Vector3(58, 0.12, 0)
		][crossing_index]
		for stripe_index in range(4):
			if crossing_index < 2:
				_box(Vector3(4.8, 0.035, 0.55), crossing_center + Vector3(-2.4 + stripe_index * 1.6, 0, 0), crossing_mat)
			else:
				_box(Vector3(0.55, 0.035, 4.8), crossing_center + Vector3(0, 0, -2.4 + stripe_index * 1.6), crossing_mat)
	_build_settlement_road_details(center, settlement_name, style)
	_add_landmark_sign(center + Vector3(0, 14, -72), settlement_name)

func _build_settlement_road_details(center: Vector3, settlement_name: String, style: int) -> void:
	var pole_mat := _material(Color(0.15, 0.17, 0.18))
	var lamp_mat := _material(Color(0.98, 0.82, 0.52))
	var line_mat := _material(Color(0.88, 0.86, 0.72))
	var sign_mat := _material(Color(0.08, 0.25, 0.29))
	for side_x in [-1.0, 1.0]:
		for side_z in [-1.0, 1.0]:
			var lamp_pos := center + Vector3(side_x * 9.0, 0.0, side_z * 9.0)
			_box(Vector3(0.22, 5.8, 0.22), lamp_pos + Vector3(0, 2.9, 0), pole_mat)
			_box(Vector3(1.1, 0.16, 0.32), lamp_pos + Vector3(0.45, 5.65, 0), lamp_mat)
	for dash_index in range(6):
		var z_offset := -58.0 + float(dash_index) * 22.0
		_box(Vector3(0.18, 0.035, 3.8), center + Vector3(0, 0.11, z_offset), line_mat)
	for bar_index in range(6):
		var x_offset := -25.0 + float(bar_index) * 10.0
		_box(Vector3(5.5, 0.04, 0.65), center + Vector3(x_offset, 0.12, -5.2), line_mat)
		_box(Vector3(5.5, 0.04, 0.65), center + Vector3(x_offset, 0.12, 5.2), line_mat)
	var entry_sign := _box(Vector3(8.0, 2.0, 0.22), center + Vector3(0, 4.2, -78.0), sign_mat)
	entry_sign.name = "SettlementEntrySign"
	var entry_label := Label3D.new()
	entry_label.name = "SettlementEntryName"
	entry_label.text = settlement_name
	entry_label.font_size = 24
	entry_label.outline_size = 5
	entry_label.pixel_size = 0.009
	entry_label.modulate = Color(1.0, 0.91, 0.7)
	entry_label.position = center + Vector3(0, 4.2, -77.8)
	entry_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(entry_label)
	if style == 2:
		_box(Vector3(0.7, 3.0, 0.7), center + Vector3(-11, 1.5, 28), _material(Color(0.16, 0.42, 0.3)))
		_box(Vector3(0.7, 3.0, 0.7), center + Vector3(11, 1.5, 28), _material(Color(0.16, 0.42, 0.3)))
	elif style == 3:
		_box(Vector3(1.0, 2.5, 1.0), center + Vector3(-12, 1.25, 30), _material(Color(0.62, 0.68, 0.7)))
		_box(Vector3(1.0, 2.5, 1.0), center + Vector3(12, 1.25, 30), _material(Color(0.62, 0.68, 0.7)))


func _build_outer_region(center: Vector3, region_name: String, tint: Color, kind: int) -> void:
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(340, 340)
	var ground_node := MeshInstance3D.new()
	ground_node.mesh = ground_mesh
	ground_node.position = center + Vector3(0, 0.015, 0)
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = tint
	ground_material.roughness = 1.0
	ground_node.material_override = ground_material
	add_child(ground_node)
	match kind:
		0, 7:
			for i in range(13):
				var angle := float(i) * 2.399963
				var radius := 28.0 + float((i * 17) % 105)
				var tree_pos := center + Vector3(cos(angle) * radius, 0, sin(angle) * radius)
				_box(Vector3(1.2, 9.0, 1.2), tree_pos + Vector3(0, 4.5, 0), _material(Color(0.25, 0.15, 0.09)))
				_box(Vector3(7.0, 8.0, 7.0), tree_pos + Vector3(0, 10.0, 0), _material(Color(0.12, 0.29, 0.13)))
			if kind == 7:
				_box(Vector3(24, 7, 18), center + Vector3(0, 3.5, 0), _material(Color(0.65, 0.53, 0.36)))
				_box(Vector3(7, 12, 7), center + Vector3(25, 6, -18), _material(Color(0.72, 0.68, 0.55)))
		1:
			var lake := PlaneMesh.new()
			lake.size = Vector2(175, 145)
			var water := MeshInstance3D.new()
			water.mesh = lake
			water.position = center + Vector3(0, 0.22, 0)
			water.material_override = _material(Color(0.08, 0.42, 0.62, 0.88))
			add_child(water)
			_box(Vector3(26, 5, 18), center + Vector3(110, 2.5, 70), _material(Color(0.66, 0.58, 0.43)))
		2, 3:
			for i in range(7):
				var peak := center + Vector3(-120 + float(i) * 40, 0, float((i % 3) * 45 - 45))
				var mountain := _box(Vector3(42, 48 + float(i % 3) * 18, 42), peak + Vector3(0, 24 + float(i % 3) * 9, 0), _material(tint.darkened(0.16)))
				mountain.rotation.y = float(i) * 0.31
			_box(Vector3(55, 2, 12), center + Vector3(0, 1, 105), _material(Color(0.2, 0.2, 0.19)))
		4:
			var lagoon := PlaneMesh.new()
			lagoon.size = Vector2(230, 130)
			var lagoon_node := MeshInstance3D.new()
			lagoon_node.mesh = lagoon
			lagoon_node.position = center + Vector3(0, 0.18, 0)
			lagoon_node.material_override = _material(Color(0.06, 0.38, 0.55))
			add_child(lagoon_node)
			for i in range(5):
				_box(Vector3(35, 0.7, 25), center + Vector3(-110 + float(i) * 55, 0.5, 100), _material(Color(0.72, 0.64, 0.42)))
		5:
			for i in range(10):
				var marsh_tree := center + Vector3(-115 + float(i) * 25, 0, float((i % 4) * 28 - 40))
				_box(Vector3(0.8, 6, 0.8), marsh_tree + Vector3(0, 3, 0), _material(Color(0.25, 0.19, 0.12)))
				_box(Vector3(4.5, 3.5, 4.5), marsh_tree + Vector3(0, 7, 0), _material(Color(0.22, 0.31, 0.19)))
		6:
			for i in range(9):
				var dune := _box(Vector3(42, 5 + float(i % 3) * 2, 30), center + Vector3(-100 + float(i) * 24, 2.5, float((i % 3) * 38 - 40)), _material(Color(0.69, 0.52, 0.31)))
				dune.rotation.y = float(i) * 0.22
			_box(Vector3(22, 10, 16), center + Vector3(0, 5, 0), _material(Color(0.52, 0.4, 0.29)))
	_build_region_biome_props(center, kind)
	_add_landmark_sign(center + Vector3(0, 28, -145), region_name)


func _build_region_biome_props(center: Vector3, kind: int) -> void:
	# Lightweight, non-colliding MultiMesh scenery gives every outer biome
	# a recognizable silhouette without creating hundreds of physics bodies.
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261206 + kind * 7919
	var trunk_transforms: Array[Transform3D] = []
	var canopy_transforms: Array[Transform3D] = []
	var ground_detail_transforms: Array[Transform3D] = []
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22
	trunk_mesh.bottom_radius = 0.34
	trunk_mesh.height = 2.0
	var canopy_mesh := SphereMesh.new()
	canopy_mesh.radius = 1.0
	canopy_mesh.height = 2.0
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 1.0
	rock_mesh.height = 2.0
	var detail_mesh := BoxMesh.new()
	detail_mesh.size = Vector3(1.0, 1.0, 1.0)
	var trunk_color := Color(0.27, 0.17, 0.1)
	var canopy_color := Color(0.12, 0.31, 0.15)
	var detail_color := Color(0.42, 0.43, 0.34)

	match kind:
		0:
			trunk_color = Color(0.25, 0.16, 0.1)
			canopy_color = Color(0.09, 0.25, 0.12)
			detail_color = Color(0.18, 0.32, 0.16)
		1:
			trunk_color = Color(0.37, 0.31, 0.2)
			canopy_color = Color(0.16, 0.39, 0.3)
			detail_color = Color(0.62, 0.64, 0.52)
		2, 3:
			trunk_color = Color(0.34, 0.31, 0.27)
			canopy_color = Color(0.48, 0.43, 0.36)
			detail_color = Color(0.38, 0.35, 0.31)
		4:
			trunk_color = Color(0.48, 0.31, 0.16)
			canopy_color = Color(0.13, 0.39, 0.22)
			detail_color = Color(0.73, 0.65, 0.43)
		5:
			trunk_color = Color(0.28, 0.22, 0.14)
			canopy_color = Color(0.22, 0.34, 0.2)
			detail_color = Color(0.36, 0.47, 0.31)
		6:
			trunk_color = Color(0.25, 0.42, 0.2)
			canopy_color = Color(0.31, 0.48, 0.23)
			detail_color = Color(0.68, 0.54, 0.34)
		7:
			trunk_color = Color(0.32, 0.22, 0.13)
			canopy_color = Color(0.16, 0.34, 0.14)
			detail_color = Color(0.53, 0.61, 0.28)

	for index in range(52):
		var angle := rng.randf_range(0.0, TAU)
		var radius := rng.randf_range(72.0, 205.0)
		var offset := Vector2(cos(angle), sin(angle)) * radius
		# Keep scenery clear of the main north/south and east/west access lanes.
		if absf(offset.x) < 16.0 or absf(offset.y) < 16.0:
			continue
		var position := center + Vector3(offset.x, 0.0, offset.y)
		if kind in [0, 7, 4]:
			var height := rng.randf_range(5.5, 9.0) if kind != 4 else rng.randf_range(8.0, 12.0)
			trunk_transforms.append(Transform3D(
				Basis.IDENTITY.scaled(Vector3(0.28, height * 0.5, 0.28)),
				position + Vector3.UP * height * 0.5
			))
			var crown_scale := Vector3(3.4, 3.0, 3.4) if kind != 4 else Vector3(4.2, 1.25, 4.2)
			canopy_transforms.append(Transform3D(
				Basis.IDENTITY.scaled(crown_scale),
				position + Vector3.UP * (height + (2.0 if kind != 4 else 0.2))
			))
		elif kind in [1, 5]:
			var reed_height := rng.randf_range(1.3, 3.2)
			trunk_transforms.append(Transform3D(
				Basis.IDENTITY.scaled(Vector3(0.12, reed_height * 0.5, 0.12)),
				position + Vector3.UP * reed_height * 0.5
			))
			if index % 3 == 0:
				ground_detail_transforms.append(Transform3D(
					Basis.IDENTITY.scaled(Vector3(1.8, 0.35, 1.5)),
					position + Vector3.UP * 0.18
				))
		elif kind in [2, 3]:
			var rock_scale := Vector3(
				rng.randf_range(2.0, 5.0),
				rng.randf_range(1.1, 3.8),
				rng.randf_range(2.0, 5.0)
			)
			ground_detail_transforms.append(Transform3D(
				Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(rock_scale),
				position + Vector3.UP * rock_scale.y * 0.45
			))
		elif kind == 6:
			var cactus_height := rng.randf_range(2.2, 4.8)
			trunk_transforms.append(Transform3D(
				Basis.IDENTITY.scaled(Vector3(0.42, cactus_height * 0.5, 0.42)),
				position + Vector3.UP * cactus_height * 0.5
			))
			if index % 2 == 0:
				ground_detail_transforms.append(Transform3D(
					Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(0.22, 1.0, 0.22)),
					position + Vector3.UP * cactus_height * 0.58
				))
	# Greenhaven gets visible crop rows in addition to scattered farm trees.
	if kind == 7:
		for row in range(9):
			for column in range(12):
				var crop_position := center + Vector3(-92.0 + float(column) * 16.0, 0.45, 55.0 + float(row) * 10.0)
				ground_detail_transforms.append(Transform3D(
					Basis(Vector3.UP, 0.0).scaled(Vector3(0.28, 0.9, 0.28)),
					crop_position
				))
	var detail_material_color := detail_color
	if kind in [2, 3]:
		_add_world_multimesh_batch("BiomeRockClusters_%d" % kind, rock_mesh, ground_detail_transforms, detail_material_color)
	else:
		_add_world_multimesh_batch("BiomeGroundDetails_%d" % kind, detail_mesh, ground_detail_transforms, detail_material_color)
	_add_world_multimesh_batch("BiomeTrunksAndPlants_%d" % kind, trunk_mesh, trunk_transforms, trunk_color)
	_add_world_multimesh_batch("BiomeCanopies_%d" % kind, canopy_mesh, canopy_transforms, canopy_color)


func _build_landmark_districts() -> void:
	_build_airport_district()
	_build_industrial_district()
	_build_city_park()
	_build_waterfront_district()
	_build_stadium_district()
	_build_hospital_district()
	_build_university_district()
	_build_fire_station_district()
	_build_outer_districts()
	_build_100_city_locations()



func _build_outer_districts() -> void:
	_build_outer_landmark(Vector3(0, 0, -420), "NORTH SUBURBS", Color(0.42, 0.62, 0.42), 0)
	_build_outer_landmark(Vector3(0, 0, 420), "SOUTH BEACH", Color(0.18, 0.55, 0.72), 1)
	_build_outer_landmark(Vector3(420, 0, 0), "EAST HILLS", Color(0.38, 0.48, 0.3), 2)
	_build_outer_landmark(Vector3(-420, 0, 0), "WEST PORT", Color(0.36, 0.42, 0.48), 3)
	_build_outer_landmark(Vector3(420, 0, -440), "HILLTOP OBSERVATORY", Color(0.32, 0.34, 0.48), 4)
	_build_outer_landmark(Vector3(420, 0, 440), "GRAND MOTOR CIRCUIT", Color(0.48, 0.34, 0.24), 5)
	_build_outer_landmark(Vector3(-420, 0, 440), "DEFENCE COMPLEX", Color(0.34, 0.4, 0.3), 6)
	_build_outer_landmark(Vector3(-420, 0, -440), "STONE QUARRY", Color(0.48, 0.43, 0.36), 7)

func _build_outer_landmark(center: Vector3, label: String, tint: Color, kind: int) -> void:
	_box(Vector3(34, 0.16, 34), center, _material(tint.darkened(0.35)))
	for side in [-1.0, 1.0]:
		_box(Vector3(1.2, 2.8, 1.2), center + Vector3(side * 20.0, 1.4, -20.0), _material(Color(0.18, 0.2, 0.22)))
		_box(Vector3(1.2, 2.8, 1.2), center + Vector3(side * 20.0, 1.4, 20.0), _material(Color(0.18, 0.2, 0.22)))
	match kind:
		0:
			for i in range(4):
				_box(Vector3(8, 5, 8), center + Vector3(-13 + float(i % 2) * 26, 2.5, -12 + float(i / 2) * 24), _material(tint))
		1:
			_box(Vector3(34, 0.08, 10), center + Vector3(0, 0.14, 13), _material(Color(0.72, 0.66, 0.48)))
			for i in range(6):
				_box(Vector3(1.1, 0.5, 1.1), center + Vector3(-15 + float(i) * 6, 0.5, -12), _material(Color(0.2, 0.48, 0.24)))
		2, 4:
			_box(Vector3(12, 9, 12), center + Vector3(0, 4.5, 0), _material(tint))
			_box(Vector3(18, 0.8, 18), center + Vector3(0, 9.4, 0), _material(tint.lightened(0.25)))
		3:
			for i in range(3):
				_box(Vector3(8, 4, 18), center + Vector3(-13 + float(i) * 13, 2, 0), _material(tint))
		5:
			for i in range(3):
				var angle := float(i) * TAU / 3.0
				_box(Vector3(3, 0.3, 22), center + Vector3(cos(angle) * 12.0, 0.25, sin(angle) * 12.0), _material(Color(0.85, 0.78, 0.35)))
		6:
			_box(Vector3(25, 4, 18), center + Vector3(0, 2, 0), _material(tint))
			_box(Vector3(28, 0.4, 21), center + Vector3(0, 4.2, 0), _material(tint.darkened(0.25)))
		7:
			for i in range(4):
				_box(Vector3(7, 2 + float(i % 2) * 3, 7), center + Vector3(-13 + float(i) * 8, 1.5, 0), _material(tint))
	_add_landmark_sign(center + Vector3(0, 12, -24), label)


func _build_100_city_locations() -> void:
	var base_transforms: Array[Transform3D] = []
	var type_transforms: Array = [[], [], [], [], []]
	var type_colors := [
		Color(0.24, 0.48, 0.72), Color(0.72, 0.42, 0.18),
		Color(0.34, 0.58, 0.36), Color(0.52, 0.42, 0.68),
		Color(0.68, 0.62, 0.34)
	]
	var building_sizes := [
		Vector3(10, 8, 10), Vector3(15, 5, 10), Vector3(12, 4, 8),
		Vector3(8, 10, 8), Vector3(14, 1.2, 14)
	]
	var building_heights := [4.0, 2.5, 2.0, 5.0, 0.6]
	# GPS destinations are populated later by _start_gps(), after the GPS node exists.
	for x_index in range(LOCATION_BLOCK_GRID.size()):
		for z_index in range(LOCATION_BLOCK_GRID.size()):
			var location_index := x_index * LOCATION_BLOCK_GRID.size() + z_index
			var block_x: int = LOCATION_BLOCK_GRID[x_index]
			var block_z: int = LOCATION_BLOCK_GRID[z_index]
			var center := Vector3(block_x * 40.0 + 20.0, 0, block_z * 40.0 + 20.0)
			base_transforms.append(Transform3D(Basis.IDENTITY, center + Vector3(0, 0.08, 0)))
			var kind := location_index % 5
			type_transforms[kind].append(Transform3D(Basis.IDENTITY, center + Vector3(0, building_heights[kind], 0)))
			var sign := Label3D.new()
			sign.name = "LocationSign_%03d" % (location_index + 1)
			sign.text = EXTRA_LOCATION_NAMES[location_index]
			sign.font_size = 22
			sign.position = center + Vector3(0, 12, -13)
			sign.modulate = Color(0.96, 0.96, 0.88)
			sign.outline_size = 6
			add_child(sign)
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(26, 0.16, 26)
	_add_location_multimesh(base_mesh, _material(Color(0.22, 0.25, 0.27)), base_transforms)
	for kind in range(5):
		var structure_mesh := BoxMesh.new()
		structure_mesh.size = building_sizes[kind]
		_add_location_multimesh(structure_mesh, _material(type_colors[kind]), type_transforms[kind])

func _add_location_multimesh(mesh: Mesh, material: Material, transforms: Array) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = transforms.size()
	for i in range(transforms.size()):
		multi.set_instance_transform(i, transforms[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = material
	add_child(node)

func _build_airport_district() -> void:
	var center := Vector3(180, 0, -220)
	_box(Vector3(35, 0.12, 35), center + Vector3.ZERO, _material(Color(0.24, 0.27, 0.29)))
	_box(Vector3(29, 0.08, 7), center + Vector3(0, 0.11, 0), _material(Color(0.075, 0.085, 0.095)))
	for i in range(9):
		_box(Vector3(1.2, 0.035, 0.18), center + Vector3(-12.0 + float(i) * 3.0, 0.17, 0), _material(Color(0.95, 0.94, 0.82)))
	_box(Vector3(12, 3.8, 7), center + Vector3(-9, 1.95, -12), _material(Color(0.52, 0.58, 0.63)))
	_box(Vector3(13, 0.35, 8), center + Vector3(-9, 4.0, -12), _material(Color(0.18, 0.24, 0.31)))
	_box(Vector3(7, 2.6, 5), center + Vector3(10, 1.35, 12), _material(Color(0.68, 0.7, 0.72)))
	# Simple low-poly aircraft on the airport apron.
	_box(Vector3(2.0, 0.8, 9.0), center + Vector3(10, 1.2, 0), _material(Color(0.82, 0.84, 0.86)))
	_box(Vector3(11.0, 0.18, 2.0), center + Vector3(10, 1.35, 0), _material(Color(0.72, 0.76, 0.8)))
	_box(Vector3(4.0, 0.16, 1.2), center + Vector3(10, 1.65, 4.0), _material(Color(0.72, 0.76, 0.8)))
	_box(Vector3(1.8, 3.0, 1.8), center + Vector3(14, 1.5, -12), _material(Color(0.38, 0.48, 0.56)))
	_add_landmark_sign(center + Vector3(0, 5.2, -16), "CITY AIRPORT")


func _build_industrial_district() -> void:
	var center := Vector3(-220, 0, -220)
	_box(Vector3(35, 0.14, 35), center, _material(Color(0.29, 0.3, 0.29)))
	for i in range(3):
		var x := -11.0 + float(i) * 11.0
		_box(Vector3(8, 6.5, 10), center + Vector3(x, 3.25, -6), _material(Color(0.38, 0.42, 0.43)))
		_box(Vector3(8.5, 0.4, 10.5), center + Vector3(x, 6.7, -6), _material(Color(0.19, 0.22, 0.24)))
		_box(Vector3(1.2, 8.5, 1.2), center + Vector3(x + 2.5, 4.25, 5), _material(Color(0.32, 0.34, 0.35)))
	_box(Vector3(12, 1.2, 5), center + Vector3(8, 0.7, 11), _material(Color(0.68, 0.42, 0.16)))
	_add_landmark_sign(center + Vector3(0, 8.0, -15), "INDUSTRIAL YARD")


func _build_city_park() -> void:
	var center := Vector3(180, 0, 180)
	_box(Vector3(35, 0.16, 35), center, _material(Color(0.16, 0.38, 0.2)))
	_box(Vector3(5, 0.08, 30), center + Vector3(0, 0.12, 0), _material(Color(0.68, 0.63, 0.48)))
	_box(Vector3(30, 0.08, 5), center + Vector3(0, 0.13, 0), _material(Color(0.68, 0.63, 0.48)))
	for point in [Vector3(-11, 0, -11), Vector3(11, 0, -11), Vector3(-11, 0, 11), Vector3(11, 0, 11)]:
		_box(Vector3(0.55, 2.4, 0.55), center + point + Vector3.UP * 1.2, _material(Color(0.3, 0.18, 0.1)))
		_box(Vector3(3.0, 2.8, 3.0), center + point + Vector3.UP * 3.2, _material(Color(0.12, 0.32, 0.14)))
	_box(Vector3(5, 0.7, 1.1), center + Vector3(7, 0.55, -5), _material(Color(0.38, 0.25, 0.16)))
	_add_landmark_sign(center + Vector3(0, 4.0, -15), "CENTRAL PARK")


func _build_waterfront_district() -> void:
	var center := Vector3(-220, 0, 180)
	_box(Vector3(35, 0.12, 35), center, _material(Color(0.22, 0.34, 0.31)))
	_box(Vector3(31, 0.08, 13), center + Vector3(0, 0.1, 10), _material(Color(0.08, 0.34, 0.52)))
	_box(Vector3(31, 0.12, 4), center + Vector3(0, 0.18, 1.5), _material(Color(0.55, 0.48, 0.35)))
	_box(Vector3(18, 0.28, 5), center + Vector3(0, 0.35, 7), _material(Color(0.38, 0.25, 0.15)))
	# Small low-poly boats tied to the waterfront pier.
	_box(Vector3(5.5, 0.65, 2.0), center + Vector3(-8, 0.62, 11), _material(Color(0.88, 0.88, 0.82)))
	_box(Vector3(1.8, 1.2, 1.5), center + Vector3(-8, 1.45, 11), _material(Color(0.18, 0.28, 0.38)))
	_box(Vector3(4.8, 0.5, 1.8), center + Vector3(8, 0.55, 14), _material(Color(0.78, 0.28, 0.12)))
	for x in [-8.0, 8.0]:
		for z in [5.0, 9.0]:
			_box(Vector3(0.3, 1.5, 0.3), center + Vector3(x, 1.1, z), _material(Color(0.24, 0.18, 0.12)))
	_add_landmark_sign(center + Vector3(0, 3.5, -15), "WESTERN WATERFRONT")


func _build_stadium_district() -> void:
	var center := Vector3(220, 0, 220)
	_box(Vector3(35, 0.14, 35), center, _material(Color(0.22, 0.25, 0.27)))
	_box(Vector3(25, 4.0, 25), center + Vector3(0, 2.0, 0), _material(Color(0.58, 0.6, 0.62)))
	_box(Vector3(20, 0.45, 20), center + Vector3(0, 4.2, 0), _material(Color(0.12, 0.36, 0.2)))
	_box(Vector3(8, 0.3, 5), center + Vector3(0, 4.6, 0), _material(Color(0.82, 0.82, 0.76)))
	for x in [-14.0, 14.0]:
		for z in [-14.0, 14.0]:
			_box(Vector3(0.35, 8.0, 0.35), center + Vector3(x, 4.0, z), _material(Color(0.2, 0.22, 0.24)))
			_box(Vector3(1.8, 0.25, 1.8), center + Vector3(x, 8.2, z), _material(Color(0.95, 0.82, 0.55)))
	_add_landmark_sign(center + Vector3(0, 7.0, -15), "CITY STADIUM")


func _build_hospital_district() -> void:
	var center := Vector3(220, 0, 20)
	_box(Vector3(35, 0.14, 35), center, _material(Color(0.7, 0.72, 0.72)))
	_box(Vector3(21, 9, 18), center + Vector3(0, 4.5, 0), _material(Color(0.82, 0.85, 0.86)))
	_box(Vector3(23, 0.5, 20), center + Vector3(0, 9.25, 0), _material(Color(0.18, 0.28, 0.36)))
	_box(Vector3(5, 0.22, 1.2), center + Vector3(0, 7.0, -9.2), _material(Color(0.82, 0.08, 0.08)))
	_box(Vector3(1.2, 0.22, 5), center + Vector3(0, 7.0, -9.2), _material(Color(0.82, 0.08, 0.08)))
	_box(Vector3(2.2, 0.18, 1.2), center + Vector3(0, 10.1, 0), _material(Color(0.82, 0.08, 0.08)))
	_box(Vector3(1.2, 0.18, 2.2), center + Vector3(0, 10.1, 0), _material(Color(0.82, 0.08, 0.08)))
	_add_landmark_sign(center + Vector3(0, 11.0, -15), "CITY HOSPITAL")


func _build_university_district() -> void:
	var center := Vector3(-220, 0, 220)
	_box(Vector3(35, 0.14, 35), center, _material(Color(0.36, 0.39, 0.32)))
	_box(Vector3(20, 7, 12), center + Vector3(0, 3.5, -5), _material(Color(0.68, 0.58, 0.43)))
	_box(Vector3(22, 0.45, 14), center + Vector3(0, 7.2, -5), _material(Color(0.22, 0.25, 0.29)))
	_box(Vector3(7, 5, 7), center + Vector3(0, 2.5, 8), _material(Color(0.72, 0.72, 0.66)))
	_box(Vector3(2.0, 5.0, 2.0), center + Vector3(0, 2.5, -12), _material(Color(0.56, 0.46, 0.32)))
	_box(Vector3(8.0, 0.3, 1.2), center + Vector3(0, 5.2, -12), _material(Color(0.2, 0.24, 0.28)))
	_add_landmark_sign(center + Vector3(0, 9.0, -15), "CITY UNIVERSITY")


func _build_fire_station_district() -> void:
	var center := Vector3(-220, 0, 20)
	_box(Vector3(35, 0.14, 35), center, _material(Color(0.32, 0.3, 0.29)))
	_box(Vector3(21, 5.5, 15), center + Vector3(0, 2.75, 0), _material(Color(0.58, 0.16, 0.12)))
	for x in [-6.0, 6.0]:
		_box(Vector3(7, 3.4, 0.18), center + Vector3(x, 1.9, -7.6), _material(Color(0.16, 0.19, 0.22)))
		_box(Vector3(1.2, 1.2, 0.2), center + Vector3(x, 2.0, -7.75), _material(Color(0.88, 0.82, 0.62)))
	_add_landmark_sign(center + Vector3(0, 7.0, -15), "FIRE STATION")


func _add_landmark_sign(at: Vector3, caption: String) -> void:
	var sign := Label3D.new()
	sign.text = caption
	sign.font_size = 36
	sign.position = at
	sign.modulate = Color(0.95, 0.95, 0.88)
	sign.outline_size = 8
	add_child(sign)


func _build_city_shops() -> void:
	var definitions := [
		{"name": "24/7 MARKET", "kind": "snack", "position": Vector3(9, 0, 9), "color": Color(0.12, 0.62, 0.28)},
		{"name": "CITY PHARMACY", "kind": "health", "position": Vector3(49, 0, 9), "color": Color(0.08, 0.58, 0.78)},
		{"name": "AMMO DEPOT", "kind": "ammo", "position": Vector3(-31, 0, 49), "color": Color(0.72, 0.2, 0.12)}
	]
	for data in definitions:
		var at: Vector3 = data.position
		var body := StaticBody3D.new()
		body.position = at + Vector3(0, 2.0, 0)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(4.2, 4.0, 4.2)
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
		_shop_mesh(Vector3(4.0, 3.8, 4.0), at + Vector3(0, 1.9, 0), _material(Color(0.16, 0.18, 0.2)))
		_shop_mesh(Vector3(4.05, 0.22, 4.05), at + Vector3(0, 3.95, 0), _material(data.color))
		_shop_mesh(Vector3(3.3, 1.4, 0.08), at + Vector3(0, 2.2, -2.04), _material(Color(0.12, 0.42, 0.55)))
		_shop_mesh(Vector3(0.9, 2.1, 0.12), at + Vector3(-1.25, 1.1, -2.08), _material(Color(0.32, 0.2, 0.12)))
		var sign := Label3D.new()
		sign.text = data.name
		sign.font_size = 42
		sign.position = at + Vector3(0, 3.35, -2.12)
		sign.modulate = Color.WHITE
		sign.outline_size = 8
		add_child(sign)
		var marker := MeshInstance3D.new()
		var ring := CylinderMesh.new()
		ring.top_radius = 1.6
		ring.bottom_radius = 1.6
		ring.height = 0.08
		marker.mesh = ring
		marker.position = at + Vector3(0, 0.08, -3.2)
		marker.material_override = _material(data.color)
		add_child(marker)
		var shop_interactable := Node3D.new()
		shop_interactable.name = "Interactable_" + str(data.name).replace(" ", "")
		shop_interactable.set_script(SHOP_INTERACTABLE_SCRIPT)
		shop_interactable.set("world", self)
		shop_interactable.set("shop_name", str(data.name))
		shop_interactable.position = at + Vector3(0, 0, -3.2)
		shop_interactable.add_to_group("player_interactables")
		add_child(shop_interactable)
		city_shops.append({"name": data.name, "kind": data.kind, "position": at + Vector3(0, 0, -3.2)})

func _shop_mesh(size: Vector3, at: Vector3, material: Material) -> void:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = at
	mesh_node.material_override = material
	add_child(mesh_node)

func _nearest_city_shop() -> Dictionary:
	if player == null or not player.active:
		return {}
	var nearest: Dictionary = {}
	var best_distance := 8.5
	for shop in city_shops:
		var distance: float = player.global_position.distance_to(shop.position)
		if distance < best_distance:
			best_distance = distance
			nearest = shop
	return nearest

func _use_city_shop() -> void:
	var shop := _nearest_city_shop()
	if shop.is_empty():
		_notify("MOVE CLOSER TO A SHOP")
		return
	match shop.kind:
		"snack":
			if cash_total < 35:
				_notify("MARKET SNACK COSTS $35")
				return
			cash_total -= 35
			player.stamina = 100.0
			player.health = mini(player.max_health, player.health + 15)
			_on_health_changed(player.health)
			_notify("SNACK BOUGHT — HEALTH AND STAMINA RESTORED")
		"health":
			if cash_total < 100 or player.health >= player.max_health:
				_notify("MEDKIT: $100 — HEALTH MUST BE LOW")
				return
			cash_total -= 100
			player.health = player.max_health
			_on_health_changed(player.health)
			_notify("PHARMACY MEDKIT — HEALTH RESTORED")
		"ammo":
			if cash_total < 50 or player.ammo >= player.weapon_capacity[player.weapon_index]:
				_notify("AMMO REFILL: $50")
				return
			cash_total -= 50
			player.reload_weapon()
			_notify("AMMO DEPOT — WEAPON REFILLED")
	_on_cash_collected(0)


func _build_traffic_lights() -> void:
	var phase := 0.0
	var stripe_transforms: Array[Transform3D] = []
	for road_index in range(-15, 16):
		var road := float(road_index) * 40.0
		for side in [-1.0, 1.0]:
			for stripe in range(5):
				var offset: float = float(side) * (6.5 + float(stripe) * 0.85)
				stripe_transforms.append(Transform3D(Basis.IDENTITY, Vector3(road, 0.065, offset)))
				var rotated := Basis(Vector3.UP, PI * 0.5)
				stripe_transforms.append(Transform3D(rotated, Vector3(offset, 0.065, road)))
	# Place coordinated signals at a distributed set of real city intersections.
	# One signal per road axis avoids creating hundreds of redundant light nodes.
	for x_index in range(-15, 16, 3):
		for z_index in range(-15, 16, 3):
			var intersection := Vector3(float(x_index) * 40.0, 0.0, float(z_index) * 40.0)
			var vertical_light = TRAFFIC_LIGHT_SCRIPT.new()
			vertical_light.position = intersection
			vertical_light.direction_axis = Vector3.FORWARD
			vertical_light.phase_offset = phase
			phase += 3.5
			add_child(vertical_light)
			var horizontal_light = TRAFFIC_LIGHT_SCRIPT.new()
			horizontal_light.position = intersection
			horizontal_light.rotation.y = PI * 0.5
			horizontal_light.direction_axis = Vector3.RIGHT
			horizontal_light.phase_offset = phase
			phase += 3.5
			add_child(horizontal_light)
	var stripe_mesh := BoxMesh.new()
	stripe_mesh.size = Vector3(8.0, 0.04, 0.42)
	var crosswalks := MultiMesh.new()
	crosswalks.transform_format = MultiMesh.TRANSFORM_3D
	crosswalks.mesh = stripe_mesh
	crosswalks.instance_count = stripe_transforms.size()
	for i in range(stripe_transforms.size()):
		crosswalks.set_instance_transform(i, stripe_transforms[i])
	var crosswalk_node := MultiMeshInstance3D.new()
	crosswalk_node.name = "CityCrosswalkMarkings"
	crosswalk_node.multimesh = crosswalks
	var stripe_material := StandardMaterial3D.new()
	stripe_material.albedo_color = Color(0.82, 0.84, 0.82)
	crosswalk_node.material_override = stripe_material
	add_child(crosswalk_node)

func _spawn_vehicle() -> void:
	car = CAR_SCRIPT.new()
	car.vehicle_label = "RED SPORTS CAR"
	car.paint_color = paint_colors[paint_index]
	car.position = Vector3(3, 0.8, 5)
	car.fuel = saved_fuel
	car.speed_upgrade_level = saved_speed_upgrade
	car.handling_upgrade_level = saved_handling_upgrade
	car.max_speed = 28.0 + float(saved_speed_upgrade) * 4.0
	add_child(car)
	car.set_weather(weather_mode)
	var blue_car = CAR_SCRIPT.new()
	blue_car.vehicle_label = "BLUE COUPE"
	blue_car.handling_profile = 2
	blue_car.paint_color = Color(0.04, 0.22, 0.85)
	blue_car.max_speed = 32.0
	blue_car.position = Vector3(43, 0.8, 5)
	add_child(blue_car)
	blue_car.set_weather(weather_mode)
	var yellow_car = CAR_SCRIPT.new()
	yellow_car.vehicle_label = "YELLOW TAXI"
	yellow_car.handling_profile = 1
	yellow_car.paint_color = Color(0.95, 0.68, 0.04)
	yellow_car.max_speed = 24.0
	yellow_car.position = Vector3(-43, 0.8, 5)
	add_child(yellow_car)
	yellow_car.set_weather(weather_mode)
	var supercar = CAR_SCRIPT.new()
	supercar.vehicle_label = "NEON V12 SUPERCAR"
	supercar.is_supercar = true
	supercar.handling_profile = 2
	supercar.paint_color = Color(0.015, 0.045, 0.12)
	supercar.max_speed = 240.0 / 3.6 / 1.12
	supercar.position = Vector3(83, 0.8, 5)
	supercar.nitro = 100.0
	supercar.fuel = 100.0
	add_child(supercar)
	supercar.set_weather(weather_mode)
	var motorcycle := MOTORCYCLE_SCRIPT.new() as CityVehicle
	motorcycle.vehicle_label = "STREET MOTORCYCLE"
	motorcycle.paint_color = Color(0.86, 0.08, 0.045)
	motorcycle.position = Vector3(123, 0.8, 5)
	add_child(motorcycle)
	motorcycle.set_weather(weather_mode)
	var truck := TRUCK_SCRIPT.new() as CityVehicle
	truck.vehicle_label = "HEAVY DELIVERY TRUCK"
	truck.paint_color = Color(0.12, 0.32, 0.52)
	truck.position = Vector3(-83, 0.8, 5)
	add_child(truck)
	truck.set_weather(weather_mode)

func _spawn_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.position = Vector3(-3, 0.2, 5)
	# The player.vehicle reference is reserved for an occupied vehicle; parked cars are not player state.
	player.respawn_position = checkpoint_position
	player.weapon_ammo = saved_weapon_ammo.duplicate()
	player.weapon_reserve = saved_weapon_reserve.duplicate()
	player.weapon_index = clampi(saved_weapon_index, 0, 2)
	player.max_health = 100 + (player_level - 1) * 5
	player.health = clampi(saved_player_health, 1, player.max_health)
	player.set_max_stamina(100.0, true)
	player.consume_stamina(maxf(0.0, 100.0 - saved_player_stamina))
	player.set_max_shield(100.0, true)
	player.set_shield(saved_player_shield)
	player.set_armor_maximum(100.0, true)
	player.set_armor(saved_player_armor)
	player.walk_speed = 6.0 + float(player_level - 1) * 0.05
	player.sprint_speed = 9.0 + float(player_level - 1) * 0.15
	player.ammo = player.weapon_ammo[player.weapon_index]
	player.health_changed.connect(_on_health_changed)
	player.interaction_available.connect(_on_player_interaction_available)
	player.customization_changed.connect(_on_player_customization_changed)
	player.ammo_changed.connect(_on_ammo_changed)
	player.weapon_changed.connect(_on_weapon_changed)
	car.vehicle_health_changed.connect(_on_vehicle_health_changed)
	if car.has_signal("vehicle_destroyed"):
		car.vehicle_destroyed.connect(_on_mission_vehicle_destroyed)
	add_child(player)
	if not saved_player_appearance.is_empty():
		player.apply_customization(saved_player_appearance, false)

func _spawn_city_life() -> void:
	var population_rng := RandomNumberGenerator.new()
	population_rng.seed = 20261207
	for i in range(56):
		var pedestrian := PEDESTRIAN_SCRIPT.new()
		var block_x := population_rng.randi_range(-15, 14)
		var block_z := population_rng.randi_range(-15, 14)
		while _is_special_city_plot(block_x, block_z):
			block_x = population_rng.randi_range(-15, 14)
			block_z = population_rng.randi_range(-15, 14)
		var sidewalk_axis := population_rng.randi_range(0, 1)
		var sidewalk_side := -1.0 if population_rng.randf() < 0.5 else 1.0
		var offset := population_rng.randf_range(11.0, 14.0) * sidewalk_side
		var along := population_rng.randf_range(-7.0, 7.0)
		var local_x := offset if sidewalk_axis == 0 else along
		var local_z := along if sidewalk_axis == 0 else offset
		pedestrian.position = Vector3(block_x * 40.0 + 20.0 + local_x, 0.2, block_z * 40.0 + 20.0 + local_z)
		pedestrian.cash_dropped.connect(_spawn_cash_drop)
		add_child(pedestrian)
	police = POLICE_SCRIPT.new()
	police.position = Vector3(0, 0.2, -28)
	police.target = null
	add_child(police)
	police.arrest_requested.connect(_on_police_arrest_requested)
	police_dispatch = POLICE_DISPATCH_SCRIPT.new() as CityPoliceDispatch
	police_dispatch.name = "PoliceDispatch"
	add_child(police_dispatch)
	police_dispatch.configure(self, police)
	police_dispatch.radio_message.connect(_on_police_radio_message)

func _spawn_traffic_and_cash() -> void:
	# Populate all fifteen north/south avenues, not only the original central streets.
	for road_index in range(-15, 16):
		for lane_index in range(2):
			var traffic := TRAFFIC_SCRIPT.new()
			var lane_x := float(road_index) * 40.0 + (-2.5 if lane_index == 0 else 2.5)
			traffic.position = Vector3(lane_x, 0.15, -560.0 + float((road_index + 15) * 37 + lane_index * 18))
			traffic.travel_axis = Vector3.FORWARD if (road_index + lane_index) % 2 == 0 else Vector3.BACK
			traffic.vehicle_class = posmod(road_index * 3 + lane_index * 2 + 30, 6)
			traffic.speed = 5.0 + float((road_index + lane_index + 30) % 4) * 1.2
			traffic.travel_limit = 570.0
			traffic.near_miss.connect(_on_near_miss_reward)
			add_child(traffic)
	# Add cross-city traffic on every east/west avenue as well.
	for road_index in range(-15, 16):
		for lane_index in range(2):
			var cross_traffic := TRAFFIC_SCRIPT.new()
			var lane_z := float(road_index) * 40.0 + (-2.5 if lane_index == 0 else 2.5)
			cross_traffic.position = Vector3(-560.0 + float((road_index + 15) * 37 + lane_index * 18), 0.15, lane_z)
			cross_traffic.travel_axis = Vector3.RIGHT if (road_index + lane_index) % 2 == 0 else Vector3.LEFT
			cross_traffic.vehicle_class = posmod(road_index * 5 + lane_index * 3 + 45, 6)
			cross_traffic.speed = 5.5 + float((road_index + lane_index + 30) % 4) * 1.2
			cross_traffic.travel_limit = 570.0
			cross_traffic.near_miss.connect(_on_near_miss_reward)
			add_child(cross_traffic)
	var cash_spots: Array[Vector3] = [
		Vector3(-3, 1, -22), Vector3(-3, 1, -50), Vector3(-3, 1, -78),
		Vector3(37, 1, -105), Vector3(-43, 1, -132), Vector3(77, 1, 65),
		Vector3(-83, 1, 105), Vector3(117, 1, -25), Vector3(-123, 1, 25),
		Vector3(37, 1, 145), Vector3(-43, 1, 65), Vector3(117, 1, 115),
		Vector3(157, 1, -115), Vector3(-163, 1, -85), Vector3(157, 1, 155),
		Vector3(-163, 1, 145), Vector3(77, 1, -165), Vector3(-83, 1, -165),
		Vector3(117, 1, 175), Vector3(-123, 1, -175)
	]
	for spot in cash_spots:
		var pickup := CASH_SCRIPT.new()
		pickup.position = spot
		pickup.collected.connect(_on_cash_collected)
		add_child(pickup)

func _on_near_miss_reward(amount: int) -> void:
	_on_cash_collected(amount)
	_notify("NEAR MISS BONUS +$%d" % amount)

func _on_cash_collected(amount: int) -> void:
	cash_total += amount
	if achievement_manager and amount > 0:
		achievement_manager.record("cash_earned", amount)
		achievement_manager.record("cash_pickups")
	if amount > 0:
		_award_xp(maxi(1, int(amount / 10)))
	if money_label:
		money_label.text = "CASH: $" + str(cash_total)
	_save_game()

func _start_missions() -> void:
	missions = MISSION_SCRIPT.new()
	missions.player = player
	missions.car = car
	missions.world = self
	missions.mission_index = saved_mission_index
	missions.mission_attempts = saved_mission_attempts
	missions.completed = saved_missions_complete
	missions.mission_updated.connect(_on_mission_updated)
	missions.dialogue_changed.connect(_on_dialogue_changed)
	missions.reward_earned.connect(_on_mission_reward)
	missions.progress_changed.connect(_on_mission_progress_changed)
	missions.objective_progress_changed.connect(_on_objective_progress_changed)
	missions.attempt_count_changed.connect(_on_mission_attempt_changed)
	missions.campaign_stats_changed.connect(_on_campaign_stats_changed)
	missions.restore_campaign_stats(saved_campaign_stats)
	if player and player.has_signal("player_died"):
		player.player_died.connect(_on_player_died)
	add_child(missions)

func _on_mission_progress_changed(index: int, is_complete: bool) -> void:
	saved_mission_index = index
	saved_missions_complete = is_complete
	_save_game()


func _on_mission_attempt_changed(attempts: int) -> void:
	saved_mission_attempts = maxi(1, attempts)
	_save_game()

func _on_campaign_stats_changed(stats: Dictionary) -> void:
	saved_campaign_stats = stats.duplicate(true)
	_save_game()

func _on_mission_updated(title: String, progress: String) -> void:
	if mission_label:
		mission_label.text = title + " — " + progress

func _on_objective_progress_changed(progress: String) -> void:
	if mission_progress_label:
		mission_progress_label.text = progress

func _on_mission_retry_pressed() -> void:
	if missions:
		wanted_level = 0
		escape_time = 0.0
		if police_dispatch:
			police_dispatch.clear_response(player.global_position if player else Vector3.ZERO)
		if wanted_label:
			wanted_label.text = "WANTED: CLEAR"
		missions.retry_current_mission()

func _on_player_died() -> void:
	if missions:
		missions.fail_current_mission("YOU WERE TAKEN DOWN")

func _on_mission_vehicle_destroyed() -> void:
	if missions and player and car and car.get("driver") == player:
		missions.fail_current_mission("YOUR VEHICLE WAS DESTROYED")

func _on_mission_reward(amount: int) -> void:
	cash_total += amount
	if achievement_manager:
		achievement_manager.record("cash_earned", amount)
	if achievement_manager:
		achievement_manager.record("missions", 1)
	_award_xp(maxi(20, int(amount / 8)))
	if money_label:
		money_label.text = "CASH: $" + str(cash_total)
	_save_game()


func _build_police_jail() -> void:
	# Remote holding block is kept outside the playable city grid.
	var floor_mat := _material(Color(0.22, 0.24, 0.26))
	var wall_mat := _material(Color(0.36, 0.39, 0.42))
	var trim_mat := _material(Color(0.12, 0.15, 0.18))
	var center := jail_cell_position
	_box(Vector3(24, 0.35, 20), center + Vector3(0, -0.18, 0), floor_mat)
	_box(Vector3(24, 7, 0.5), center + Vector3(0, 3.5, -10), wall_mat)
	_box(Vector3(24, 7, 0.5), center + Vector3(0, 3.5, 10), wall_mat)
	_box(Vector3(0.5, 7, 20), center + Vector3(-12, 3.5, 0), wall_mat)
	_box(Vector3(0.5, 7, 20), center + Vector3(12, 3.5, 0), wall_mat)
	_box(Vector3(24, 0.5, 20), center + Vector3(0, 7.0, 0), trim_mat)
	# Barred front wall with a clear doorway in the centre.
	for x_offset in [-10.5, -8.5, -6.5, -4.5, 4.5, 6.5, 8.5, 10.5]:
		_box(Vector3(0.22, 5.6, 0.22), center + Vector3(x_offset, 2.8, -9.65), trim_mat)
	_box(Vector3(7.0, 0.22, 0.22), center + Vector3(-8.5, 5.7, -9.65), trim_mat)
	_box(Vector3(7.0, 0.22, 0.22), center + Vector3(8.5, 5.7, -9.65), trim_mat)
	var sign := Label3D.new()
	sign.text = "CITY POLICE — TEMPORARY HOLDING"
	sign.font_size = 28
	sign.outline_size = 6
	sign.position = center + Vector3(0, 5.8, -9.2)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)
	var bed := _box(Vector3(3.0, 0.45, 1.2), center + Vector3(-7.0, 0.55, 5.5), trim_mat)
	bed.name = "HoldingCellBench"

func _on_police_radio_message(message: String) -> void:
	police_radio_text = message
	police_radio_timer = 3.5
	if mission_label:
		mission_label.text = message

func _update_police_radio(delta: float) -> void:
	if police_radio_timer <= 0.0:
		return
	police_radio_timer = maxf(0.0, police_radio_timer - delta)
	if wanted_label:
		wanted_label.text = "POLICE RADIO: " + police_radio_text


func _apply_handcuffs() -> void:
	_remove_handcuffs()
	handcuff_visual = Node3D.new()
	handcuff_visual.name = "PoliceHandcuffs"
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.55, 0.62, 0.68)
	metal.metallic = 0.92
	metal.roughness = 0.22
	for side in [-1.0, 1.0]:
		var cuff := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 0.055
		ring.outer_radius = 0.09
		cuff.mesh = ring
		cuff.position = Vector3(side * 0.27, 0.72, 0.14)
		cuff.rotation.x = deg_to_rad(90.0)
		cuff.scale = Vector3(0.85, 0.85, 0.85)
		cuff.material_override = metal
		handcuff_visual.add_child(cuff)
	var chain := MeshInstance3D.new()
	var chain_mesh := BoxMesh.new()
	chain_mesh.size = Vector3(0.28, 0.045, 0.045)
	chain.mesh = chain_mesh
	chain.position = Vector3(0.0, 0.72, 0.14)
	chain.material_override = metal
	handcuff_visual.add_child(chain)
	player.add_child(handcuff_visual)

func _remove_handcuffs() -> void:
	if handcuff_visual and is_instance_valid(handcuff_visual):
		handcuff_visual.queue_free()
	handcuff_visual = null


func _on_police_arrest_requested(suspect: Node3D) -> void:
	if player_in_jail or wanted_level <= 0 or suspect != player:
		return
	if player == null or not is_instance_valid(player):
		return
	if player.vehicle is CityVehicle and player.vehicle.driver == player:
		player.vehicle.exit_vehicle()
	player_in_jail = true
	jail_timer = 20.0
	jail_escape_progress = 0.0
	player.velocity = Vector3.ZERO
	player.active = false
	player.set_physics_process(false)
	player.global_position = jail_cell_position + Vector3(0, 0.1, 0)
	player.rotation = Vector3.ZERO
	player.health = maxi(45, player.health)
	_apply_handcuffs()
	wanted_level = 0
	escape_time = 0.0
	wanted_visual_lost_time = 0.0
	wanted_escalation_timer = 0.0
	if cash_total > 0:
		cash_total = maxi(0, cash_total - 150)
	if money_label:
		money_label.text = "CASH: $" + str(cash_total)
	if police_dispatch:
		police_dispatch.clear_response(jail_cell_position)
	if police and is_instance_valid(police):
		police.begin_search(police.global_position, 1.0)
	if wanted_label:
		wanted_label.text = "ARRESTED — HOLDING 20s | INTERACT TO ESCAPE"
	if mission_label:
		mission_label.text = "POLICE ARREST: $150 FINE — WAIT OR ESCAPE"
	_save_game()

func _update_jail_state(delta: float) -> void:
	if not player_in_jail:
		return
	jail_timer = maxf(0.0, jail_timer - delta)
	if Input.is_action_pressed("interact"):
		jail_escape_progress = minf(5.0, jail_escape_progress + delta)
	else:
		jail_escape_progress = maxf(0.0, jail_escape_progress - delta * 0.65)
	if wanted_label:
		wanted_label.text = "HOLDING: %ds | ESCAPE: %d%% (HOLD E)" % [int(ceil(jail_timer)), int(jail_escape_progress / 5.0 * 100.0)]
	if jail_escape_progress >= 5.0:
		_release_from_jail(true)
	elif jail_timer <= 0.0:
		_release_from_jail(false)

func _release_from_jail(escaped: bool) -> void:
	player_in_jail = false
	_remove_handcuffs()
	jail_timer = 0.0
	jail_escape_progress = 0.0
	player.global_position = checkpoint_position + Vector3(0, 0.2, 0)
	player.velocity = Vector3.ZERO
	player.active = true
	player.set_physics_process(true)
	player.health = maxi(55, player.health)
	if escaped:
		wanted_level = 1
		if police_dispatch:
			var chase_target: Node3D = player.vehicle if player.vehicle is CityVehicle and player.vehicle.driver == player else player
			police_dispatch.raise_wanted(wanted_level, chase_target)
		if wanted_label:
			wanted_label.text = "JAILBREAK — WANTED LEVEL 1"
		if mission_label:
			mission_label.text = "YOU ESCAPED HOLDING — POLICE ARE SEARCHING"
	else:
		wanted_level = 0
		if wanted_label:
			wanted_label.text = "RELEASED — WANTED LEVEL CLEARED"
		if mission_label:
			mission_label.text = "RELEASED FROM POLICE HOLDING"
	_save_game()

func _update_police_pursuit(delta: float) -> void:
	if player_in_jail or wanted_level <= 0 or player == null or not is_instance_valid(player):
		return
	var chase_target: Node3D = player.vehicle if player.vehicle is CityVehicle and player.vehicle.driver == player else player
	if police_dispatch:
		if police_dispatch.target != chase_target:
			police_dispatch.update_target(chase_target)
		if police and is_instance_valid(police) and police.target == null and police.has_method("_has_line_of_sight") and police.call("_has_line_of_sight", chase_target):
			police_dispatch.reacquire_target(chase_target)
	var visual := false
	if police and is_instance_valid(police) and police.target != null:
		visual = bool(police.get("visual_contact"))
	if visual:
		wanted_visual_lost_time = 0.0
		wanted_escalation_timer += delta
	else:
		wanted_visual_lost_time += delta
		wanted_escalation_timer = 0.0
	if wanted_escalation_timer >= 20.0 and wanted_level < 5:
		wanted_escalation_timer = 0.0
		wanted_level += 1
		if police_dispatch:
			police_dispatch.escalate(wanted_level)
	if wanted_visual_lost_time >= 22.0:
		if achievement_manager:
			achievement_manager.record("police_escapes")
		wanted_level = 0
		wanted_visual_lost_time = 0.0
		wanted_escalation_timer = 0.0
		escape_time = 0.0
		if police_dispatch:
			police_dispatch.clear_response(player.global_position)
		if wanted_label:
			wanted_label.text = "WANTED: CLEAR — YOU LOST THE SEARCH TEAMS"
		if mission_label:
			mission_label.text = "POLICE SEARCH ENDED — YOU ESCAPED"
		_save_game()
	if wanted_label and wanted_level > 0:
		wanted_label.text = "WANTED: " + "★".repeat(wanted_level) + " | " + ("VISUAL CONTACT" if visual else "SEARCHING") + " | ESCAPE %ds" % int(maxf(0.0, 22.0 - wanted_visual_lost_time))


func _start_police_chase() -> void:
	if player_in_jail or player == null or not is_instance_valid(player):
		return
	wanted_level = mini(5, wanted_level + 1)
	escape_time = 0.0
	if faction_manager:
		faction_manager.record_crime(player.global_position, 15)
	var chase_target: Node3D = player.vehicle if player.vehicle is CityVehicle and player.vehicle.driver == player else player
	if police_dispatch:
		police_dispatch.raise_wanted(wanted_level, chase_target)
	if mission_label:
		mission_label.text = "WANTED LEVEL %d — POLICE RESPONSE INCOMING" % wanted_level
	if wanted_label:
		wanted_label.text = "WANTED: " + "★".repeat(wanted_level) + "   ESCAPE: 12s"


func _build_dialogue_panel(layer: CanvasLayer) -> void:
	dialogue_panel = PanelContainer.new()
	dialogue_panel.set_anchor(SIDE_LEFT, 0.0)
	dialogue_panel.set_anchor(SIDE_TOP, 1.0)
	dialogue_panel.set_anchor(SIDE_RIGHT, 1.0)
	dialogue_panel.set_anchor(SIDE_BOTTOM, 1.0)
	dialogue_panel.offset_left = 18.0
	dialogue_panel.offset_top = -178.0
	dialogue_panel.offset_right = -18.0
	dialogue_panel.offset_bottom = -18.0
	dialogue_panel.custom_minimum_size = Vector2(0, 160)
	dialogue_panel.visible = false
	layer.add_child(dialogue_panel)
	var content := VBoxContainer.new()
	dialogue_panel.add_child(content)
	dialogue_speaker_label = Label.new()
	dialogue_speaker_label.add_theme_font_size_override("font_size", 18)
	content.add_child(dialogue_speaker_label)
	dialogue_line_label = Label.new()
	dialogue_line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_line_label.custom_minimum_size = Vector2(580, 76)
	dialogue_line_label.add_theme_font_size_override("font_size", 16)
	content.add_child(dialogue_line_label)
	dialogue_continue_button = Button.new()
	dialogue_continue_button.text = "CONTINUE  •  E / ENTER"
	dialogue_continue_button.pressed.connect(_on_dialogue_continue_pressed)
	content.add_child(dialogue_continue_button)

func _on_dialogue_changed(speaker: String, line: String, visible: bool, line_number: int, line_total: int) -> void:
	if dialogue_panel == null:
		return
	dialogue_panel.visible = visible
	if visible:
		dialogue_speaker_label.text = speaker + "   •   %d / %d" % [line_number, line_total]
		dialogue_line_label.text = line
		dialogue_continue_button.text = "CONTINUE  •  E / ENTER" if not OS.has_feature("mobile") else "TAP TO CONTINUE"

func _on_dialogue_continue_pressed() -> void:
	if missions:
		missions.advance_dialogue()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	var label := Label.new()
	label.text = "OPEN WORLD CRIME CITY   |   E: ENTER / EXIT NEAREST CAR"
	label.add_theme_font_size_override("font_size", 18)
	panel.add_child(label)
	layer.add_child(panel)
	money_label = Label.new()
	money_label.text = "CASH: $" + str(cash_total)
	money_label.position = Vector2(18, 54)
	money_label.add_theme_font_size_override("font_size", 18)
	layer.add_child(money_label)
	vehicle_health_label = Label.new()
	vehicle_health_label.text = "CAR: 100"
	vehicle_health_label.position = Vector2(18, 102)
	vehicle_health_label.add_theme_font_size_override("font_size", 18)
	layer.add_child(vehicle_health_label)
	health_label = Label.new()
	health_label.text = "HEALTH: 100"
	health_label.position = Vector2(18, 78)
	health_label.add_theme_font_size_override("font_size", 18)
	layer.add_child(health_label)
	var hint := Label.new()
	hint.text = "WASD: MOVE / DRIVE   SPACE: JUMP   V: HANDBRAKE   N: NITRO   5: DRIVE MODE   6: CRUISE   7: ENGINE   8: LIGHTS   L: CAMERA VIEW   G: HORN"
	hint.position = Vector2(18, 130)
	hint.add_theme_font_size_override("font_size", 15)
	layer.add_child(hint)
	wanted_label = Label.new()
	wanted_label.text = "WANTED: CLEAR"
	wanted_label.position = Vector2(18, 156)
	wanted_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(wanted_label)
	mission_label = Label.new()
	mission_label.text = "MISSION 1: Enter your red car (E)"
	mission_label.position = Vector2(18, 182)
	layer.add_child(mission_label)
	mission_progress_label = Label.new()
	mission_progress_label.text = "MISSION STATUS: PREPARING"
	mission_progress_label.position = Vector2(18, 208)
	mission_progress_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(mission_progress_label)
	mission_retry_button = Button.new()
	mission_retry_button.text = "RESTART MISSION  •  R"
	mission_retry_button.position = Vector2(18, 232)
	mission_retry_button.custom_minimum_size = Vector2(190, 30)
	mission_retry_button.pressed.connect(_on_mission_retry_pressed)
	layer.add_child(mission_retry_button)
	_build_dialogue_panel(layer)
	speed_label = Label.new()
	speed_label.text = "SPEED: 0 km/h"
	speed_label.position = Vector2(18, 276)
	speed_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(speed_label)
	transmission_label = Label.new()
	transmission_label.text = "DRIVE: --"
	transmission_label.position = Vector2(18, 328)
	transmission_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(transmission_label)
	interaction_prompt_label = Label.new()
	interaction_prompt_label.name = "PlayerInteractionPrompt"
	interaction_prompt_label.text = ""
	interaction_prompt_label.position = Vector2(18, 458)
	interaction_prompt_label.add_theme_font_size_override("font_size", 17)
	interaction_prompt_label.visible = false
	layer.add_child(interaction_prompt_label)
	stamina_label = Label.new()
	stamina_label.text = "STAMINA: 100%"
	stamina_label.position = Vector2(18, 302)
	stamina_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(stamina_label)
	combat_label = Label.new()
	combat_label.text = "SHIELD 100/100 | ARMOR 100 | RELOAD READY"
	combat_label.position = Vector2(18, 432)
	combat_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(combat_label)
	status_label = Label.new()
	status_label.text = "C GARAGE | 1 SPEED | 2 HANDLING | 3 PAINT | 4 FUEL"
	status_label.position = Vector2(340, 572)
	status_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(status_label)
	clock_hud = Label.new()
	clock_hud.position = Vector2(18, 354)
	clock_hud.add_theme_font_size_override("font_size", 14)
	layer.add_child(clock_hud)
	fuel_label = Label.new()
	fuel_label.position = Vector2(18, 380)
	fuel_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(fuel_label)
	nitro_label = Label.new()
	nitro_label.position = Vector2(18, 406)
	nitro_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(nitro_label)
	garage_hint = Label.new()
	garage_hint.position = Vector2(340, 468)
	garage_hint.add_theme_font_size_override("font_size", 14)
	layer.add_child(garage_hint)
	weather_label = Label.new()
	weather_label.position = Vector2(340, 494)
	weather_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(weather_label)
	bank_label = Label.new()
	bank_label.text = "BANK: $" + str(bank_balance)
	bank_label.position = Vector2(340, 520)
	bank_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(bank_label)
	safehouse_hint = Label.new()
	safehouse_hint.position = Vector2(340, 546)
	safehouse_hint.add_theme_font_size_override("font_size", 14)
	layer.add_child(safehouse_hint)
	var minimap_script = preload("res://scripts/minimap.gd")
	minimap = minimap_script.new()
	minimap.position = Vector2(1095, 18)
	minimap.size = Vector2(165, 165)
	layer.add_child(minimap)
	district_label = Label.new()
	district_label.text = "DOWNTOWN"
	district_label.position = Vector2(340, 234)
	district_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(district_label)
	package_label = Label.new()
	package_label.text = "HIDDEN PACKAGES: %d / %d" % [saved_packages.size(), package_total]
	package_label.position = Vector2(340, 260)
	package_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(package_label)
	progression_label = Label.new()
	progression_label.text = "LEVEL %d | XP 0 / 500" % player_level
	progression_label.position = Vector2(340, 286)
	progression_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(progression_label)
	business_label = Label.new()
	business_label.text = "BUSINESSES: 0/6 | B BUY / U UPGRADE / C COLLECT"
	business_label.position = Vector2(340, 312)
	business_label.add_theme_font_size_override("font_size", 13)
	layer.add_child(business_label)
	side_job_label = Label.new()
	side_job_label.text = "SIDE JOB: J AT GOLD MARKER"
	side_job_label.position = Vector2(340, 338)
	side_job_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(side_job_label)
	activity_label = Label.new()
	activity_label.text = "REGIONAL EVENTS: 0/24 | REGIONS: 0/8"
	activity_label.position = Vector2(340, 598)
	activity_label.add_theme_font_size_override("font_size", 13)
	layer.add_child(activity_label)
	faction_label = Label.new()
	faction_label.text = "FACTION: INDEPENDENT"
	faction_label.position = Vector2(340, 624)
	faction_label.add_theme_font_size_override("font_size", 13)
	layer.add_child(faction_label)
	gps_label = Label.new()
	gps_label.text = "GPS: P TO SELECT DESTINATION"
	gps_label.position = Vector2(340, 364)
	gps_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(gps_label)
	engine_label = Label.new()
	engine_label.text = "ENGINE: --"
	engine_label.position = Vector2(340, 390)
	engine_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(engine_label)
	shop_prompt = Label.new()
	shop_prompt.position = Vector2(340, 416)
	shop_prompt.add_theme_font_size_override("font_size", 16)
	layer.add_child(shop_prompt)
	interior_prompt = Label.new()
	interior_prompt.position = Vector2(340, 442)
	interior_prompt.add_theme_font_size_override("font_size", 16)
	layer.add_child(interior_prompt)
	weapon_label = Label.new()
	weapon_label.text = "WEAPON: PISTOL"
	weapon_label.position = Vector2(340, 182)
	weapon_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(weapon_label)
	ammo_label = Label.new()
	ammo_label.text = "AMMO: 12 / 12"
	ammo_label.position = Vector2(340, 208)
	ammo_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(ammo_label)
	mission_label.add_theme_font_size_override("font_size", 16)
	var mobile_scroll := ScrollContainer.new()
	mobile_scroll.name = "ResponsiveMobileControls"
	mobile_scroll.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	mobile_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mobile_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	layer.add_child(mobile_scroll)
	var mobile := VBoxContainer.new()
	mobile.add_theme_constant_override("separation", 4)
	mobile_scroll.add_child(mobile)
	get_viewport().size_changed.connect(_layout_mobile_scroll.bind(mobile_scroll, mobile))
	_add_touch_button(mobile, "▲  FORWARD", "move_forward")
	var row := HBoxContainer.new()
	mobile.add_child(row)
	_add_touch_button(row, "◀", "move_left")
	_add_touch_button(row, "▶", "move_right")
	_add_touch_button(mobile, "▼  REVERSE", "move_back")
	_add_touch_button(mobile, "ENTER / EXIT", "interact")
	_add_touch_button(mobile, "SHOP / BUY", "shop_interact")
	_add_touch_button(mobile, "ENTER / EXIT BUILDING", "interior_toggle")
	_add_touch_button(mobile, "SLEEP / REST (SAFEHOUSE)", "safehouse")
	_add_touch_button(mobile, "BANK DEPOSIT", "bank_deposit")
	_add_touch_button(mobile, "BANK WITHDRAW", "bank_withdraw")
	_add_touch_button(mobile, "JUMP", "jump")
	_add_touch_button(mobile, "MELEE", "attack")
	_add_touch_button(mobile, "SHOOT", "shoot")
	_add_touch_button(mobile, "RELOAD", "reload")
	_add_touch_button(mobile, "DODGE", "dodge")
	_add_touch_button(mobile, "NEXT WEAPON", "weapon_next")
	_add_touch_button(mobile, "GPS TARGET", "gps_next")
	_add_touch_button(mobile, "LEFT SIGNAL", "indicator_left")
	_add_touch_button(mobile, "RIGHT SIGNAL", "indicator_right")
	_add_touch_button(mobile, "HAZARDS", "hazard_lights")
	_add_touch_button(mobile, "SIDE JOB", "side_job")
	_add_touch_button(mobile, "POLICE", "wanted")
	_add_touch_button(mobile, "REPAIR $50", "repair")
	_add_touch_button(mobile, "SPRINT", "sprint")
	_add_touch_button(mobile, "NITRO", "nitro")
	_add_touch_button(mobile, "HEAL $100", "heal")
	_add_touch_button(mobile, "AMMO $50", "buy_ammo")
	_add_touch_button(mobile, "HORN", "horn")
	_add_touch_button(mobile, "GARAGE", "garage")
	_add_touch_button(mobile, "NEXT CAR", "garage_select")
	_add_touch_button(mobile, "BRAKE", "handbrake")
	_add_touch_button(mobile, "REFUEL", "refuel")
	_add_touch_button(mobile, "SPEED UP", "upgrade_speed")
	_add_touch_button(mobile, "HANDLING UP", "upgrade_handling")
	_add_touch_button(mobile, "PAINT", "paint_car")
	_add_touch_button(mobile, "WEATHER", "weather")
	_layout_mobile_scroll(mobile_scroll, mobile)
	call_deferred("_layout_mobile_scroll", mobile_scroll, mobile)
	_add_touch_button(mobile, "SAFEHOUSE", "safehouse")
	_add_touch_button(mobile, "BANK +", "bank_deposit")
	_add_touch_button(mobile, "BANK -", "bank_withdraw")
	_add_business_touch_button(mobile, "BUY BUSINESS", "buy")
	_add_business_touch_button(mobile, "UPGRADE BUSINESS", "upgrade")
	_add_business_touch_button(mobile, "COLLECT PROFITS", "collect")
	_add_business_touch_button(mobile, "HIRE STAFF", "staff")
	_add_business_touch_button(mobile, "RESTOCK BUSINESS", "stock")
	_add_business_touch_button(mobile, "START DELIVERY", "delivery")
	_add_business_touch_button(mobile, "BUY PROPERTY", "property_buy")
	_add_business_touch_button(mobile, "COLLECT RENT", "property_rent")
	_add_business_touch_button(mobile, "IMPROVE PROPERTY", "property_upgrade")

func _add_business_touch_button(parent: Node, caption: String, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(76, 42)
	button.add_theme_font_size_override("font_size", 13)
	button.visible = false
	button.pressed.connect(_on_business_touch_action.bind(action))
	parent.add_child(button)
	business_touch_buttons[action] = button

func _update_business_touch_buttons() -> void:
	var nearby: bool = business_manager != null and business_manager.nearby_index >= 0
	var nearby_property: bool = business_manager != null and business_manager.nearby_property_index >= 0
	for action in business_touch_buttons:
		var button: Button = business_touch_buttons[action]
		button.visible = nearby_property if action.begins_with("property_") else nearby
	if nearby_property:
		var property_item: Dictionary = business_manager.property_portfolio[business_manager.nearby_property_index]
		if business_touch_buttons.has("property_buy"):
			business_touch_buttons["property_buy"].visible = not bool(property_item.get("owned", false))
		for action in ["property_rent", "property_upgrade"]:
			if business_touch_buttons.has(action):
				business_touch_buttons[action].visible = bool(property_item.get("owned", false))
	if not nearby:
		return
	var item: Dictionary = business_manager.portfolio[str(business_manager.nearby_index)]
	if business_touch_buttons.has("buy"):
		business_touch_buttons["buy"].visible = not bool(item.get("owned", false))
	for action in ["upgrade", "collect", "staff", "stock", "delivery"]:
		if business_touch_buttons.has(action):
			business_touch_buttons[action].visible = bool(item.get("owned", false))

func _on_business_touch_action(action: String) -> void:
	if business_manager == null:
		return
	if action.begins_with("property_"):
		if business_manager.nearby_property_index < 0:
			return
		var property_index: int = business_manager.nearby_property_index
		match action:
			"property_buy":
				business_manager.purchase_property(property_index)
			"property_rent":
				business_manager.collect_property_rent(property_index)
			"property_upgrade":
				business_manager.upgrade_property(property_index)
		return
	if business_manager.nearby_index < 0:
		return
	var index: int = business_manager.nearby_index
	match action:
		"buy":
			business_manager.purchase(index)
		"upgrade":
			business_manager.upgrade(index)
		"collect":
			business_manager.collect(index)
		"staff":
			business_manager.hire_staff(index)
		"stock":
			business_manager.restock(index)
		"delivery":
			business_manager.start_delivery(index)

func _add_touch_button(parent: Node, caption: String, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(76, 42)
	button.add_theme_font_size_override("font_size", 13)
	button.set_meta("mobile_touch_action", action)
	button.add_to_group("mobile_touch_buttons")
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)


func _layout_mobile_scroll(scroll: ScrollContainer, controls: VBoxContainer) -> void:
	if not is_instance_valid(scroll) or not is_instance_valid(controls):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var compact := viewport_size.x < 760.0 or viewport_size.y < 520.0
	var panel_width := clampf(viewport_size.x * (0.30 if compact else 0.22), 132.0, 190.0)
	var panel_height := clampf(viewport_size.y * 0.48, 170.0, 350.0)
	if viewport_size.y < 420.0:
		panel_height = clampf(viewport_size.y * 0.55, 140.0, 220.0)
	scroll.size = Vector2(panel_width, panel_height)
	scroll.position = Vector2(-panel_width - 14.0, -panel_height - 14.0)
	controls.custom_minimum_size.x = panel_width - 10.0
	for child in controls.get_children():
		if child is Button:
			child.custom_minimum_size = Vector2(panel_width - 14.0, 38.0 if compact else 42.0)
			child.add_theme_font_size_override("font_size", 11 if compact else 13)
		elif child is HBoxContainer:
			for button in child.get_children():
				if button is Button:
					button.custom_minimum_size = Vector2((panel_width - 24.0) * 0.5, 38.0 if compact else 42.0)
					button.add_theme_font_size_override("font_size", 11 if compact else 13)

func _notification(what: int) -> void:
	# Android can suspend the process while the scene tree is still alive.
	# Serialize current gameplay state and drain the writer before backgrounding.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_save_game()
		if save_writer:
			save_writer.flush()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		for button in get_tree().get_nodes_in_group("mobile_touch_buttons"):
			if button is Button and button.has_meta("mobile_touch_action"):
				Input.action_release(str(button.get_meta("mobile_touch_action")))

func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.material_override = mat
	add_child(mesh_instance)
	if size.y > 0.2:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.position = pos
		body.add_child(shape)
		add_child(body)
	return mesh_instance

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	return mat

func _buy_health() -> void:
	if cash_total < 100 or player == null or player.health >= player.max_health:
		return
	cash_total -= 100
	player.health = player.max_health
	_on_health_changed(player.health)
	_on_cash_collected(0)
	service_message = "HEALTH RESTORED"
	service_timer = 2.0
	if status_label:
		status_label.text = service_message

func _buy_ammo() -> void:
	if cash_total < 50 or player == null:
		return
	if player.ammo >= player.weapon_capacity[player.weapon_index]:
		_notify("CURRENT WEAPON AMMO IS FULL")
		return
	cash_total -= 50
	player.reload_weapon()
	_on_cash_collected(0)
	service_message = "AMMO REFILLED"
	service_timer = 2.0
	if status_label:
		status_label.text = service_message

func _build_garage() -> void:
	var pad := _box(Vector3(16, 0.16, 12), garage_position, _material(Color(0.12, 0.16, 0.2)))
	pad.name = "VehicleGarage"
	_box(Vector3(12, 5, 0.5), garage_position + Vector3(0, 2.5, -6), _material(Color(0.9, 0.55, 0.08)))
	var marker := MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.top_radius = 2.0
	ring.bottom_radius = 2.0
	ring.height = 0.12
	marker.mesh = ring
	marker.position = garage_position + Vector3(0, 0.18, 0)
	marker.material_override = _material(Color(0.1, 0.85, 0.95))
	add_child(marker)

func _garage_select_next() -> void:
	if player == null or player.global_position.distance_to(garage_position) > 16.0:
		_notify("GARAGE REQUIRED — WALK TO THE SERVICE PAD")
		return
	if player.vehicle is CityVehicle and player.vehicle.driver == player:
		_notify("EXIT YOUR CURRENT VEHICLE FIRST")
		return
	if fleet_manager:
		fleet_manager.rebuild_registry()
	var candidates: Array[CityVehicle] = fleet_manager.get_available_vehicles() if fleet_manager else []
	if candidates.is_empty():
		_notify("NO AVAILABLE VEHICLES")
		return
	var current_index := candidates.find(player.vehicle) if player.vehicle is CityVehicle else -1
	var next_index := (current_index + 1) % candidates.size()
	var selected: CityVehicle = candidates[next_index]
	selected.current_speed = 0.0
	selected.lateral_velocity = Vector3.ZERO
	var display_slot := Vector3(-5.0 + float(next_index % 3) * 5.0, 0.8, -3.0 + float(int(next_index / 3)) * 5.0)
	selected.global_position = garage_position + display_slot
	selected.global_rotation = Vector3.ZERO
	selected.repair()
	player.vehicle = selected
	if fleet_manager:
		fleet_manager.selected_vehicle = selected
		fleet_manager.vehicle_selected.emit(selected)
	_notify("GARAGE SLOT %d/6: %s (%s) — APPROACH AND PRESS ENTER" % [next_index + 1, selected.vehicle_label, str(selected.vehicle_kind).to_upper()])

func _use_garage() -> void:
	if player == null or player.global_position.distance_to(garage_position) > 16.0:
		_notify("DRIVE TO THE GARAGE FIRST")
		return
	_notify("GARAGE: 1 SPEED | 2 HANDLING | 3 PAINT | 4 FUEL")

func _garage_vehicle() -> CityVehicle:
	if player and player.vehicle is CityVehicle:
		return player.vehicle
	return car

func _garage_upgrade(kind: String) -> void:
	if player == null or player.global_position.distance_to(garage_position) > 16.0:
		_notify("GARAGE REQUIRED")
		return
	var target := _garage_vehicle()
	if kind == "speed":
		if target.speed_upgrade_level >= 3 or cash_total < 250:
			_notify("SPEED UPGRADE: $250 — MAX 3")
			return
		cash_total -= 250
		target.upgrade_speed()
		saved_speed_upgrade = target.speed_upgrade_level
	else:
		if target.handling_upgrade_level >= 3 or cash_total < 200:
			_notify("HANDLING UPGRADE: $200 — MAX 3")
			return
		cash_total -= 200
		target.upgrade_handling()
		saved_handling_upgrade = target.handling_upgrade_level
	_on_cash_collected(0)
	_notify("UPGRADE INSTALLED")

func _garage_paint() -> void:
	if player == null or player.global_position.distance_to(garage_position) > 16.0:
		_notify("GARAGE REQUIRED")
		return
	if cash_total < 100:
		_notify("PAINT COSTS $100")
		return
	paint_index = (paint_index + 1) % paint_colors.size()
	_garage_vehicle().repaint(paint_colors[paint_index])
	cash_total -= 100
	_on_cash_collected(0)
	_notify("VEHICLE REPAINTED")

func _garage_refuel() -> void:
	if player == null or player.global_position.distance_to(garage_position) > 16.0:
		_notify("GARAGE REQUIRED")
		return
	var target := _garage_vehicle()
	if target.fuel >= 99.0 or cash_total < 75:
		_notify("REFUEL: $75")
		return
	cash_total -= 75
	target.refuel()
	saved_fuel = target.fuel
	_on_cash_collected(0)
	_notify("FUEL TANK FULL")

func _notify(message: String) -> void:
	service_message = message
	service_timer = 3.0
	if status_label:
		status_label.text = message

func _build_weather_system() -> void:
	rain_particles = CPUParticles3D.new()
	rain_particles.name = "CityRain"
	rain_particles.amount = 180
	rain_particles.lifetime = 1.4
	rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_particles.emission_box_extents = Vector3(48, 1, 48)
	rain_particles.direction = Vector3(0, -1, 0)
	rain_particles.spread = 4.0
	rain_particles.gravity = Vector3(0, -24, 0)
	rain_particles.initial_velocity_min = 22.0
	rain_particles.initial_velocity_max = 30.0
	var drop := QuadMesh.new()
	drop.size = Vector2(0.025, 0.32)
	var drop_mat := StandardMaterial3D.new()
	drop_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop_mat.albedo_color = Color(0.65, 0.78, 0.95, 0.55)
	drop_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.material = drop_mat
	rain_particles.mesh = drop
	rain_particles.emitting = false
	add_child(rain_particles)

func _cycle_weather() -> void:
	weather_mode = (weather_mode + 1) % 3
	if world_environment:
		world_environment.fog_enabled = weather_mode == 1
		world_environment.fog_density = 0.018 if weather_mode == 1 else 0.0
	if sky_material:
		sky_material.sky_top_color = [Color(0.12, 0.32, 0.58), Color(0.28, 0.32, 0.38), Color(0.12, 0.2, 0.3)][weather_mode]
		sky_material.sky_horizon_color = [Color(0.72, 0.82, 0.9), Color(0.48, 0.5, 0.52), Color(0.28, 0.36, 0.45)][weather_mode]
	if rain_particles:
		rain_particles.emitting = weather_mode == 2
	for vehicle_node in get_tree().get_nodes_in_group("drivable_vehicles"):
		vehicle_node.set_weather(weather_mode)
	_notify(["CLEAR WEATHER", "FOG HAS MOVED IN", "RAIN HAS STARTED"][weather_mode])
	_save_game()

func _build_safehouse_and_bank() -> void:
	_box(Vector3(10, 0.18, 10), safehouse_position, _material(Color(0.12, 0.42, 0.25)))
	_box(Vector3(8, 3.5, 0.5), safehouse_position + Vector3(0, 1.75, -5), _material(Color(0.2, 0.62, 0.35)))
	_box(Vector3(10, 0.18, 10), bank_position, _material(Color(0.12, 0.22, 0.52)))
	_box(Vector3(8, 4, 0.5), bank_position + Vector3(0, 2, -5), _material(Color(0.2, 0.38, 0.82)))
	var safe_marker := MeshInstance3D.new()
	var marker_mesh := CylinderMesh.new()
	marker_mesh.top_radius = 1.3
	marker_mesh.bottom_radius = 1.3
	safe_marker.mesh = marker_mesh
	safe_marker.position = safehouse_position + Vector3.UP * 0.2
	safe_marker.material_override = _material(Color(0.15, 0.95, 0.35))
	add_child(safe_marker)
	var bank_marker := MeshInstance3D.new()
	bank_marker.mesh = marker_mesh
	bank_marker.position = bank_position + Vector3.UP * 0.2
	bank_marker.material_override = _material(Color(0.2, 0.65, 1.0))
	add_child(bank_marker)


func _build_city_interiors() -> void:
	_build_interior_room(safehouse_interior, "SAFEHOUSE")
	_build_interior_room(bank_interior, "CITY BANK")
	# Safehouse furniture: bed, bedside tables, sofa and warm lamps.
	_box(Vector3(3.2, 0.42, 2.2), safehouse_interior + Vector3(-3.8, 0.28, 2.0), _material(Color(0.28, 0.34, 0.52)))
	_box(Vector3(3.0, 0.22, 1.9), safehouse_interior + Vector3(-3.8, 0.58, 2.0), _material(Color(0.78, 0.82, 0.88)))
	_box(Vector3(1.0, 0.7, 0.9), safehouse_interior + Vector3(-5.3, 0.35, 2.0), _material(Color(0.38, 0.24, 0.16)))
	_box(Vector3(3.8, 0.55, 1.2), safehouse_interior + Vector3(3.7, 0.42, 2.5), _material(Color(0.16, 0.34, 0.28)))
	_box(Vector3(2.4, 0.45, 0.8), safehouse_interior + Vector3(0.0, 0.3, -3.0), _material(Color(0.42, 0.25, 0.14)))
	# Bank interior: teller counter, queue desk and secure vault.
	_box(Vector3(8.0, 1.15, 1.0), bank_interior + Vector3(0, 0.58, 2.0), _material(Color(0.22, 0.28, 0.38)))
	_box(Vector3(2.6, 0.18, 0.9), bank_interior + Vector3(-3.4, 1.28, 2.0), _material(Color(0.72, 0.75, 0.78)))
	_box(Vector3(2.6, 0.18, 0.9), bank_interior + Vector3(3.4, 1.28, 2.0), _material(Color(0.72, 0.75, 0.78)))
	_box(Vector3(2.2, 2.6, 0.5), bank_interior + Vector3(0, 1.3, 5.5), _material(Color(0.32, 0.36, 0.42)))
	_box(Vector3(1.0, 1.0, 0.12), bank_interior + Vector3(0, 1.5, 5.18), _material(Color(0.12, 0.16, 0.22)))
	_add_interior_sign(safehouse_interior + Vector3(0, 2.8, -5.75), "SAFEHOUSE")
	_add_interior_sign(bank_interior + Vector3(0, 2.8, -5.75), "CITY BANK")
	# A visible ATM terminal beside the teller counter.
	_box(Vector3(1.0, 1.7, 0.65), bank_interior + Vector3(-4.7, 0.85, -1.2), _material(Color(0.12, 0.16, 0.2)))
	_box(Vector3(0.72, 0.52, 0.08), bank_interior + Vector3(-4.7, 1.35, -1.56), _material(Color(0.08, 0.48, 0.68)))
	_box(Vector3(0.4, 0.08, 0.08), bank_interior + Vector3(-4.7, 0.92, -1.56), _material(Color(0.72, 0.78, 0.82)))

func _build_interior_room(origin: Vector3, room_name: String) -> void:
	var wall := _material(Color(0.62, 0.64, 0.66))
	var trim := _material(Color(0.16, 0.2, 0.25))
	var floor_mat := _material(Color(0.28, 0.3, 0.32))
	_box(Vector3(14, 0.4, 12), origin + Vector3(0, -0.2, 0), floor_mat)
	_box(Vector3(14, 0.25, 12), origin + Vector3(0, 3.65, 0), trim)
	_box(Vector3(0.25, 3.6, 12), origin + Vector3(-6.9, 1.8, 0), wall)
	_box(Vector3(0.25, 3.6, 12), origin + Vector3(6.9, 1.8, 0), wall)
	_box(Vector3(14, 3.6, 0.25), origin + Vector3(0, 1.8, 5.9), wall)
	# Keep a doorway open in the front wall so the entrance is visually clear.
	_box(Vector3(5.0, 3.6, 0.25), origin + Vector3(-4.5, 1.8, -5.9), wall)
	_box(Vector3(5.0, 3.6, 0.25), origin + Vector3(4.5, 1.8, -5.9), wall)
	_box(Vector3(4.0, 0.65, 0.25), origin + Vector3(0, 3.28, -5.9), trim)
	_box(Vector3(14, 0.18, 0.22), origin + Vector3(0, 0.08, -5.72), trim)
	var lamp := OmniLight3D.new()
	lamp.position = origin + Vector3(0, 3.0, 0)
	lamp.light_color = Color(1.0, 0.84, 0.62) if room_name == "SAFEHOUSE" else Color(0.72, 0.84, 1.0)
	lamp.light_energy = 1.1
	lamp.omni_range = 15.0
	add_child(lamp)

func _add_interior_sign(at: Vector3, caption: String) -> void:
	var sign := Label3D.new()
	sign.text = caption
	sign.font_size = 48
	sign.position = at
	sign.modulate = Color.WHITE
	sign.outline_size = 8
	add_child(sign)

func _nearby_interior_prompt() -> String:
	if player == null or (player.vehicle is CityVehicle and player.vehicle.driver == player):
		return ""
	if player.global_position.distance_to(safehouse_position) < 13.0:
		return "K: ENTER SAFEHOUSE"
	if player.global_position.distance_to(bank_position) < 13.0:
		return "K: ENTER CITY BANK"
	return ""

func _interior_action_prompt() -> String:
	if active_interior == "SAFEHOUSE":
		return "K: EXIT | T: SLEEP, HEAL, RESTOCK & SAVE"
	if active_interior == "CITY BANK":
		return "K: EXIT | U: DEPOSIT ALL | I: WITHDRAW ALL"
	return _nearby_interior_prompt()

func _toggle_city_interior() -> void:
	if player == null:
		return
	if not active_interior.is_empty():
		player.global_position = interior_return_position
		active_interior = ""
		_notify("EXITED BUILDING")
		return
	if player.vehicle is CityVehicle and player.vehicle.driver == player:
		_notify("EXIT YOUR VEHICLE FIRST")
		return
	if player.global_position.distance_to(safehouse_position) < 13.0:
		interior_return_position = player.global_position
		player.global_position = safehouse_interior + Vector3(0, 0.25, -2.0)
		active_interior = "SAFEHOUSE"
	elif player.global_position.distance_to(bank_position) < 13.0:
		interior_return_position = player.global_position
		player.global_position = bank_interior + Vector3(0, 0.25, -2.0)
		active_interior = "CITY BANK"
	else:
		_notify("MOVE CLOSE TO THE SAFEHOUSE OR BANK")
		return
	_notify("ENTERED " + active_interior)

func _use_safehouse() -> void:
	if player == null or (active_interior != "SAFEHOUSE" and player.global_position.distance_to(safehouse_position) > 12.0):
		_notify("VISIT THE SAFEHOUSE FIRST")
		return
	checkpoint_position = safehouse_position + Vector3(0, 0.2, 7)
	player.respawn_position = checkpoint_position
	player.health = player.max_health
	player.health_changed.emit(player.health)
	for weapon_slot in range(player.weapon_capacity.size()):
		player.weapon_ammo[weapon_slot] = player.weapon_capacity[weapon_slot]
	player.ammo = player.weapon_ammo[player.weapon_index]
	player.ammo_changed.emit(player.ammo)
	if active_interior == "SAFEHOUSE":
		world_clock = fposmod(world_clock + (8.0 / 24.0), 1.0)
		player.stamina = 100.0
		_notify("RESTED: 8 HOURS PASSED — HEALTH, AMMO AND STAMINA RESTORED")
	else:
		_notify("SAFEHOUSE: HEALTH, AMMO AND CHECKPOINT RESTORED")
	_save_game()

func _bank_deposit() -> void:
	if player == null or active_interior != "CITY BANK":
		_notify("ENTER THE CITY BANK TO USE THE ATM")
		return
	if cash_total <= 0:
		_notify("NO CASH TO DEPOSIT")
		return
	bank_balance += cash_total
	cash_total = 0
	if money_label:
		money_label.text = "CASH: $0"
	if bank_label:
		bank_label.text = "BANK: $" + str(bank_balance)
	_notify("CASH DEPOSITED")
	_save_game()

func _bank_withdraw() -> void:
	if player == null or active_interior != "CITY BANK":
		_notify("ENTER THE CITY BANK TO USE THE ATM")
		return
	if bank_balance <= 0:
		_notify("BANK BALANCE IS EMPTY")
		return
	cash_total += bank_balance
	bank_balance = 0
	if money_label:
		money_label.text = "CASH: $" + str(cash_total)
	if bank_label:
		bank_label.text = "BANK: $0"
	_notify("BANK CASH WITHDRAWN")
	_save_game()

func _spawn_hidden_packages() -> void:
	var spots: Array[Vector3] = [
		Vector3(0, 1, 160), Vector3(160, 1, 0), Vector3(0, 1, -160),
		Vector3(-160, 1, 0), Vector3(80, 1, 80), Vector3(-80, 1, 80),
		Vector3(80, 1, -80), Vector3(-80, 1, -80), Vector3(0, 1, 120),
		Vector3(120, 1, 0), Vector3(0, 1, -120), Vector3(-120, 1, 0)
	]
	for i in range(spots.size()):
		if saved_packages.has(i):
			continue
		var package = PACKAGE_SCRIPT.new()
		package.package_id = i
		package.reward = 150 + (i % 4) * 50
		package.position = spots[i]
		package.collected.connect(_on_hidden_package_collected)
		add_child(package)

func _on_hidden_package_collected(package_id: int, reward: int) -> void:
	if saved_packages.has(package_id):
		return
	saved_packages.append(package_id)
	if achievement_manager:
		achievement_manager.set_stat("packages", saved_packages.size())
	cash_total += reward
	_award_xp(50 + package_id * 5)
	if saved_packages.size() == package_total:
		cash_total += 1000
		_notify("ALL 12 PACKAGES FOUND — $1000 BONUS!")
	else:
		_notify("HIDDEN PACKAGE FOUND — $%d" % reward)
	if money_label:
		money_label.text = "CASH: $" + str(cash_total)
	_save_game()

func _start_achievements() -> void:
	achievement_manager = ACHIEVEMENTS_SCRIPT.new() as CityAchievementManager
	achievement_manager.name = "AchievementManager"
	achievement_manager.achievement_unlocked.connect(_on_achievement_unlocked)
	achievement_manager.restore_save_data(saved_achievement_data)
	achievement_manager.set_stat("player_level", player_level)
	achievement_manager.set_stat("packages", saved_packages.size())
	add_child(achievement_manager)
	achievement_label = Label.new()
	achievement_label.name = "AchievementProgressLabel"
	achievement_label.text = achievement_manager.get_summary()
	achievement_label.position = Vector2(18, 236)
	achievement_label.add_theme_font_size_override("font_size", 13)
	achievement_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.28))
	get_tree().root.add_child.call_deferred(achievement_label)

func _on_achievement_unlocked(title: String, description: String, reward: int) -> void:
	cash_total += reward
	_notify("ACHIEVEMENT UNLOCKED: %s — %s | +$%d" % [title, description, reward])
	if money_label:
		money_label.text = "CASH: $" + str(cash_total)
	_save_game()

func _start_businesses() -> void:
	business_manager = BUSINESS_SCRIPT.new()
	business_manager.player = player
	business_manager.cash_changed.connect(_on_business_cash_changed)
	business_manager.status_changed.connect(_on_business_status_changed)
	business_manager.portfolio_changed.connect(_on_business_portfolio_changed)
	add_child(business_manager)
	business_manager.set_cash_balance(cash_total)
	business_manager.restore_portfolio(saved_business_portfolio)

func _on_business_cash_changed(delta: int) -> void:
	cash_total = maxi(0, cash_total + delta)
	if achievement_manager and delta > 0:
		achievement_manager.record("cash_earned", delta)
	if business_manager:
		business_manager.set_cash_balance(cash_total)
	if money_label:
		money_label.text = "CASH: $" + str(cash_total)
	_save_game()

func _on_business_status_changed(message: String) -> void:
	if not message.is_empty():
		_notify(message)
	if achievement_manager and business_manager:
		var owned_count := 0
		for item in business_manager.portfolio.values():
			if item is Dictionary and bool(item.get("owned", false)):
				owned_count += 1
		achievement_manager.set_stat("businesses_owned", owned_count)

func _on_business_portfolio_changed(data: Dictionary) -> void:
	saved_business_portfolio = data.duplicate(true)
	_save_game()

func _start_side_jobs() -> void:
	side_jobs = SIDE_JOBS_SCRIPT.new()
	side_jobs.player = player
	side_jobs.reward_earned.connect(_on_mission_reward)
	side_jobs.status_changed.connect(_notify)
	side_jobs.stats_changed.connect(_on_side_job_stats_changed)
	add_child(side_jobs)
	side_jobs.restore_career_stats(saved_side_job_stats)

func _on_side_job_stats_changed(stats: Dictionary) -> void:
	saved_side_job_stats = stats.duplicate(true)
	if achievement_manager:
		achievement_manager.set_stat("side_jobs", int(stats.get("completed", stats.get("completed_jobs", 0))))
	_save_game()

func _start_faction_system() -> void:
	faction_manager = FACTION_SCRIPT.new() as CityFactionManager
	faction_manager.name = "RegionalFactionManager"
	faction_manager.status_changed.connect(_notify)
	faction_manager.standing_changed.connect(_on_faction_standing_changed)
	add_child(faction_manager)
	faction_manager.restore_save_data(saved_faction_data)

func _on_faction_standing_changed(_region: String, _faction: String, _reputation: int, _rank: String) -> void:
	if faction_manager:
		saved_faction_data = faction_manager.get_save_data()
	_save_game()

func _spawn_regional_faction_population() -> void:
	if faction_manager == null:
		return
	for faction in faction_manager.get_map_data():
		var center: Vector3 = faction.center
		for resident_index in range(2):
			var resident := PEDESTRIAN_SCRIPT.new() as CityPedestrian
			resident.faction_name = str(faction.name)
			resident.faction_color = faction.color
			resident.position = center + Vector3(-12.0 + float(resident_index) * 24.0, 0.2, 14.0 if resident_index == 0 else -14.0)
			resident.cash_dropped.connect(_spawn_cash_drop)
			add_child(resident)

func _start_world_activities() -> void:
	world_activities = WORLD_ACTIVITIES_SCRIPT.new() as CityWorldActivities
	world_activities.name = "RegionalWorldActivities"
	world_activities.status_changed.connect(_on_world_activity_status)
	world_activities.reward_earned.connect(_on_world_activity_reward)
	world_activities.heat_requested.connect(_on_world_activity_heat)
	world_activities.career_changed.connect(_on_world_activity_career_changed)
	add_child(world_activities)
	world_activities.configure(player)
	world_activities.restore_career(saved_activity_career)

func _on_world_activity_status(message: String) -> void:
	_notify(message)

func _on_world_activity_reward(cash: int, xp: int, title: String, region: String) -> void:
	var faction_bonus := faction_manager.record_activity(region, cash) if faction_manager else 0
	cash_total += cash + faction_bonus
	if achievement_manager:
		achievement_manager.record("cash_earned", cash)
		achievement_manager.record("world_activities", 1)
	_award_xp(xp)
	if business_manager:
		business_manager.set_cash_balance(cash_total)
	if money_label:
		money_label.text = "CASH: $" + str(cash_total)
	_notify("%s COMPLETE — +$%d / +%d XP%s" % [title,cash,xp," | FACTION BONUS +$%d" % faction_bonus if faction_bonus > 0 else ""])
	_save_game()

func _on_world_activity_heat(level: int) -> void:
	for _i in range(clampi(level,1,3)):
		_start_police_chase()

func _on_world_activity_career_changed(data: Dictionary) -> void:
	saved_activity_career = data.duplicate(true)
	if achievement_manager:
		achievement_manager.set_stat("activity_regions", (data.get("regions_completed",[]) as Array).size())
	_save_game()

func _start_gps() -> void:
	gps = GPS_SCRIPT.new()
	gps.player = player
	gps.set_destinations([
		{"name":"GARAGE","position":garage_position},
		{"name":"SAFEHOUSE","position":safehouse_position},
		{"name":"BANK","position":bank_position},
		{"name":"DOWNTOWN","position":Vector3(0,0,0)},
		{"name":"NORTH DISTRICT","position":Vector3(0,0,-120)},
		{"name":"SOUTH DISTRICT","position":Vector3(0,0,120)},
		{"name":"EAST DISTRICT","position":Vector3(120,0,0)},
		{"name":"WEST DISTRICT","position":Vector3(-120,0,0)},
		{"name":"CITY STADIUM","position":Vector3(220,0,220)},
		{"name":"CITY HOSPITAL","position":Vector3(220,0,20)},
		{"name":"CITY UNIVERSITY","position":Vector3(-220,0,220)},
		{"name":"FIRE STATION","position":Vector3(-220,0,20)},
		{"name":"CITY AIRPORT","position":Vector3(180,0,-220)},
		{"name":"INDUSTRIAL YARD","position":Vector3(-220,0,-220)},
		{"name":"CENTRAL PARK","position":Vector3(180,0,180)},
		{"name":"WESTERN WATERFRONT","position":Vector3(-220,0,180)},
		{"name":"NORTH SUBURBS","position":Vector3(0,0,-440)},
		{"name":"SOUTH BEACH","position":Vector3(0,0,440)},
		{"name":"EAST HILLS","position":Vector3(440,0,0)},
		{"name":"WEST PORT","position":Vector3(-440,0,0)},
		{"name":"HILLTOP OBSERVATORY","position":Vector3(440,0,-440)},
		{"name":"GRAND MOTOR CIRCUIT","position":Vector3(440,0,440)},
		{"name":"DEFENCE COMPLEX","position":Vector3(-440,0,440)},
		{"name":"STONE QUARRY","position":Vector3(-440,0,-440)},
		{"name":"PINEWOOD NATIONAL FOREST","position":Vector3(0,0,-1250)},
		{"name":"MIRROR LAKE COUNTRY","position":Vector3(1120,0,-1120)},
		{"name":"REDSTONE MOUNTAIN RANGE","position":Vector3(1250,0,0)},
		{"name":"GRAND CANYONLAND","position":Vector3(1120,0,1120)},
		{"name":"SUNCOAST ISLANDS","position":Vector3(0,0,1250)},
		{"name":"SILVERMIST WETLANDS","position":Vector3(-1120,0,1120)},
		{"name":"DUSTLAND DESERT","position":Vector3(-1250,0,0)},
		{"name":"GREENHAVEN FARMLANDS","position":Vector3(-1120,0,-1120)},
		{"name":"TRAILWATCH VILLAGE","position":Vector3(-82,0,-1230)},
		{"name":"TIMBERLINE CAMP","position":Vector3(82,0,-1270)},
		{"name":"BLUEWATER HAMLET","position":Vector3(1060,0,-1150)},
		{"name":"NORTHSHORE MARINA","position":Vector3(1175,0,-1050)},
		{"name":"QUARRYSIDE TOWN","position":Vector3(1190,0,-70)},
		{"name":"SUMMIT PASS OUTPOST","position":Vector3(1310,0,70)},
		{"name":"CANYON GATE","position":Vector3(1050,0,1110)},
		{"name":"MESA CROSSING","position":Vector3(1180,0,1180)},
		{"name":"PELICAN KEY","position":Vector3(-75,0,1200)},
		{"name":"CORAL POINT","position":Vector3(80,0,1300)},
		{"name":"REEDWATER VILLAGE","position":Vector3(-1150,0,1050)},
		{"name":"MARSHLIGHT DOCK","position":Vector3(-1050,0,1180)},
		{"name":"SANDRIFT JUNCTION","position":Vector3(-1300,0,-70)},
		{"name":"CACTUS WELLS","position":Vector3(-1190,0,75)},
		{"name":"MILLBROOK FARMS","position":Vector3(-1190,0,-1180)},
		{"name":"ORCHARD BEND","position":Vector3(-1040,0,-1080)}
	])
	for x_index in range(LOCATION_BLOCK_GRID.size()):
		for z_index in range(LOCATION_BLOCK_GRID.size()):
			var location_index := x_index * LOCATION_BLOCK_GRID.size() + z_index
			var location_position := Vector3(LOCATION_BLOCK_GRID[x_index] * 40.0 + 20.0, 0, LOCATION_BLOCK_GRID[z_index] * 40.0 + 20.0)
			gps.destinations.append({"name": EXTRA_LOCATION_NAMES[location_index], "position": location_position})
	for discovery in REGIONAL_DISCOVERIES_SCRIPT.get_points():
		gps.destinations.append({"name": str(discovery.name), "position": discovery.position})
	for service in _get_regional_service_sites():
		gps.destinations.append({"name": service.name, "position": service.position})
	# Add clear GPS targets for every new trade district, residential estate and rail station.
	var trade_names := ["PINEWOOD","MIRROR LAKE","REDSTONE","GRAND CANYON","SUNCOAST","SILVERMIST","DUSTLAND","GREENHAVEN"]
	var estate_names := ["PINEWOOD HEIGHTS","MIRROR SHORE","REDSTONE VILLAGE","CANYON VIEW","SUNCOAST GARDENS","SILVERMIST MEADOWS","DUSTLAND TERRACES","GREENHAVEN PARK"]
	var station_names := ["PINEWOOD CENTRAL","MIRROR LAKE EXCHANGE","REDSTONE TERMINAL","CANYON GATE STATION","SUNCOAST CENTRAL","SILVERMIST EXCHANGE","DUSTLAND TERMINAL","GREENHAVEN CENTRAL"]
	for region_index in range(8):
		var regional_angle := -PI * 0.5 + float(region_index) * PI / 4.0 + PI / 8.0
		var trade_center := Vector2(cos(regional_angle),sin(regional_angle)) * 850.0
		var estate_center := Vector2(cos(regional_angle),sin(regional_angle)) * 1250.0
		gps.destinations.append({"name": trade_names[region_index] + " TRADE DISTRICT", "position": Vector3(trade_center.x,0,trade_center.y)})
		gps.destinations.append({"name": estate_names[region_index], "position": Vector3(estate_center.x,0,estate_center.y)})
		var town_angle := -PI * 0.5 + float(region_index) * PI / 4.0
		var town_center := Vector2(cos(town_angle),sin(town_angle)) * 900.0
		var town_rotation := town_angle - PI * 0.5
		var station_position := town_center + Vector2(27.0,16.0).rotated(town_rotation)
		gps.destinations.append({"name": station_names[region_index] + " RAIL STATION", "position": Vector3(station_position.x,0,station_position.y)})
	# Add every individual city storefront and civic premise as a searchable
	# GPS address, matching the coordinates used by the road-network graph.
	var city_business_index := 0
	for city_x in range(-15, 15):
		for city_z in range(-15, 15):
			if city_business_index >= 900:
				break
			var business_position := Vector3(float(city_x) * 40.0 + 20.0, 0.0, float(city_z) * 40.0 + 20.0)
			gps.destinations.append({
				"name": "CITY BUSINESS %04d" % (city_business_index + 1),
				"position": business_position
			})
			city_business_index += 1
		if city_business_index >= 900:
			break
	for civic_index in range(100):
		var civic_row := int(civic_index / 10)
		var civic_column := civic_index % 10
		var civic_side := -1.0 if civic_row % 2 == 0 else 1.0
		var civic_position := Vector3(
			-560.0 + float(civic_column) * 124.0,
			0.0,
			civic_side * (690.0 + float(civic_row) * 42.0)
		)
		gps.destinations.append({
			"name": "CITY CIVIC PREMISE %03d" % (civic_index + 1),
			"position": civic_position
		})
	var trade_region_names := ["PINEWOOD","MIRROR LAKE","REDSTONE","GRAND CANYON","SUNCOAST","SILVERMIST","DUSTLAND","GREENHAVEN"]
	for region_index in range(8):
		var trade_angle := -PI * 0.5 + float(region_index) * PI / 4.0 + PI / 8.0
		var trade_center_address := Vector2(cos(trade_angle), sin(trade_angle)) * 850.0
		for site_index in range(125):
			var trade_column := site_index % 12
			var trade_row := int(site_index / 12)
			var trade_position := trade_center_address + Vector2(
				-132.0 + float(trade_column) * 24.0,
				-120.0 + float(trade_row) * 24.0
			)
			gps.destinations.append({
				"name": "%s TRADE PREMISE %03d" % [trade_region_names[region_index], site_index + 1],
				"position": Vector3(trade_position.x, 0.0, trade_position.y)
			})
		var estate_angle := trade_angle
		var estate_center_address := Vector2(cos(estate_angle), sin(estate_angle)) * 1250.0
		for home_index in range(125):
			var home_column := home_index % 13
			var home_row := int(home_index / 13)
			var home_position := estate_center_address + Vector2(
				-110.0 + float(home_column) * 20.0,
				-90.0 + float(home_row) * 20.0
			)
			gps.destinations.append({
				"name": "%s HOME %03d" % [estate_names[region_index], home_index + 1],
				"position": Vector3(home_position.x, 0.0, home_position.y)
			})
	gps.target_changed.connect(_on_gps_target_changed)
	gps.arrived.connect(_on_gps_arrived)
	add_child(gps)
	if minimap:
		minimap.set("gps", gps)
		minimap.call("set_road_network", gps.road_network)



func _get_regional_service_sites() -> Array[Dictionary]:
	return [
		{"name":"PINEWOOD RANGER STATION","position":Vector3(0,0,-1535)},
		{"name":"MIRROR LAKE SERVICE LODGE","position":Vector3(1405,0,-1120)},
		{"name":"REDSTONE MOUNTAIN RESCUE","position":Vector3(1535,0,0)},
		{"name":"GRAND CANYON VISITOR CENTRE","position":Vector3(1405,0,1120)},
		{"name":"SUNCOAST FERRY TERMINAL","position":Vector3(0,0,1535)},
		{"name":"SILVERMIST RESEARCH STATION","position":Vector3(-1405,0,1120)},
		{"name":"DUSTLAND TRUCK STOP","position":Vector3(-1535,0,0)},
		{"name":"GREENHAVEN FARM CO-OP","position":Vector3(-1405,0,-1120)}
	]

func _on_gps_target_changed(target_name: String) -> void:
	_notify("GPS DESTINATION: " + target_name)

func _on_gps_arrived(target_name: String) -> void:
	_notify("GPS ARRIVED: " + target_name)
	if achievement_manager:
		achievement_manager.record("gps_arrivals")

func _award_xp(amount: int) -> void:
	if amount <= 0:
		return
	player_xp += amount
	if achievement_manager:
		achievement_manager.set_stat("player_level", player_level)
	var levelled_up := false
	while player_level < 50 and player_xp >= player_level * 500:
		player_xp -= player_level * 500
		player_level += 1
		if achievement_manager:
			achievement_manager.set_stat("player_level", player_level)
		levelled_up = true
		if player:
			player.max_health += 5
			player.walk_speed += 0.05
			player.sprint_speed += 0.15
			player.health = player.max_health
			player.health_changed.emit(player.health)
	if levelled_up:
		_notify("LEVEL UP! YOU ARE NOW LEVEL %d" % player_level)
	_save_game()

func _spawn_cash_drop(drop_position: Vector3, amount: int) -> void:
	var drop := CASH_SCRIPT.new()
	drop.position = drop_position + Vector3.UP * 0.45
	drop.amount = amount
	drop.collected.connect(_on_cash_collected)
	add_child(drop)

func _spawn_world_pickup(pos: Vector3, kind: String) -> void:
	var pickup := Area3D.new()
	pickup.position = pos
	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.55
	sphere.height = 1.1
	mesh.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 1.0, 0.3) if kind == "health" else Color(0.2, 0.65, 1.0)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mesh.material_override = mat
	pickup.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.2
	collision.shape = shape
	pickup.add_child(collision)
	pickup.body_entered.connect(func(body: Node3D):
		if body != player:
			return
		if kind == "health":
			player.health = mini(player.max_health, player.health + 30)
			player.health_changed.emit(player.health)
			_notify("HEALTH PICKUP +30")
		else:
			player.ammo = mini(player.weapon_capacity[player.weapon_index], player.ammo + 6)
			player.weapon_ammo[player.weapon_index] = player.ammo
			player.ammo_changed.emit(player.ammo)
			_notify("AMMO PICKUP +6")
		pickup.queue_free()
	)
	add_child(pickup)

func _district_name(pos: Vector3) -> String:

	if pos.distance_to(Vector3(0, 0, -1250)) < 190.0:
		return "PINEWOOD NATIONAL FOREST"
	if pos.distance_to(Vector3(1120, 0, -1120)) < 190.0:
		return "MIRROR LAKE COUNTRY"
	if pos.distance_to(Vector3(1250, 0, 0)) < 190.0:
		return "REDSTONE MOUNTAIN RANGE"
	if pos.distance_to(Vector3(1120, 0, 1120)) < 190.0:
		return "GRAND CANYONLAND"
	if pos.distance_to(Vector3(0, 0, 1250)) < 190.0:
		return "SUNCOAST ISLANDS"
	if pos.distance_to(Vector3(-1120, 0, 1120)) < 190.0:
		return "SILVERMIST WETLANDS"
	if pos.distance_to(Vector3(-1250, 0, 0)) < 190.0:
		return "DUSTLAND DESERT"
	if pos.distance_to(Vector3(-1120, 0, -1120)) < 190.0:
		return "GREENHAVEN FARMLANDS"
	if pos.distance_to(Vector3(0, 0, -420)) < 34.0:
		return "NORTH SUBURBS"
	if pos.distance_to(Vector3(0, 0, 420)) < 34.0:
		return "SOUTH BEACH"
	if pos.distance_to(Vector3(420, 0, 0)) < 34.0:
		return "EAST HILLS"
	if pos.distance_to(Vector3(-420, 0, 0)) < 34.0:
		return "WEST PORT"
	if pos.distance_to(Vector3(420, 0, -440)) < 34.0:
		return "HILLTOP OBSERVATORY"
	if pos.distance_to(Vector3(420, 0, 440)) < 34.0:
		return "GRAND MOTOR CIRCUIT"
	if pos.distance_to(Vector3(-420, 0, 440)) < 34.0:
		return "DEFENCE COMPLEX"
	if pos.distance_to(Vector3(-420, 0, -440)) < 34.0:
		return "STONE QUARRY"
	if pos.x > 145.0 and pos.x < 215.0 and pos.z < -185.0 and pos.z > -255.0:
		return "CITY AIRPORT"
	if pos.x < -185.0 and pos.x > -255.0 and pos.z < -185.0 and pos.z > -255.0:
		return "INDUSTRIAL YARD"
	if pos.x > 145.0 and pos.x < 215.0 and pos.z > 145.0 and pos.z < 215.0:
		return "CENTRAL PARK"
	if pos.x < -185.0 and pos.x > -255.0 and pos.z > 145.0 and pos.z < 215.0:
		return "WESTERN WATERFRONT"
	if pos.x > 185.0 and pos.x < 255.0 and pos.z > 185.0 and pos.z < 255.0:
		return "CITY STADIUM"
	if pos.x > 185.0 and pos.x < 255.0 and pos.z > -15.0 and pos.z < 55.0:
		return "CITY HOSPITAL"
	if pos.x < -185.0 and pos.x > -255.0 and pos.z > 185.0 and pos.z < 255.0:
		return "CITY UNIVERSITY"
	if pos.x < -185.0 and pos.x > -255.0 and pos.z > -15.0 and pos.z < 55.0:
		return "FIRE STATION"
	if pos.z < -80.0:
		return "NORTH DISTRICT"
	if pos.z > 80.0:
		return "SOUTH DISTRICT"
	if pos.x > 80.0:
		return "EAST DISTRICT"
	if pos.x < -80.0:
		return "WEST DISTRICT"
	return "DOWNTOWN"

func _on_vehicle_health_changed(value: int) -> void:
	if vehicle_health_label:
		vehicle_health_label.text = "CAR: " + str(value)

func _on_player_customization_changed(data: Dictionary) -> void:
	saved_player_appearance = data.duplicate(true)
	_save_game()


func _on_player_interaction_available(target: Node, prompt: String) -> void:
	if interaction_prompt_label == null:
		return
	interaction_prompt_label.visible = is_instance_valid(target) and not prompt.is_empty()
	interaction_prompt_label.text = "E / USE: " + prompt if interaction_prompt_label.visible else ""


func _on_health_changed(value: int) -> void:
	if health_label:
		health_label.text = "HEALTH: " + str(value)

func _load_save() -> void:
	# The async writer keeps the last complete snapshot as .bak while promoting
	# a new save. Prefer the primary file and recover the backup only when needed.
	var recovery: Dictionary = GUARD.load_config_with_backup("user://city_save.cfg", "user://city_save.cfg.bak")
	if not bool(recovery.get("ok", false)):
		return
	var save: ConfigFile = recovery["config"]
	save_recovered_from_backup = bool(recovery.get("recovered", false))
	if save_recovered_from_backup:
		push_warning("Recovered the last complete city save from its backup.")
		# Repair the primary before the autosave writer rotates files. The backup
		# remains intact if this synchronous recovery write is interrupted.
		var repaired_primary := GUARD.restore_backup_to_primary("user://city_save.cfg", "user://city_save.cfg.bak")
		if not repaired_primary:
			push_warning("Could not repair the primary save yet; recovery backup was preserved.")

	# Keep backward compatibility with saves created before the schema marker.
	var stored_schema: Variant = save.get_value("meta", "schema_version", 1)
	if (typeof(stored_schema) == TYPE_INT or typeof(stored_schema) == TYPE_FLOAT) and int(stored_schema) > 2:
		push_warning("Save file was created by a newer game version; loading supported fields only.")

	cash_total = GUARD.safe_int(save.get_value("player", "cash", 0), 0, 0, 2000000000)
	player_xp = GUARD.safe_int(save.get_value("player", "xp", 0), 0, 0, 1000000000)
	player_level = GUARD.safe_int(save.get_value("player", "level", 1), 1, 1, 50)
	saved_mission_index = GUARD.safe_int(save.get_value("player", "mission_index", 0), 0, 0, 119)
	saved_missions_complete = GUARD.safe_bool(save.get_value("player", "missions_complete", false), false)
	saved_mission_attempts = GUARD.safe_int(save.get_value("player", "mission_attempts", 1), 1, 1, 9999)
	saved_campaign_stats = GUARD.safe_dictionary(save.get_value("player", "campaign_stats", {}))
	saved_side_job_stats = GUARD.safe_dictionary(save.get_value("player", "side_job_stats", {}))
	saved_activity_career = GUARD.safe_dictionary(save.get_value("player", "world_activity_career", {}))
	saved_faction_data = GUARD.safe_dictionary(save.get_value("player", "faction_standings", {}))
	saved_business_portfolio = GUARD.safe_dictionary(save.get_value("player", "business_portfolio", {}))
	saved_player_appearance = GUARD.safe_dictionary(save.get_value("player", "appearance", {}))
	saved_achievement_data = GUARD.safe_dictionary(save.get_value("player", "achievements", {}))

	achievement_districts_seen.clear()
	for district in GUARD.safe_array(save.get_value("world", "achievement_districts", [])):
		var district_name := str(district).strip_edges()
		if not district_name.is_empty() and district_name.length() <= 80 and not achievement_districts_seen.has(district_name):
			achievement_districts_seen.append(district_name)

	saved_ammo = GUARD.safe_int(save.get_value("player", "ammo", 12), 12, 0, 12)
	saved_player_health = GUARD.safe_int(save.get_value("player", "health", 100), 100, 1, 1000)
	saved_player_stamina = GUARD.safe_float(save.get_value("player", "stamina", 100.0), 100.0, 0.0, 10000.0)
	saved_player_shield = GUARD.safe_float(save.get_value("player", "shield", 100.0), 100.0, 0.0, 100000.0)
	saved_player_armor = GUARD.safe_float(save.get_value("player", "armor", 100.0), 100.0, 0.0, 100000.0)
	var loaded_weapon_ammo: Array = GUARD.safe_array(save.get_value("player", "weapon_ammo", [saved_ammo, 60, 8]))
	var loaded_weapon_reserve: Array = GUARD.safe_array(save.get_value("player", "weapon_reserve", [48, 180, 24]))
	var capacities := [12, 60, 8]
	saved_weapon_ammo = [12, 60, 8]
	saved_weapon_reserve = [48, 180, 24]
	for weapon_slot in range(mini(3, loaded_weapon_ammo.size())):
		saved_weapon_ammo[weapon_slot] = GUARD.safe_int(loaded_weapon_ammo[weapon_slot], saved_weapon_ammo[weapon_slot], 0, capacities[weapon_slot])
	for reserve_slot in range(mini(3, loaded_weapon_reserve.size())):
		saved_weapon_reserve[reserve_slot] = GUARD.safe_int(loaded_weapon_reserve[reserve_slot], saved_weapon_reserve[reserve_slot], 0, 999)
	saved_weapon_ammo[0] = saved_ammo
	saved_weapon_index = GUARD.safe_int(save.get_value("player", "weapon_index", 0), 0, 0, 2)

	world_clock = fposmod(GUARD.safe_float(save.get_value("player", "clock", 0.25), 0.25, -100000.0, 100000.0), 1.0)
	checkpoint_position = GUARD.safe_vector3(save.get_value("player", "checkpoint", checkpoint_position), checkpoint_position)
	saved_fuel = GUARD.safe_float(save.get_value("vehicle", "fuel", 100.0), 100.0, 0.0, 100.0)
	saved_speed_upgrade = GUARD.safe_int(save.get_value("vehicle", "speed_upgrade", 0), 0, 0, 3)
	saved_handling_upgrade = GUARD.safe_int(save.get_value("vehicle", "handling_upgrade", 0), 0, 0, 3)
	paint_index = GUARD.safe_int(save.get_value("vehicle", "paint_index", 0), 0, 0, 4)
	bank_balance = GUARD.safe_int(save.get_value("player", "bank", 0), 0, 0, 2000000000)

	saved_packages.clear()
	for package_id in GUARD.safe_array(save.get_value("world", "packages", [])):
		var safe_id := GUARD.safe_int(package_id, -1, -1, package_total - 1)
		if safe_id >= 0 and not saved_packages.has(safe_id):
			saved_packages.append(safe_id)
	weather_mode = GUARD.safe_int(save.get_value("world", "weather", 0), 0, 0, 2)

func _save_game() -> void:
	var save := ConfigFile.new()
	save.set_value("meta", "schema_version", 2)
	save.set_value("player", "cash", maxi(0, cash_total))
	save.set_value("player", "xp", player_xp)
	save.set_value("player", "level", player_level)
	save.set_value("player", "mission_index", saved_mission_index)
	save.set_value("player", "missions_complete", saved_missions_complete)
	save.set_value("player", "mission_attempts", saved_mission_attempts)
	save.set_value("player", "campaign_stats", saved_campaign_stats)
	save.set_value("player", "side_job_stats", saved_side_job_stats)
	save.set_value("player", "world_activity_career", world_activities.get_save_data() if world_activities else saved_activity_career)
	save.set_value("player", "faction_standings", faction_manager.get_save_data() if faction_manager else saved_faction_data)
	save.set_value("player", "business_portfolio", saved_business_portfolio)
	save.set_value("player", "appearance", player.get_customization_data() if player else saved_player_appearance)
	if achievement_manager:
		save.set_value("player", "achievements", achievement_manager.get_save_data())
	save.set_value("world", "achievement_districts", achievement_districts_seen)
	save.set_value("player", "ammo", saved_ammo)
	save.set_value("player", "health", player.health if player else saved_player_health)
	save.set_value("player", "stamina", player.stamina if player else saved_player_stamina)
	save.set_value("player", "shield", player.shield if player else saved_player_shield)
	save.set_value("player", "armor", player.armor_rating if player else saved_player_armor)
	save.set_value("player", "weapon_ammo", saved_weapon_ammo)
	save.set_value("player", "weapon_reserve", saved_weapon_reserve)
	save.set_value("player", "weapon_index", player.weapon_index if player else saved_weapon_index)
	save.set_value("player", "clock", world_clock)
	save.set_value("player", "checkpoint", checkpoint_position)
	save.set_value("player", "bank", bank_balance)
	save.set_value("world", "weather", weather_mode)
	save.set_value("world", "packages", saved_packages)
	if car:
		save.set_value("vehicle", "fuel", car.fuel)
		save.set_value("vehicle", "speed_upgrade", car.speed_upgrade_level)
		save.set_value("vehicle", "handling_upgrade", car.handling_upgrade_level)
		save.set_value("vehicle", "paint_index", paint_index)
	var save_snapshot := save.encode_to_text()
	if save_writer:
		save_writer.request_save(ProjectSettings.globalize_path("user://city_save.cfg"), save_snapshot)
	else:
		var fallback := FileAccess.open("user://city_save.cfg", FileAccess.WRITE)
		if fallback:
			fallback.store_string(save_snapshot)
			fallback.flush()

func _exit_tree() -> void:
	if save_writer:
		save_writer.flush()

func _on_ammo_changed(value: int) -> void:
	if player:
		saved_weapon_ammo[player.weapon_index] = value
		saved_weapon_reserve = player.weapon_reserve.duplicate()
		saved_ammo = player.weapon_ammo[0]
	if ammo_label:
		var reserve := player.weapon_reserve[player.weapon_index] if player else 48
		ammo_label.text = "AMMO: " + str(value) + " / " + str(player.weapon_capacity[player.weapon_index] if player else 12) + "  |  RESERVE: " + str(reserve)
	_save_game()

func _on_weapon_changed(name: String, current_ammo: int, capacity: int) -> void:
	if player:
		saved_weapon_index = player.weapon_index
		saved_weapon_ammo = player.weapon_ammo.duplicate()
		saved_weapon_reserve = player.weapon_reserve.duplicate()
	if weapon_label:
		weapon_label.text = "WEAPON: " + name
	if ammo_label:
		var reserve := player.weapon_reserve[player.weapon_index] if player else 48
		ammo_label.text = "AMMO: " + str(current_ammo) + " / " + str(capacity) + "  |  RESERVE: " + str(reserve)


func _build_game_menu() -> void:
	var menu: CityGameMenu = MENU_SCRIPT.new()
	menu.world = self
	add_child(menu)

func _build_world_map() -> void:
	var world_map: Control = WORLD_MAP_SCRIPT.new()
	world_map.name = "FullScreenWorldMap"
	world_map.world = self
	add_child(world_map)


func _get_regional_district_sites() -> Array[Dictionary]:
	var centers := [
		Vector3(0,0,-1250), Vector3(1120,0,-1120), Vector3(1250,0,0), Vector3(1120,0,1120),
		Vector3(0,0,1250), Vector3(-1120,0,1120), Vector3(-1250,0,0), Vector3(-1120,0,-1120)
	]
	var region_names := ["PINEWOOD","MIRROR LAKE","REDSTONE","GRAND CANYON","SUNCOAST","SILVERMIST","DUSTLAND","GREENHAVEN"]
	var facility_names := ["COMMUNITY CLINIC","FREIGHT EXCHANGE","CIVIC CENTRE","EQUIPMENT DEPOT"]
	var sites: Array[Dictionary] = []
	for region_index in range(centers.size()):
		for site_index in [1,3,5,7]:
			var angle := float(site_index) * TAU / 16.0
			var direction := Vector3(cos(angle),0.0,sin(angle))
			var position: Vector3 = centers[region_index] + direction * 370.0
			sites.append({
				"name": region_names[region_index] + " " + facility_names[(site_index - 1) / 2],
				"position": position,
				"hub": centers[region_index],
				"direction": direction,
				"kind": (site_index - 1) / 2,
				"region": region_index
			})
	return sites


func _build_regional_district_facilities() -> void:
	# Four distinct civic/industrial destinations in each outer region.
	# Each site has a drivable spur, collision, parking apron and a named building.
	var road_mat := _material(Color(0.07,0.08,0.09))
	var apron_mat := _material(Color(0.31,0.34,0.34))
	var roof_mat := _material(Color(0.16,0.19,0.21))
	var glass_mat := _material(Color(0.18,0.39,0.48))
	var sign_mat := _material(Color(0.08,0.2,0.23))
	var facility_colors := [
		Color(0.72,0.78,0.73), Color(0.68,0.59,0.43),
		Color(0.62,0.68,0.72), Color(0.72,0.65,0.48)
	]
	for site in _get_regional_district_sites():
		var position: Vector3 = site.position
		var direction: Vector3 = site.direction
		var yaw := atan2(direction.x, direction.z)
		var midpoint := position - direction * 50.0
		var road := _box(Vector3(11.0,0.14,102.0), midpoint + Vector3.UP * 0.035, road_mat)
		road.rotation.y = yaw
		_add_regional_road_collision(Vector3(11.0,0.32,102.0), midpoint, yaw)
		_box(Vector3(42,0.16,34), position + Vector3(0,0.10,0), apron_mat)
		_add_regional_road_collision(Vector3(42,0.3,34), position + Vector3(0,0.10,0))
		var basis := Basis(Vector3.UP,yaw)
		var kind := int(site.kind)
		var building_size := Vector3(18,7,13) if kind != 1 else Vector3(23,8,15)
		var building := _box(building_size, position + basis * Vector3(5,building_size.y * 0.5 + 0.16,-2), _material(facility_colors[kind]))
		building.rotation.y = yaw
		var roof := _box(Vector3(building_size.x + 1.2,0.55,building_size.z + 1.2), position + basis * Vector3(5,building_size.y + 0.48,-2), roof_mat)
		roof.rotation.y = yaw
		var entrance := _box(Vector3(8,3.2,0.2), position + basis * Vector3(5,3.4,4.65), glass_mat)
		entrance.rotation.y = yaw
		for bay in range(4):
			var bay_x := -15.0 + float(bay) * 9.0
			var marking := _box(Vector3(0.2,0.045,12), position + basis * Vector3(bay_x,0.2,9), _material(Color(0.91,0.84,0.62)))
			marking.rotation.y = yaw
		var sign_board := _box(Vector3(15,2.0,0.4), position + basis * Vector3(-14,4.0,-13), sign_mat)
		sign_board.rotation.y = yaw
		var label := Label3D.new()
		label.text = str(site.name)
		label.font_size = 19
		label.outline_size = 5
		label.pixel_size = 0.009
		label.modulate = Color(1.0,0.93,0.76)
		label.position = position + basis * Vector3(-14,4.1,-12.7)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(label)


func _build_regional_trade_districts() -> void:
	# Eight connected regional trade towns, each with 125 real commercial/industrial premises.
	var region_names := ["PINEWOOD","MIRROR LAKE","REDSTONE","GRAND CANYON","SUNCOAST","SILVERMIST","DUSTLAND","GREENHAVEN"]
	var sector_types := [
		["TIMBER YARD","SAWMILL","FORESTRY SUPPLY","TRAIL EQUIPMENT","WOOD PRODUCTS"],
		["COLD STORAGE","BOAT REPAIR","DAIRY PROCESSING","FISH PACKING","MARINA SUPPLY"],
		["QUARRY OFFICE","AGGREGATE WORKS","HEAVY REPAIR","STONE CUTTING","MINE SUPPLY"],
		["TOUR OPERATIONS","WATER DEPOT","CAMPER SERVICE","OUTDOOR SUPPLY","ROAD CONTRACTOR"],
		["SEAFOOD MARKET","MARINE REPAIR","FERRY LOGISTICS","ICE PLANT","COASTAL SUPPLY"],
		["WATER TESTING","WETLAND RESEARCH","PUMP WORKS","BOAT MAINTENANCE","RECYCLING DEPOT"],
		["FREIGHT DEPOT","TRUCK REPAIR","FUEL DISTRIBUTION","TIRE SERVICE","WAREHOUSE"],
		["GRAIN ELEVATOR","PRODUCE PACKING","FARM MACHINERY","SEED SUPPLY","COLD CHAIN"]
	]
	var district_colors := [
		Color(0.49,0.38,0.25), Color(0.38,0.55,0.59), Color(0.48,0.46,0.42), Color(0.62,0.43,0.29),
		Color(0.32,0.53,0.59), Color(0.39,0.52,0.43), Color(0.58,0.48,0.34), Color(0.46,0.55,0.34)
	]
	var building_mesh := BoxMesh.new()
	building_mesh.size = Vector3(14,8,14)
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(14.8,0.18,14.8)
	var sign_mesh := BoxMesh.new()
	sign_mesh.size = Vector3(8,0.14,0.24)
	var apron_mesh := BoxMesh.new()
	apron_mesh.size = Vector3(16,0.12,7)
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(8,0.12,1)
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0 + PI / 8.0
		var district_center := Vector2(cos(angle),sin(angle)) * 850.0
		var building_transforms: Array[Transform3D] = []
		var roof_transforms: Array[Transform3D] = []
		var sign_transforms: Array[Transform3D] = []
		var apron_transforms: Array[Transform3D] = []
		var road_transforms: Array[Transform3D] = []
		# A 13-by-12 junction grid forms 25 connected streets in every trade town.
		for grid_x in range(13):
			var x_offset := -144.0 + float(grid_x) * 24.0
			var road_position := Vector3(district_center.x + x_offset,0.04,district_center.y)
			road_transforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1,1,264)),road_position))
			_add_regional_road_collision(Vector3(8,0.3,264),road_position)
		for grid_z in range(12):
			var z_offset := -132.0 + float(grid_z) * 24.0
			var road_position := Vector3(district_center.x,0.04,district_center.y + z_offset)
			var road_basis := Basis(Vector3.UP,PI * 0.5)
			road_transforms.append(Transform3D(road_basis.scaled(Vector3(1,1,288)),road_position))
			_add_regional_road_collision(Vector3(8,0.3,288),road_position,PI * 0.5)
		# Connect the town's outer street to the existing perimeter highway.
		var access_start: Vector2
		var access_end: Vector2
		var access_yaw := 0.0
		if absf(district_center.x) > absf(district_center.y):
			var x_side := signf(district_center.x)
			access_start = district_center + Vector2(x_side * 144.0,0)
			access_end = Vector2(x_side * 1000.0,district_center.y)
			access_yaw = PI * 0.5
		else:
			var z_side := signf(district_center.y)
			access_start = district_center + Vector2(0,z_side * 132.0)
			access_end = Vector2(district_center.x,z_side * 1000.0)
		var access_delta := access_end - access_start
		var access_mid := (access_start + access_end) * 0.5
		var access_length := access_delta.length()
		access_yaw = atan2(access_delta.x,access_delta.y)
		var access_position := Vector3(access_mid.x,0.04,access_mid.y)
		var access_basis := Basis(Vector3.UP,access_yaw)
		road_transforms.append(Transform3D(access_basis.scaled(Vector3(1,1,access_length)),access_position))
		_add_regional_road_collision(Vector3(12,0.3,access_length),access_position,access_yaw)
		# 125 separately named premises per region: 1,000 new physical destinations.
		for site_index in range(125):
			var column := site_index % 12
			var row := int(site_index / 12)
			var local_x := -132.0 + float(column) * 24.0
			var local_z := -120.0 + float(row) * 24.0
			var site_position := Vector3(district_center.x + local_x,0,district_center.y + local_z)
			var height := 7.0 + float(site_index % 4) * 2.0
			var building_basis := Basis.IDENTITY.scaled(Vector3(1,height / 8.0,1))
			building_transforms.append(Transform3D(building_basis,site_position + Vector3(0,height * 0.5,0)))
			roof_transforms.append(Transform3D(Basis.IDENTITY,site_position + Vector3(0,height + 0.12,0)))
			sign_transforms.append(Transform3D(Basis.IDENTITY,site_position + Vector3(0,2.8,7.12)))
			apron_transforms.append(Transform3D(Basis.IDENTITY,site_position + Vector3(0,0.08,10.5)))
			_add_regional_road_collision(Vector3(14,height,14),site_position + Vector3(0,height * 0.5,0))
			_add_regional_road_collision(Vector3(16,0.3,7),site_position + Vector3(0,0.08,10.5))
			var label := Label3D.new()
			label.name = "TradePremise_%02d_%03d" % [region_index,site_index + 1]
			label.text = sector_types[region_index][site_index % sector_types[region_index].size()] + " " + str(site_index + 1)
			label.font_size = 9
			label.outline_size = 3
			label.pixel_size = 0.012
			label.modulate = Color(1.0,0.94,0.78)
			label.position = site_position + Vector3(0,height + 1.2,0)
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			add_child(label)
		_add_world_multimesh_batch(region_names[region_index] + "TradeBuildings",building_mesh,building_transforms,district_colors[region_index])
		_add_world_multimesh_batch(region_names[region_index] + "TradeRoofs",roof_mesh,roof_transforms,Color(0.17,0.19,0.2))
		_add_world_multimesh_batch(region_names[region_index] + "TradeSigns",sign_mesh,sign_transforms,Color(0.12,0.2,0.23))
		_add_world_multimesh_batch(region_names[region_index] + "LoadingAprons",apron_mesh,apron_transforms,Color(0.31,0.34,0.34))
		_add_world_multimesh_batch(region_names[region_index] + "TradeStreetGrid",road_mesh,road_transforms,Color(0.065,0.075,0.085))
		var district_label := Label3D.new()
		district_label.text = region_names[region_index] + " TRADE DISTRICT"
		district_label.font_size = 30
		district_label.outline_size = 6
		district_label.pixel_size = 0.012
		district_label.modulate = Color(1.0,0.84,0.48)
		district_label.position = Vector3(district_center.x,18,district_center.y - 158)
		district_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(district_label)


func _build_regional_residential_estates() -> void:
	# Eight road-connected residential estates, 125 physical homes in each.
	var estate_names := ["PINEWOOD HEIGHTS","MIRROR SHORE","REDSTONE VILLAGE","CANYON VIEW","SUNCOAST GARDENS","SILVERMIST MEADOWS","DUSTLAND TERRACES","GREENHAVEN PARK"]
	var estate_colors := [
		Color(0.55,0.49,0.39),Color(0.44,0.58,0.61),Color(0.58,0.49,0.42),Color(0.65,0.48,0.36),
		Color(0.43,0.59,0.62),Color(0.48,0.59,0.49),Color(0.63,0.54,0.41),Color(0.53,0.62,0.43)
	]
	var home_mesh := BoxMesh.new()
	home_mesh.size = Vector3(12,7,12)
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(12.8,0.35,12.8)
	var porch_mesh := BoxMesh.new()
	porch_mesh.size = Vector3(4,0.35,2.2)
	var driveway_mesh := BoxMesh.new()
	driveway_mesh.size = Vector3(9,0.12,5)
	var street_mesh := BoxMesh.new()
	street_mesh.size = Vector3(8,0.12,1)
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0 + PI / 8.0
		var center_2d := Vector2(cos(angle),sin(angle)) * 1250.0
		var home_transforms: Array[Transform3D] = []
		var roof_transforms: Array[Transform3D] = []
		var porch_transforms: Array[Transform3D] = []
		var driveway_transforms: Array[Transform3D] = []
		var street_transforms: Array[Transform3D] = []
		# Seven north-south and six east-west streets form 42 GPS junctions per estate.
		for grid_x in range(7):
			var x_offset := -120.0 + float(grid_x) * 40.0
			var road_position := Vector3(center_2d.x + x_offset,0.04,center_2d.y)
			street_transforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1,1,200)),road_position))
			_add_regional_road_collision(Vector3(8,0.3,200),road_position)
		for grid_z in range(6):
			var z_offset := -100.0 + float(grid_z) * 40.0
			var road_position := Vector3(center_2d.x,0.04,center_2d.y + z_offset)
			var road_basis := Basis(Vector3.UP,PI * 0.5)
			street_transforms.append(Transform3D(road_basis.scaled(Vector3(1,1,240)),road_position))
			_add_regional_road_collision(Vector3(8,0.3,240),road_position,PI * 0.5)
		# Connect the inward-facing estate junction to the existing perimeter highway.
		var access_start: Vector2
		var access_end := Vector2(clampf(center_2d.x,-1000.0,1000.0),clampf(center_2d.y,-1000.0,1000.0))
		var edge_x := 3
		var edge_z := 2
		if absf(center_2d.x) > absf(center_2d.y):
			edge_x = 0 if center_2d.x > 0.0 else 6
			access_start = center_2d + Vector2(-120.0 if center_2d.x > 0.0 else 120.0, -20.0)
		else:
			edge_z = 0 if center_2d.y > 0.0 else 5
			access_start = center_2d + Vector2(0.0, -100.0 if center_2d.y > 0.0 else 100.0)
		var access_delta := access_end - access_start
		var access_length := access_delta.length()
		var access_yaw := atan2(access_delta.x,access_delta.y)
		var access_mid := (access_start + access_end) * 0.5
		var access_position := Vector3(access_mid.x,0.04,access_mid.y)
		var access_basis := Basis(Vector3.UP,access_yaw)
		street_transforms.append(Transform3D(access_basis.scaled(Vector3(1,1,access_length)),access_position))
		_add_regional_road_collision(Vector3(12,0.3,access_length),access_position,access_yaw)
		# 13 x 10 residential lots: 125 homes, each with a collision body and driveway.
		for site_index in range(125):
			var column := site_index % 13
			var row := int(site_index / 13)
			var local_x := -110.0 + float(column) * 20.0
			var local_z := -90.0 + float(row) * 20.0
			var site := Vector3(center_2d.x + local_x,0,center_2d.y + local_z)
			var height := 6.5 + float(site_index % 3) * 0.75
			var width_scale := 0.94 + float(site_index % 4) * 0.04
			var home_basis := Basis.IDENTITY.scaled(Vector3(width_scale,height / 7.0,width_scale))
			home_transforms.append(Transform3D(home_basis,site + Vector3(0,height * 0.5,0)))
			roof_transforms.append(Transform3D(Basis.IDENTITY,site + Vector3(0,height + 0.2,0)))
			porch_transforms.append(Transform3D(Basis.IDENTITY,site + Vector3(0,0.25,7.0)))
			driveway_transforms.append(Transform3D(Basis.IDENTITY,site + Vector3(0,0.08,11.0)))
			_add_regional_road_collision(Vector3(12.0 * width_scale,height,12.0 * width_scale),site + Vector3(0,height * 0.5,0))
		_add_world_multimesh_batch(estate_names[region_index].replace(" ","") + "Homes",home_mesh,home_transforms,estate_colors[region_index])
		_add_world_multimesh_batch(estate_names[region_index].replace(" ","") + "Roofs",roof_mesh,roof_transforms,Color(0.19,0.22,0.24))
		_add_world_multimesh_batch(estate_names[region_index].replace(" ","") + "Porches",porch_mesh,porch_transforms,Color(0.42,0.39,0.34))
		_add_world_multimesh_batch(estate_names[region_index].replace(" ","") + "Driveways",driveway_mesh,driveway_transforms,Color(0.31,0.33,0.34))
		_add_world_multimesh_batch(estate_names[region_index].replace(" ","") + "StreetGrid",street_mesh,street_transforms,Color(0.065,0.075,0.085))
		var estate_label := Label3D.new()
		estate_label.name = "ResidentialEstateLabel_%02d" % region_index
		estate_label.text = estate_names[region_index] + "  •  RESIDENTIAL DISTRICT"
		estate_label.font_size = 28
		estate_label.outline_size = 6
		estate_label.pixel_size = 0.012
		estate_label.modulate = Color(0.9,0.96,1.0)
		estate_label.position = Vector3(center_2d.x,17,center_2d.y - 118)
		estate_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(estate_label)


func _build_regional_arterial_and_rail_network() -> void:
	# Eight new regional transit towns: 2,000 road junctions and 3,720 connected street links.
	var station_names := ["PINEWOOD CENTRAL","MIRROR LAKE EXCHANGE","REDSTONE TERMINAL","CANYON GATE STATION","SUNCOAST CENTRAL","SILVERMIST EXCHANGE","DUSTLAND TERMINAL","GREENHAVEN CENTRAL"]
	var road_vertical_mesh := BoxMesh.new()
	road_vertical_mesh.size = Vector3(8,0.12,144)
	var road_horizontal_mesh := BoxMesh.new()
	road_horizontal_mesh.size = Vector3(432,0.12,8)
	var dash_vertical_mesh := BoxMesh.new()
	dash_vertical_mesh.size = Vector3(0.22,0.045,3.0)
	var dash_horizontal_mesh := BoxMesh.new()
	dash_horizontal_mesh.size = Vector3(3.0,0.045,0.22)
	var station_mesh := BoxMesh.new()
	station_mesh.size = Vector3(12,8,12)
	var station_roof_mesh := BoxMesh.new()
	station_roof_mesh.size = Vector3(14,0.6,14)
	var platform_mesh := BoxMesh.new()
	platform_mesh.size = Vector3(4.5,0.65,72)
	var canopy_mesh := BoxMesh.new()
	canopy_mesh.size = Vector3(24,0.65,76)
	var support_mesh := BoxMesh.new()
	support_mesh.size = Vector3(0.8,8,0.8)
	var rail_mesh := BoxMesh.new()
	rail_mesh.size = Vector3(0.32,0.55,1.0)
	var sleeper_mesh := BoxMesh.new()
	sleeper_mesh.size = Vector3(6.2,0.18,2.0)
	var rail_bed_mesh := BoxMesh.new()
	rail_bed_mesh.size = Vector3(7.0,0.34,1.0)
	var vertical_roads: Array[Transform3D] = []
	var horizontal_roads: Array[Transform3D] = []
	var vertical_dashes: Array[Transform3D] = []
	var horizontal_dashes: Array[Transform3D] = []
	var station_buildings: Array[Transform3D] = []
	var station_roofs: Array[Transform3D] = []
	var station_platforms: Array[Transform3D] = []
	var station_canopies: Array[Transform3D] = []
	var station_supports: Array[Transform3D] = []
	var rail_transforms: Array[Transform3D] = []
	var sleeper_transforms: Array[Transform3D] = []
	var rail_bed_transforms: Array[Transform3D] = []
	var town_centers: Array[Vector2] = []
	var region_angles: Array[float] = []
	var arterial_access_roads: Array[Transform3D] = []
	var arterial_access_mesh := BoxMesh.new()
	arterial_access_mesh.size = Vector3(12,0.12,1)
	for region_index in range(8):
		var angle := -PI * 0.5 + float(region_index) * PI / 4.0
		var center := Vector2(cos(angle),sin(angle)) * 900.0
		var rotation := angle - PI * 0.5
		var basis := Basis(Vector3.UP,rotation)
		town_centers.append(center)
		region_angles.append(angle)
		# 25 columns by 10 rows, with real 18 m x 16 m street spacing.
		for grid_x in range(25):
			var local_x := -216.0 + float(grid_x) * 18.0
			var world_position := center + Vector2(local_x,0).rotated(rotation)
			var road_position := Vector3(world_position.x,0.045,world_position.y)
			vertical_roads.append(Transform3D(basis,road_position))
			_add_regional_road_collision(Vector3(8,0.3,144),road_position,rotation)
			for dash_index in range(5):
				var local_z := -54.0 + float(dash_index) * 27.0
				var dash_world := center + Vector2(local_x,local_z).rotated(rotation)
				vertical_dashes.append(Transform3D(basis,Vector3(dash_world.x,0.13,dash_world.y)))
		for grid_z in range(10):
			var local_z := -72.0 + float(grid_z) * 16.0
			var world_position := center + Vector2(0,local_z).rotated(rotation)
			var road_position := Vector3(world_position.x,0.045,world_position.y)
			horizontal_roads.append(Transform3D(basis,road_position))
			_add_regional_road_collision(Vector3(432,0.3,8),road_position,rotation)
			for dash_index in range(15):
				var local_x := -196.0 + float(dash_index) * 28.0
				var dash_world := center + Vector2(local_x,local_z).rotated(rotation)
				horizontal_dashes.append(Transform3D(basis,Vector3(dash_world.x,0.13,dash_world.y)))
		# A small station building occupies a block beside the two passenger platforms.
		var station_local := Vector2(27,16)
		var station_2d := center + station_local.rotated(rotation)
		var station_position := Vector3(station_2d.x,0,station_2d.y)
		station_buildings.append(Transform3D(basis,station_position + Vector3.UP * 4.0))
		station_roofs.append(Transform3D(basis,station_position + Vector3.UP * 8.3))
		_add_regional_road_collision(Vector3(12,8,12),station_position + Vector3.UP * 4.0,rotation)
		for side in [-1.0,1.0]:
			var platform_2d := center + Vector2(side * 7.5,0).rotated(rotation)
			station_platforms.append(Transform3D(basis,Vector3(platform_2d.x,0.35,platform_2d.y)))
			_add_regional_road_collision(Vector3(4.5,0.65,72),Vector3(platform_2d.x,0.35,platform_2d.y),rotation)
			for support_z in [-30.0,30.0]:
				var support_2d := center + Vector2(side * 10.0,support_z).rotated(rotation)
				station_supports.append(Transform3D(basis,Vector3(support_2d.x,4.2,support_2d.y)))
		station_canopies.append(Transform3D(basis,Vector3(center.x,8.5,center.y)))
		var station_label := Label3D.new()
		station_label.name = "RegionalRailStationLabel_%02d" % region_index
		station_label.text = station_names[region_index] + "  •  REGIONAL RAIL"
		station_label.font_size = 28
		station_label.outline_size = 6
		station_label.pixel_size = 0.012
		station_label.modulate = Color(0.95,0.96,1.0)
		station_label.position = station_position + Vector3(0,15,0)
		station_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(station_label)
	# Each town receives a real road connection from its nearest outer street edge to the perimeter highway.
	for region_index in range(8):
		var center: Vector2 = town_centers[region_index]
		var rotation: float = region_angles[region_index] - PI * 0.5
		var best_position := Vector2.ZERO
		var best_grid_x := 0
		var best_grid_z := 0
		var best_boundary_gap := INF
		for grid_x in range(25):
			for grid_z in range(10):
				var local_x := -216.0 + float(grid_x) * 18.0
				var local_z := -72.0 + float(grid_z) * 16.0
				var candidate := center + Vector2(local_x,local_z).rotated(rotation)
				var gap_x := 1000.0 - absf(candidate.x)
				var gap_z := 1000.0 - absf(candidate.y)
				var boundary_gap := minf(gap_x,gap_z)
				if gap_x >= 0.0 and gap_z >= 0.0 and boundary_gap < best_boundary_gap:
					best_boundary_gap = boundary_gap
					best_position = candidate
					best_grid_x = grid_x
					best_grid_z = grid_z
		var boundary := best_position
		if 1000.0 - absf(best_position.x) <= 1000.0 - absf(best_position.y):
			boundary.x = signf(best_position.x) * 1000.0
		else:
			boundary.y = signf(best_position.y) * 1000.0
		var access_delta := boundary - best_position
		var access_length := access_delta.length()
		if access_length > 0.5:
			var access_yaw := atan2(access_delta.x,access_delta.y)
			var access_basis := Basis(Vector3.UP,access_yaw)
			var access_mid := (best_position + boundary) * 0.5
			var access_position := Vector3(access_mid.x,0.045,access_mid.y)
			arterial_access_roads.append(Transform3D(access_basis.scaled(Vector3(1,1,access_length)),access_position))
			_add_regional_road_collision(Vector3(12,0.3,access_length),access_position,access_yaw)
	_add_world_multimesh_batch("RegionalArterialHighwayAccessRoads8",arterial_access_mesh,arterial_access_roads,Color(0.075,0.085,0.095))
	# Railway loop is outside the residential estates; eight radial spurs connect all regional stations.
	var outer_rail_points: Array[Vector2] = []
	for region_index in range(8):
		var angle: float = region_angles[region_index]
		outer_rail_points.append(Vector2(cos(angle),sin(angle)) * 1580.0)
	var rail_segments: Array[Array] = []
	for region_index in range(8):
		rail_segments.append([town_centers[region_index],outer_rail_points[region_index]])
		rail_segments.append([outer_rail_points[region_index],outer_rail_points[(region_index + 1) % 8]])
	for segment in rail_segments:
		var start: Vector2 = segment[0]
		var finish: Vector2 = segment[1]
		var delta := finish - start
		var length := delta.length()
		var yaw := atan2(delta.x,delta.y)
		var track_basis := Basis(Vector3.UP,yaw)
		var midpoint := Vector3((start.x + finish.x) * 0.5,0.48,(start.y + finish.y) * 0.5)
		var rail_bed_basis := track_basis.scaled(Vector3(1,1,length))
		rail_bed_transforms.append(Transform3D(rail_bed_basis,midpoint + Vector3.UP * -0.31))
		for side in [-1.0,1.0]:
			var rail_basis := track_basis.scaled(Vector3(1,1,length))
			rail_transforms.append(Transform3D(rail_basis,midpoint + track_basis * Vector3(side * 2.2,0.28,0)))
		for sleeper_index in range(int(length / 8.0)):
			var offset := -length * 0.5 + 4.0 + float(sleeper_index) * 8.0
			sleeper_transforms.append(Transform3D(track_basis,midpoint + track_basis * Vector3(0,-0.08,offset)))
	_add_world_multimesh_batch("RegionalArterialRoadsVertical200",road_vertical_mesh,vertical_roads,Color(0.075,0.085,0.095))
	_add_world_multimesh_batch("RegionalArterialRoadsHorizontal80",road_horizontal_mesh,horizontal_roads,Color(0.075,0.085,0.095))
	_add_world_multimesh_batch("RegionalArterialLaneDashes",dash_vertical_mesh,vertical_dashes,Color(0.92,0.82,0.35))
	_add_world_multimesh_batch("RegionalArterialCrossStreetDashes",dash_horizontal_mesh,horizontal_dashes,Color(0.92,0.82,0.35))
	_add_world_multimesh_batch("RegionalRailStationBuildings",station_mesh,station_buildings,Color(0.34,0.43,0.49))
	_add_world_multimesh_batch("RegionalRailStationRoofs",station_roof_mesh,station_roofs,Color(0.15,0.19,0.23))
	_add_world_multimesh_batch("RegionalRailPlatforms",platform_mesh,station_platforms,Color(0.48,0.5,0.49))
	_add_world_multimesh_batch("RegionalRailCanopies",canopy_mesh,station_canopies,Color(0.22,0.28,0.33))
	_add_world_multimesh_batch("RegionalRailStationSupports",support_mesh,station_supports,Color(0.3,0.34,0.38))
	_add_world_multimesh_batch("RegionalRailTrackBed",rail_bed_mesh,rail_bed_transforms,Color(0.27,0.26,0.23))
	_add_world_multimesh_batch("RegionalRailTrackRails",rail_mesh,rail_transforms,Color(0.55,0.61,0.66))
	_add_world_multimesh_batch("RegionalRailTrackSleepers",sleeper_mesh,sleeper_transforms,Color(0.22,0.18,0.14))


func _build_city_business_frontages() -> void:
	# 900 named, street-facing business premises fitted to existing city blocks.
	# These reuse the existing building shells instead of duplicating whole buildings.
	var business_types := ["GROCERY","PHARMACY","CAFE","RESTAURANT","REPAIR GARAGE","BARBER","HARDWARE","ELECTRONICS","CLOTHING","BAKERY","LAUNDROMAT","BOOKSHOP"]
	var business_names := ["CORNERSTONE","NORTHSTAR","RIVERSIDE","CENTRAL","GOLDEN GATE","PARKSIDE","METRO","HARBOR","SUNRISE","OAK AND IRON","BLUEBIRD","CROSSROADS","MARKET HOUSE","CITYLINE","GRAND AVENUE","EAST END","WESTWARD","HIGHLAND","FOUNDERS","STATION"]
	var sign_materials: Array[StandardMaterial3D] = []
	for index in range(business_types.size()):
		var hue := float(index) / float(business_types.size())
		sign_materials.append(_material(Color.from_hsv(hue,0.48,0.55)))
	var glass := _material(Color(0.12,0.32,0.40))
	var trim := _material(Color(0.12,0.14,0.16))
	var count := 0
	for x in range(-15,15):
		for z in range(-15,15):
			if count >= 900:
				break
			var center := Vector3(float(x) * 40.0 + 20.0,0.0,float(z) * 40.0 + 20.0)
			var frontage := center + Vector3(0,0,-8.7)
			var type_index := count % business_types.size()
			var name_index := int(count / business_types.size()) % business_names.size()
			var business_name: String = business_names[name_index] + " " + business_types[type_index] + " " + str(count + 1)
			var sign := _box(Vector3(8.5,1.15,0.28),frontage + Vector3(0,5.1,0),sign_materials[type_index])
			sign.name = "BusinessSign_%04d" % count
			var entrance := _box(Vector3(3.0,2.8,0.16),frontage + Vector3(0,1.55,0),glass)
			entrance.name = "BusinessEntrance_%04d" % count
			_box(Vector3(9.0,0.22,1.0),frontage + Vector3(0,3.95,-0.25),trim)
			var label := Label3D.new()
			label.name = "BusinessLabel_%04d" % count
			label.text = business_name
			label.font_size = 13
			label.outline_size = 3
			label.pixel_size = 0.008
			label.modulate = Color(1.0,0.94,0.78)
			label.position = frontage + Vector3(0,5.15,0.18)
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			add_child(label)
			count += 1
		if count >= 900:
			break
	# A further 100 named municipal/transport service premises around the city edge.
	var civic_types := ["BUS DEPOT","FIRE STATION","POLICE ANNEX","WATER WORKS","POWER SUBSTATION","RECYCLING CENTRE","POST DEPOT","ROAD MAINTENANCE","PUBLIC PARKING","TRANSIT EXCHANGE"]
	for index in range(100):
		var row := int(index / 10)
		var column := index % 10
		var side := -1.0 if row % 2 == 0 else 1.0
		var position := Vector3(-560.0 + float(column) * 124.0,0.0,side * (690.0 + float(row) * 42.0))
		var road_start := Vector3(position.x,0.04,side * 600.0)
		var road_end := position + Vector3(0,0.04,0)
		var road_delta := road_end - road_start
		var road_yaw := atan2(road_delta.x,road_delta.z)
		var road_midpoint := (road_start + road_end) * 0.5
		var access_road := _box(Vector3(9.0,0.12,road_delta.length() + 1.0),road_midpoint,_material(Color(0.07,0.08,0.09)))
		access_road.rotation.y = road_yaw
		_add_regional_road_collision(Vector3(9.0,0.3,road_delta.length() + 1.0),road_midpoint,road_yaw)
		var yaw := 0.0 if side > 0.0 else PI
		var basis := Basis(Vector3.UP,yaw)
		var civic_name: String = civic_types[index % civic_types.size()] + " " + str(index + 1)
		var apron := _box(Vector3(24,0.14,20),position + Vector3(0,0.08,0),_material(Color(0.29,0.32,0.33)))
		_add_regional_road_collision(Vector3(24,0.28,20),position + Vector3(0,0.08,0))
		var building := _box(Vector3(16,6,12),position + Vector3(0,3.2,0),_material(Color(0.55,0.61,0.62)))
		building.name = "MunicipalFacility_%03d" % index
		var roof := _box(Vector3(17,0.5,13),position + Vector3(0,6.45,0),trim)
		var sign := _box(Vector3(12,1.8,0.35),position + basis * Vector3(0,4.6,-6.3),sign_materials[index % sign_materials.size()])
		sign.rotation.y = yaw
		var label := Label3D.new()
		label.text = civic_name
		label.font_size = 15
		label.outline_size = 4
		label.position = position + basis * Vector3(0,4.8,-6.0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(label)
