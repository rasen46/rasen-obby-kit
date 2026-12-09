local ObbyAPI
local UpdateService
local PlayerService

local defaults = {
    Duration = 0,
    
    ActivateOnPlayer = true,
	ActivateOnPart = true,
	ActivateOnClick = false,
	ActivateOnKey = false,
    
    TargetProperties = {
        Size = Vector3.new(4,4,4), 
        Color = Color3.fromRGB(255, 255, 255),
        Material = Enum.Material.Smooth,
        Shape = Enum.PartType.Block,
        Truss = false,
        CanCollide = true,
        CanTouch = true,
        CanQuery = true,
        CastShadow = true,
        Anchored = false, 
    },
    
    ShowOnionskin = true,
    OnionskinProperties = {
        Transparency = 0.5,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
        Anchored = true,
    },
    
    Tweens = {
        Duration = 0.5,
        EasingDirection = "out",
        EasingExponent = 2
    },

    Timers = {
		Containers = {
			Frame = {
				Size = UDim2.fromScale(0.1, 1),
				Position = UDim2.new(0, 0, 0, 0),
				AnchorPoint = Vector2.zero,

				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
			},
			SurfaceGui = {
				MaxDistance = 0,
				AlwaysOnTop = false,
				Face = Enum.NormalId.Top,
				SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, 
				PixelsPerStud = 50,
			},
			BillboardGui = {
				Size = UDim2.new(0, 100, 0, 100),
				StudsOffset = Vector3.zero,
				AlwaysOnTop = true,
				MaxDistance = 0,
			},
		},
		ContainerTweens = {
			Frame = {
				TweenIn = {
					Duration = 0.2,
					EasingStyle = 2,
					EasingDirection = "out",
					Properties = { Size = UDim2.fromScale(0, 0) },
				},
				TweenOut = {
					Duration = 0.2,
					EasingStyle = 2,
					EasingDirection = "in",
					Properties = { Size = UDim2.fromScale(0, 0) },
				},
			},
			SurfaceGui = {
				TweenIn = { Duration = 0.2, Properties = {} },
				TweenOut = { Duration = 0.2, Properties = {} },
			},
			BillboardGui = {
				TweenIn = {
					Duration = 0.2,
					EasingStyle = 2,
					EasingDirection = "out",
					Properties = { Size = UDim2.fromScale(0, 0) },
				},
				TweenOut = {
					Duration = 0.2,
					EasingStyle = 2,
					EasingDirection = "in",
					Properties = { Size = UDim2.fromScale(0, 0) },
				},
			},
		},
		Text = {
			Text = {
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),

				BackgroundTransparency = 1,
				BackgroundColor3 = Color3.new(1, 1, 1),

				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 14,
				TextTransparency = 0,
				TextScaled = true,
				TextWrapped = false,

				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Font = Enum.Font.Roboto,
			},

			Stroke = {
				Color = Color3.new(0, 0, 0),
				Thickness = 2.5,
				Transparency = 0,
			},

			TweenIn = {
				Duration = 0.2,
				EasingStyle = 2,
				EasingDirection = "out",

				Properties = {
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0, 0),
					TextTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),

					Stroke = {
						Transparency = 1,
						Thickness = 2.5,
					},
				},
			},

			TweenOut = {
				Duration = 0.2,
				EasingStyle = 2,
				EasingDirection = "in",

				Properties = {
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0, 0),
					TextTransparency = 1,
					AnchorPoint = Vector2.new(0.5, 0.5),

					Stroke = {
						Transparency = 1,
						Thickness = 2.5,
					},
				},
			},
		},
	},
}

local function def(value, fallback)
	if value == nil then
		return fallback
	end

	return value
end

local function merge(ref, override)
	local result = table.clone(ref)
	for i, v in pairs(override or {}) do
		result[i] = v
	end

	return result
end

local function setupTween(settings, shared, fallback)
	settings = settings or {}
	shared = shared or {}
	fallback = fallback or {}

	return {
		Duration = def(settings.Duration, def(shared.Duration, def(fallback.Duration, defaults.Tweens.Duration))),
		EasingDirection = def(
			settings.EasingDirection,
			def(shared.EasingDirection, def(fallback.EasingDirection, defaults.Tweens.EasingDirection))
		),
		EasingExponent = def(settings.EasingExponent, def(shared.EasingExponent, defaults.Tweens.EasingExponent)),
		EasingStyle = def(settings.EasingStyle, fallback.EasingStyle),
	}
end

local function setupGui(cfg, EType, part)
	if not cfg then
		return nil
	end

	local containerClass = ({
		[1] = "Frame",
		[2] = "SurfaceGui",
		[3] = "BillboardGui",
	})[EType]

	if not containerClass then
		error(`Invalid EType in setupGui: {EType}`)
	end

	if EType ~= 1 and not part then
		error(`setupGui requires a part for EType {EType}`)
	end

	local textDefaults = defaults.Timers.Text
	local containerDefaults = defaults.Timers.Containers[containerClass]

	local containerTweens = defaults.Timers.ContainerTweens[containerClass] or {}
    local userContainer = cfg.Container or {}

    local container = Instance.new(containerClass)

    for prop, value in pairs(containerDefaults) do
	   container[prop] = def(cfg[prop], value)
    end

    local timerConfig = {
	   Rounding = def(cfg.Rounding, 2),
	   Text = merge(textDefaults.Text, cfg.Text),
	   Stroke = merge(textDefaults.Stroke, cfg.Stroke),
	   TweenIn = merge(textDefaults.TweenIn, cfg.TweenIn),
	   TweenOut = merge(textDefaults.TweenOut, cfg.TweenOut),

	   Container = container,
	   ContainerTweenIn = merge(containerTweens.TweenIn or {}, userContainer.TweenIn),
	   ContainerTweenOut = merge(containerTweens.TweenOut or {}, userContainer.TweenOut),
    }

	local newTimer = TimerService.newTimer(timerConfig)
	local newTimerInst = newTimer.Instance

	if EType == 1 then
		container.Visible = false
		container.Parent = UIService.KitUI.TopUIContainer
	else
		container.Parent = part
	end

	newTimerInst.Parent = container

	return {
		Timer = newTimer,
		Container = container,
	}
end

local function executeGuis(data, now)
	local timers = {}

	for _, name in ipairs({
		"ScreenGui",
		"SurfaceGui",
		"BillboardGui",
	}) do
		local gui = data[name]

		if gui and gui.Timer then
			local timer = gui.Timer

			timer:Activate(now, data.Duration)
			timers[#timers + 1] = timer

			if gui.Container and gui.Container:IsA("Frame") then
				gui.Container.Visible = true
			end
		end
	end

	return function(updateNow)
		for i = #timers, 1, -1 do
			local timer = timers[i]

			if not timer or type(timer.Thread) ~= "function" then
				table.remove(timers, i)
				continue
			end

			if not timer:Thread(updateNow) then
				table.remove(timers, i)
			end
		end

		return #timers > 0
	end
end

local function createPropertyTween(from, target, settings, now)
	settings = settings or {}

	local duration = settings.Duration or 1
	local exponent = settings.EasingExponent or 1
	local direction = settings.EasingDirection or "out"

	return {
		From = from,
		Target = target,

		Duration = duration,
		Ease = TweeningService.makeEase(direction, exponent),

		StartTime = now,
	}
end

local function startTargetTweens(data, restoring)
	local now = os.clock()
	local tweens = {}

	for targetPart, properties in pairs(data.TargetParts) do
		if targetPart.Parent then
			local originals = data.OriginalProperties[targetPart]

			for property, targetValue in pairs(properties) do
				local destination = if restoring then originals[property] else targetValue

				if destination ~= nil then
					local current = targetPart[property]
					local settings = restoring and data.TweenOut or data.TweenIn

					if data.Tweens and data.Tweens[property] then
						settings = data.Tweens[property]
					end

					tweens[#tweens + 1] = {
						Part = targetPart,
						Property = property,

						State = createPropertyTween(current, destination, settings, now),
					}
				end
			end
		end
	end

	data.PropertyTweens = tweens
end

local function updateTweens(tweens, now)
	if not tweens then
		return nil
	end

	for i = #tweens, 1, -1 do
		local tween = tweens[i]
		local instance = tween.Part
		local state = tween.State

		if not instance.Parent then
			table.remove(tweens, i)
			continue
		end

		local alpha = if state.Duration <= 0 then 1 else math.clamp((now - state.StartTime) / state.Duration, 0, 1)

		if alpha >= 1 then
			instance[tween.Property] = state.Target
			table.remove(tweens, i)
			continue
		end

		local valueType = typeof(state.From)

		if valueType ~= "boolean" and valueType ~= "string" and valueType ~= "EnumItem" then
			local value = TweeningService.lerp(state.From, state.Target, state.Ease(alpha))

			if value ~= nil then
				instance[tween.Property] = value
			end
		end
	end

	return if #tweens > 0 then tweens else nil
end

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		PlayerService = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	PlayerService = module.Packages.PlayerService
end

function module:Activate(cfg)
    self:Deactivate(cfg)
    
    local newPart = Instance.new("Part")
    
    for propName, value in pairs(cfg.TargetProperties) do
        newPart[propName] = value
    end
    
    newPart.Position = cfg.TargetPosition.Position
    newPart.Parent = workspace
    cfg.CurrentInstance = newPart
end

function module:Deactivate(cfg)
    if cfg.CurrentInstance and cfg.CurrentInstance:IsA("Part") then
        cfg.CurrentInstance:Destroy()
        cfg.CurrentInstance = false
    end
end

function module:Execute(obby, part, data)
	if not data then
		error("Got 'nil' for data for " .. part.Name)
	end
	
	local packagedData = ObbyAPI:WriteToMem(obby, "Spawners", part.Id, {
	    ActivateOnPlayer = def(data.ActivateOnPlayer, true),
		ActivateOnPart = def(data.ActivateOnPart, true),
		ActivateOnClick = def(data.ActivateOnClick, false),
		ActivateOnKey = def(data.ActivateOnKey, false),
		
	    TargetPosition = data.TargetPosition or part,
	    TargetProperties = data.TargetProperties or defaults.TargetProperties,
	    Duration = data.Duration or defaults.Duration,
	    
	    ShowOnionskin = def(data.ShowOnionskin, true),
	    OnionskinProperties = def(data.OnionskinProperties, defaults.OnionskinProperties),
	    
		TweenIn = setupTween(data.TweenIn, data.Tween),
		TweenOut = setupTween(data.TweenOut, data.Tween),
		
		CurrentInstance = false,
		
		Tweens = {}
	})
	
	local connection, tID, teID, kID
	local lastHit

	tID = ObbyAPI:InitConnection(obby, part, "Touched", function(hit)
		const hPar = hit:FindFirstAncestorOfClass("Model")
		if packagedData.ActivateOnPlayer and (hPar and hPar.Id) == PlayerService.Character.Id then
			lasthit = hit
			self:Activate(packagedData)
		elseif packagedData.ActivateOnPart then
			if not packagedData.ActivateOnPlayer or (hPar and hPar.Id) ~= PlayerService.Character.Id then
				lasthit = hit
				self:Activate(packagedData)
			end
		end
	end)

	teId = ObbyAPI:InitConnection(obby, part, "TouchEnded", function(hit) 
		if hit == lastHit then
			self:Deactivate(packagedData)
		end
	end)
	
	connection = UpdateService.Register(function(dt)
		if not part then
			return
		end
		
	end)
	
	if packagedData.ShowOnionskin then
	    local newPart = Instance.new("Part")
	    
	    local partProps = merge(packagedData.TargetProperties, packagedData.OnionskinProperties)
	    
        for propName, value in pairs(partProps) do
            newPart[propName] = value
        end
        
        newPart.CFrame = packagedData.TargetPosition.CFrame
        newPart.Parent = workspace
	end

	return connection, tID, teID
end

return module
