--!strict
-- Surface Detection Module
-- Handles raycasting and surface normal detection for wall walking

local WallWalkConfig = require(script.Parent.WallWalkConfig)

local SurfaceDetector = {}

-- Check if a part is a valid walkable surface
function SurfaceDetector.IsWalkablePart(part: BasePart): boolean
	if not part then
		return false
	end
	
	-- Don't walk on non-solid parts
	if not part:IsA("BasePart") then
		return false
	end
	
	-- Don't walk on non-anchored parts (they'll move)
	if not part.Anchored and part.Name:lower() ~= "baseplate" then
		return false
	end
	
	-- If WalkOnAllParts is enabled, allow all anchored parts
	if WallWalkConfig.WalkOnAllParts then
		return true
	end
	
	-- Otherwise, check if the part's name contains "Wall" (case-insensitive)
	local partName = part.Name:lower()
	local configName = WallWalkConfig.WallPartName:lower()
	
	if partName:find(configName) then
		return true
	end
	
	-- Also allow walking on terrain and baseplate
	if part:IsA("Part") and (part.Name:lower() == "baseplate" or part:IsA("Terrain")) then
		return true
	end
	
	return false
end

-- Cast rays in multiple directions to find the nearest surface
function SurfaceDetector.FindNearestSurface(character: Model, humanoidRootPart: BasePart): (Vector3?, BasePart?, Vector3?)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = {character}
	
	local position = humanoidRootPart.Position
	local currentUp = humanoidRootPart.CFrame.UpVector
	local currentLook = humanoidRootPart.CFrame.LookVector
	local currentRight = humanoidRootPart.CFrame.RightVector
	
	-- Check multiple directions with both local and world space directions
	local directions = {
		{direction = -currentUp, name = "Down", isFloor = true},
		{direction = Vector3.new(0, -1, 0), name = "WorldDown", isFloor = true},
		{direction = currentLook, name = "Forward", isFloor = false},
		{direction = -currentLook, name = "Back", isFloor = false},
		{direction = currentRight, name = "Right", isFloor = false},
		{direction = -currentRight, name = "Left", isFloor = false},
		{direction = currentUp, name = "Up", isFloor = false},
		-- Add many diagonal checks for better wall detection at all angles
		{direction = (currentLook + Vector3.new(0, -0.3, 0)).Unit, name = "ForwardDown", isFloor = false},
		{direction = (currentLook + Vector3.new(0, 0.3, 0)).Unit, name = "ForwardUp", isFloor = false},
		{direction = (currentRight + Vector3.new(0, -0.3, 0)).Unit, name = "RightDown", isFloor = false},
		{direction = (-currentRight + Vector3.new(0, -0.3, 0)).Unit, name = "LeftDown", isFloor = false},
		{direction = (currentRight + Vector3.new(0, 0.3, 0)).Unit, name = "RightUp", isFloor = false},
		{direction = (-currentRight + Vector3.new(0, 0.3, 0)).Unit, name = "LeftUp", isFloor = false},
		-- Add world-space horizontal directions
		{direction = Vector3.new(1, 0, 0), name = "WorldRight", isFloor = false},
		{direction = Vector3.new(-1, 0, 0), name = "WorldLeft", isFloor = false},
		{direction = Vector3.new(0, 0, 1), name = "WorldForward", isFloor = false},
		{direction = Vector3.new(0, 0, -1), name = "WorldBack", isFloor = false},
	}
	
	local closestFloor = nil
	local closestFloorDistance = math.huge
	local closestWall = nil
	local closestWallDistance = math.huge
	local floorDirection = "None"
	local wallDirection = "None"
	
	for _, directionData in ipairs(directions) do
		local direction = directionData.direction
		
		local rayOrigin = position
		local rayDirection = direction * WallWalkConfig.RaycastDistance
		
		local result = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
		
		if result and SurfaceDetector.IsWalkablePart(result.Instance) then
			local distance = result.Distance
			
			-- Separate floor and wall detections
			if directionData.isFloor then
				if distance < closestFloorDistance then
					closestFloor = result
					closestFloorDistance = distance
					floorDirection = directionData.name
				end
			else
				-- Check if this is actually a wall (normal points horizontally more than vertically)
				local normalDot = math.abs(result.Normal.Y)
				if normalDot < 0.7 then -- Less than 45 degrees from horizontal = wall
					if distance < closestWallDistance then
						closestWall = result
						closestWallDistance = distance
						wallDirection = directionData.name
					end
				end
			end
		end
	end
	
	-- Decide which surface to use: prioritize walls if they're close enough
	local chosenResult = nil
	local chosenDirection = "None"
	
	-- Prefer walls over floors when close enough
	if closestWall and closestWallDistance < WallWalkConfig.RaycastDistance then
		chosenResult = closestWall
		chosenDirection = wallDirection
		if WallWalkConfig.ShowDebugInfo then
			print(string.format("✅ Wall detected: %s (%.1f studs away)", 
				closestWall.Instance.Name, closestWallDistance))
		end
	-- Otherwise, use the floor if we found one
	elseif closestFloor and closestFloorDistance < WallWalkConfig.RaycastDistance then
		chosenResult = closestFloor
		chosenDirection = floorDirection
	end
	
	if chosenResult then
		return chosenResult.Normal, chosenResult.Instance, chosenResult.Position
	end
	
	return nil, nil, nil
end

-- Get the target orientation based on surface normal
function SurfaceDetector.GetTargetOrientation(surfaceNormal: Vector3, currentCFrame: CFrame): CFrame
	-- The up vector should align with the surface normal
	local targetUp = surfaceNormal
	
	-- Calculate a right vector perpendicular to both the current look direction and target up
	local currentLook = currentCFrame.LookVector
	local targetRight = currentLook:Cross(targetUp)
	
	-- If the cross product is too small, use a different reference vector
	if targetRight.Magnitude < 0.01 then
		-- Use the current right vector as reference instead
		targetRight = currentCFrame.RightVector:Cross(targetUp)
	end
	
	targetRight = targetRight.Unit
	local targetLook = targetUp:Cross(targetRight).Unit
	
	return CFrame.fromMatrix(currentCFrame.Position, targetRight, targetUp, -targetLook)
end

return SurfaceDetector

