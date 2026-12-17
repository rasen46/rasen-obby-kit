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

return module
