# Open World Crime City

An original open-world action driving prototype built with **Godot 4**. This is not Rockstar's GTA 6 and contains no GTA copyrighted assets.

## Current prototype
## Driving systems
- Each wheel now samples nearby ground independently with suspension travel, allowing wheel height to respond to uneven road surfaces.
- Sustained high-speed handbrake slides gradually wear tyres; reduced tyre condition lowers available grip until repaired.
- Automatic five-speed forward transmission with reverse gear and live RPM telemetry.
- Opposite-pedal braking: pressing reverse while moving forward brakes first; reverse engages only near a stop.
- Reverse speed limiter, brake lamps, reverse lamps, turn indicators, persistent hazard flashers and horn.
- Normal, Sport and Eco drive modes with different speed, acceleration and fuel-use profiles.
- Cruise control holds the selected road speed and disengages when the driver brakes or changes pedal input.
- ABS-style service braking, traction/stability assistance, rain-sensitive grip and speed-sensitive steering.
- High-speed steering is reduced for stability; wheels animate with suspension response.
- Nitro only boosts forward acceleration and consumes its own reserve; vehicle damage reduces available performance.
- Mobile driving controls include throttle, brake/reverse, handbrake, nitro, drive mode, cruise, indicators, hazards, horn, ignition and headlights.
- Engine ignition can be switched off and restarted (keyboard 7); an empty fuel tank prevents starting and engine-off coasting remains possible.
- Keyboard vehicle shortcuts: 5 drive mode, 6 cruise control, 7 engine ignition, 8 headlights, L camera view.
- Collision impacts can reduce tyre condition, which reduces grip until a garage repair restores the tyres.
- Engine temperature, engine state, tyre condition, RPM, gear, drive mode and cruise status appear in driving telemetry.

- Traffic now respects the current one-lane-per-direction avenue layout: unsafe lane changes into opposing traffic are disabled until dedicated same-direction overtaking lanes are built.
- Eight collidable regional hub connector roads link outer-region hubs to the perimeter highway, with batched shoulders, lane dashes and reflectors.
- Procedurally generated small city with roads, sidewalks, buildings, streetlights and a sky.
- Third-person player movement, jumping and camera.
- A drivable car with acceleration, reverse and steering.
- Enter/exit vehicle interaction (press **E**).
- Keyboard controls and on-screen touch controls.
- Ten basic wandering pedestrian NPCs.
- Eight lightweight moving traffic cars.
- Collectible cash pickups that update the cash HUD.
- Five-level wanted system with police pursuit and escape timer (F or POLICE touch button).
- Vehicle health, crash damage and paid repair button ($50).
- Player melee attack with cooldown (press Q or tap ATTACK).
- Pedestrian and police health; defeated NPCs are removed.
- Player health, respawn, saved cash, saved mission progress and saved ammunition.
- Paid repair now targets the car currently being driven (or the main car when on foot), and only charges when repairs are needed.
- Ten linked city missions with a visible green objective marker, route targets, escalating rewards and a final campaign bonus.
- Mission completion rewards added to the saved cash balance.
- Mobile-first touch controls, with performance and Android export still requiring real-device testing.
- Sprint stamina that drains while running and regenerates at rest.
- Nitro boost with a rechargeable fuel meter while driving.
- Dynamic day/night lighting cycle with a saved world time.
- Speedometer and stamina HUD.
- Five named city districts shown by player location.
- Paid health restoration ($100) and ammunition refill ($50).
- Horn action and mobile button.
- Expanded population to 16 pedestrians, traffic to 12 cars and cash pickups to 20.
- New garage service bay with three-level speed and handling upgrades, five paint colors, and paid refuelling.
- Fuel consumption, empty-tank engine limitation, persistent fuel and tuning for the main car.
- Live minimap with player position, road grid, north indicator and garage marker.
- Reverse lights, handbrake, speed-sensitive driving camera FOV, and active-vehicle police targeting.
- Clock, fuel and nitro HUD indicators plus periodic save updates.
- Three weather states: clear, fog and rain, with rain particle effects and fog/sky changes.
- Safehouse checkpoint with health, ammo and vehicle repair service.
- Bank account with cash deposit and withdrawal, saved between sessions.
- Four world pickups for health and ammunition.
- Pedestrians flee from nearby players and police, with a short panic state that no longer gets overwritten by wandering.
- Police patrol when not chasing and safely clear invalid pursuit targets.
- Expanded campaign route: plaza, docks, north, south, east, west, garage and safehouse driving objectives.
- Mobile control panel is scrollable to prevent the large action list from running off-screen.
- Minimap moved to the upper-right to avoid overlapping the lower-left HUD.
- Low-fuel and critical-health warnings.
- Safehouse only repairs the car when the player is actually driving it.
- Vehicle brake lights respond to handbrake and deceleration.
- Reverse and brake lighting are separate visual systems.
- Mission objectives now require the player to drive the car to route destinations.
- Mission rewards increase gradually across the campaign.
- Campaign completion bonus increased to $300.
- Five timed side jobs with delivery destinations, countdowns, payouts and failure states.
- Side-job acceptance requires the player to be driving and near a job board.
- Side-job completion rewards scale from $300 to $400.
- Twelve hidden collectible packages placed across the outer city and districts.
- Hidden packages use floating, rotating pickup visuals and proximity collection.
- Package collection progress is saved between sessions.
- Finding all twelve packages awards a $1,000 completion bonus.
- AI police pursuit vehicles spawn as wanted level increases, up to three units.
- Police cruisers have alternating emergency lights, pursuit steering and close-range damage.
- Police vehicles receive the current target and wanted-level difficulty.
- Police pursuit units are cleared after a successful escape.
- Traffic cars now reduce speed when another traffic car is too close ahead.
- Traffic spacing checks account for forward distance and lane alignment.
- Traffic cars receive randomized paint colours at spawn.
- Traffic cars orient to their assigned travel direction.
- Traffic vehicles have visible front lamps and reactive brake lights.
- Traffic impact areas detect collisions with the player and drivable vehicles.
- Traffic collisions damage player health or vehicle health and reduce vehicle speed.
- Traffic collision cooldown prevents repeated damage every frame.
- Pedestrians react to nearby police pursuit cars as well as foot patrols.
- Pedestrians steer back toward the playable city when wandering near its outer boundary.
- Defeated pedestrians drop a small randomized cash pickup.
- Cash dropped by pedestrians uses the existing collectible and save/reward pipeline.
- High wanted levels create two physical police roadblocks ahead of the chase.
- Roadblocks use solid collision and alternating red/blue warning beacons.
- Roadblocks are removed when the pursuit is escaped.
- Vehicle drifting now increases steering response while the handbrake is held.
- Handbrake deceleration is tuned to allow a short controlled slide.
- Rear tire smoke particles activate during high-speed handbrake slides.
- Critically damaged vehicles emit occasional orange spark particles.
- Vehicle smoke, drift and spark particle counts are capped for mobile performance.
- Vehicle wheels rotate with forward and reverse movement.
- Reverse-light visibility is independent of brake-light state.
- Added a mobile SIDE JOB action and J keyboard shortcut.
- Minimap markers for the garage, safehouse and bank.
- Garage, upgrade, paint, refuel and handbrake touch/keyboard actions.

- Three selectable combat weapons: pistol, SMG and shotgun.
- Pistol, SMG and shotgun have separate damage values.
- Each weapon has its own effective firing range.
- Each weapon has its own firing cooldown and magazine capacity.
- Weapon cycling is available with M and the mobile NEXT WEAPON button.
- Ammunition counts are tracked independently for each weapon.
- Weapon ammunition is saved between sessions.
- Ammo pickups refill the equipped weapon without exceeding its magazine capacity.
- Paid ammo refills check the equipped weapon before charging.
- Safehouse resupply fills all three weapon magazines.
- Weapon name and current magazine are displayed in the HUD.
- Player dodge burst is available with X and a mobile button.
- Dodge uses stamina and has a cooldown.
- Dodge provides a short damage-protection window.
- Fall impacts apply damage based on landing speed.
- Player XP is earned from cash collection.
- Player XP is earned from mission and side-job rewards.
- Hidden package discovery awards bonus XP.
- Player level and XP are saved.
- Level-ups increase maximum health.
- Level-ups improve walking speed.
- Level-ups improve sprint speed.
- Level-ups restore health to the new maximum.
- Player progression supports up to 50 levels.
- Healing and health pickups respect upgraded maximum health.
- GPS destination selector includes the garage.
- GPS destination selector includes the safehouse.
- GPS destination selector includes the bank.
- GPS destination selector includes all five city districts.
- GPS displays the selected destination name.
- GPS displays live distance to the destination.
- GPS displays cardinal direction.
- GPS provides an approximate travel-time estimate.
- GPS marker rotates and floats above the destination.
- GPS automatically detects arrival within eight metres.
- GPS clears the active destination after arrival.
- Five timed side-job contracts can be replayed.
- Side jobs require a nearby job board and an occupied vehicle.
- Side jobs have individual target destinations and time limits.
- Side jobs fail when the countdown expires.
- Faster side-job completion increases the payout.
- Side-job countdown and contract name appear in the HUD.
- Twelve hidden packages are placed at accessible road locations.
- Hidden packages rotate and float above the ground.
- Hidden package collection is saved between sessions.
- Collecting all twelve packages awards a completion bonus.
- Police vehicles join the chase as wanted level increases.
- Police pursuit fleet scales up to three cruisers.
- Police cruisers use alternating red and blue emergency lights.
- Police cruisers pursue the active player or driven vehicle.
- Police cruisers can damage the player or vehicle at close range.
- High wanted levels deploy physical police roadblocks.
- Roadblocks have solid collision and flashing warning beacons.
- Roadblocks are removed after escaping the pursuit.
- Police foot patrols search the player's last known location.
- Police return to patrol after their search timer ends.
- Pedestrians react to nearby police pursuit vehicles.
- Pedestrians drop randomized cash pickups when defeated.
- Traffic vehicles use randomized paint colours.
- Traffic vehicles align their visuals to their travel direction.
- Traffic vehicles have front lamps and brake lights.
- Traffic vehicles slow down when another car is too close ahead.
- Traffic collision zones can damage the player.
- Traffic collision zones can damage drivable vehicles.
- Traffic collision cooldown prevents repeated impact damage.
- Vehicle wheels rotate with forward and reverse movement.
- Vehicles display separate reverse and brake lights.
- Vehicles have front and rear left/right turn indicators.
- Hazard lights flash on both sides of a vehicle.
- Turn indicators automatically switch off after eight seconds.
- Turn signals and hazard lights have mobile touch controls.
- Vehicle engine temperature rises under sustained throttle.
- Nitro use adds extra engine heat.
- Engine temperature cools while the vehicle is idle.
- Engine overheating limits engine output and top speed.
- Engine overheat state is shown in the HUD.
- Drivers receive a warning when the engine overheats.
- Engine output returns after the temperature cools.
- Rain reduces vehicle steering grip.
- Clear and fog weather retain normal steering grip.
- Weather changes are applied to all drivable vehicles.
- All three starting vehicles inherit saved weather conditions at game start.
- Rain particle count is reduced for lower-cost mobile rendering.
- New vehicles inherit the current weather handling state.
- Traffic proximity areas detect high-speed near misses.
- Near misses reward cash without applying collision damage.
- Near-miss rewards have a cooldown to prevent repeated farming.
- Near-miss cash also contributes to player XP.
- Near-miss rewards only trigger for a driven vehicle above the speed threshold.
- Near-miss detection has a two-second reward cooldown.
- Engine temperature is clamped to a safe display range from 25°C to 125°C.
- Overheat warnings do not repeat until the engine has cooled below 75°C.
- Nitro boost creates a short blue exhaust particle effect.
- Damaged vehicles emit smoke below the health threshold.
- Critically damaged vehicles emit orange spark particles.
- Handbrake drifting increases steering response.
- High-speed drifting creates rear tyre smoke.
- Vehicle particle effects use capped counts for mobile performance.
- Safehouse checkpoint position persists after restarting the game.
- Side-job, GPS, weapon, dodge and vehicle signal controls are available on mobile.

## Run
1. Install Godot 4.3 or newer.
2. Clone/download this repository.
3. Open the folder containing `project.godot` in Godot.
4. Press **F6** or **F5** to run.

## Controls
- WASD / Arrow keys: move or drive
- V: handbrake
- C: garage; 1: speed upgrade; 2: handling upgrade; 3: paint; 4: refuel
- Y: cycle clear/fog/rain weather; T: safehouse; U: deposit cash at bank; I: withdraw cash at bank
- Space: jump (on foot)
- E: enter/exit nearby car
- Shift: sprint; N: nitro; G: horn
- H: restore health for $100; B: buy ammo for $50
- Touch buttons: mobile movement and driving
- F: raise wanted level / trigger police pursuit
- Q: melee attack (keyboard) / ATTACK touch button
- POLICE touch button: trigger a wanted level
- Collect the gold cash tokens on foot or while driving

## Android export
Install Godot export templates, configure an Android SDK/JDK in Editor Settings, then use Project → Export → Android. An APK is not included yet.

## Next development priorities
1. Improve police-car pathfinding, road awareness and pursuit tactics.
2. Build enterable shops, interiors and additional mission chains.
3. Replace prototype character and vehicle visuals with polished original models and animations.
4. Add original engine, traffic, weapon and city ambience audio.
5. Profile on real Android devices and produce a signed APK.

All game code and world assets in this repository are original prototype content.


## Combat controls
- **Q / MELEE:** close-range attack.
- **Left mouse / SHOOT:** fire a ranged shot (12-round magazine).
- **R / RELOAD:** refill the magazine.
- Mobile players can use the on-screen MELEE, SHOOT and RELOAD buttons.


## Ultra update: pause and settings
- Pause/resume overlay with keyboard and mobile-friendly UI buttons.
- Dedicated settings screen.
- Master audio volume slider saved between sessions.
- Selectable 30, 45, 60, 90 and 120 FPS caps.
- Adjustable interface scale saved between sessions.
- Manual save button in the pause menu.
- Settings stored separately from campaign progress.

The 1,000-feature target is being developed in tested batches. The entries above describe implemented prototype features only; future ideas are not counted as completed. CI validates Godot import and a short headless launch, not full gameplay or real-device performance.


## Ultra Pro Max update: game menu integration
- Pause/settings CanvasLayer is now instantiated by the world startup sequence.
- The live world node is passed to the menu so its Save Game button calls the real save function.
- Added a large on-screen pause button for touch devices; it hides while the pause overlay is open.
- Pause controls use always-processing UI so the menu remains responsive while the game tree is paused.
- These are implemented prototype features, not a claim that 100,000 independent features are complete.


## Procedural street-detail update
- Added a deterministic street-decoration pass for the procedural city.
- Added batched tree trunks and canopies using MultiMesh rendering.
- Added randomized street-side utility props, bins, benches and hydrants.
- Reuses a fixed seed so decorative placement remains consistent between launches.
- Uses a small number of batched render nodes instead of creating one scene node per prop.
- Decoration is visual-only in this prototype; props do not yet have individual collision or interaction.


## City population and street-prop expansion
- Increased the ambient pedestrian population from 16 to 24.
- Pedestrians now spawn across the city's sidewalk areas using a fixed layout seed instead of clustering near the starting point.
- Expanded the batched street-detail set with additional poles, sign panels, bollards, street furniture, planters and utility props.
- Street props are rendered in MultiMesh batches to limit scene-node overhead.
- These props are visual decoration only; individual prop collision and interaction are not implemented yet.

### Traffic signal system
- Added 18 timed traffic signals along the main north/south traffic routes.
- Signal heads cycle through green, amber, and red with staggered timing offsets.
- Civilian traffic slows and stops for red/amber signals, then resumes on green.
- Improved following-distance braking so cars queue more smoothly behind stopped traffic.
- Signal props and logic use lightweight nodes; no extra physics bodies are created.

### Streets, crossings, and pedestrian movement
- Added optimized zebra-crossing markings at the signalized intersections using one MultiMesh render node.
- Pedestrians now follow the sidewalk direction near their spawn point instead of wandering diagonally into nearby roads.
- Pedestrians turn around at a short local walking boundary and still flee from nearby threats.

### Interactive city shops
- Added three visible, interactable storefronts: 24/7 Market, City Pharmacy, and Ammo Depot.
- Market snacks cost $35 and restore stamina plus a small amount of health.
- Pharmacy medkits cost $100 and restore player health to maximum.
- Ammo Depot refills the currently selected weapon for $50.
- Added an on-screen nearby-shop prompt, keyboard interaction (O), and a mobile SHOP / BUY touch control.
- Store kiosks use simple geometry and a single collision body each to keep the feature lightweight.

- Pedestrians can cross at marked signalized crossings when traffic has a red/amber phase.
- Crossing pedestrians check nearby traffic before stepping into the road and return to normal sidewalk wandering afterward.
- Pedestrian crossing behavior yields immediately to nearby threats and police panic reactions.

- Enterable safehouse interior with a bed, sofa, bedside furniture and warm indoor lighting.
- Enterable city bank interior with teller counters, queue desks and a secure vault feature wall.
- Building interiors use a separate off-map interior area, keeping the playable city lightweight.
- Press K or use the mobile ENTER / EXIT BUILDING button near the safehouse or bank to enter and leave.
- Players must exit their vehicle before entering a building; exit returns them to the exact outdoor entry position.
- Safehouse rest action advances the in-game clock by eight hours, restores health, stamina and all weapon magazines, updates the respawn checkpoint and saves progress.
- City bank interior now includes a visible ATM; deposit and withdraw actions work only while inside the bank, with mobile touch controls.


## Expanded city map update
- Expanded the ground and collision footprint to support a 640m x 640m city area.
- Increased the road network from a 9 x 9 intersection grid to a 15 x 15 grid.
- Expanded procedural building coverage from 8 x 8 blocks to 14 x 14 blocks (196 generated building plots).
- Increased building height variation and added more exterior colour variation.
- Extended avenue street lamps across the expanded map.
- The expanded map uses deterministic procedural placement so the layout remains consistent between runs.
- Android performance and full-world traversal still require gameplay profiling; this update does not claim the new map has been tested on a physical phone.


## Player movement expansion
- Added a hold-to-crouch movement state on the Control key.
- Crouching lowers the player capsule, body mesh and third-person camera and reduces movement speed.
- Standing back up checks overhead clearance first, preventing the player from expanding into a low ceiling.
- Jump input is disabled while crouching.
- Touchscreen crouch control and additional parkour moves are planned for the next movement pass.

## Expanded city map
- Expanded the playable city to a 15-by-15 road grid across a 640-by-640 metre ground area.
- Added continuous outer-loop roads, sidewalks, curbs, lane dashes and a city perimeter barrier.
- Batched lane markings and street props with MultiMesh to reduce individual scene nodes.
- Added named destinations and district detection for the airport, industrial yard, central park, western waterfront, stadium, hospital, university and fire station.
- Added low-poly airport apron and aircraft, industrial buildings, park paths and trees, waterfront water and boats, stadium, hospital, university and fire station landmarks.
- Expanded the procedural building plots and spread street props throughout the full city while reserving landmark blocks.
- Increased city pedestrians to 48 and added traffic on both north/south and east/west avenues.
- Added traffic lights and crosswalk markings on both road directions, with pedestrian crossing behavior for both orientations.
- Extended the minimap to show the full road grid and nearby landmark markers.
- Added GPS destinations for all new landmarks.
- Map generation and traffic density still require hands-on gameplay and Android device performance testing; CI validation is not a substitute for those tests.


## Mega-city and long campaign expansion
- Expanded the playable ground to 1,280m x 1,280m, with physical boundaries around the larger world.
- Expanded the road layout to a 31 x 31 intersection grid, with extended avenues, sidewalks, curbs and lane markings.
- Expanded the procedural building area to 30 x 30 block positions, with eight additional reserved outer-district landmark sites.
- Added eight outer-city destinations: North Suburbs, South Beach, East Hills, West Port, Hilltop Observatory, Grand Motor Circuit, Defence Complex and Stone Quarry.
- Added GPS and minimap markers for the outer-city destinations.
- Extended civilian traffic routes across the expanded avenues and distributed pedestrians through more city blocks.
- Expanded the story campaign framework from 10 to 120 sequential mission stages across ten named chapters, with saved campaign progress and increasing rewards.
- The current 120-stage campaign uses driving routes and waypoint objectives. Mission-specific heists, combat encounters, branching choices, cutscenes and bespoke objectives still need to be built; the 120-stage count is not a claim that all those mission mechanics are finished.
- Godot CI import and short headless launch checks passed for the campaign and mega-city landmark code. Physical Android performance and full gameplay testing remain outstanding.


## 100 additional named city locations
- Added 100 distinct location names spread across a 10 x 10 grid throughout the city.
- Added lightweight, batched landmark platforms and five visual landmark styles; text signs identify each location.
- Reserved all 100 landmark blocks so procedural buildings and street decorations do not cover them.
- Added all 100 destinations to GPS cycling and added their nearby pins to the minimap.
- Locations include Harborview Marina, Old Town Market, Metro Central Station, Northgate Mall, Coral Bay Resort, Eastgate Business Park, University Research Park, Grand Theatre, Steelworks Foundry, Green Valley Farm, Velocity Kart Track and many more.
- These are lightweight landmark sites, not yet 100 fully explorable interiors or bespoke mission hubs; detailed interiors and activities remain future work.


## Ultimate connected-world expansion
- Preserved the original central mega-city and its 100 named landmark sites.
- Expanded the continuous ground and collision footprint to 3.2 km x 3.2 km.
- Added four cross-country highway corridors and a large outer loop connecting the existing city exits to eight new outer regions.
- Added Pinewood National Forest, Mirror Lake Country, Redstone Mountain Range, Grand Canyonland, Suncoast Islands, Silvermist Wetlands, Dustland Desert and Greenhaven Farmlands.
- Added distinct low-poly forest, lake, mountain, canyon, island/coastal, wetland, desert and farmland scenery.
- Added GPS destinations, district names and minimap markers for all eight outer regions.
- This is an original connected map expansion, not a recreation of GTA 6's copyrighted map. Region scenery is an initial world foundation; detailed roads, settlements, interiors, missions, boats, aircraft and environmental simulation remain to be developed and tested.


## Outer settlement road-network update
- Connected each of the 16 new outer settlements to its nearest regional highway hub with a dedicated access road.
- Kept the settlement streets connected to those access roads.
- Updated the full-screen map to draw the new settlement-to-region road links.
- No additional place names were introduced in this update; existing city and settlement names remain unchanged.
- Roads are currently straight prototype connectors; terrain-following curves, bridges, intersections, traffic lanes and road signage remain future polish work.

## Regional road infrastructure
- Added a raised, collidable bridge across Mirror Lake between the north-shore settlements.
- Added a raised Suncoast lagoon causeway with guardrails and support pillars.
- Added a switchback-style Redstone mountain pass road and a Greenhaven rural crossroad.


## Regional landmark diversity update
- Replaced the identical-looking regional beacon-only presentation with eight distinct visual landmark families.
- Added 100 region-specific signature structures across the eight outer regions.
- Added 200 supporting visual props, arranged in batched MultiMesh groups for lower scene-node overhead.
- Forest sites use tree forms, lake sites use piers, mountain sites use rock spires, canyon sites use mesas, coastal sites use palms, wetland sites use reed clusters, desert sites use cactus forms, and farmland sites use silo structures.
- These are visual landmark models; they do not yet include bespoke interiors, interactions, or individual collision.


## Regional discovery access-road update
- Added 100 short access-road spurs, one for each regional discovery site.
- Added 200 road shoulders, 200 reflective roadside markers, and 100 entrance pylons.
- The new scenery is grouped into four MultiMesh batches to reduce individual scene-node overhead.
- The roads are visual access spurs; full drivable collision, AI pathfinding, and GPS turn-by-turn routing remain future work.


## Regional discovery road functionality update
- Added collision geometry to all 100 regional discovery access-road spurs.
- Added 300 short centre-line dashes across those roads.
- Added all 100 access spurs to the full-screen map as short route links.
- Road surfaces use a shared static collision body and batched visual meshes.
- These are short landmark approach roads, not a complete road-navigation graph; turn-by-turn GPS and AI driving routes remain future work.


## Regional discovery hub-road connection update
- Extended each of the 100 discovery approach roads from its site toward the centre of its assigned region, creating 100 longer hub connectors rather than isolated 46-metre stubs.
- Added collision shapes sized to each connector's actual length.
- Road meshes and shoulders use per-instance transforms and shared MultiMesh batches.
- Added repeated centre-line dashes along the longer connectors and roadside reflectors.
- Updated the full-screen map to draw each discovery connector all the way to its regional hub.
- These are regional landmark access connectors; they do not yet form a complete street graph or support turn-by-turn GPS pathfinding.


## City road graph and street-following GPS
- Added an A* navigation graph for all 961 intersections in the 31 x 31 central-city road grid.
- The graph contains 1,860 bidirectional road links joining adjacent intersections.
- GPS now finds a shortest street-grid route between the player's nearest intersection and the destination's nearest intersection.
- GPS direction guidance follows the next route waypoint instead of always pointing directly at the destination.
- The full-screen map draws the calculated route in cyan, following the city street grid.
- The route graph currently covers the central 1.2 km city grid. Regional highways, settlement streets and landmark access roads still need to be joined into one continuous world-wide navigation graph.


## Full-world regional GPS network expansion
- Expanded the A* navigation graph beyond the central city to cover the outer highway loop and regional landmark access network.
- Added 1,000 intermediate navigation waypoints: ten per each of the 100 regional discovery access roads.
- Added the 100 regional discovery sites as graph nodes and all 8 regional hubs as connected routing nodes.
- Added a 4-sided perimeter highway loop with 84 sampled loop nodes, plus four highway spurs joining it to the central-city grid.
- Added 16 settlement access nodes and 2 transport-facility access nodes.
- All 100 regional discovery sites are now selectable GPS destinations.
- GPS map paths can now route across the connected city / perimeter / regional discovery graph instead of being restricted to the central city grid.
- This is a navigation representation of the existing road layout; it does not create new physical roads or guarantee vehicle AI lane-level navigation.


## Physical regional road and settlement-detail update
- Added a shared regional road-collision network for the cross-country highways, perimeter loop, eight regional access corridors, settlement connectors and local settlement streets.
- Added collision-backed surfaces for the Mirror Lake bridge, Suncoast causeway, Redstone pass, Greenhaven crossroad, Dustland airfield access surfaces and Silvermist harbour roads/piers.
- Added settlement street lighting, road-centre dashes, crosswalk bars and named entry signs across all 16 outer settlements.
- Increased reflective roadside markers along all 100 regional discovery access roads, with repeated markers placed at regular intervals and rendered in a shared MultiMesh batch.
- Updated the full-screen map so the discovery-road endpoints and eight regional access corridors better match the physical road geometry.
- These changes improve physical road coverage and visual navigation; traffic AI lane-following, curved terrain-conforming roads and real-device performance still need separate testing.


## Twenty playable timed side-job contracts
- Expanded the side-job board from 5 to 20 distinct contracts.
- Added 15 named regional jobs covering medical supply runs, airport crew transport, harbour manifests, mountain rescue supplies, ranger dispatch, university equipment, stadium shuttles, wetland surveys, quarry safety, farm produce, evidence transfer, VIP convoy support, emergency generator parts, coastal tours and industrial parts.
- New regional contracts use ordered multi-checkpoint routes instead of a single destination.
- Each contract has its own start point, route, time limit and base reward.
- The active marker advances to the next checkpoint when the player reaches the current one.
- The countdown and time-bonus payout remain active through the complete route.
- These are playable driving contracts; bespoke cutscenes, passenger animations, cargo loading and mission-specific AI encounters are not yet implemented.


## Regional map connectivity pass
- Added two collision-backed access roads connecting Dustland Regional Airfield and Silvermist Harbour to their nearest regional highway hubs.
- Added road shoulders and centre markings to both facility access roads.
- Expanded the A* road graph inside all 16 outer settlements with 80 local street nodes and 80 links matching their existing two-street layouts.
- Updated the full-screen map to show each settlement's local streets and the two transport-facility access roads.
- The navigation graph now represents the local settlement streets instead of treating each settlement as one isolated destination point.
- These changes improve map and GPS connectivity; vehicle lane-following, curved terrain roads and full Android traversal testing remain outstanding.

## Regional settlement street-loop expansion
- Expanded all 16 outer settlements with a closed eight-segment perimeter road loop.
- Added four feeder links per settlement connecting the existing north, south, east and west streets to the new loop.
- Added collision geometry for all 192 new road sections, making the loops physically drivable.
- Added 128 GPS graph nodes and 192 links so navigation can follow the loop streets and feeder junctions.
- Added 256 crosswalk stripe elements at the four feeder connections in each settlement.
- Updated the full-screen map to display the new loops and feeder roads.
- The new roads extend the existing village layouts; they do not add new settlement names or claim that all regional terrain roads are complete.

## Eight regional service compounds
- Added eight distinct outer-region destinations: Pinewood Ranger Station, Mirror Lake Service Lodge, Redstone Mountain Rescue, Grand Canyon Visitor Centre, Suncoast Ferry Terminal, Silvermist Research Station, Dustland Truck Stop and Greenhaven Farm Co-op.
- Each compound has a paved forecourt, marked parking bays, a main service building, garage, covered service canopy, signage and a collidable road connecting it to its regional hub.
- Added eight GPS destinations and eight regional navigation connections.
- Added all eight compound markers and their access roads to the full-screen map.
- These are world locations and navigation destinations; gameplay service interactions are not claimed as implemented.

## Eight-region distributor-road network
- Added eight continuous regional distributor loops, one in each outer region.
- Each loop contains 16 physical road sections, four direct access spurs to its regional hub, and four marked junctions.
- Added collision geometry to all 160 road sections so the network is physically drivable.
- Added 128 GPS graph nodes and 160 matching route links across the eight loops and their hub connections.
- Updated the full-screen map to display each loop and its four hub access roads.
- The roads connect the regional hubs to a new intermediate road layer; they do not add new named settlements or claim that all regional terrain has been roaded.


## 32 regional civic and industrial destinations
- Added four named destinations in each of the eight outer regions: a community clinic, freight exchange, civic centre and equipment depot.
- Built a drivable access spur, collision, paved apron, marked parking and a distinct named facility building at every site.
- Connected all 32 destinations to the matching regional distributor-loop junction in the A* GPS graph.
- Added the access spurs and facility markers to the full-screen map.
- These are physical world destinations; bespoke NPC services and interactive facility gameplay are not claimed as implemented.


## 1,000 city business and civic premises
- Added 900 named street-facing business premises across the existing central-city blocks, using the existing building shells rather than duplicating entire buildings.
- Business categories include groceries, pharmacies, cafes, restaurants, repair garages, barbers, hardware, electronics, clothing, bakeries, laundromats and bookshops.
- Added 100 municipal and transport premises: bus depots, fire stations, police annexes, water works, power substations, recycling centres, postal depots, road maintenance yards, public parking and transit exchanges.
- Added 1,000 matching A* navigation destination nodes and map markers.
- These are physical storefronts/facilities and routable destinations; staffed NPC services, interior access and purchase interactions are not claimed as implemented.


## Eight regional trade towns and 1,000 new premises
- Built one connected commercial/industrial trade district in each of the eight outer regions.
- Added 125 named physical premises per district (1,000 total), with region-specific uses such as timber processing, cold storage, quarry services, marine repair, freight, water services and agricultural processing.
- Each premise has a building shell, roof, sign, loading apron and collision; repeated building geometry is batched with MultiMesh for lower scene-node overhead.
- Added a collidable 13-by-12 junction grid in each town, plus a direct access road to the perimeter highway.
- Added 1,000 matching GPS destinations and connected each district street grid to the existing highway graph.
- Updated the full-screen map with all eight town footprints, street grids, highway access roads and 1,000 premise markers.
- These are physical exterior premises and navigation destinations; interior access and bespoke business interactions are not claimed as implemented.


## Eight regional residential estates and 1,000 homes
- Added eight named residential districts around the outer regions: Pinewood Heights, Mirror Shore, Redstone Village, Canyon View, Suncoast Gardens, Silvermist Meadows, Dustland Terraces and Greenhaven Park.
- Each district contains 125 physical homes (1,000 total), with roof, porch and driveway geometry, plus building collision.
- Added seven north-south and six east-west streets per estate, creating 42 connected GPS junctions in each district.
- Connected each estate's inward-facing street junction to the perimeter highway with a physical road and matching GPS link.
- Added 1,000 individual home-address GPS destinations and matching map markers.
- Batched repeated home and street meshes with MultiMesh to limit rendering overhead.
- These are exterior residential properties; furnished interiors, residents and home-entry gameplay remain future work.


## Regional road and rail network completion
- Added eight new regional arterial towns, one aligned with each major outer-region corridor.
- Each town contains a 25-by-10 street-junction grid: 250 GPS junctions per town and 2,000 total.
- The eight grids add 3,720 connected local-road links, with matching physical road surfaces, collision and lane markings.
- Added eight named passenger rail stations with station buildings, platforms, canopies, supports, access to the local street grid and map labels.
- Added a continuous regional railway: eight radial station-to-outer-ring spurs plus an eight-sided outer loop, with track rails and sleepers.
- Updated the world map to show the new street grids, all eight stations and the full rail corridor.
- The railway is currently physical map infrastructure; a drivable/train vehicle, schedules, passenger AI and train gameplay are not yet implemented.
- The map is now geographically populated across the central city, eight outer regions, regional trade districts, residential estates, arterial towns, highways and rail corridors. Final completion still requires in-game route, collision, scale and mobile-performance testing.


## Final regional map connectivity audit
- Corrected the regional arterial towns so each physical street grid has a matching road and GPS connection to the perimeter highway.
- Corrected all 100 civic GPS addresses so they connect to the real city-edge access roads rather than connecting to themselves.
- Corrected settlement ring construction so all eight junctions are created before the ring roads are linked.
- Corrected the map drawing so the central-city street grid is shown only inside the actual central-city boundary.
- Added named GPS targets for all eight regional trade districts, all eight residential estates and all eight passenger rail stations.
- Added an automated Godot 4.3 map audit. It checks map bounds, required destination counts, all 2,000 arterial junctions, 3,720 arterial links, eight stations and full graph connectivity.
- Latest successful audit: 9,203 of 9,203 navigation points reachable from the central city, with every point inside the +/-1,600 metre world boundary.
- CI now fails on script parse/compile errors and runs the game headlessly before the navigation audit. This automated check does not replace visual testing on a physical Android device.

### Player vehicle handling profiles
The drivable vehicle controller supports five selectable-by-configuration handling profiles: Compact, Sedan, Sports, SUV and Off-road. Profiles tune acceleration, maximum speed, steering response, lateral grip, braking and collision damage resistance while keeping the same lightweight controller. The starter sports car and taxi use Sports and Sedan profiles respectively. These are handling presets, not separate fully modelled vehicle bodies or a full four-wheel rigid-body simulation.


### Vehicle interaction update
- Four animated hinged door visuals can be opened and closed while driving (keyboard 9 or the mobile DOORS control).
- Vehicle body and cabin visuals progressively compress as health falls; repair restores their undamaged shape.
- Damage deformation is visual-only and adds no extra collision bodies.

- Garage vehicle display now assigns selected vehicles to separate marked service-pad slots instead of stacking them at one point.
- Driving status now reports fuel, tyre condition, body health, door state, engine state and driving assists.

- First-person driving now includes a cockpit dashboard, a steering wheel that follows steering input, and a live instrument readout for speed, gear, RPM and fuel. The instrument display changes warning color at low fuel or critical vehicle health.

## Driving update

- The driving controller now supports automatic and manual five-speed transmission, with gear-up/down controls on the `]` and `[` keys and transmission mode on the `\\` key.
- Manual gears limit speed by gear, while the RPM readout responds to the selected gear and throttle.
- Handbrake behavior is tuned for controlled rear-traction loss and drifting rather than acting like a second full-strength foot brake.
- ABS now pulses under hard braking, and the handling model tracks wheel slip for traction-control and stability assistance.
- Wet and adverse weather reduce grip; tyre wear and tyre condition continue to affect traction.


### Building entry and service interaction update
- Safehouse and city bank now have real collision openings in their front walls; players no longer need to teleport through a solid facade.
- Both entrances are registered with the existing player-interactable group and can be entered with E / USE or the existing K control.
- Exiting either interior returns the player to the exact exterior position used to enter and clears residual movement velocity.
- The garage service pad is also available through the existing E / USE interaction flow and opens the current garage service prompt.
- The safehouse and bank remain the only enterable building interiors; the 900 storefronts and 100 civic premises retain their existing exterior/business destination roles.
- Bank balance, business portfolios, safehouse checkpoint and other existing progression continue using the existing save system; no second interaction or save manager was added.
