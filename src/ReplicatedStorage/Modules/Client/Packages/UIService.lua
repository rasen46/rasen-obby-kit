local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local PlayerService
<<<<<<< HEAD
local UpdateService
local SettingsAPI
local kitUI

local currentThread

=======
local SettingsAPI
local kitUI

>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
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

local function format(t)
    local minutes = math.floor(t / 60)
    local seconds = math.floor(t % 60)
    local milliseconds = math.floor((t % 1) * 1000)
    
    return string.format("%d:%02d:%03d", minutes, seconds, milliseconds)
end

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
<<<<<<< HEAD
        UpdateService = false,
=======
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
    },
    KitUI = false
}

local templates = {}

function module.Init()
    PlayerService = module.Packages.PlayerService
    SettingsAPI = module.Packages.SettingsAPI
<<<<<<< HEAD
    UpdateService = module.Packages.UpdateService
end

function module.execute()
    if currentThread then
        currentThread:Disconnect()
    end
    
=======
end

function module.execute()
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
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
    
    local toListen = {}
    local previousStates = {}
    local original = {}
    local keyChildren = keyOverlay:GetDescendants()
    local uiScales = {}

    for _, gotChild in ipairs(keyChildren) do
        if gotChild:IsA("TextLabel") then
            if PlayerService.HeldKeys[gotChild.Name] ~= nil
            or PlayerService.Mouse[gotChild.Name] ~= nil
            or gotChild.Name == "Shift" then
                table.insert(toListen, gotChild)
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
                TextL.BackgroundColor3 = active and darken(original[TextL.Id].BackgroundColor3, 0.5) or original[TextL.Id].BackgroundColor3
                TextL.Size = original[TextL.Id].Size
            end
        else
            local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(TextL, tweenInfo, Targets):Play()
        end
    end
    
<<<<<<< HEAD
    currentThread = UpdateService.Register(function()
=======
    RunService.RenderStepped:Connect(function()
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
        if timer.Visible then
            timer.TextLabel.Text = format(os.clock() - startTime)
        end

        if keyOverlay.Visible then
            for _, TextL in ipairs(toListen) do
                local name = TextL.Name

                local active = PlayerService.HeldKeys[name] == true or PlayerService.Mouse[name] == true 
                    or if name == "Shift" then PlayerService.HeldKeys.LeftShift or PlayerService.HeldKeys.RightShift else false

                if previousStates[TextL] ~= active then
                    previousStates[TextL] = active
                    tweenTL(TextL, active)
                end
            end
            local mDelta = PlayerService.Mouse.MouseDelta
            keyOverlay.Mouse.Display.Dot.Position = UDim2.new(
                0.5,
                math.clamp(mDelta.X, -keyOverlay.Mouse.Display.AbsoluteSize.X/2, keyOverlay.Mouse.Display.AbsoluteSize.X/2), 
                0.5, 
                math.clamp(mDelta.Y,-keyOverlay.Mouse.Display.AbsoluteSize.Y/2, keyOverlay.Mouse.Display.AbsoluteSize.Y/2)
            )
        end
        
        local v1, v2, v3, v4 = SettingsAPI.get("Visual", 1, 1)/100, SettingsAPI.get("Visual", 1, 2), SettingsAPI.get("Visual", 1, 3), SettingsAPI.get("Visual", 1, 4)
        if v1 ~= uiScales[1].Scale then
            for i=1, #uiScales do
                uiScales[i].Scale = v1
            end
        end
        
        if v2 ~= PStats.Visible then
            PStats.Visible = v2
        end
        
        if v3 ~= keyOverlay.Visible then
            keyOverlay.Visible = v3
        end
        
        if v4 ~= timer.Visible then
            timer.Visible = v4
        end
    end)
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
