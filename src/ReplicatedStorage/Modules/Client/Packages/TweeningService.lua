--[[

port from rJS library
additional edits made by Laminar

]]

local module = {}

local function linear(alpha)
	return alpha
end

@native local function easeInQuad(a) return a * a end
@native local function easeInExp(a, exp) return a ^ exp end

@native local function easeOutQuad(a)
	local inv = 1 - a
	return 1 - inv * inv
end

@native local function easeOutExp(a, exp)
	return 1 - (1 - a) ^ exp
end

@native local function easeInOut(a, exp)
	if a < 0.5 then
		return 0.5 * (2 * a) ^ exp
	end
	return 1 - 0.5 * (2 * (1 - a)) ^ exp
end

local function canLerp(value)
	local valueType = typeof(value)

	return valueType == "number"
		or valueType == "Vector3"
		or valueType == "Color3"
		or valueType == "CFrame"
		or valueType == "UDim2"
		or valueType == "Vector2"
end

local function buildTween(from, to, cfg, t)
	cfg = cfg or {}

	local duration = cfg.Duration or 1
	local exponent = cfg.EasingExponent or 1
	local direction = cfg.EasingDirection or "out"

	return {
		From = from,
		Target = to,

		Duration = duration,
		Ease = module.makeEase(direction, exponent),

		StartTime = t,
	}
end

function module.makeEase(direction, exponent)
	direction = string.lower(direction or "out")
	exponent = exponent or 2

	if exponent == 1 then
		return linear
	end

	if direction == "in" then
		if exponent == 2 then
			return easeInQuad
		end
		return function(a)
			return easeInExp(a, exponent)
		end
	elseif direction == "out" then
		if exponent == 2 then
			return easeOutQuad
		end
		return function(a)
			return easeOutExp(a, exponent)
		end
	elseif direction == "inout" then
		return function(a)
			return easeInOut(a, exponent)
		end
	end

	return linear
end

@native function module.lerp(a, b, alpha)
	if typeof(a) == "number" then
		return a + (b - a) * alpha
	end
    
	if canLerp(a) then
		return a:Lerp(b, alpha)
	end
    
	return false
end

function module.initTargetTweens(data, restoring)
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

						State = buildTween(current, destination, settings, now),
					}
				end
			end
		end
	end

	data.PropertyTweens = tweens
end

function module.updateTweens(tweens, now)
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
			local value = module.lerp(state.From, state.Target, state.Ease(alpha))

			if value ~= nil then
				instance[tween.Property] = value
			end
		end
	end

	return if #tweens > 0 then tweens else nil
end

return module
