--!strict
-- Wall Climbing Controller
-- Simplified system focused on climbing walls

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WallWalkConfig = require(ReplicatedStorage.Shared.WallWalkConfig)
local SurfaceDetector = require(ReplicatedStorage.Shared.SurfaceDetector)

local GravityController = {}
GravityController.__index = GravityController

local CLIMB_MODE = {
	NONE = 0,
	WALL = 1,
	CEILING = 2
}

function GravityController.new(character: Model, humanoid: Humanoid, rootPart: BasePart)
	local self = setmetatable({}, GravityController)
	
	self.Character = character
	self.Humanoid = humanoid
	self.RootPart = rootPart
	self.ClimbMode = CLIMB_MODE.NONE
	self.CurrentSurfaceNormal = Vector3.new(0, 1, 0)
	self.IsActive = false
	self.DebugTimer = 0
	
	-- Create BodyGyro for rotation control
	local bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(0, 0, 0)
	bodyGyro.P = 9000
	bodyGyro.D = 500
	bodyGyro.Parent = rootPart
	
	self.BodyGyro = bodyGyro
	
	-- Create BodyVelocity for climbing movement
	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(0, 0, 0)
	bodyVelocity.Velocity = Vector3.new(0, 0, 0)
	bodyVelocity.P = 1250
	bodyVelocity.Parent = rootPart
	
	self.BodyVelocity = bodyVelocity
	
	return self
end

function GravityController:Start()
	self.IsActive = true
	
	-- Disable falling/ragdoll states
	self.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	self.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	
	print("🧗 Wall Climbing System Started!")
	print("Walk into a wall to start climbing!")
end

function GravityController:Stop()
	self.IsActive = false
	self:ExitClimbMode()
	
	-- Re-enable normal states
	self.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
	self.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
end

function GravityController:EnterClimbMode(surfaceNormal: Vector3)
	self.ClimbMode = CLIMB_MODE.WALL
	self.CurrentSurfaceNormal = surfaceNormal
	
	-- Enable BodyGyro for rotation
	self.BodyGyro.MaxTorque = Vector3.new(100000, 100000, 100000)
	
	-- Disable BodyVelocity (let Humanoid walk naturally on the wall)
	self.BodyVelocity.MaxForce = Vector3.new(0, 0, 0)
	
	print("🧗 ENTERING CLIMB MODE!")
	print(string.format("  Surface Normal: (%.2f, %.2f, %.2f)", 
		surfaceNormal.X, surfaceNormal.Y, surfaceNormal.Z))
end

function GravityController:ExitClimbMode()
	if self.ClimbMode == CLIMB_MODE.NONE then
		return
	end
	
	self.ClimbMode = CLIMB_MODE.NONE
	
	-- Disable controllers
	self.BodyGyro.MaxTorque = Vector3.new(0, 0, 0)
	self.BodyVelocity.MaxForce = Vector3.new(0, 0, 0)
	
	print("🚶 Exited climb mode - back to normal")
end

function GravityController:Update(deltaTime: number)
	if not self.IsActive then
		return
	end
	
	-- Find the nearest surface
	local surfaceNormal, surfacePart, surfacePosition = SurfaceDetector.FindNearestSurface(
		self.Character,
		self.RootPart
	)
	
	-- Check if we found a wall (not floor/ceiling)
	if surfaceNormal then
		local isWall = math.abs(surfaceNormal.Y) < WallWalkConfig.WallDetectionThreshold
		
		if isWall then
			-- Enter climb mode if not already climbing
			if self.ClimbMode == CLIMB_MODE.NONE then
				self:EnterClimbMode(surfaceNormal)
			end
			
			-- Update surface normal (in case wall angle changed)
			self.CurrentSurfaceNormal = surfaceNormal
			
			-- Calculate target rotation to stick to wall
			-- The character's "up" should point away from the wall
			local targetUp = surfaceNormal
			
			-- Calculate right and look vectors
			local worldUp = Vector3.new(0, 1, 0)
			local targetRight = worldUp:Cross(targetUp)
			
			if targetRight.Magnitude < 0.01 then
				-- Wall is horizontal (ceiling/floor), use different reference
				targetRight = Vector3.new(1, 0, 0):Cross(targetUp)
			end
			
			targetRight = targetRight.Unit
			local targetLook = targetUp:Cross(targetRight).Unit
			
			-- Build target CFrame (position + rotation)
			local currentPos = self.RootPart.Position
			local targetCFrame = CFrame.fromMatrix(currentPos, targetRight, targetUp, -targetLook)
			
			-- Set BodyGyro to target rotation
			self.BodyGyro.CFrame = targetCFrame
			
			-- Debug output (reduced spam)
			if WallWalkConfig.ShowDebugInfo then
				self.DebugTimer = self.DebugTimer + deltaTime
				if self.DebugTimer >= 2 then
					print(string.format("🧗 Climbing! Target Up: (%.2f, %.2f, %.2f)", 
						targetUp.X, targetUp.Y, targetUp.Z))
					self.DebugTimer = 0
				end
			end
			
		else
			-- On floor/ceiling - exit climb mode
			if self.ClimbMode ~= CLIMB_MODE.NONE then
				self:ExitClimbMode()
			end
		end
	else
		-- No surface nearby - exit climb mode
		if self.ClimbMode ~= CLIMB_MODE.NONE then
			self:ExitClimbMode()
		end
	end
end

function GravityController:Destroy()
	self:Stop()
	
	if self.BodyGyro then
		self.BodyGyro:Destroy()
	end
	if self.BodyVelocity then
		self.BodyVelocity:Destroy()
	end
end

return GravityController

