local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local UIService
local PlayerService

local dict = {
	Boolean = {
		["©"] = false,
		["®"] = true,
	},
	Enum = Enum.KeyCode,
}

local constructors = {}

local subButtons = {}
local currentCategory, currentGroup
local lastInteract
local keyListener
local dragConns = {}

local categoryButtons
local subFrame
local content

local templates

local module = {
	_layout = {
		Gameplay = {
		    {
				Name = "General",
				Options = {}
			}
		},
		Visual = {
			{
				Name = "General",
				Options = {
					{ Name = "HUD Scale", Type = "Value", Range = { 25, 200 } },
					{ Name = "Show Performance Stats", Type = "Switch" },
					{ Name = "Show Keyboard Overlay", Type = "Switch" },
					{ Name = "Show Timer", Type = "Switch" },
				},
			},
			{
				Name = "Accessibility",
				Options = {
					{ Name = "Reduce UI Motion", Type = "Switch" },
				},
			},
		},
		Audio = {
			{
				Name = "General",
				Options = {
					{ Name = "Music Volume", Type = "Value", Range = { 0, 200 } },
					{ Name = "SFX Volume", Type = "Value", Range = { 0, 200 } },
					{ Name = "Smooth transitions", Type = "Switch" },
				},
			},
		},
		Keybinds = {
			{ Name = "General", Options = {
				{ Name = "Key Activated Buttons", Type = "Input" },
			}},
			{
				Name = "Tools",
				Options = {
				    { Name = "Toggle Noclip", Type = "Input" },
				    { Name = "Toggle/Activate Heal", Type = "Input" },
					{ Name = "Set Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Return to last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Delete last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Reset noclip speed", Type = "Input" },
<<<<<<< HEAD
=======
									    { Name = "Toggle Noclip", Type = "Input" },
				    { Name = "Toggle/Activate Heal", Type = "Input" },
					{ Name = "Set Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Return to last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Delete last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Reset noclip speed", Type = "Input" },
									    { Name = "Toggle Noclip", Type = "Input" },
				    { Name = "Toggle/Activate Heal", Type = "Input" },
					{ Name = "Set Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Return to last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Delete last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Reset noclip speed", Type = "Input" },
									    { Name = "Toggle Noclip", Type = "Input" },
				    { Name = "Toggle/Activate Heal", Type = "Input" },
					{ Name = "Set Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Return to last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Delete last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Reset noclip speed", Type = "Input" },
									    { Name = "Toggle Noclip", Type = "Input" },
				    { Name = "Toggle/Activate Heal", Type = "Input" },
					{ Name = "Set Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Return to last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Delete last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Reset noclip speed", Type = "Input" },
									    { Name = "Toggle Noclip", Type = "Input" },
				    { Name = "Toggle/Activate Heal", Type = "Input" },
					{ Name = "Set Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Return to last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Delete last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Reset noclip speed", Type = "Input" },
									    { Name = "Toggle Noclip", Type = "Input" },
				    { Name = "Toggle/Activate Heal", Type = "Input" },
					{ Name = "Set Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Return to last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Delete last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Reset noclip speed", Type = "Input" },
									    { Name = "Toggle Noclip", Type = "Input" },
				    { Name = "Toggle/Activate Heal", Type = "Input" },
					{ Name = "Set Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Return to last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Delete last Checkpoint (Alljumper)", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Increase noclip speed", Type = "Input" },
					{ Name = "Reset noclip speed", Type = "Input" },
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
				},
			},
		},
		Tools = {
			{ Name = "Alljump", Options = {
				{ Name = "Enabled", Type = "Switch" },
				{ Name = "Show Indicators", Type = "Switch" },
				{ Name = "Center Indicators to Torso", Type = "Switch" },
				{ Name = "Save Orientation", Type = "Switch" },
				{ Name = "Save Velocity", Type = "Switch" },
				{ Name = "Default to SpawnLocation", Type = "Switch" },
			}},
			{ Name = "Noclip", Options = {
				{ Name = "Enabled", Type = "Switch" },
				{ Name = "Dafault Noclip Speed", Type = "Value", Range = {1, 100}},
				{ Name = "Noclip Speed Increment", Type = "Value", Range = {1, 25}},
				{ Name = "Use Velocity Fix", Type = "Switch" },
				{ Name = "Use Animation Fix", Type = "Switch" },
			}},
			{ Name = "Heal", Options = {
				{ Name = "Enabled", Type = "Switch" },
				{ Name = "Heal Amount", Type = "Value", Range = {1, 100}},
			}},
		}
	},
	_dat = {
		["Gameplay"] = {},
		["Visual"] = {
			{ 100, "©", "©", "®" },
			{ "©" },
		},
		["Audio"] = {
			{ 100, 100, "®" },
		},
		["Keybinds"] = {
			{ "E" },
			{ "One", "Two", "F", "R", "V", "M", "N", "B", "C" },
		},
		["Tools"] = {
		    {"®", "®", "®", "®", "®", "®"},
		    {"®", 10, 5, "®", "©"},
		    {"®", 100},
		}
	},
	Packages = {
		UIService = false,
		PlayerService = false,
	},
}

local function returnValue(value)
	if typeof(value) == "string" then
		local booleanValue = dict.Boolean[value]

		if booleanValue ~= nil then
			return booleanValue
		end

		return dict.Enum[value]
	end

	return value
end

local function writeValue(dat, category, tablei, i)
	if dat == nil then
		error("Got nil data when writing setting value")
	end

	local formatted = dat

	if typeof(dat) == "boolean" then
		formatted = dat and "®" or "©"
	end

	local categoryData = module._dat[category]
	local groupData = categoryData and categoryData[tablei]

	if not groupData then
		error(("Invalid settings path: %s[%s]"):format(tostring(category), tostring(tablei)))
	end

	groupData[i] = formatted
end

local function isSame(path, category, gi, oi)
	return path[1] == category and path[2] == gi and path[3] == oi
end

local function clearDupeInputs(path, key)
	for category, groups in module._layout do
		for gi, group in groups do
			for oi, opt in group.Options do
				if
					opt.Type == "Input"
					and not isSame(path, category, gi, oi)
					and module.get(category, gi, oi) == key
				then
					module.set(category, gi, oi, Enum.KeyCode.Unknown)
				end
			end
		end
	end
end

local function clearOptions()
	if keyListener then
		keyListener:Disconnect()
		keyListener = nil
	end
	for _, c in dragConns do
		c:Disconnect()
	end
	table.clear(dragConns)
	for _, child in content:GetChildren() do
		if not child:IsA("UIListLayout") then
			child:Destroy()
		end
	end
end

local function playInteractSound(cfg)
    local newInteractSound = UIService.KitUI.Sounds.InteractSound:Clone()
    newInteractSound.Parent = game.SoundService
    
    newInteractSound.Ended:Once(function()
        newInteractSound:Destroy()
    end)
    
    if typeof(cfg) == "table" then
        for name, value in pairs(cfg) do
            newInteractSound[name] = value
        end
    end
    
    newInteractSound:Play()
<<<<<<< HEAD
=======
    print("i am sounding")
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
end

local function selectGroup(category, groupIndex, overrideChecks)
    if currentGroup == groupIndex and lastInteract == currentCategory and not overrideChecks then 
        return
    end
    
    lastInteract = category
	currentGroup = groupIndex
	clearOptions()
	for i, btn in subButtons do
		btn.BackgroundColor3 = (i == groupIndex) and Color3.fromRGB(234, 234, 234)
			or Color3.fromRGB(163.2, 163.2, 165.75)
		btn.Position = (i == groupIndex) and UDim2.new(btn.Position.X.Scale, 1, 1, 1)
			or UDim2.new(btn.Position.X.Scale, 1, 1, 0)
		btn.Size = (i == groupIndex) and UDim2.new(0.25, -2, 1, 1) or UDim2.new(0.25, -2, 1, -2)
	end

	local group = module._layout[category][groupIndex]
	if not group then
		return
	end

	for optionIndex, opt in group.Options do
		local template = templates("OptionTemplate" .. opt.Type)
		
		if template then
			template.Name = opt.Name
			template.LayoutOrder = optionIndex
			template.Title.Text = opt.Name
			template.Parent = content
			constructors[opt.Type](template, opt, { category, groupIndex, optionIndex })
		else
			warn("No template for option type:", opt.Type)
		end
	end
end

local function selectCategory(category)
    if currentCategory == category then return end
	currentCategory = category
	local groups = module._layout[category]

	for i, btn in subButtons do
		local group = groups[i]
		btn.Visible = group ~= nil
		if group then
			btn.Text = group.Name
		end
	end

	if groups[1] then
		selectGroup(category, 1)
	else
		currentGroup = nil
		clearOptions()
	end
end

local function refreshCurrent()
    if currentCategory and currentGroup then
        selectGroup(currentCategory, currentGroup, true)
    end
end

function constructors.Switch(row, opt, path)
    local isOn = module.get(unpack(path)) == true
    
	local toggle = row.Interact.Toggle
	local indicator = row.Interact.Indicator
	
	local function render()
		isOn = module.get(unpack(path)) == true
		
		if module.get("Visual", 2, 1) then
		    indicator.Position = isOn and UDim2.fromScale(0.75,0.5) or UDim2.fromScale(0,0.5)
		    row.Interact.BackgroundColor3 = isOn and Color3.fromRGB(7, 221, 39) or Color3.fromRGB(225, 4, 4)
    	    row.Interact.UIStroke.Color = isOn and Color3.fromRGB(16, 94, 2) or Color3.fromRGB(113, 0, 0)
	    else
    	    local tween1 = TweenService:Create(indicator, TweenInfo.new(0.2), {Position = isOn and UDim2.fromScale(0.75,0.5) or UDim2.fromScale(0,0.5)})
    	    local tween2 = TweenService:Create(row.Interact, TweenInfo.new(0.2), {BackgroundColor3 = isOn and Color3.fromRGB(7, 221, 39) or Color3.fromRGB(225, 4, 4)})
    	    local tween3 = TweenService:Create(row.Interact.UIStroke, TweenInfo.new(0.2), {Color = isOn and Color3.fromRGB(16, 94, 2) or Color3.fromRGB(113, 0, 0)})
		
    		tween3:Play()
    		tween2:Play()
    		tween1:Play()
		end
	end
	
	toggle.Activated:Connect(function()
	    playInteractSound()
	    
		module.set(path[1], path[2], path[3], not module.get(unpack(path)))
		render()
	end)
	
	render()
end

function constructors.Value(row, opt, path)
	local bar = row.Interact.Bar
	local fill, handle = bar.Fill, bar.Draggable
	local label = row.Interact.Value
	local min = opt.Range and opt.Range[1] or 0
	local max = opt.Range and opt.Range[2] or 100
	
	local function render(v)
		local a = (v - min) / (max - min)
		fill.Size = UDim2.new(a, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
		handle.Position = UDim2.new(a, 0, handle.Position.Y.Scale, handle.Position.Y.Offset)
		label.Text = tostring(v)
	end

	local function getValue()
		return math.clamp(module.get(unpack(path)) or min, min, max)
	end

	render(getValue())

	handle.MouseButton1Down:Connect(function()
		local startX = UserInputService:GetMouseLocation().X
		local startAlpha = (getValue() - min) / (max - min)
		
		local move, finish
		local lastp = 0
		move = UserInputService.InputChanged:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseMovement
				or i.UserInputType == Enum.UserInputType.Touch then
				local dx = UserInputService:GetMouseLocation().X - startX
				local a = math.clamp(startAlpha + dx / bar.AbsoluteSize.X, 0, 1)
				local v = math.round(min + a * (max - min))
				render(v)
				module.set(path[1], path[2], path[3], v)
				
				if math.abs(a - lastp) > 0.05 then
				    lastp = a
				    playInteractSound({PlaybackSpeed = math.clamp(a + 0.5, 0.5, 2)})
				end
			end
		end)
		
		finish = UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1
				or i.UserInputType == Enum.UserInputType.Touch then
				move:Disconnect()
				finish:Disconnect()
			end
		end)
		
		table.insert(dragConns, move)
		table.insert(dragConns, finish)
	end)
end

function constructors.Input(row, opt, path)
	local button = row.Interact.Key
	local function render()
		local key = module.get(unpack(path))
		button.Text = (key and key ~= Enum.KeyCode.Unknown) and key.Name or "None"
	end

	button.Activated:Connect(function() 
	    playInteractSound() 
	    
		if keyListener then
			keyListener:Disconnect()
		end
		button.Text = "..."
		keyListener = UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			keyListener:Disconnect()
			keyListener = nil

			if input.KeyCode ~= Enum.KeyCode.Escape then
				if not opt.CannotOverride then
					clearDupeInputs(path, input.KeyCode)
				end
				module.set(path[1], path[2], path[3], input.KeyCode)
				button.Text = tostring(input.KeyCode.Name)
			end
		end)
	end)
	render()
end

function module.execute()
	UIService = module.Packages.UIService
	PlayerService = module.Packages.PlayerService

	local PlayerGui = PlayerService.PlayerGui
	local SettingsFrame = PlayerGui._rokGuiMain.SettingsFrame

	local Content = SettingsFrame.Content

	module.Changed = Instance.new("BindableEvent")

	categoryButtons = SettingsFrame.Catagories.Buttons
	subFrame = Content.Subcatagories
	content = Content.MainContent.Content

	templates = UIService.GetTemplate

	subButtons = {}
	for _, child in subFrame:GetChildren() do
		if child:IsA("TextButton") then
			table.insert(subButtons, child)
		end
	end

	table.sort(subButtons, function(a, b)
		return a.Name < b.Name
	end)

	for _, btn in categoryButtons:GetChildren() do
		if btn:IsA("TextButton") then
			btn.Activated:Connect(function()
				selectCategory(btn.Name)
				
				playInteractSound()
			end)
		end
	end

	for i, btn in subButtons do
		btn.Activated:Connect(function()
			if currentCategory then
				selectGroup(currentCategory, i)
			end
			
			playInteractSound()
		end)
	end

	selectCategory("Visual")
	
	PlayerGui._rokGuiMain.SideButtons.Settings.Activated:Connect(function()
	    SettingsFrame.Visible = not SettingsFrame.Visible
	    
	    playInteractSound()
	end)
end

function module.get(category, gi, oi)
	local group = module._dat[category] and module._dat[category][gi]
	return group and returnValue(group[oi])
end

function module.set(category, gi, oi, value)
	writeValue(value, category, gi, oi)
	module.Changed:Fire(category, gi, oi, value)
end

return module
