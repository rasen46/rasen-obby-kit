local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local UpdateService

local Vector3_zero = Vector3.zero
local Vector3_new = Vector3.new

local sqrt = math.sqrt
local abs = math.abs

local leg_Offsets = {
    Vector3_new(-1, 0, -0.5),
    Vector3_new(-1, 0, 0.5),
    Vector3_new(1, 0, -0.5),
    Vector3_new(1, 0, 0.5),
    Vector3_new(1, 2, -0.5),
    Vector3_new(1, 2, 0.5),
    Vector3_new(-1, 2, -0.5),
    Vector3_new(-1, 2, 0.5),
}

local leg_BoundCenter = Vector3.new(0, 0.9, 0)
local leg_Hitbox = Vector3.new(2, 2, 1)
local leg_maxDist = 1.5  

local corners = table.create(8)
local cx, cy, cz = 0, 0, 0

const module = {
	Targets = {},
<<<<<<< HEAD
	HumanoidDefaults = {},
=======
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
	_refData = {},
	
	HeldKeys = {
        W = false, 
        A = false, 
        S = false,
        D = false, 
        Space = false, 
        LeftShift = false,
        RightShift = false,
    },
    
    Mouse = {
        RightClick = false, 
        LeftClick = false, 
        MouseDelta = Vector3_zero,  
    },
	
	Packages = {
	    UpdateService = false
	}
}

local function prepOffsets()
    local targetCF = module.Targets.TargetCFrame

    for i = 1, 8 do
        corners[i] = targetCF * leg_Offsets[i]
    end

    local center = targetCF.Position + leg_BoundCenter

    cx, cy, cz = center.X, center.Y, center.Z
end

function module.Init()
    UpdateService = module.Packages.UpdateService
    
    local player = Players.LocalPlayer
    local char = player.Character or player.CharacterAdded:Wait()
    
    module.PlayerInstance = player
    module.PlayerGui = player.PlayerGui
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    local HRP = char:FindFirstChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    
<<<<<<< HEAD
    corners = table.create(#leg_Offsets)
    
    local hK = module.HeldKeys
=======
    player.CharacterAdded:Connect(function(character)
        char = character
        hum = character:FindFirstChildOfClass("Humanoid")
        HRP = character:FindFirstChild("HumanoidRootPart")
        
        module.Character = char
        module.Humanoid = hum
        module.HRP = HRP
    end)
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
    
    local function keyheld(inp,pro,pressed)
        if pro and pressed then return end
        local keyName = inp.KeyCode.Name
        
        if module.HeldKeys[keyName] ~= nil then
            module.HeldKeys[keyName] = pressed
        elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
            module.Mouse.LeftClick = pressed
        elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then
            module.Mouse.RightClick = pressed
        end
    end
    
<<<<<<< HEAD
    player.CharacterAdded:Connect(function(character)
        char = character
        hum = character:FindFirstChildOfClass("Humanoid")
        HRP = character:FindFirstChild("HumanoidRootPart")
        
        module.Character = char
        module.Humanoid = hum
        module.HRP = HRP
    end)
    
=======
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        keyheld(input, gameProcessed, true)
    end)
    
    UserInputService.InputEnded:Connect(function(input, gameProcessed)
        keyheld(input, gameProcessed, false)
    end)
    
<<<<<<< HEAD
=======
    corners = table.create(#leg_Offsets)
    
    local hK = module.HeldKeys
    
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
    UpdateService.Register(function()
        local hrpCFrame = HRP.CFrame
        
        if module.Targets.TargetCFrame ~= hrpCFrame then
            module.Targets.TargetCFrame = hrpCFrame
        end

        module.MoveDirection = hum.MoveDirection
        module.Mouse.MouseDelta = UserInputService:GetMouseDelta()
    end, 10)
    
    UpdateService.Register(function()
        local nextCF = module.Targets.TargetCFrame
        local nextVelo = module.Targets.TargetVelocity
        local nextRotVelo = module.Targets.TargetRotVelocity
        
        local addedVelo = module.Targets.TargetAcceleration
        local addedRotVelo = module.Targets.TargetRotAcceleration
        local addedForce = module.Targets.TargetForce
        
        if nextCF ~= HRP.CFrame then
            HRP.CFrame = nextCF
        end
        
        if nextVelo ~= Vector3_zero then
            HRP.AssemblyLinearVelocity = nextVelo
        elseif addedVelo ~= Vector3_zero then
            HRP.AssemblyLinearVelocity += addedVelo
        end
        
        local forceMag = addedForce.Magnitude
        if forceMag > 0 then
            local dir = addedForce / forceMag
            local cVelocity = HRP.AssemblyLinearVelocity
            local dProd = cVelocity:Dot(dir)
            
            if dProd < forceMag then
                HRP.AssemblyLinearVelocity = cVelocity + dir * (forceMag - dProd)
            end
        end
        
        if nextRotVelo ~= Vector3_zero then
            HRP.AssemblyAngularVelocity = nextRotVelo
        elseif addedRotVelo ~= Vector3_zero then
            HRP.AssemblyAngularVelocity += addedRotVelo
        end
        
        module.Targets.TargetAcceleration = Vector3_zero
        module.Targets.TargetRotAcceleration = Vector3_zero
        module.Targets.TargetVelocity = Vector3_zero
        module.Targets.TargetRotVelocity = Vector3_zero
        module.Targets.TargetForce = Vector3_zero
<<<<<<< HEAD
        
        for prop, value in pairs(module.Targets.HumanoidTargets) do
            local d = module.HumanoidDefaults[prop]

            if d ~= nil then
                module.Humanoid[prop] = d + value
            end
        end
=======
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
    end, -10)
end

function module.execute(refData)
    if not refData then
        local character = module.PlayerInstance.Character or module.PlayerInstance.CharacterAdded:Wait()
        
        module.Character = character
        module.Humanoid = character:FindFirstChildOfClass("Humanoid")
        module.HRP = character:FindFirstChild("HumanoidRootPart")
        module.Velocity = Vector3_zero
        module.RotationVelocity = Vector3_zero
        module.Camera = workspace.CurrentCamera
        module.MoveDirection = Vector3_zero
    end

    module.Targets = {
        TargetCFrame = module.HRP.CFrame,
        TargetAcceleration = Vector3.zero,
        TargetRotAcceleration = Vector3_zero,
        TargetVelocity = Vector3_zero,
        TargetRotVelocity = Vector3_zero,
        TargetForce = Vector3_zero,
<<<<<<< HEAD
        
        HumanoidTargets = {}
    }
    
    module:SetHumanoidDefault("WalkSpeed", 16)
    module:SetHumanoidDefault("JumpPower", 50)
    module:SetHumanoidDefault("MaxHealth", 100)
=======
    }
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd

    module._refData = refData
end

function module.StandingOn(cfg)
    local filterType = cfg and cfg.FilterType or "Exclude"
    local source = cfg and cfg.FilterDescendantsInstances

    local list = {}

    if filterType == "Exclude" then
        list[1] = module.Character
    end

    if source then
        for i = 1, #source do
            list[#list + 1] = source[i]
        end
    end

    return workspace:Blockcast(module.Targets.TargetCFrame, leg_Hitbox, leg_BoundCenter, {
        FilterType = filterType,
        FilterDescendantsInstances = list
    })
end

function module.IsStandingOn(part)
    return workspace:Blockcast(module.Targets.TargetCFrame, leg_Hitbox, leg_BoundCenter, {
		FilterDescendantsInstances = {part},
		FilterType = "Include",
	})
end

@native local function checkBounds(part)
    local cf = part.CFrame
    local size = part.Size
    local pos = cf.Position

    local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5

    local dx = cx - pos.X
    local dy = cy - pos.Y
    local dz = cz - pos.Z
    
    local dist = sqrt(hx*hx + hy*hy + hz*hz) + leg_maxDist

    if dx*dx + dy*dy + dz*dz > dist*dist then
        return false
    end
    
    local rv = cf.RightVector
    local uv = cf.UpVector
    local lv = cf.LookVector

    for i = 1, 8 do
        local c = corners[i] - pos

        if abs(c:Dot(rv)) <= hx
            and abs(c:Dot(uv)) <= hy
            and abs(c:Dot(lv)) <= hz then
            return true
        end
    end

    return false
end

function module.StrictIsStandingOn(part)
    prepOffsets()
    return checkBounds(part)
end

function module.GetStrictStandingOn(filterList)
    if typeof(filterList) ~= "table" then return end
    
    prepOffsets()

    for i = 1, #filterList do
        local part = filterList[i]

        if checkBounds(part) then
            return part
        end
    end
end

<<<<<<< HEAD
function module:SetHumanoidDefault(property, value)
    self.HumanoidDefaults[property] = value
end

function module:AddToHumanoid(property, value)
    local hTargets = self.Targets.HumanoidTargets
    hTargets[property] = (hTargets[property] or 0) + value
end

=======
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
return module
