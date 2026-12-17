local TweenService = game:GetService("TweenService")
local UIService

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

local module = {
	Packages = {
		UIService = false,
	},
}

function module.Init()
	UIService = module.Packages.UIService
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
