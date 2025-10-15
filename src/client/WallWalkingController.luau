--!strict
-- Wall Walking Controller
-- Main controller that manages the wall walking system

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WallWalkConfig = require(ReplicatedStorage.Shared.WallWalkConfig)
local GravityController = require(script.Parent.GravityController)

local WallWalkingController = {}
WallWalkingController.__index = WallWalkingController

function WallWalkingController.new(player: Player)
	local self = setmetatable({}, WallWalkingController)
	
	self.Player = player
	self.Character = nil
	self.Humanoid = nil
	self.RootPart = nil
	self.GravityController = nil
	self.Camera = workspace.CurrentCamera
	
	self.UpdateConnection = nil
	self.RenderConnection = nil
	self.CharacterAddedConnection = nil
	
	self:SetupCharacter()
	
	-- Listen for character respawns
	self.CharacterAddedConnection = player.CharacterAdded:Connect(function()
		task.wait(0.5) -- Wait for character to fully load
		self:SetupCharacter()
	end)
	
	return self
end

function WallWalkingController:SetupCharacter()
	-- Clean up previous character
	if self.GravityController then
		self.GravityController:Destroy()
		self.GravityController = nil
	end
	
	if self.UpdateConnection then
		self.UpdateConnection:Disconnect()
		self.UpdateConnection = nil
	end
	
	if self.RenderConnection then
		self.RenderConnection:Disconnect()
		self.RenderConnection = nil
	end
	
	-- Get character components
	self.Character = self.Player.Character
	if not self.Character then
		return
	end
	
	self.Humanoid = self.Character:WaitForChild("Humanoid") :: Humanoid
	self.RootPart = self.Character:WaitForChild("HumanoidRootPart") :: BasePart
	
	-- Wait a moment for the character to fully initialize
	task.wait(0.1)
	
	-- Create gravity controller
	self.GravityController = GravityController.new(self.Character, self.Humanoid, self.RootPart)
	self.GravityController:Start()
	
	-- Set up update loop
	self.UpdateConnection = RunService.Heartbeat:Connect(function(deltaTime)
		self:Update(deltaTime)
	end)
	
	-- Set up camera update loop
	if WallWalkConfig.SmoothCamera then
		self.RenderConnection = RunService.RenderStepped:Connect(function(deltaTime)
			self:UpdateCamera(deltaTime)
		end)
	end
	
	print("========================================")
	print("Wall Walking System activated for " .. self.Player.Name)
	print("Walk towards any anchored part to climb it!")
	print("Check Output window for debug info")
	print("========================================")
end

function WallWalkingController:Update(deltaTime: number)
	if not self.Character or not self.Humanoid or not self.RootPart then
		return
	end
	
	if self.Humanoid.Health <= 0 then
		return
	end
	
	-- Update gravity controller
	if self.GravityController then
		self.GravityController:Update(deltaTime)
	end
end

function WallWalkingController:UpdateCamera(deltaTime: number)
	if not self.RootPart or not self.Camera then
		return
	end
	
	-- Get the current up vector from the RootPart
	local currentUp = self.RootPart.CFrame.UpVector
	
	-- Calculate the target camera CFrame that aligns with the player's orientation
	local cameraOffset = self.Camera.CFrame.Position - self.RootPart.Position
	local cameraDistance = cameraOffset.Magnitude
	
	-- Smoothly rotate the camera to match the player's up vector
	local targetCameraUp = currentUp
	local cameraCFrame = self.Camera.CFrame
	
	-- Extract camera's current up vector
	local currentCameraUp = cameraCFrame.UpVector
	
	-- Lerp between current and target up vector
	local newCameraUp = currentCameraUp:Lerp(targetCameraUp, deltaTime * WallWalkConfig.CameraTransitionSpeed)
	
	-- Calculate new right and look vectors
	local cameraLook = (self.RootPart.Position - cameraCFrame.Position).Unit
	local cameraRight = cameraLook:Cross(newCameraUp).Unit
	local newCameraLook = newCameraUp:Cross(cameraRight).Unit
	
	-- Only apply if vectors are valid
	if cameraRight.Magnitude > 0.01 and newCameraLook.Magnitude > 0.01 then
		local newCameraCFrame = CFrame.fromMatrix(
			cameraCFrame.Position,
			cameraRight,
			newCameraUp,
			-newCameraLook
		)
		
		self.Camera.CFrame = newCameraCFrame
	end
end

function WallWalkingController:Destroy()
	if self.GravityController then
		self.GravityController:Destroy()
	end
	
	if self.UpdateConnection then
		self.UpdateConnection:Disconnect()
	end
	
	if self.RenderConnection then
		self.RenderConnection:Disconnect()
	end
	
	if self.CharacterAddedConnection then
		self.CharacterAddedConnection:Disconnect()
	end
end

return WallWalkingController

