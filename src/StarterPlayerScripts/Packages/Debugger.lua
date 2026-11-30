local RunService = game:GetService("RunService")

local UIService

local KitUI

local update_rate = 1/60
local fps_poll_rate = 0.1

local maxDataPoints = 30
local barWidth = 5 
local barSpacing = 0
local maxValue = 100
local graphHeight = 157

local frames_rendered = 0
local last_update = os.clock() - update_rate
local last_fps_poll = os.clock() - fps_poll_rate
local multiplier = 1 / update_rate

local module = {
    Packages = {
        UIService = false,
    },
    
    FPSData = {},
    KitData = {}
}

local function clearGraph(g)
	maxValue = 100
	for _, child in ipairs(g:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

local function createBars(g, index, value1, max1)
	local h1 = math.clamp((value1 / max1) * graphHeight, 0, graphHeight)
	
	local xPos = (barWidth + barSpacing) * (index - 1)
	local color = Color3.fromRGB(7, 138, 48)
	
	if value1 > 100 then
	    color = Color3.fromRGB(252, 231, 66)
	    if value1 > 500 then
	        color = Color3.fromRGB(217, 17, 24)
	    end
	end
	
	local bar1 = Instance.new("Frame")
	bar1.Size = UDim2.new(0, barWidth, 0, h1)
	bar1.Position = UDim2.new(0, xPos, 1, 0)
	bar1.AnchorPoint = Vector2.new(0, 1)
	bar1.BackgroundColor3 = color
	bar1.BorderSizePixel = 0
	bar1.Parent = g
end

local function updateLabels(mV)
    local labels = KitUI.BottomTools.PStats.GraphContainer.labels
    
    labels.Top.Text = mV.." μs"
    labels.Mid.Text = math.round(mV / 2).." μs"
end

local function updateGraph(g)
	local startIndex = math.max(#module.KitData - maxDataPoints + 1, 1)
	local drawIndex = 1
	
	local localMax = 100
	for i = startIndex, #module.KitData do
		if module.KitData[i] then
			localMax = math.max(localMax, module.KitData[i])
		end
	end
	
	localMax = math.ceil(localMax)
	
	clearGraph(g)
	updateLabels(localMax)
	
	for i = startIndex, #module.KitData do
		if module.KitData[i] then
			createBars(g, drawIndex, module.KitData[i], localMax)
			drawIndex += 1
		end
	end
end

local function getMinMaxAvg(tbl)
    local min = math.huge
    local max = -math.huge
    
    local total = 0
    local entries = #tbl
    
    if entries == 0 then
        return 0, 0, 0
    end
    
    for i=1, entries do
        local value = tbl[i]
        
        if value > max then
            max = value
        end

        if value < min then
            min = value
        end
        total += value
    end
    
    return min, max, (total / entries)
end

function module.execute()
    UIService = module.Packages.UIService
    
    KitUI = UIService.KitUI
    
    local PStats = KitUI.BottomTools.PStats
    local GraphContainer = PStats.GraphContainer
    local TimerContainer = PStats.TimerContainer
    
    local ClientFPS = TimerContainer.ClientFPS
    local KitTickTimes = TimerContainer.KitTickTimes
    
    RunService.RenderStepped:Connect(function()
        if #module.KitData > maxDataPoints then table.remove(module.KitData, 1) end
        if not PStats.Visible then return end
        
        frames_rendered += 1

        local now = os.clock()

        if now - last_fps_poll >= fps_poll_rate then
            local elapsed = now - last_fps_poll
            local fps = math.round(frames_rendered / elapsed)

            ClientFPS.FPS.Text = "FPS: "..fps
            table.insert(module.FPSData, fps)

            if #module.FPSData > maxDataPoints then
                table.remove(module.FPSData, 1)
            end

            frames_rendered = 0
            last_fps_poll = now
        end
        
    	if now - last_update >= update_rate then
    		local minFPS, maxFPS, avgFPS = getMinMaxAvg(module.FPSData)
    		local minTick, maxTick, avgTick = getMinMaxAvg(module.KitData)

            ClientFPS.FPSMIN.Text = "Min: "..minFPS
            ClientFPS.FPSAVG.Text = "Avg: "..math.round(avgFPS)
            
            local format = "%.1fμs" 
            
            KitTickTimes.KitTick.Text = "Kit overhead: "..string.format(format, (module.KitData[#module.KitData - 1] or 0))
            KitTickTimes.KitAVGTick.Text = "Avg: "..string.format(format, math.round(avgTick*10)/10)
            KitTickTimes.KitMAXTick.Text = "Max: "..string.format(format, maxTick)
    		
    		updateGraph(GraphContainer.Main)
    		
    		last_update = now
    	end
    end)
end

return module