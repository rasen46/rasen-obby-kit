local ObbyAPI
local UpdateService
local TweeningService

local module = {
	Packages = {
		ObbyAPI = false,
		UpdateService = false,
		TweeningService = false,
	},
}

function module.Init()
	ObbyAPI = module.Packages.ObbyAPI
	UpdateService = module.Packages.UpdateService
	TweeningService = module.Packages.TweeningService
end

local function getSegs(targets, tweens)
	local segments = table.create(#targets)
	local default = tweens.Default or {
		Duration = 1,
		EasingExponent = 1,
		EasingDirection = "out",
	}

	for i, target in targets do
		local s = tweens[i] or default
		segments[i] = {
			Target = target,
			Duration = s.Duration or 1,
			Ease = TweeningService.makeEase(s.EasingDirection, s.EasingExponent or 1),
		}
	end

	return segments
end

local function nextFrame(part, state, now)
	local index = state.Index
	local seg = state.Segments[index]
	local duration = seg.Duration
	local elapsed = now - state.StartTime

	if duration <= 0 or elapsed >= duration then
		part.Position = seg.Target
		state.StartPosition = seg.Target
		state.StartTime = duration <= 0 and now or state.StartTime + duration
		state.Index = index % state.Count + 1
		return
	end

	part.Position = state.StartPosition:Lerp(seg.Target, seg.Ease(elapsed / duration))
end

function module:Execute(obby, part, data)
    if not data then
        error(`Got 'nil' for data for {part.Name}`)
    end
    
	local targets = data.TargetPositions
	if not targets or #targets == 0 then
		return
	end
	table.insert(targets, part.Position)

	local state = {
		Segments = getSegs(targets, data.Tweens or data.Tween or {}),
		Count = #targets,
		Index = 1,
		StartTime = os.clock(),
		StartPosition = part.Position,
	}

	ObbyAPI:WriteToMem(obby, "Movables", part.Id, state)

	local connection = UpdateService.Register(function(_dt, now)
		if not part.Parent then
			connection.Disconnect()
			return
		end

		nextFrame(part, state, now)
	end)

	return connection
end

return module
