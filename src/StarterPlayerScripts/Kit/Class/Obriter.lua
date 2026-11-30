local ObbyAPI
local UpdateService

local cos = math.cos
local sin = math.sin
local rad = math.rad
local deg = math.deg
local asin = math.asin
local atan2 = math.atan2
local clamp = math.clamp
local Vector3_new = Vector3.new
local Vector3_zero = Vector3.zero

local defaults = {
    Axis = Vector3_zero,
    AxisOffset = Vector3_zero,
    Distance = 1,
    AngularSpeed = 1,
}

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
end


function module:Execute(obby, part, data)
    if not data then
        error("Got 'nil' for data for " .. part.Name)
    end

    local origin = data.Origin or {
        Position = part.Position,
    }

    local axis = data.Axis or defaults.Axis
    local offset = data.AxisOffset or defaults.AxisOffset

    local distance = data.Distance or defaults.Distance

    local orbitAxis = CFrame.Angles(
        rad(axis.X + offset.X),
        rad(axis.Y + offset.Y),
        rad(axis.Z + offset.Z)
    )

    local orbitX = orbitAxis.RightVector * distance
    local orbitZ = orbitAxis.LookVector * -distance
    
    local faceOrigin = data.FaceOrigin == true
    local shouldX = faceOrigin or data.FaceOriginX == true
    local shouldY = faceOrigin or data.FaceOriginY == true
    
    local angularSpeed = rad(data.AngularSpeed or defaults.AngularSpeed)

    local packagedData = ObbyAPI:WriteToMem(obby,"Orbiter",part.Id,
        {
            Origin = origin,
            Angle = 0,
            Roll = 0,
            OrbitX = orbitX,
            OrbitZ = orbitZ,
            AngularSpeed = angularSpeed,
            FaceOrigin = faceOrigin,
        }
    )

    return UpdateService.Register(function(dt)
        local angle = packagedData.Angle + packagedData.AngularSpeed * dt
        packagedData.Angle = angle

        local position = origin.Position+ orbitX * cos(angle)+ orbitZ * sin(angle)
        part.Position = position

        if shouldX or shouldY then
            local dir = (origin.Position - position).Unit
            local x, y = 0, 0
            
            if shouldX then
                x = deg(asin(clamp(dir.Y, -1, 1)))
            end
            if shouldY then
                y = deg(atan2(-dir.X, -dir.Z))
            end
            
            part.Orientation = Vector3_new(x,y,0)
        end
    end)
end

return module