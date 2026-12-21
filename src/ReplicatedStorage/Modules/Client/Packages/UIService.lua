local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local PlayerService
local UpdateService
local SettingsAPI
local kitUI

local currentThread

local clamp = math.clamp

local guiProperties = {
    TextColor3 = true,
    TextTransparency = true,
    Font = true,
    BackgroundColor3 = true,
    BackgroundTransparency = true,
    AnchorPoint = true,
    Size = true,
    Position = true,
}

local objectProperties = {
    Face = true,
    AlwaysOnTop = true,
    MaxDistance = true,
    PixelsPerStud = true,
}

local function isProperty(prop, target, breakScript)
    local ok, err = xpcall(function()
         target[prop] = target[prop]
    end, function(err)
		return tostring(err) or "error"
	end)
    
    if not ok and breakScript then
        error(err)
    end
    
    return ok
end

local module = {
    Packages = {
        PlayerService = false,
        SettingsAPI = false,
        UpdateService = false,
    },
    KitUI = false
}

local templates = {}

function module.Init()
    PlayerService = module.Packages.PlayerService
    SettingsAPI = module.Packages.SettingsAPI
    UpdateService = module.Packages.UpdateService
end

function module.execute()
    if currentThread then
        currentThread:Disconnect()
    end
    
    module.KitUI = PlayerService.PlayerGui:WaitForChild("_rokGuiMain")
    kitUI = module.KitUI
    
    local templatesFolder = kitUI.Templates
    
    templates = {
        Text = templatesFolder.Text,
        OptionTemplateInput = templatesFolder.OptionTemplateInput,
        OptionTemplateSwitch = templatesFolder.OptionTemplateSwitch,
        OptionTemplateValue = templatesFolder.OptionTemplateValue,
    }
    
    -- STOP HARDCODING BS LIL BRO
    
    local startTime = os.clock()
    local keyOverlay = kitUI.BottomTools.KeyOverlay
    local PStats = kitUI.BottomTools.PStats
    local timer = kitUI.ReservedContainer.Timer
    
    local timerLabel = timer.TextLabel
    
    local toListen = {}
    local previousStates = {}
    local original = {}
    local keyChildren = keyOverlay:GetDescendants()
    local uiScales = {}
    
    local timerFormat = "%d:%02d:%03d"
    
    local shouldUpdateTimer = SettingsAPI.get("Visual", 1, 4)
    local shouldUpdateKeyOverlay = SettingsAPI.get("Visual", 1, 3)
    
    local mouseDisplay = keyOverlay.Mouse.Display
    local dot = mouseDisplay.Dot
    local hX, hY = mouseDisplay.AbsoluteSize.X / 2, mouseDisplay.AbsoluteSize.Y / 2
    local lDX, lDY = 0, 0
    
    local function darken(c, f)
    	local s = math.clamp(1 - f, 0, 1)
    	return Color3.new(c.R * s, c.G * s, c.B * s)
    end
    
    local function tweenTL(TextL, active)
        local Targets = {
            BackgroundColor3 = active and darken(original[TextL.Id].BackgroundColor3, 0.5) or original[TextL.Id].BackgroundColor3,
            Size = active and original[TextL.Id].Size - UDim2.fromScale(0.025,0.025) or original[TextL.Id].Size,
        }
        
        if SettingsAPI.get("Visual", 2, 1) then
            for prop, val in pairs(Targets) do
                TextL.BackgroundColor3 = Targets.BackgroundColor3
                TextL.Size = Targets.Size
            end
        else
            local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(TextL, tweenInfo, Targets):Play()
        end
    end

    for _, gotChild in ipairs(keyChildren) do
        if gotChild:IsA("TextLabel") then
            if PlayerService.HeldKeys[gotChild.Name] ~= nil
            or PlayerService.Mouse[gotChild.Name] ~= nil
            or gotChild.Name == "Shift" then
                table.insert(toListen, {Label = gotChild, Name = gotChild.Name})
                
                original[gotChild.Id] = {
                    BackgroundColor3 = gotChild.BackgroundColor3,
                    Size = gotChild.Size
                }
            end
        end
    end
    
    for _, uiScale in ipairs(kitUI:GetDescendants()) do
        if uiScale:IsA("UIScale") then
            uiScales[#uiScales + 1] = uiScale
        end
    end
    
    SettingsAPI.Changed.Event:Connect(function(category, gi, oi, value)
        if category == "Visual" and gi == 1 then
            if oi == 1 then
                for i=1, #uiScales do
                    uiScales[i].Scale = value/100
                end
            elseif oi == 2 then
                PStats.Visible = value
            elseif oi == 3 then
                keyOverlay.Visible = value
                shouldUpdateKeyOverlay = value
            elseif oi == 4 then
                timer.Visible = value
                shouldUpdateTimer = value
            end
        end
    end)

    mouseDisplay:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        local s = mouseDisplay.AbsoluteSize
        hX, hY = s.X / 2, s.Y / 2
    end)
    
    currentThread = UpdateService.Register(function(dt, t)
        if shouldUpdateTimer then
            local ms = ((t - startTime) * 1000) // 1
            timerLabel.Text = timerFormat:format(ms // 60000, ms // 1000 % 60, ms % 1000)
        end

        if shouldUpdateKeyOverlay then
            for i=1, #toListen do
                local entry = toListen[i]
                local name = entry.Name
                local label = entry.Label

                local active = PlayerService.HeldKeys[name] == true or PlayerService.Mouse[name] == true 
                    or if name == "Shift" then PlayerService.HeldKeys.LeftShift or PlayerService.HeldKeys.RightShift else false

                if previousStates[label] ~= active then
                    previousStates[label] = active
                    tweenTL(label, active)
                end
            end
            
            local md = PlayerService.Mouse.MouseDelta
            local dx = clamp(md.X, -hX, hX)
            local dy = clamp(md.Y, -hY, hY)
            
            if dx ~= lDX or dy ~= lDY then
                lDX, lDY = dx, dy
                dot.Position = UDim2.new(0.5, dx, 0.5, dy)
            end
        end
    end, -9)
end

function module.GetTemplate(EType, cfg)
    local template = templates[EType]

    if not template then
        error(`Got invalid ui template: {EType}`)
    end

    local newTemp = template:Clone()
    
    repeat task.wait() until newTemp

    if cfg then
        local valueLabel = newTemp:FindFirstChild("Value", true)

        for name, value in pairs(cfg) do
            if name == "Stroke" and type(value) == "table" then
                if valueLabel then
                    local stroke =
                        valueLabel:FindFirstChildOfClass("UIStroke")

                    if stroke then
                        for property, strokeValue in pairs(value) do
                            if isProperty(property, stroke) then
                                stroke[property] = strokeValue
                            end
                        end
                    end
                end

            elseif guiProperties[name] then
                if valueLabel and isProperty(name, valueLabel) then
                    valueLabel[name] = value
                end
            elseif objectProperties[name] then
                if isProperty(name, newTemp) then
                    newTemp[name] = value
                end
            end
        end
    end

    return newTemp
end

return module
