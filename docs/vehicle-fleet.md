# Motorcycle and truck fleet integration

The world spawns a six-vehicle garage fleet: four existing cars, a street motorcycle and a heavy delivery truck. The garage cycles all unoccupied drivable vehicles through the existing service-pad selection flow.

## Vehicle behaviour

- **Motorcycle:** narrow collision footprint, two visible centred wheels, fuel tank and handlebar visuals, faster acceleration and steering response, higher top speed, and dedicated mobile throttle, brake, lean and boost controls.
- **Truck:** wider and longer collision footprint, larger wheel placement, cargo body, lower acceleration and top speed, slower steering response, and stronger braking.
- Both vehicle types retain the shared fuel, health, weather, damage, transmission, lights, and vehicle-entry systems.

## Fleet manager

CityFleetManager registers live drivable vehicles, returns available vehicles, tracks the selected vehicle, and exposes an audit report for vehicle counts, duplicate registrations, and missing drivable-group membership.

## Independent audit

Run from the repository root with Godot 4.3:

    godot --headless --path . --script res://tests/fleet_audit.gd

The audit verifies all three vehicle categories, motorcycle width and wheel count, truck width and length, and drivable-group membership. CI runs this audit alongside the existing map, gameplay, mission, and mobile-performance audits.

Headless checks do not replace visual gameplay testing or real Android device profiling.