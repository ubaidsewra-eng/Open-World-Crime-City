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
const REGION_NAMES := [["PINEWOOD","Whispering Pines","Ranger Lookout","Wolf Creek Falls","Old Logging Camp","Eagle Nest Ridge","Fern Hollow","Northstar Cabin","Mossy Bridge","Timber Wolf Trail","Cedar Run","Lost Prospector Mine","Moonrise Clearing","Bearclaw Crossing"],["MIRROR LAKE","Glasswater Pier","Blue Heron Point","Stillwater Lodge","Frostline Marina","Silver Birch Cove","Echowood Island","Otter Creek","Lakewatch Tower","Pebble Beach Camp","Northwind Boathouse","Crystal Reed Bay","Paddlefish Inlet"],["REDSTONE","Iron Peak Summit","Switchback Station","Granite Crown","Raven's Perch","Copper Vein Mine","Highpass Relay","Boulderfield Camp","Thunder Ridge","Slate Quarry","Avalanche Memorial","Redrock Tunnel","Eagle Pass Bridge"],["CANYON","Sunscar Mesa","Dry River Bend","Coyote Bluff","Dust Devil Basin","Painted Arch","Rattlesnake Gulch","Copperhead Crossing","Red Sand Overlook","Last Chance Depot","Scorpion Wash","Canyon Echo Camp","Pioneer Fossil Site"],["SUNCOAST","Turtle Bay","Pelican Shoals","Coral Lantern Point","Seafarer Cove","Bluefin Beach","Driftwood Pier","Whale Song Lookout","Seaglass Strand","Lagoon Garden","Saltwind Resort","Stormwatch Beacon","Starfish Inlet","Southlight Jetty"],["SILVERMIST","Heron Marsh","Willowfen Boardwalk","Blackwater Hide","Reedveil Landing","Egret Watch","Cypress Hollow","Fogbell Pier","Mirestone Causeway","Dragonfly Pool","Mosslight Sanctuary","Mudlark Crossing","Rainbird Camp","Stillfen Reserve"],["DUSTLAND","Sunstroke Junction","Drybone Outpost","Mirage Flats","Rustbucket Yard","Jackal Ridge","Cinderstone Pit","Dust Devil Ranch","Old Route 9","Saguaro Wells","Red Dune Lookout","Broken Windmill","Scorchline Relay","Ghost Train Siding"],["GREENHAVEN","Golden Harvest Farm","Applewood Orchard","Windmill Rise","Cloverfield Barn","Haystack Crossing","Meadowlark Pond","Old Mill Ford","Sunflower Ridge","Harvest Moon Silo","Greenbriar Lane","Shepherd's Rest","Barleybrook Farm","Foxglove Meadow"]]
const SITE_NAMES := [
	"PINEWOOD",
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
	"MIRROR LAKE",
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
	"REDSTONE",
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
	"CANYON",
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
	"SUNCOAST",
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
	"SILVERMIST",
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
	"DUSTLAND",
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
	"GREENHAVEN",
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
	"Foxglove Meadow"
]

static func get_points() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var offset := 0
	for region_index in range(REGIONS.size()):
		var region: Dictionary = REGIONS[region_index]
		var count := REGION_NAMES[region_index].size()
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

func _make_material(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	return material
