local ObbyAPI
local UpdateService
local TweeningService
local TimerService
local UIService
local PlayerService

local defaults = {
    Duration = 1,
    
    ActivateOnPlayer = true,
	ActivateOnPart = true,
	ActivateOnClick = false,
	ActivateOnKey = false,
	
	ActivateOnKeyDistance = 10,
    
	Tweens = {
		Duration = 0.2,
		EasingDirection = "out",
		EasingExponent = 2,
		Settings = {
			ApplyNonFloatsNow = false,
		}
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

	local function merge(base, override)
		local out = table.clone(base)
		for k, v in pairs(override or {}) do
			out[k] = v
		end

		return out
	end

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
		TweeningService = false,
		TimerService = false,
		UIService = false,
		PlayerService = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	TweeningService = module.Packages.TweeningService
	TimerService = module.Packages.TimerService
	UIService = module.Packages.UIService
	PlayerService = module.Packages.PlayerService
end

function module:Execute(obby, part, data)
	if not data then
		error(`Got 'nil' for data for {part.Name}`)
	end

	local packagedData = ObbyAPI:WriteToMem(obby, "Button", part.Id, {
		Duration = def(data.Duration, defaults.Duration),
		
	    ActivateOnPlayer = def(data.ActivateOnPlayer, defaults.ActivateOnPlayer),
		ActivateOnPart = def(data.ActivateOnPart, defaults.ActivateOnPart),
		ActivateOnClick = def(data.ActivateOnClick, defaults.ActivateOnClick),
		ActivateOnKey = def(data.ActivateOnKey, defaults.ActivateOnKey),
		
		ActivateOnKeyDistance = def(data.ActivateOnKeyDistance, defaults.ActivateOnKeyDistance),

		TweenIn = setupTween(data.TweenIn, data.Tween),
		TweenOut = setupTween(data.TweenOut, data.Tween),

		Tweens = data.Tweens,

		ScreenGui = setupGui(data.ScreenGui, 1, part),
		SurfaceGui = setupGui(data.SurfaceGui, 2, part),
		BillboardGui = setupGui(data.BillboardGui, 3, part),

		TargetParts = {},
		OriginalProperties = {},

		OnActivate = data.OnActivate,
		OnDeactivate = data.OnDeactivate,

		TimerThread = false,

		Active = false,
		Destroyed = false,
	})
	
	for targetPart, config in pairs(data.TargetParts or {}) do
		packagedData.TargetParts[targetPart] = config
		packagedData.OriginalProperties[targetPart] = {}

		for property in pairs(config) do
			packagedData.OriginalProperties[targetPart][property] = targetPart[property]
		end
	end
	
	local tID, cID, kID
	tID = ObbyAPI:InitConnection(obby, part, "Touched", function(hit)
		if packagedData.Active or packagedData.Destroyed then
			return
		end
		
		if packagedData.Destroyed then
		    ObbyAPI:DisconnectConnection(obby, part.Id, tID)
		    return 
		end
		
		local partModel = hit:FindFirstAncestorOfClass("Model")
		
		if packagedData.ActivateOnPlayer then
	        if (partModel and partModel.Id) ~= PlayerService.Character.Id and not packagedData.ActivateOnPart then
	            return 
	        end
	    elseif packagedData.ActivateOnPart then
	        if (partModel and partModel.Id) == PlayerService.Character.Id and not packagedData.ActivateOnPlayer then
	            return
	        end
	    end

		self:Activate(obby, part, packagedData)
	end)

	local connection = UpdateService.Register(function(dt, now)
		if not (packagedData.Active or packagedData.PropertyTweens) then
			return
		end

		if not part or not part.Parent then
		    packagedData.Destroyed = true
		    ObbyAPI:DisconnectConnection(obby, part.Id, tID)
		    return
	    end
	
	    packagedData.PropertyTweens = updateTweens(packagedData.PropertyTweens, now)

        if packagedData.TimerThread and not packagedData.TimerThread(now, false) then
            packagedData.TimerThread = false
        end

        if packagedData.Duration ~= 0 and packagedData.ActivateTime and now - packagedData.ActivateTime >= packagedData.Duration then
            self:Deactivate(obby, part, packagedData)
        end
    end)
    
	return connection
end

function module:Activate(obby, part, data)
	if data.Active or data.Destroyed then
		return
	end

	data.Active = true
	data.ActivateTime = os.clock()

	startTargetTweens(data, false)
	data.TimerThread = executeGuis(data, data.ActivateTime)

	if data.OnActivate then
		data.OnActivate(obby, part, data)
	end
end

function module:Deactivate(obby, part, data)
	if not data.Active or data.Destroyed then
		return
	end

	data.Active = false
	data.ActivateTime = nil

	startTargetTweens(data, true)

	if data.OnDeactivate then
		data.OnDeactivate(obby, part, data)
	end
end

return module
