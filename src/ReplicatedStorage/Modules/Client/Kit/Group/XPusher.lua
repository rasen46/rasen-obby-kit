<<<<<<< HEAD
--here ya go -laminar :DDDDD

local ObbyAPI
local UpdateService
local PlayerService

local clamp = math.clamp
local floor = math.floor
local sqrt = math.sqrt
local atan2 = math.atan2
local asin = math.asin
local deg = math.deg
local abs = math.abs
local min = math.min
local max = math.max

local sort = table.sort
local insert = table.insert

local Vector3_zero = Vector3.zero
local Vector3_new = Vector3.new
local EPSILON = 1e-6

local defaults = {
	Acceleration = 40,
	ReturnAcceleration = 25,
	MaxSpeed = 20,

	CurveResolution = 20,

	_MinDot = 0.5,
	_RangeToContact = 1.1,

	RotateOnX = true,
	RotateOnY = false,
	
	VisiblePath = {
        Size = Vector3_new(0.5, 0.5, 0.5),
        Color = Color3.fromRGB(255, 255, 255),
        Material = Enum.Material.Smooth,
        Transparency = 0,
        Resolution = 10,
        Offset = Vector3_new(0, -2, 0)
    },
}

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		PlayerService = false,
	},
}

local function def(value, fallback)
	if value == nil then
		return fallback
	end

	return value
end

local function approach(current, target, delta)
	return current + clamp(target - current, -delta, delta)
end

-- based off of wikipedia yo
local function catmull(p0, p1, p2, p3, t)
	local t2 = t * t
	local t3 = t2 * t

	return 0.5 * (2 * p1 + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end

local function buildPath(points, resolution)
	local tempPoints = {}
	local lengths = {}

	local tangents = {}
	local invLengths = {}

	local total = 0
	local prev

	for i = 1, #points - 1 do
		local p0 = points[max(i - 1, 1)]
		local p1 = points[i]
		local p2 = points[i + 1]
		local p3 = points[min(i + 2, #points)]

		for j = 0, resolution - 1 do
			local pos = catmull(p0, p1, p2, p3, j / resolution)

			if prev then
				local delta = pos - prev
				local length = delta.Magnitude

				total += length

				invLengths[#tempPoints] = length > EPSILON and 1 / length or 0

				tangents[#tempPoints] = length > EPSILON and delta / length or Vector3.zAxis
			end

			tempPoints[#tempPoints + 1] = pos
			lengths[#lengths + 1] = total

			prev = pos
		end
	end

	local finalPoint = points[#points]

	local delta = finalPoint - prev
	local length = delta.Magnitude

	total += length

	invLengths[#tempPoints] = length > EPSILON and 1 / length or 0

	tangents[#tempPoints] = length > EPSILON and delta / length or Vector3.zAxis

	tempPoints[#tempPoints + 1] = finalPoint
	lengths[#lengths + 1] = total

	return tempPoints, lengths, tangents, invLengths, total
end

local function createVisiblePath(points, data, baseResolution)
    if not data then
        return
    end

    local resolution = max(1, math.floor(data.Resolution or baseResolution))
    local pathPoints = points

    if resolution ~= baseResolution then
        pathPoints = buildPath(points, resolution)
    end

	local folder = Instance.new("Folder")
	folder.Name = "_XPusherVisual"

	local size = data.Size
	local color = data.Color
	local material = data.Material
	local transparency = data.Transparency
	local offset = data.Offset

	local newPart = Instance.new("Part")

	newPart.Anchored = true
	newPart.CanCollide = false
	newPart.CanTouch = false
	newPart.CanQuery = false
	newPart.CastShadow = false

	newPart.Size = size
	newPart.Color = color
	newPart.Material = material
	newPart.Transparency = transparency

	for i = 1, #pathPoints - 1 do
		local a = pathPoints[i]
		local b = pathPoints[i + 1]

		local difference = b - a
		local distance = difference.Magnitude

		if distance > EPSILON then
			local part = newPart:Clone()

			part.Size = Vector3_new(
				size.X,
				size.Y,
				distance + 0.02
			)

			part.CFrame = CFrame.new(
				(a + b) * 0.5,
				b
			) + offset

			part.Parent = folder
		end
	end

	newPart:Destroy()
	folder.Parent = workspace

	return folder
end

local function getOrderedPoints(folder, startPosition)
	local children = folder:GetChildren()

	sort(children, function(a, b)
		return (tonumber(a.Name) or math.huge) < (tonumber(b.Name) or math.huge)
	end)

	local points = { startPosition }

	for _, point in ipairs(children) do
		if point:IsA("Part") then
			insert(points, point.Position)
		end
	end

	return points
end

local function getPointAt(points, lengths, tangents, invLengths, total, dist, index)
	dist = clamp(dist, 0, total)

	while index > 2 and lengths[index - 1] >= dist do
		index -= 1
	end

	while index < #lengths and lengths[index] < dist do
		index += 1
	end

	local segment = index - 1

	local alpha = (dist - lengths[segment]) * invLengths[segment]
	alpha = clamp(alpha, 0, 1)

	return points[segment]:Lerp(points[index], alpha), tangents[segment], index
end

local function getPush(pusher, tangent, halfSize, rangeSq, minDot, moveDirection, curPlayerPos)
	local cf = pusher.CFrame
	local localPos = cf:PointToObjectSpace(curPlayerPos)

	local closestLocal = Vector3_new(
		clamp(localPos.X, -halfSize.X, halfSize.X),
		clamp(localPos.Y, -halfSize.Y, halfSize.Y),
		clamp(localPos.Z, -halfSize.Z, halfSize.Z)
	)

	local distanceSq = (closestLocal - localPos).Magnitude ^ 2
	if distanceSq > rangeSq then
		return 0
	end

	local contact = cf:PointToWorldSpace(closestLocal) - curPlayerPos
	contact = Vector3_new(contact.X, 0, contact.Z)
	if contact.Magnitude < EPSILON then
		return 0
	end
	contact = contact.Unit

	local move = Vector3_new(moveDirection.X, 0, moveDirection.Z)
	if move.Magnitude < EPSILON then
		return 0
	end
	move = move.Unit

	local flatTan = Vector3_new(tangent.X, 0, tangent.Z)
	if flatTan.Magnitude < EPSILON then
		return 0
	end
	flatTan = flatTan.Unit

	local into = move:Dot(contact)
	if into <= minDot then
		return 0
	end

	local along = contact:Dot(flatTan)
	if abs(along) < minDot then
		return 0
	end

	return along * into
end

local function getOrientation(tangent, cfg)
	local x, y = 0, 0
	local d = -tangent.Unit

	if cfg[1] then
		x = deg(asin(clamp(d.Y, -1, 1)))
	end
	if cfg[2] then
		y = deg(atan2(-d.X, -d.Z))
	end

	return x, y
end

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	PlayerService = module.Packages.PlayerService
end

function module:Execute(obby, groupName, groupData)
	if not groupData then
		error("Missing groupData for " .. tostring(groupName))
	end

	local pusher = groupData.Pusher
	local pathFolder = groupData.PathFolder

	if not pusher or not pathFolder then
		error("Missing XPusher references for " .. tostring(groupName))
	end
	
	local pConfig = groupData.VisiblePath

    if pConfig == nil then
    	pConfig = false
    elseif pConfig ~= false then
    	local defaultPath = table.clone(defaults.VisiblePath)

    	for propName, propValue in pairs(pConfig) do
    		defaultPath[propName] = propValue
    	end

    	pConfig = defaultPath
    end

	local packagedData = ObbyAPI:WriteToMem(obby, "XPusher", groupName, {
		Pusher = groupData.Pusher,
		PathFolder = groupData.PathFolder,

		Acceleration = def(groupData.Acceleration, defaults.Acceleration),
		ReturnAcceleration = def(groupData.ReturnAcceleration, defaults.ReturnAcceleration),
		MaxSpeed = def(groupData.MaxSpeed, defaults.MaxSpeed),

		CurveResolution = def(groupData.CurveResolution, defaults.CurveResolution),

		RotateOnX = def(groupData.RotateOnX, defaults.RotateOnX),
		RotateOnY = def(groupData.RotateOnY, defaults.RotateOnY),
		
        VisiblePath = pConfig,

		_RangeToContact = def(groupData._RangeToContact, defaults._RangeToContact),
		_MinDot = def(groupData._MinDot, defaults._MinDot),
	})

	local ACCEL = packagedData.Acceleration
	local RETURN_ACCEL = packagedData.ReturnAcceleration
	local MAX_SPEED = packagedData.MaxSpeed

	local CONTACT_RANGE = packagedData._RangeToContact
	local MIN_DOT = packagedData._MinDot

	local resolution = math.max(1, floor(packagedData.CurveResolution))
	local points = getOrderedPoints(pathFolder, pusher.Position)

	if not (#points >= 2) then
		error("XPusher got zero points: " .. tostring(groupName))
	end

	local gotPoints, lengths, tangents, invLengths, total = buildPath(points, resolution)

	if total <= EPSILON then
		warn("XPusher got a zero-length path, stopping for optimization sake: " .. tostring(groupName))
		ObbyAPI:WriteToMem(obby, "XPusher", groupName, nil)
		return
	end
	
    local visualPathFolder

    if packagedData.VisiblePath ~= false then
        visualPathFolder = createVisiblePath(points, packagedData.VisiblePath, resolution)
    end

	local halfSize = pusher.Size * 0.5
	local rangeSq = CONTACT_RANGE * CONTACT_RANGE

	local rotationCfg = {
		packagedData.RotateOnY,
		packagedData.RotateOnX,
	}

	local _, currentTangent = getPointAt(gotPoints, lengths, tangents, invLengths, total, 0, 2)

	local initialX, initialY = getOrientation(currentTangent, rotationCfg)
	local rotationOffset = pusher.Orientation - Vector3_new(initialX, initialY, 0)

	local currentPosition = pusher.Position
	local pointIndex = 2

	local direction = 0
	local dist = 0
	local curSpeed = 0
	local curPush = 0

	local INPUT_SMOOTHING = 6

	return UpdateService.Register(function(dt)
		if not pusher.Parent then
			if connection then
				connection:Disconnect()
			end

			return
		end

		local curPlayerPos = PlayerService.Character:GetPivot().Position
		local targetPush =getPush(pusher, currentTangent, halfSize, rangeSq, MIN_DOT, PlayerService.MoveDirection, curPlayerPos)

		curPush = approach(curPush, targetPush, INPUT_SMOOTHING * dt)

		local targetSpeed

		if abs(curPush) > EPSILON then
			targetSpeed = curPush * MAX_SPEED
		else
			local brakingSpeed = sqrt(2 * RETURN_ACCEL * dist)

			targetSpeed = -min(MAX_SPEED, brakingSpeed)
		end

		local acceleration = abs(curPush) > EPSILON and ACCEL or RETURN_ACCEL

		curSpeed = approach(curSpeed, targetSpeed, acceleration * dt)

		local nextDistance = dist + curSpeed * dt

		if nextDistance <= 0 then
			dist = 0
			curSpeed = 0
		elseif nextDistance >= total then
			dist = total
			curSpeed = 0
		else
			dist = nextDistance
		end

		currentPosition, currentTangent, pointIndex =getPointAt(gotPoints, lengths, tangents, invLengths, total, dist, pointIndex)

		if rotationCfg[1] or rotationCfg[2] then
			local x, y = getOrientation(currentTangent, rotationCfg)

			pusher.Orientation = Vector3_new(x + rotationOffset.X, y + rotationOffset.Y, rotationOffset.Z)
		end

		pusher.Position = currentPosition
	end)
end

return module
=======
--here ya go -laminar :DDDDD

local ObbyAPI
local UpdateService
local PlayerService

local clamp = math.clamp
local floor = math.floor
local sqrt = math.sqrt
local atan2 = math.atan2
local asin = math.asin
local deg = math.deg
local abs = math.abs
local min = math.min
local max = math.max

local sort = table.sort
local insert = table.insert

local Vector3_zero = Vector3.zero
local Vector3_new = Vector3.new
local EPSILON = 1e-6

local defaults = {
	Acceleration = 40,
	ReturnAcceleration = 25,
	MaxSpeed = 20,

	CurveResolution = 20,

	_MinDot = 0.5,
	_RangeToContact = 1.1,

	RotateOnX = true,
	RotateOnY = false,
	
	VisiblePath = {
        Size = Vector3_new(0.5, 0.5, 0.5),
        Color = Color3.fromRGB(255, 255, 255),
        Material = Enum.Material.Smooth,
        Transparency = 0,
        Resolution = 10,
        Offset = Vector3_new(0, -2, 0)
    },
}

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		PlayerService = false,
	},
}

local function def(value, fallback)
	if value == nil then
		return fallback
	end

	return value
end

local function approach(current, target, delta)
	return current + clamp(target - current, -delta, delta)
end

-- based off of wikipedia yo
local function catmull(p0, p1, p2, p3, t)
	local t2 = t * t
	local t3 = t2 * t

	return 0.5 * (2 * p1 + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end

local function buildPath(points, resolution)
	local tempPoints = {}
	local lengths = {}

	local tangents = {}
	local invLengths = {}

	local total = 0
	local prev

	for i = 1, #points - 1 do
		local p0 = points[max(i - 1, 1)]
		local p1 = points[i]
		local p2 = points[i + 1]
		local p3 = points[min(i + 2, #points)]

		for j = 0, resolution - 1 do
			local pos = catmull(p0, p1, p2, p3, j / resolution)

			if prev then
				local delta = pos - prev
				local length = delta.Magnitude

				total += length

				invLengths[#tempPoints] = length > EPSILON and 1 / length or 0

				tangents[#tempPoints] = length > EPSILON and delta / length or Vector3.zAxis
			end

			tempPoints[#tempPoints + 1] = pos
			lengths[#lengths + 1] = total

			prev = pos
		end
	end

	local finalPoint = points[#points]

	local delta = finalPoint - prev
	local length = delta.Magnitude

	total += length

	invLengths[#tempPoints] = length > EPSILON and 1 / length or 0

	tangents[#tempPoints] = length > EPSILON and delta / length or Vector3.zAxis

	tempPoints[#tempPoints + 1] = finalPoint
	lengths[#lengths + 1] = total

	return tempPoints, lengths, tangents, invLengths, total
end

local function createVisiblePath(points, data, baseResolution)
    if not data then
        return
    end

    local resolution = max(1, math.floor(data.Resolution or baseResolution))
    local pathPoints = points

    if resolution ~= baseResolution then
        pathPoints = buildPath(points, resolution)
    end

	local folder = Instance.new("Folder")
	folder.Name = "_XPusherVisual"

	local size = data.Size
	local color = data.Color
	local material = data.Material
	local transparency = data.Transparency
	local offset = data.Offset

	local newPart = Instance.new("Part")

	newPart.Anchored = true
	newPart.CanCollide = false
	newPart.CanTouch = false
	newPart.CanQuery = false
	newPart.CastShadow = false

	newPart.Size = size
	newPart.Color = color
	newPart.Material = material
	newPart.Transparency = transparency

	for i = 1, #pathPoints - 1 do
		local a = pathPoints[i]
		local b = pathPoints[i + 1]

		local difference = b - a
		local distance = difference.Magnitude

		if distance > EPSILON then
			local part = newPart:Clone()

			part.Size = Vector3_new(
				size.X,
				size.Y,
				distance + 0.02
			)

			part.CFrame = CFrame.new(
				(a + b) * 0.5,
				b
			) + offset

			part.Parent = folder
		end
	end

	newPart:Destroy()
	folder.Parent = workspace

	return folder
end

local function getOrderedPoints(folder, startPosition)
	local children = folder:GetChildren()

	sort(children, function(a, b)
		return (tonumber(a.Name) or math.huge) < (tonumber(b.Name) or math.huge)
	end)

	local points = { startPosition }

	for _, point in ipairs(children) do
		if point:IsA("Part") then
			insert(points, point.Position)
		end
	end

	return points
end

local function getPointAt(points, lengths, tangents, invLengths, total, dist, index)
	dist = clamp(dist, 0, total)

	while index > 2 and lengths[index - 1] >= dist do
		index -= 1
	end

	while index < #lengths and lengths[index] < dist do
		index += 1
	end

	local segment = index - 1

	local alpha = (dist - lengths[segment]) * invLengths[segment]
	alpha = clamp(alpha, 0, 1)

	return points[segment]:Lerp(points[index], alpha), tangents[segment], index
end

local function getPush(pusher, tangent, halfSize, rangeSq, minDot, moveDirection, curPlayerPos)
	local cf = pusher.CFrame
	local localPos = cf:PointToObjectSpace(curPlayerPos)

	local closestLocal = Vector3_new(
		clamp(localPos.X, -halfSize.X, halfSize.X),
		clamp(localPos.Y, -halfSize.Y, halfSize.Y),
		clamp(localPos.Z, -halfSize.Z, halfSize.Z)
	)

	local distanceSq = (closestLocal - localPos).Magnitude ^ 2
	if distanceSq > rangeSq then
		return 0
	end

	local contact = cf:PointToWorldSpace(closestLocal) - curPlayerPos
	contact = Vector3_new(contact.X, 0, contact.Z)
	if contact.Magnitude < EPSILON then
		return 0
	end
	contact = contact.Unit

	local move = Vector3_new(moveDirection.X, 0, moveDirection.Z)
	if move.Magnitude < EPSILON then
		return 0
	end
	move = move.Unit

	local flatTan = Vector3_new(tangent.X, 0, tangent.Z)
	if flatTan.Magnitude < EPSILON then
		return 0
	end
	flatTan = flatTan.Unit

	local into = move:Dot(contact)
	if into <= minDot then
		return 0
	end

	local along = contact:Dot(flatTan)
	if abs(along) < minDot then
		return 0
	end

	return along * into
end

local function getOrientation(tangent, cfg)
	local x, y = 0, 0
	local d = -tangent.Unit

	if cfg[1] then
		x = deg(asin(clamp(d.Y, -1, 1)))
	end
	if cfg[2] then
		y = deg(atan2(-d.X, -d.Z))
	end

	return x, y
end

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	PlayerService = module.Packages.PlayerService
end

function module:Execute(obby, groupName, groupData)
	if not groupData then
		error("Missing groupData for " .. tostring(groupName))
	end

	local pusher = groupData.Pusher
	local pathFolder = groupData.PathFolder

	if not pusher or not pathFolder then
		error("Missing XPusher references for " .. tostring(groupName))
	end
	
	local pConfig = groupData.VisiblePath

    if pConfig == nil then
    	pConfig = false
    elseif pConfig ~= false then
    	local defaultPath = table.clone(defaults.VisiblePath)

    	for propName, propValue in pairs(pConfig) do
    		defaultPath[propName] = propValue
    	end

    	pConfig = defaultPath
    end

	local packagedData = ObbyAPI:WriteToMem(obby, "XPusher", groupName, {
		Pusher = groupData.Pusher,
		PathFolder = groupData.PathFolder,

		Acceleration = def(groupData.Acceleration, defaults.Acceleration),
		ReturnAcceleration = def(groupData.ReturnAcceleration, defaults.ReturnAcceleration),
		MaxSpeed = def(groupData.MaxSpeed, defaults.MaxSpeed),

		CurveResolution = def(groupData.CurveResolution, defaults.CurveResolution),

		RotateOnX = def(groupData.RotateOnX, defaults.RotateOnX),
		RotateOnY = def(groupData.RotateOnY, defaults.RotateOnY),
		
        VisiblePath = pConfig,

		_RangeToContact = def(groupData._RangeToContact, defaults._RangeToContact),
		_MinDot = def(groupData._MinDot, defaults._MinDot),
	})

	local ACCEL = packagedData.Acceleration
	local RETURN_ACCEL = packagedData.ReturnAcceleration
	local MAX_SPEED = packagedData.MaxSpeed

	local CONTACT_RANGE = packagedData._RangeToContact
	local MIN_DOT = packagedData._MinDot

	local resolution = math.max(1, floor(packagedData.CurveResolution))

	local points = getOrderedPoints(pathFolder, pusher.Position)

	if not (#points >= 2) then
		error("XPusher got zero points: " .. tostring(groupName))
	end

	local gotPoints, lengths, tangents, invLengths, total = buildPath(points, resolution)

	if total <= EPSILON then
		warn("XPusher got a zero-length path, stopping for optimization sake: " .. tostring(groupName))
		return
	end
	
    local visualPathFolder

    if packagedData.VisiblePath ~= false then
        visualPathFolder = createVisiblePath(points, packagedData.VisiblePath, resolution)
    end

	local halfSize = pusher.Size * 0.5
	local rangeSq = CONTACT_RANGE * CONTACT_RANGE

	local rotationCfg = {
		packagedData.RotateOnY,
		packagedData.RotateOnX,
	}

	local _, currentTangent = getPointAt(gotPoints, lengths, tangents, invLengths, total, 0, 2)

	local initialX, initialY = getOrientation(currentTangent, rotationCfg)
	local rotationOffset = pusher.Orientation - Vector3_new(initialX, initialY, 0)

	local currentPosition = pusher.Position
	local pointIndex = 2

	local direction = 0
	local dist = 0
	local curSpeed = 0
	local curPush = 0

	local INPUT_SMOOTHING = 6

	local connection

	connection = UpdateService.Register(function(dt)
		if not pusher.Parent then
			if connection then
				connection:Disconnect()
			end

			return
		end

		local curPlayerPos = PlayerService.Character:GetPivot().Position
		local targetPush =
getPush(pusher, currentTangent, halfSize, rangeSq, MIN_DOT, PlayerService.MoveDirection, curPlayerPos)

		curPush = approach(curPush, targetPush, INPUT_SMOOTHING * dt)

		local targetSpeed

		if abs(curPush) > EPSILON then
			targetSpeed = curPush * MAX_SPEED
		else
			local brakingSpeed = sqrt(2 * RETURN_ACCEL * dist)

			targetSpeed = -min(MAX_SPEED, brakingSpeed)
		end

		local acceleration = abs(curPush) > EPSILON and ACCEL or RETURN_ACCEL

		curSpeed = approach(curSpeed, targetSpeed, acceleration * dt)

		local nextDistance = dist + curSpeed * dt

		if nextDistance <= 0 then
			dist = 0
			curSpeed = 0
		elseif nextDistance >= total then
			dist = total
			curSpeed = 0
		else
			dist = nextDistance
		end

		currentPosition, currentTangent, pointIndex =
getPointAt(gotPoints, lengths, tangents, invLengths, total, dist, pointIndex)

		if rotationCfg[1] or rotationCfg[2] then
			local x, y = getOrientation(currentTangent, rotationCfg)

			pusher.Orientation = Vector3_new(x + rotationOffset.X, y + rotationOffset.Y, rotationOffset.Z)
		end

		pusher.Position = currentPosition
	end)

	return connection
end

return module
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
