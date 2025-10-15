--!strict
-- Configuration for the Wall Walking System

local WallWalkConfig = {
	-- Detection settings
	RaycastDistance = 8, -- How far to check for surfaces (studs)
	WallDetectionThreshold = 0.7, -- If surface normal Y is less than this, it's a wall
	
	-- Movement settings
	ClimbSpeed = 16, -- How fast player can climb
	WallGravityMultiplier = 1.5, -- How strongly to pull toward wall
	
	-- Part detection
	WallPartName = "Wall", -- Name of parts that can be walked on (case-insensitive)
	WalkOnAllParts = true, -- If true, all parts can be walked on. If false, only parts with WallPartName
	
	-- Gravity settings
	CustomGravity = 250, -- Strength of custom gravity (increased to stick better to walls)
	MaxWalkSpeed = 16, -- Maximum walk speed on walls
	
	-- Jump settings
	JumpCooldown = 0.8, -- Seconds after jumping before wall-sticking re-enables
	
	-- Camera settings
	SmoothCamera = true, -- Whether to smoothly rotate camera with player
	CameraTransitionSpeed = 5, -- How fast camera follows orientation changes
	
	-- Debug settings
	ShowDebugInfo = true, -- Print debug information to console
	VisualizeRaycasts = false, -- Show raycast visualization (use for debugging)
}

return WallWalkConfig

