extends RefCounted
class_name CityVehicleCatalog

# Data-only definitions shared by fleet spawning, garage storage and tests.
const VEHICLES := {
	"compact_hatch": {"label":"COMPACT HATCHBACK","kind":"car","profile":0,"speed":23.0,"acceleration":20.0,"price":4500,"color":Color(0.18,0.62,0.34),"fuel":75.0},
	"city_sedan": {"label":"CITY SEDAN","kind":"car","profile":1,"speed":26.0,"acceleration":17.0,"price":7000,"color":Color(0.16,0.36,0.78),"fuel":85.0},
	"sports_coupe": {"label":"SPORTS COUPE","kind":"car","profile":2,"speed":34.0,"acceleration":23.0,"price":18000,"color":Color(0.78,0.08,0.035),"fuel":80.0},
	"offroad_suv": {"label":"OFF-ROAD SUV","kind":"car","profile":4,"speed":24.0,"acceleration":17.0,"price":14000,"color":Color(0.34,0.38,0.24),"fuel":90.0},
	"heavy_truck": {"label":"HEAVY HAULER","kind":"truck","profile":3,"speed":18.0,"acceleration":11.0,"price":26000,"color":Color(0.72,0.42,0.12),"fuel":100.0},
	"street_bike": {"label":"STREET MOTORCYCLE","kind":"motorcycle","profile":0,"speed":31.0,"acceleration":25.0,"price":8500,"color":Color(0.08,0.08,0.1),"fuel":65.0},
	"sport_bike": {"label":"SPORT MOTORCYCLE","kind":"motorcycle","profile":2,"speed":42.0,"acceleration":31.0,"price":16000,"color":Color(0.04,0.32,0.9),"fuel":60.0}
}

static func get_vehicle(vehicle_id: String) -> Dictionary:
	if not VEHICLES.has(vehicle_id):
		return {}
	return (VEHICLES[vehicle_id] as Dictionary).duplicate(true)

static func get_vehicle_ids() -> Array[String]:
	var result: Array[String] = []
	for vehicle_id in VEHICLES.keys():
		result.append(str(vehicle_id))
	result.sort()
	return result

static func is_valid_vehicle(vehicle_id: String) -> bool:
	return VEHICLES.has(vehicle_id)
