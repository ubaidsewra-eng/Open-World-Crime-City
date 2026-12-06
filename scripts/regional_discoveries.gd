extends Node3D
## One hundred discoverable regional landmarks spread across all eight outer regions.
const REGIONS := [
	{"center":Vector2(0,-1250),"angle":0.15},
	{"center":Vector2(1120,-1120),"angle":0.62},
	{"center":Vector2(1250,0),"angle":1.05},
	{"center":Vector2(1120,1120),"angle":1.48},
	{"center":Vector2(0,1250),"angle":1.92},
	{"center":Vector2(-1120,1120),"angle":2.34},
	{"center":Vector2(-1250,0),"angle":2.78},
	{"center":Vector2(-1120,-1120),"angle":3.18}
]
const REGION_NAMES := [["Whispering Pines","Ranger Lookout","Wolf Creek Falls","Old Logging Camp","Eagle Nest Ridge","Fern Hollow","Northstar Cabin","Mossy Bridge","Timber Wolf Trail","Cedar Run","Lost Prospector Mine","Moonrise Clearing","Bearclaw Crossing"],["Glasswater Pier","Blue Heron Point","Stillwater Lodge","Frostline Marina","Silver Birch Cove","Echowood Island","Otter Creek","Lakewatch Tower","Pebble Beach Camp","Northwind Boathouse","Crystal Reed Bay","Paddlefish Inlet"],["Iron Peak Summit","Switchback Station","Granite Crown","Raven's Perch","Copper Vein Mine","Highpass Relay","Boulderfield Camp","Thunder Ridge","Slate Quarry","Avalanche Memorial","Redrock Tunnel","Eagle Pass Bridge"],["Sunscar Mesa","Dry River Bend","Coyote Bluff","Dust Devil Basin","Painted Arch","Rattlesnake Gulch","Copperhead Crossing","Red Sand Overlook","Last Chance Depot","Scorpion Wash","Canyon Echo Camp","Pioneer Fossil Site"],["Turtle Bay","Pelican Shoals","Coral Lantern Point","Seafarer Cove","Bluefin Beach","Driftwood Pier","Whale Song Lookout","Seaglass Strand","Lagoon Garden","Saltwind Resort","Stormwatch Beacon","Starfish Inlet","Southlight Jetty"],["Heron Marsh","Willowfen Boardwalk","Blackwater Hide","Reedveil Landing","Egret Watch","Cypress Hollow","Fogbell Pier","Mirestone Causeway","Dragonfly Pool","Mosslight Sanctuary","Mudlark Crossing","Rainbird Camp","Stillfen Reserve"],["Sunstroke Junction","Drybone Outpost","Mirage Flats","Rustbucket Yard","Jackal Ridge","Cinderstone Pit","Dust Devil Ranch","Old Route 9","Saguaro Wells","Red Dune Lookout","Broken Windmill","Scorchline Relay","Ghost Train Siding"],["Golden Harvest Farm","Applewood Orchard","Windmill Rise","Cloverfield Barn","Haystack Crossing","Meadowlark Pond","Old Mill Ford","Sunflower Ridge","Harvest Moon Silo","Greenbriar Lane","Shepherd's Rest","Barleybrook Farm"]]
const SITE_NAMES := [
	"Whispering Pines",
	"Ranger Lookout",
	"Wolf Creek Falls",
	"Old Logging Camp",
	"Eagle Nest Ridge",
	"Fern Hollow",
	"Northstar Cabin",
	"Mossy Bridge",
	"Timber Wolf Trail",
	"Cedar Run",
	"Lost Prospector Mine",
	"Moonrise Clearing",
	"Bearclaw Crossing",
	"Glasswater Pier",
	"Blue Heron Point",
	"Stillwater Lodge",
	"Frostline Marina",
	"Silver Birch Cove",
	"Echowood Island",
	"Otter Creek",
	"Lakewatch Tower",
	"Pebble Beach Camp",
	"Northwind Boathouse",
	"Crystal Reed Bay",
	"Paddlefish Inlet",
	"Iron Peak Summit",
	"Switchback Station",
	"Granite Crown",
	"Raven's Perch",
	"Copper Vein Mine",
	"Highpass Relay",
	"Boulderfield Camp",
	"Thunder Ridge",
	"Slate Quarry",
	"Avalanche Memorial",
	"Redrock Tunnel",
	"Eagle Pass Bridge",
	"Sunscar Mesa",
	"Dry River Bend",
	"Coyote Bluff",
	"Dust Devil Basin",
	"Painted Arch",
	"Rattlesnake Gulch",
	"Copperhead Crossing",
	"Red Sand Overlook",
	"Last Chance Depot",
	"Scorpion Wash",
	"Canyon Echo Camp",
	"Pioneer Fossil Site",
	"Turtle Bay",
	"Pelican Shoals",
	"Coral Lantern Point",
	"Seafarer Cove",
	"Bluefin Beach",
	"Driftwood Pier",
	"Whale Song Lookout",
	"Seaglass Strand",
	"Lagoon Garden",
	"Saltwind Resort",
	"Stormwatch Beacon",
	"Starfish Inlet",
	"Southlight Jetty",
	"Heron Marsh",
	"Willowfen Boardwalk",
	"Blackwater Hide",
	"Reedveil Landing",
	"Egret Watch",
	"Cypress Hollow",
	"Fogbell Pier",
	"Mirestone Causeway",
	"Dragonfly Pool",
	"Mosslight Sanctuary",
	"Mudlark Crossing",
	"Rainbird Camp",
	"Stillfen Reserve",
	"Sunstroke Junction",
	"Drybone Outpost",
	"Mirage Flats",
	"Rustbucket Yard",
	"Jackal Ridge",
	"Cinderstone Pit",
	"Dust Devil Ranch",
	"Old Route 9",
	"Saguaro Wells",
	"Red Dune Lookout",
	"Broken Windmill",
	"Scorchline Relay",
	"Ghost Train Siding",
	"Golden Harvest Farm",
	"Applewood Orchard",
	"Windmill Rise",
	"Cloverfield Barn",
	"Haystack Crossing",
	"Meadowlark Pond",
	"Old Mill Ford",
	"Sunflower Ridge",
	"Harvest Moon Silo",
	"Greenbriar Lane",
	"Shepherd's Rest",
	"Barleybrook Farm",
]

static func get_points() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var offset := 0
	for region_index in range(REGIONS.size()):
		var region: Dictionary = REGIONS[region_index]
		var count: int = REGION_NAMES[region_index].size()
		for local_index in range(count):
			var angle: float = float(local_index) * TAU / float(count) + float(region.angle)
			var radius: float = 112.0 + float((local_index * 37 + region_index * 19) % 126)
			var center: Vector2 = region.center
			var position := Vector3(center.x + cos(angle) * radius, 0.0, center.y + sin(angle) * radius)
			result.append({"name": SITE_NAMES[offset + local_index], "position": position, "region": region_index})
		offset += count
	return result

func _ready() -> void:
	var points := get_points()
	var pad_mesh := BoxMesh.new()
	pad_mesh.size = Vector3(9.0, 0.22, 9.0)
	var tower_mesh := BoxMesh.new()
	tower_mesh.size = Vector3(1.4, 5.0, 1.4)
	var pads := MultiMesh.new()
	pads.transform_format = MultiMesh.TRANSFORM_3D
	pads.mesh = pad_mesh
	pads.instance_count = points.size()
	var towers := MultiMesh.new()
	towers.transform_format = MultiMesh.TRANSFORM_3D
	towers.mesh = tower_mesh
	towers.instance_count = points.size()
	for i in range(points.size()):
		var pos: Vector3 = points[i].position
		var pad_basis := Basis(Vector3.UP, float(i % 4) * PI * 0.5)
		pads.set_instance_transform(i, Transform3D(pad_basis, pos + Vector3(0,0.13,0)))
		var height := 3.0 + float(i % 5) * 0.8
		var tower_basis := Basis.IDENTITY.scaled(Vector3(1.0, height / 5.0, 1.0))
		towers.set_instance_transform(i, Transform3D(tower_basis, pos + Vector3(0,height * 0.5 + 0.25,0)))
	var pad_node := MultiMeshInstance3D.new()
	pad_node.name = "RegionalDiscoveryPads100"
	pad_node.multimesh = pads
	pad_node.material_override = _make_material(Color(0.24,0.34,0.36))
	add_child(pad_node)
	var tower_node := MultiMeshInstance3D.new()
	tower_node.name = "RegionalDiscoveryBeacons100"
	tower_node.multimesh = towers
	tower_node.material_override = _make_material(Color(0.92,0.67,0.24))
	add_child(tower_node)
	_build_regional_landmark_sets(points)
	_build_site_signage(points)
	_build_discovery_access_roads(points)
	_build_regional_detail_scatter(points)


func _build_regional_detail_scatter(points: Array[Dictionary]) -> void:
	# 100 small, deterministic environmental details around each of 100 sites.
	# The 10,000 instances are batched into 24 MultiMeshes for lower draw-call cost.
	var shrub_mesh := SphereMesh.new()
	shrub_mesh.radius = 1.15
	shrub_mesh.height = 2.3
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 0.9
	rock_mesh.height = 1.35
	var ground_mesh := SphereMesh.new()
	ground_mesh.radius = 0.62
	ground_mesh.height = 0.34
	var shrub_colors := [
		Color(0.15,0.32,0.16), Color(0.24,0.38,0.20),
		Color(0.28,0.43,0.31), Color(0.36,0.45,0.24),
		Color(0.34,0.39,0.20), Color(0.20,0.37,0.29),
		Color(0.43,0.34,0.18), Color(0.42,0.48,0.22)
	]
	var rock_colors := [
		Color(0.35,0.39,0.38), Color(0.43,0.46,0.43),
		Color(0.48,0.43,0.36), Color(0.55,0.43,0.32),
		Color(0.37,0.48,0.43), Color(0.39,0.43,0.37),
		Color(0.55,0.43,0.29), Color(0.48,0.44,0.31)
	]
	var ground_colors := [
		Color(0.28,0.43,0.19), Color(0.34,0.48,0.23),
		Color(0.40,0.49,0.29), Color(0.48,0.40,0.25),
		Color(0.24,0.48,0.36), Color(0.35,0.47,0.30),
		Color(0.53,0.43,0.23), Color(0.49,0.53,0.27)
	]
	for region_index in range(8):
		var shrubs: Array[Transform3D] = []
		var rocks: Array[Transform3D] = []
		var ground_details: Array[Transform3D] = []
		for site_index in range(points.size()):
			var point: Dictionary = points[site_index]
			if int(point.region) != region_index:
				continue
			var site: Vector3 = point.position
			for detail_index in range(100):
				var angle := float(detail_index) * 2.399963229728653 + float(site_index) * 0.173
				var radius := 9.0 + float((detail_index * 13 + site_index * 7) % 17)
				var offset := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
				var scale_factor := 0.72 + float((detail_index * 11 + site_index * 3) % 7) * 0.09
				var basis := Basis(Vector3.UP, angle).scaled(Vector3(scale_factor, scale_factor, scale_factor))
				var transform := Transform3D(basis, site + offset)
				match detail_index % 4:
					0, 1:
						shrubs.append(transform)
					2:
						rocks.append(transform)
					3:
						var flat_basis := Basis(Vector3.UP, angle).scaled(Vector3(scale_factor * 1.35, scale_factor, scale_factor * 1.35))
						ground_details.append(Transform3D(flat_basis, site + offset + Vector3.UP * 0.12))
		_add_multimesh_batch("Region%dShrubScatter" % region_index, shrub_mesh, shrubs, shrub_colors[region_index])
		_add_multimesh_batch("Region%dRockScatter" % region_index, rock_mesh, rocks, rock_colors[region_index])
		_add_multimesh_batch("Region%dGroundScatter" % region_index, ground_mesh, ground_details, ground_colors[region_index])


func _make_material(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	return material

func _build_regional_landmark_sets(points: Array[Dictionary]) -> void:
	var region_colors := [
		Color(0.20, 0.43, 0.24), Color(0.30, 0.56, 0.62),
		Color(0.48, 0.43, 0.39), Color(0.68, 0.40, 0.25),
		Color(0.22, 0.62, 0.55), Color(0.34, 0.52, 0.39),
		Color(0.70, 0.48, 0.22), Color(0.72, 0.62, 0.31)
	]
	for region_index in range(8):
		var primary_mesh: Mesh
		var accent_mesh: Mesh
		match region_index:
			0:
				var canopy := SphereMesh.new()
				canopy.radius = 1.7
				canopy.height = 3.4
				primary_mesh = canopy
				var trunk := CylinderMesh.new()
				trunk.top_radius = 0.24
				trunk.bottom_radius = 0.42
				trunk.height = 4.2
				accent_mesh = trunk
			1:
				var pier := BoxMesh.new()
				pier.size = Vector3(7.0, 0.38, 2.6)
				primary_mesh = pier
				var post := BoxMesh.new()
				post.size = Vector3(0.28, 1.5, 0.28)
				accent_mesh = post
			2:
				var peak := CylinderMesh.new()
				peak.top_radius = 0.12
				peak.bottom_radius = 1.25
				peak.height = 7.0
				peak.radial_segments = 6
				primary_mesh = peak
				var boulder := SphereMesh.new()
				boulder.radius = 0.8
				boulder.height = 1.5
				accent_mesh = boulder
			3:
				var mesa := BoxMesh.new()
				mesa.size = Vector3(4.8, 6.2, 4.8)
				primary_mesh = mesa
				var pillar := BoxMesh.new()
				pillar.size = Vector3(1.1, 3.2, 1.1)
				accent_mesh = pillar
			4:
				var palm_top := SphereMesh.new()
				palm_top.radius = 1.65
				palm_top.height = 1.5
				primary_mesh = palm_top
				var palm_trunk := CylinderMesh.new()
				palm_trunk.top_radius = 0.18
				palm_trunk.bottom_radius = 0.34
				palm_trunk.height = 5.8
				accent_mesh = palm_trunk
			5:
				var reed := CylinderMesh.new()
				reed.top_radius = 0.10
				reed.bottom_radius = 0.15
				reed.height = 3.8
				reed.radial_segments = 5
				primary_mesh = reed
				var cattail := SphereMesh.new()
				cattail.radius = 0.32
				cattail.height = 0.65
				accent_mesh = cattail
			6:
				var cactus := CylinderMesh.new()
				cactus.top_radius = 0.38
				cactus.bottom_radius = 0.48
				cactus.height = 3.8
				cactus.radial_segments = 7
				primary_mesh = cactus
				var cactus_arm := BoxMesh.new()
				cactus_arm.size = Vector3(0.38, 1.5, 0.38)
				accent_mesh = cactus_arm
			7:
				var silo := CylinderMesh.new()
				silo.top_radius = 0.88
				silo.bottom_radius = 0.88
				silo.height = 5.0
				primary_mesh = silo
				var roof := CylinderMesh.new()
				roof.top_radius = 0.0
				roof.bottom_radius = 1.15
				roof.height = 1.5
				accent_mesh = roof
		var primary_transforms: Array[Transform3D] = []
		var accent_transforms: Array[Transform3D] = []
		for point in points:
			if int(point.region) != region_index:
				continue
			var site: Vector3 = point.position
			var angle := float(primary_transforms.size()) * 0.47
			var primary_position := site + Vector3.UP * 2.0
			var accent_position := site + Vector3.UP * 2.0
			match region_index:
				0:
					primary_position = site + Vector3.UP * 5.1
					accent_position = site + Vector3.UP * 2.1
				1:
					primary_position = site + Vector3.UP * 0.55
					accent_position = site + Vector3.UP * 0.85
				2:
					primary_position = site + Vector3.UP * 3.6
					accent_position = site + Vector3.UP * 0.75
				3:
					primary_position = site + Vector3.UP * 3.2
					accent_position = site + Vector3.UP * 1.7
				4:
					primary_position = site + Vector3.UP * 5.2
					accent_position = site + Vector3.UP * 2.9
				5:
					primary_position = site + Vector3.UP * 1.9
					accent_position = site + Vector3.UP * 0.45
				6:
					primary_position = site + Vector3.UP * 2.1
					accent_position = site + Vector3.UP * 2.0
				7:
					primary_position = site + Vector3.UP * 2.8
					accent_position = site + Vector3.UP * 5.8
			var primary_scale := Vector3.ONE
			if region_index == 5:
				primary_scale = Vector3(1.0, 1.0 + float(primary_transforms.size() % 3) * 0.28, 1.0)
			primary_transforms.append(Transform3D(Basis(Vector3.UP, angle).scaled(primary_scale), primary_position))
			for accent_index in range(2):
				var side := -1.0 if accent_index == 0 else 1.0
				var offset := Vector3(side * 1.35, 0.0, 0.85 if accent_index == 0 else -0.85)
				var accent_angle := angle + float(accent_index) * 0.35
				if region_index == 1:
					offset = Vector3(side * 2.6, 0.0, 0.0)
				elif region_index == 6:
					offset = Vector3(side * 0.65, 1.0, 0.0)
				elif region_index == 7:
					offset = Vector3(side * 0.85, 0.0, 0.0)
				accent_transforms.append(Transform3D(Basis(Vector3.UP, accent_angle), accent_position + offset))
		_add_multimesh_batch("Region%dSignatureLandmarks" % region_index, primary_mesh, primary_transforms, region_colors[region_index])
		_add_multimesh_batch("Region%dSupportingProps" % region_index, accent_mesh, accent_transforms, region_colors[region_index].lightened(0.18))

func _add_multimesh_batch(batch_name: String, source_mesh: Mesh, transforms: Array[Transform3D], tint: Color) -> void:
	if transforms.is_empty():
		return
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = source_mesh
	batch.instance_count = transforms.size()
	for index in range(transforms.size()):
		batch.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = batch_name
	instance.multimesh = batch
	instance.material_override = _make_material(tint)
	add_child(instance)


func _build_site_signage(points: Array[Dictionary]) -> void:
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.22, 2.8, 0.22)
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(3.8, 1.25, 0.24)
	var post_transforms: Array[Transform3D] = []
	var board_transforms: Array[Transform3D] = []
	var post_material := _make_material(Color(0.16, 0.19, 0.20))
	var board_material := _make_material(Color(0.10, 0.24, 0.30))
	for point in points:
		var site: Vector3 = point.position
		var facing := Vector3(-site.x, 0.0, -site.z).normalized()
		var yaw := atan2(facing.x, facing.z)
		var basis := Basis(Vector3.UP, yaw)
		var board_center := site + Vector3.UP * 3.25
		for side in [-1.0, 1.0]:
			var post_offset := basis * Vector3(side * 1.55, -0.15, 0.0)
			post_transforms.append(Transform3D(basis, board_center + post_offset))
		board_transforms.append(Transform3D(basis, board_center))
		var sign_label := Label3D.new()
		sign_label.name = "SiteNameSign"
		sign_label.text = str(point.name).to_upper()
		sign_label.font_size = 32
		sign_label.outline_size = 7
		sign_label.pixel_size = 0.012
		sign_label.modulate = Color(1.0, 0.91, 0.68)
		sign_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign_label.position = board_center + Vector3.UP * 0.05
		sign_label.rotation.y = yaw
		sign_label.width = 5.0
		add_child(sign_label)
	_add_multimesh_batch("RegionalSiteSignPosts100", post_mesh, post_transforms, Color(0.16, 0.19, 0.20))
	_add_multimesh_batch("RegionalSiteSignBoards100", board_mesh, board_transforms, Color(0.10, 0.24, 0.30))


func _build_discovery_access_roads(points: Array[Dictionary]) -> void:
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(7.0, 0.14, 1.0)
	var shoulder_mesh := BoxMesh.new()
	shoulder_mesh.size = Vector3(0.75, 0.18, 1.0)
	var reflector_mesh := BoxMesh.new()
	reflector_mesh.size = Vector3(0.28, 0.65, 0.28)
	var entrance_mesh := BoxMesh.new()
	entrance_mesh.size = Vector3(0.42, 2.0, 0.42)
	var dash_mesh := BoxMesh.new()
	dash_mesh.size = Vector3(0.18, 0.035, 3.2)
	var road_transforms: Array[Transform3D] = []
	var shoulder_transforms: Array[Transform3D] = []
	var reflector_transforms: Array[Transform3D] = []
	var entrance_transforms: Array[Transform3D] = []
	var dash_transforms: Array[Transform3D] = []
	var road_collision := StaticBody3D.new()
	road_collision.name = "RegionalDiscoveryRoadCollision100"
	road_collision.collision_layer = 1
	road_collision.collision_mask = 1
	for point in points:
		var site: Vector3 = point.position
		var region_index := int(point.region)
		var center: Vector2 = REGIONS[region_index].center
		var inward := Vector3(center.x - site.x, 0.0, center.y - site.z).normalized()
		var distance_to_hub := Vector2(center.x - site.x, center.y - site.z).length()
		var road_length := maxf(48.0, distance_to_hub - 18.0)
		var yaw := atan2(inward.x, inward.z)
		var basis := Basis(Vector3.UP, yaw)
		var scaled_basis := basis.scaled(Vector3(1.0, 1.0, road_length))
		var road_center := site + inward * (road_length * 0.5) + Vector3.UP * 0.08
		road_transforms.append(Transform3D(scaled_basis, road_center))
		var road_shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = Vector3(7.0, 0.3, road_length)
		road_shape.shape = box_shape
		road_shape.transform = Transform3D(basis, road_center)
		road_collision.add_child(road_shape)
		var dash_count := int(road_length / 16.0)
		for dash_index in range(dash_count):
			var dash_offset := -road_length * 0.5 + 8.0 + float(dash_index) * 16.0
			dash_transforms.append(Transform3D(basis, road_center + basis * Vector3(0.0, 0.095, dash_offset)))
		for side in [-1.0, 1.0]:
			var shoulder_offset := basis * Vector3(side * 3.85, 0.0, 0.0)
			shoulder_transforms.append(Transform3D(scaled_basis, road_center + shoulder_offset))
		var reflector_count := maxi(2, int(road_length / 24.0))
		for reflector_index in range(reflector_count):
			var reflector_z := -road_length * 0.5 + 12.0 + float(reflector_index) * 24.0
			for side in [-1.0, 1.0]:
				var reflector_offset := basis * Vector3(side * 4.5, 0.34, reflector_z)
				reflector_transforms.append(Transform3D(basis, road_center + reflector_offset))
		var gate_offset := basis * Vector3(0.0, 1.0, -22.0)
		entrance_transforms.append(Transform3D(basis, site + gate_offset))
	_add_multimesh_batch("DiscoveryHubConnectorRoads100", road_mesh, road_transforms, Color(0.12, 0.13, 0.14))
	_add_multimesh_batch("DiscoveryHubRoadCentreDashes", dash_mesh, dash_transforms, Color(0.88, 0.86, 0.72))
	_add_multimesh_batch("DiscoveryHubRoadShoulders200", shoulder_mesh, shoulder_transforms, Color(0.43, 0.42, 0.36))
	_add_multimesh_batch("DiscoveryHubRoadReflectors200", reflector_mesh, reflector_transforms, Color(0.95, 0.78, 0.32))
	_add_multimesh_batch("DiscoveryEntrancePylons100", entrance_mesh, entrance_transforms, Color(0.18, 0.27, 0.29))
	add_child(road_collision)
