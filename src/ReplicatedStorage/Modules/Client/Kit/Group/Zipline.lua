local UpdateService
local PlayerService
local ObbyAPI
local UserInputService

local Vector3_new = Vector3.new
local Vector3_zero = Vector3.zero
local CFrame_new = CFrame.new
local clamp = math.clamp
local max = math.max

local defaults = {
    Speed = 20,
    Loop = true,
    PlayerOffset = Vector3_new(0, -2.5, 0),
    JumpVelocity = Vector3_new(0, 50, 0),

    VisiblePath = {
        Size = Vector3_new(0.5, 0.5, 0.5),
        Color = Color3.fromRGB(20,20,20),
        Material = Enum.Material.Smooth,
        Transparency = 0,
        Resolution = 10,
        Offset = Vector3_new(0, 0, 0)
    },
}

local function def(value, fallback)
	if value == nil then
		return fallback
	end

	return value
end

local function catmull(p0, p1, p2, p3, t)
	local t2 = t * t
	local t3 = t2 * t

	return 0.5 * (2 * p1 + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end

local function getPoint(points, i, loop)
	local n = #points

	if loop then
		return points[((i - 1) % n) + 1]
	end

	return points[clamp(i, 1, n)]
end

local function getPoints(points, plrOffset)
	local parts = {}

	for _, part in points:GetChildren() do
		if part:IsA("Part") then
			table.insert(parts, part)
		end
	end

	table.sort(parts, function(a, b)
		return (tonumber(a.Name) or 0) < (tonumber(b.Name) or 0)
	end)

	local points = {}

	for _, part in parts do
		table.insert(points, part.Position + plrOffset)
	end

	return points
end

local function createVisiblePath(points, data)
    if typeof(data) ~= "table" then
        return
    end

    local gotPoints = getPoints(points, data.Offset)

    if #gotPoints < 2 then
        return
    end

    local folder = Instance.new("Folder")
    folder.Name = "_ZiplineVisual"
    folder.Parent = workspace

    local function createSegment(a, b)
        local difference = b - a
        local distance = difference.Magnitude

        if distance <= 0.001 then
            return
        end

        local part = Instance.new("Part")

        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false

        part.Material = data.Material
        part.Color = data.Color
        part.Transparency = data.Transparency

        part.Size = Vector3_new(
            data.Size.X,
            data.Size.Y,
            distance + 0.05
        )

        part.CFrame = CFrame_new(
            (a + b) / 2,
            b
        ) + data.Offset

        part.Parent = folder
    end

    local resolution = math.max(data.Resolution, 2)
    local segmentCount = data.Loop and #gotPoints or #gotPoints - 1

    for i = 1, segmentCount do
        local p0 = getPoint(gotPoints, i - 1, data.Loop)
        local p1 = getPoint(gotPoints, i, data.Loop)
        local p2 = getPoint(gotPoints, i + 1, data.Loop)
        local p3 = getPoint(gotPoints, i + 2, data.Loop)

        local previousPosition = p1

        for step = 1, resolution do
            local t = step / resolution

            local position = catmull(
                p0,
                p1,
                p2,
                p3,
                t
            )

            createSegment(previousPosition, position)
            previousPosition = position
        end
    end

    return folder
end

local module = {
	Packages = {
		UpdateService = false,
		PlayerService = false,
		ObbyAPI = false,
	},
}

function module.Init()
	UpdateService = module.Packages.UpdateService
	PlayerService = module.Packages.PlayerService
	ObbyAPI = module.Packages.ObbyAPI
	UserInputService = module.Packages.UserInputService
end

function module:Execute(obby, groupName, groupData)
	if not groupData then
		error("Got nil for data for " .. groupName)
	end

	if not groupData.Path then
		error("Got nil for zipline path for " .. groupName)
	end
	
	if not groupData.TriggerOn then
		error("Got nil for zipline trigger part for " .. groupName)
	end
	
	local pConfig = groupData.VisiblePath
	
	if pConfig == nil then
    	pConfig = table.clone(defaults.VisiblePath)
    elseif pConfig ~= false then
    	local defaultPath = table.clone(defaults.VisiblePath)

    	for propName, propValue in pairs(pConfig) do
    		defaultPath[propName] = propValue
    	end

    	pConfig = defaultPath
    end

	local data = ObbyAPI:WriteToMem(obby, "Zipline", groupName, {
		Speed = def(groupData.Speed, defaults.Speed),
		Loop = def(groupData.Loop, defaults.Loop),
		PlayerOffset = def(groupData.PlayerOffset, defaults.PlayerOffset),
		Path = groupData.Path,
		TriggerOn = groupData.TriggerOn,
		JumpVelocity = def(groupData.JumpVelocity, defaults.JumpVelocity),
		
		VisiblePath = pConfig,

        _visualFolder = nil,
		_running = false,
		_points = {},
		_index = 1,
		_elapsed = 0,
		_segmentDuration = 0,
		_connection = nil,
	})
	
	data.VisiblePath["Loop"] = data.Loop
	data._visualFolder = createVisiblePath(data.Path, data.VisiblePath)

	local function stop()
		data._running = false
		data._index = 1
		data._elapsed = 0
		data._root = nil
		
		PlayerService.Targets.TargetAcceleration += data.JumpVelocity
	end

	local function start()
		if data._running then
			return
		end

		local points = getPoints(data.Path, data.PlayerOffset)

		if #points < 2 then
			warn("Need at least 2 zipline waypoints")
			return
		end

		data._points = points
		data._index = 1
		data._elapsed = 0
		data._running = true
		
		data._leadIn = PlayerService.Targets.TargetCFrame.Position
	end

	game:GetService("UserInputService").InputBegan:Connect(function(inp, pro)
		if pro then
			return
		end
		
		if inp.KeyCode == Enum.KeyCode.Space and data._running then
			stop()
		end
	end)
	
	ObbyAPI:InitConnection(obby, groupData.TriggerOn, "Touched", function(hit)
		if hit.Parent == PlayerService.Character and not data._running then
			start()
		end
	end)

<<<<<<< HEAD
	return UpdateService.Register(function(dt)
=======
	local connection = UpdateService.Register(function(dt)
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
		if not data._running then
			return
		end

		local plrCF = PlayerService.Targets.TargetCFrame
		local points = data._points

		local index = data._index
		local p1 = getPoint(points, index, data.Loop)
		local p2 = getPoint(points, index + 1, data.Loop)

		local p0 = getPoint(points, index - 1, data.Loop)
		local p3 = getPoint(points, index + 2, data.Loop)

		local distance = (p2 - p1).Magnitude
		local duration = max(distance / data.Speed, 0.01)

		data._elapsed += dt

		local t = clamp(data._elapsed / duration, 0, 1)
		local position = catmull(p0, p1, p2, p3, t)

		local currentRotation = plrCF.Rotation
		PlayerService.Targets.TargetCFrame = CFrame_new(position) * currentRotation
		PlayerService.Targets.TargetVelocity = Vector3_new(0,-1,0)
		if t >= 1 then
			data._elapsed = 0
			data._index += 1

			if not data.Loop and data._index >= #points then
				stop()
			end
		end
	end)
<<<<<<< HEAD
=======

	data._connection = connection

	return connection
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
end

return module
