local ObbyAPI
local UpdateService

local Vector3_new = Vector3.new
local Vector3_zero = Vector3.zero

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
        error("Got 'nil' for data for " .. part.Name, 2)
    end

    local axis = data.Axis or Vector3_zero
    local offset = data.AxisOffset or Vector3_zero
    local angularSpeed = data.AngularSpeed or 1

    local angle = 0

    local axisX, axisY, axisZ = axis.X, axis.Y, axis.Z
    local offsetX, offsetY, offsetZ = offset.X, offset.Y, offset.Z

    local packagedData = ObbyAPI:WriteToMem(obby, "Spinner", part.Id, {
        Axis = axis,
        AxisOffset = offset,
        AngularSpeed = angularSpeed,
        Angle = angle,
    })
    
    @native local function process(dt, t)
        angle += angularSpeed * dt
        packagedData.Angle = angle
            
        return Vector3_new(
            axisX * angle + offsetX,
            axisY * angle + offsetY,
            axisZ * angle + offsetZ
        )
    end

    return UpdateService.Register(function(dt, t)
        part.Rotation = process(dt, t)
    end), part.Id
end

return module
