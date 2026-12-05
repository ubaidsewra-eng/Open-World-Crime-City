# Open World Crime City

An original open-world action driving prototype built with **Godot 4**. This is not Rockstar's GTA 6 and contains no GTA copyrighted assets.

## Current prototype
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
1. Add a real police vehicle pursuit and more mission types.
2. Build enterable shops and interiors.
3. Improve character/car models, animations, sound and visual effects.
4. Profile on real Android devices and produce a signed APK.

All game code and world assets in this repository are original prototype content.


## Combat controls
- **Q / MELEE:** close-range attack.
- **Left mouse / SHOOT:** fire a ranged shot (12-round magazine).
- **R / RELOAD:** refill the magazine.
- Mobile players can use the on-screen MELEE, SHOOT and RELOAD buttons.
