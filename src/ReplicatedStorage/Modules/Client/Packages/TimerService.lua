local TweenService = game:GetService("TweenService")
local UIService
local Constructors
local def
local merge

local dictionary = {
	EasingStyle = {
		[-5] = Enum.EasingStyle.Bounce,
		[-4] = Enum.EasingStyle.Elastic,
		[-3] = Enum.EasingStyle.Back,
		[-2] = Enum.EasingStyle.Circular,
		[-1] = Enum.EasingStyle.Exponential,
		[0] = Enum.EasingStyle.Sine,
		[1] = Enum.EasingStyle.Linear,
		[2] = Enum.EasingStyle.Quad,
		[3] = Enum.EasingStyle.Cubic,
		[4] = Enum.EasingStyle.Quart,
		[5] = Enum.EasingStyle.Quint,
	},

	EasingDirection = {
		["in"] = Enum.EasingDirection.In,
		["out"] = Enum.EasingDirection.Out,
		["inout"] = Enum.EasingDirection.InOut,
	},
}

local tweenableTextProperties = {
	Position = true,
	Size = true,
	AnchorPoint = true,
	BackgroundTransparency = true,
	BackgroundColor3 = true,
	TextColor3 = true,
	TextSize = true,
	TextTransparency = true,
}

local tweenableStrokeProperties = {
	Color = true,
	Thickness = true,
	Transparency = true,
}

local tweenableContainerProperties = {
	Size = true,
	Position = true,
	AnchorPoint = true,
	BackgroundTransparency = true,
	BackgroundColor3 = true,
	StudsOffset = true,
	Brightness = true,
	CanvasSize = true,
}

local defaults = {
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
				AlwaysOnTop = false,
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

local module = {
	Packages = {
		UIService = false,
		Constructors = false,
	},
}

function module.Init()
	UIService = module.Packages.UIService
	Constructors = module.Packages.Constructors

	def = Constructors.def
	merge = Constructors.merge
end

function module.setupGui(cfg, EType, part, containerOverrides)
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
	local overrides = containerOverrides and containerOverrides[containerClass]

	local containerTweens = defaults.Timers.ContainerTweens[containerClass] or {}
    local userContainer = cfg.Container or {}

    local container = Instance.new(containerClass)

    for prop, value in pairs(containerDefaults) do
	   container[prop] = def(cfg[prop], def(overrides and overrides[prop], value))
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

	local newTimer = module.newTimer(timerConfig)
	local newTimerInst = newTimer.Instance

	if EType == 1 then
		container.Visible = false
		container.Parent = UIService.KitUI.ReservedContainer.TopUIContainer
	else
		container.Parent = part
	end

	newTimerInst.Parent = container

	return {
		Timer = newTimer,
		Container = container,
	}
end

function module.executeGuis(data, now)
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

local function getTweenInfo(settings)
	settings = settings or {}

	local style = settings.EasingStyle or 2
	local direction = string.lower(settings.EasingDirection or "out")

	return TweenInfo.new(
		math.max(settings.Duration or 0.2, 0),
		dictionary.EasingStyle[style] or Enum.EasingStyle.Quad,
		dictionary.EasingDirection[direction] or Enum.EasingDirection.Out
	)
end

local function filterProperties(properties, allowed)
	local filtered = {}

	for property, value in pairs(properties or {}) do
		if allowed[property] then
			filtered[property] = value
		end
	end

	return filtered
end

local function createTween(instance, settings, properties)
	if not instance or not next(properties) then
		return nil
	end

	return TweenService:Create(instance, getTweenInfo(settings), properties)
end

local function splitProperties(properties)
	local labelProperties = {}
	local strokeProperties = {}

	for property, value in pairs(properties or {}) do
		if property == "Stroke" and type(value) == "table" then
			for strokeProperty, strokeValue in pairs(value) do
				if tweenableStrokeProperties[strokeProperty] then
					strokeProperties[strokeProperty] = strokeValue
				end
			end
		elseif tweenableTextProperties[property] then
			labelProperties[property] = value
		end
	end

	return labelProperties, strokeProperties
end

function module.newTimer(cfg)
	cfg = cfg or {}

	local timer = UIService.GetTemplate("Text")
	timer.Visible = false

	local stroke = timer:FindFirstChildOfClass("UIStroke")

	local textProperties = table.clone(cfg.Text or {})
	local rounding = textProperties.Rounding
	textProperties.Rounding = nil

	local strokeProperties = cfg.Stroke or {}

	local tweenIn = cfg.TweenIn or {}
	local tweenOut = cfg.TweenOut or {}

	local inLabelProperties, inStrokeProperties = splitProperties(tweenIn.Properties)
	local outLabelProperties, outStrokeProperties = splitProperties(tweenOut.Properties)

	local textGoals = {}
	for property, value in pairs(textProperties) do
		if tweenableTextProperties[property] then
			textGoals[property] = value
		else
			timer[property] = value
		end
	end

	local strokeGoals = {}
	if stroke then
		for property, value in pairs(strokeProperties) do
			if tweenableStrokeProperties[property] then
				strokeGoals[property] = value
			else
				stroke[property] = value
			end
		end
	end

	for property, value in pairs(inLabelProperties) do
		timer[property] = value
	end

	if stroke then
		for property, value in pairs(inStrokeProperties) do
			stroke[property] = value
		end
	end

	local tweenInInfo = getTweenInfo(tweenIn)
	local tweenOutInfo = getTweenInfo(tweenOut)

	local strokeTweenIn
	local strokeTweenOut

	local onActivateTween = createTween(timer, tweenIn, textGoals)
	local onDeactivateTween = createTween(timer, tweenOut, outLabelProperties)
	
	local strokeTweenIn = createTween(stroke, tweenIn, strokeGoals)
	local strokeTweenOut = createTween(stroke, tweenOut, outStrokeProperties)

	local container = cfg.Container
	local containerIn = filterProperties((cfg.ContainerTweenIn or {}).Properties, tweenableContainerProperties)
	local containerOut = filterProperties((cfg.ContainerTweenOut or {}).Properties, tweenableContainerProperties)

	local containerBaseline = {}
	local containerTweenIn
	local containerTweenOut

	if container then
		for property in pairs(containerIn) do
			containerBaseline[property] = container[property]
		end
		for property in pairs(containerOut) do
			containerBaseline[property] = container[property]
		end

		containerTweenIn = TweenService:Create(container, getTweenInfo(cfg.ContainerTweenIn), containerBaseline)
		containerTweenOut = TweenService:Create(container, getTweenInfo(cfg.ContainerTweenOut), containerOut)
		for property, value in pairs(containerIn) do
			container[property] = value
		end
	end

	local newTimer = {
		Instance = timer,
		Rounding = cfg.Rounding or 2,
		ActivateTime = 0,
		Duration = 0,
		EndTime = 0,
		Active = false,
	}

	function newTimer:Activate(now, duration)
		onActivateTween:Cancel()
		onDeactivateTween:Cancel()

		if strokeTweenIn then
			strokeTweenIn:Cancel()
			strokeTweenOut:Cancel()
		end

		if containerTweenIn then
			containerTweenIn:Cancel()
			containerTweenOut:Cancel()

			for property, value in pairs(containerBaseline) do
				container[property] = value
			end
			for property, value in pairs(containerIn) do
				container[property] = value
			end

			if container:IsA("GuiObject") then
				container.Visible = true
			end
		end

		self.ActivateTime = now
		self.Duration = duration
		self.EndTime = now + duration
		self.Active = true

		for property, value in pairs(inLabelProperties) do
			timer[property] = value
		end

		if stroke then
			for property, value in pairs(inStrokeProperties) do
				stroke[property] = value
			end
		end

		timer.Visible = true

		onActivateTween:Play()

		if containerTweenIn then
			containerTweenIn:Play()
		end

		if strokeTweenIn then
			strokeTweenIn:Play()
		end
	end

	function newTimer:Deactivate()
		if not self.Active then
			return
		end

		self.Active = false

		onActivateTween:Cancel()
		onDeactivateTween:Play()

		if strokeTweenIn then
			strokeTweenIn:Cancel()
			strokeTweenOut:Play()
		end

		if containerTweenIn then
			containerTweenIn:Cancel()
			containerTweenOut:Play()

			local finishedContainerTween = containerTweenOut
			containerTweenOut.Completed:Once(function(playbackState)
				if
					playbackState == Enum.PlaybackState.Completed
					and not self.Active
					and containerTweenOut == finishedContainerTween
					and container:IsA("GuiObject")
				then
					container.Visible = false
				end
			end)
		end

		local finishedTween = onDeactivateTween

		onDeactivateTween.Completed:Once(function(playbackState)
			if
				playbackState == Enum.PlaybackState.Completed
				and not self.Active
				and onDeactivateTween == finishedTween
			then
				timer.Visible = false
			end
		end)
	end

	local formmated = "%." .. newTimer.Rounding .. "f"

	function newTimer:Thread(now)
		if not self.Active then
			return false
		end

		if now < self.EndTime then
			timer.Text = formmated:format(math.max(self.EndTime - now, 0))
			return true
		end

		self:Deactivate()
		return false
	end

	return newTimer
end

return module
