local ObbyAPI
local UpdateService
local PlayerService

local currentPart = nil
local lastCf = nil
local currentWelds

local module = {
    Packages = {
        ObbyAPI = false,
        UpdateService = false,
        PlayerService = false,
    }
}

function module.Init()
    ObbyAPI = module.Packages.ObbyAPI
    UpdateService = module.Packages.UpdateService
    PlayerService = module.Packages.PlayerService

    UpdateService.Register(function()
        local list = currentWeldsand currentWelds.Instance
        if not list or #list == 0 then return end
        
        local part = currentPart
        if part and not PlayerService.StrictIsStandingOn(part) then
            part = nil
        end
        
        if not part then
            local rr = PlayerService.StandingOn({FilterDescendantsInstances = list, FilterType = "Include"})
            part = rr and rr.Instance
        end

        if part ~= currentPart then
            currentPart = part
            lastCf = part and part.CFrame or nil
            return
        end

        if not part then return end

        local currentCf = part.CFrame
        if currentCf == lastCf then return end

        PlayerService.Targets.TargetCFrame =currentCf:ToWorldSpace(lastCf:ToObjectSpace(PlayerService.Targets.TargetCFrame))
        lastCf = currentCf
    end, -9)
end

@[deprecated {
     reason = "Vortex handles welding in their physics engine now, using this function is highly discouraged, as it is much less performant" 
}] function module:Execute(obby, index, part)
    local welds = currentWelds
    if not welds then
        welds = ObbyAPI:GetFromMem(obby, "PlayerWeld", "Main")
        if not welds then
            welds = { Id = {}, Instance = {} }
            ObbyAPI:WriteToMem(obby, "PlayerWeld", "Main", welds)
        end
        currentWelds = welds
    end

    local id = part.Id
    if not welds.Id[id] then
        welds.Id[id] = true
        local list = welds.Instance
        list[#list + 1] = part
    end
end

return module