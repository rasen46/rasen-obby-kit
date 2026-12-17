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
    
    local shouldRunChecks = shouldY or shouldX
    
    local angularSpeed = rad(data.AngularSpeed or defaults.AngularSpeed)

    local packagedData = ObbyAPI:WriteToMem(obby,"Orbiter",part.Id,{
            Origin = origin,
            Angle = 0,
            Roll = 0,
            OrbitX = orbitX,
            OrbitZ = orbitZ,
            AngularSpeed = angularSpeed,
            FaceOrigin = faceOrigin,
        }
    )
    
    @native local function process(dt)
        local angle = packagedData.Angle + packagedData.AngularSpeed * dt
        local position = origin.Position+ orbitX * cos(angle)+ orbitZ * sin(angle)
        local x, y = 0, 0
            
        if shouldRunChecks then
            local direction = origin.Position - position

            if shouldX then
                x = deg(atan2(
                    direction.Y,
                    math.sqrt(direction.X * direction.X + direction.Z * direction.Z)
                ))
            end

            if shouldY then
                y = deg(atan2(-direction.X, -direction.Z))
            end
        end

        return angle, position, x, y
    end

    return UpdateService.Register(function(dt)
        local angle, position, x, y = process(dt)

        packagedData.Angle = angle
        part.Position = position
        
        if shouldRunChecks then part.Orientation = Vector3_new(x,y,0) end
    end), part.Id
end

return module