# Wall Climbing System for Roblox

A simple and effective wall climbing system that allows players to climb vertical walls in your Roblox game!

## Features

- **Automatic Wall Detection**: Walk into any wall to automatically start climbing
- **Simple Climbing Mechanics**: Use W/S to climb up/down, A/D to move sideways
- **Custom Gravity**: Player sticks to walls with custom gravity forces
- **Smooth Rotation**: Character smoothly rotates to align with the wall
- **Universal Compatibility**: Works on any anchored part by default
- **Easy Configuration**: Simple settings to adjust climb speed, detection distance, and more

## How It Works

When the player walks close to a wall (any vertical surface), the system:
1. Detects the wall using raycasts
2. Rotates the player 90° to align with the wall surface
3. Applies custom gravity to pull the player toward the wall
4. Player can climb up/down using normal movement controls (WASD)

## Setup Instructions

### 1. Build and Sync with Rojo

To build the place from scratch:

```bash
rojo build -o "PlayerWalkingSystem.rbxlx"
```

To sync changes in real-time, start the Rojo server and connect from Roblox Studio:

```bash
rojo serve
```

Then in Roblox Studio, use the Rojo plugin to connect to localhost:34872.

### 2. Create Walkable Surfaces in Roblox Studio

1. Open your place in Roblox Studio
2. Create Parts in the Workspace that you want players to walk on
3. **Important**: Name these parts "Wall" (or include "wall" in the name)
   - Examples: "Wall", "GreenWall", "Wall1", "WallPanel"
4. The baseplate is automatically walkable

### 3. Test the System

1. Click "Play" in Roblox Studio
2. Walk into a wall part
3. Your character will automatically rotate and stick to the wall!
4. Press W to climb up, S to climb down, A/D to move sideways

## Configuration

You can customize the system by editing `src/shared/WallWalkConfig.luau`:

### Detection Settings
- **RaycastDistance**: How far to detect walls (default: 8 studs)
- **WallDetectionThreshold**: Determines what counts as a wall vs floor (default: 0.7)
- **WalkOnAllParts**: If true, climb on all anchored parts. If false, only parts named "Wall" (default: true)
- **WallPartName**: Name filter when WalkOnAllParts is false (default: "Wall")

### Movement Settings
- **ClimbSpeed**: How fast the player can climb (default: 16)
- **WallGravityMultiplier**: How strongly to pull toward wall (default: 1.5)

### Debug Settings
- **ShowDebugInfo**: Print debug information to console (default: true)

## File Structure

```
src/
├── client/
│   ├── init.client.luau              # Main client entry point
│   ├── WallWalkingController.luau    # Main controller
│   └── GravityController.luau        # Gravity and orientation logic
├── server/
│   └── init.server.luau              # Server initialization
└── shared/
    ├── WallWalkConfig.luau           # Configuration settings
    └── SurfaceDetector.luau          # Surface detection logic
```

## Tips for Best Results

1. **Wall Parts**: Create thick walls (Size: 4-8 studs thick) for better detection
2. **Anchoring**: Wall parts **MUST be anchored** - unanchored parts won't work
3. **Height**: Make walls tall enough to test climbing (20+ studs high)
4. **Collision**: Parts should have `CanCollide = true`
5. **Simple Test**: Start with a basic Part positioned vertically near spawn

## Controls

- **W**: Climb up the wall
- **S**: Climb down the wall  
- **A/D**: Move left/right along the wall
- **Walk away from wall**: Automatically detach and return to normal walking

## Troubleshooting

### Player doesn't climb walls
1. **Check Output window** (View > Output) - Look for "✅ Wall detected" messages
2. **Ensure wall is ANCHORED** - Select the part and check Anchored = true
3. **Get close to the wall** - Walk directly into it (within 8 studs)
4. **Create a test wall**: 
   - Insert > Part
   - Size: (4, 20, 20)
   - Anchored: true
   - Position near spawn

### Player doesn't rotate
- Check Output for "🧗 ENTERING CLIMB MODE!" message
- If you see the message but no rotation, the AlignOrientation might be conflicting with another script

### Player falls off immediately
- Increase `WallGravityMultiplier` in config (try 2.0 or 2.5)
- Make sure the wall part is solid (not transparent or non-collidable)

### Debug Messages
With `ShowDebugInfo = true`, you'll see in Output:
- `🧗 Wall Climbing System Started!` - System initialized
- `✅ Wall detected: [PartName] (X.X studs away)` - Wall found
- `🧗 ENTERING CLIMB MODE!` - Player attached to wall
- `🚶 Exited climb mode` - Player left wall

For more help with Rojo, check out [the Rojo documentation](https://rojo.space/docs).