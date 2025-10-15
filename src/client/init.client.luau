--!strict
-- Client initialization
-- Sets up the Wall Walking System for the local player

local Players = game:GetService("Players")
local WallWalkingController = require(script.WallWalkingController)

local player = Players.LocalPlayer

-- Initialize the wall walking system
local wallWalkController = WallWalkingController.new(player)

print("Wall Walking System initialized for", player.Name)
