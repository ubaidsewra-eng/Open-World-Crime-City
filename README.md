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
- Five linked city missions with a visible green objective marker.
- Mission completion rewards added to the saved cash balance.
- Mobile-first touch controls, with performance and Android export still requiring real-device testing.

## Run
1. Install Godot 4.3 or newer.
2. Clone/download this repository.
3. Open the folder containing `project.godot` in Godot.
4. Press **F6** or **F5** to run.

## Controls
- WASD / Arrow keys: move or drive
- Space: jump (on foot)
- E: enter/exit nearby car
- Shift: sprint
- Touch buttons: mobile movement and driving
- F: raise wanted level / trigger police pursuit
- Q: melee attack (keyboard) / ATTACK touch button
- POLICE touch button: trigger a wanted level
- Collect the gold cash tokens on foot or while driving

## Android export
Install Godot export templates, configure an Android SDK/JDK in Editor Settings, then use Project → Export → Android. An APK is not included yet.

## Roadmap
1. Add missions, traffic and police AI.
2. Add interiors, shops and save/load.
3. Improve character/car models, animations, sound and visual effects.
4. Profile on real Android devices and produce a signed APK.

All game code and world assets in this repository are original prototype content.


## Combat controls
- **Q / MELEE:** close-range attack.
- **Left mouse / SHOOT:** fire a ranged shot (12-round magazine).
- **R / RELOAD:** refill the magazine.
- Mobile players can use the on-screen MELEE, SHOOT and RELOAD buttons.
