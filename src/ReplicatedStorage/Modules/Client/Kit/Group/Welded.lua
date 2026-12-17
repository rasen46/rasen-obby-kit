
local UpdateService
local ObbyAPI

local module = {
    Packages = {
        ObbyAPI = false,
        UpdateService = false,
    }
}

function module.Init()
    UpdateService = module.Packages.UpdateService
    ObbyAPI = module.Packages.ObbyAPI
end

function module:Execute(obby, groupName, model)
    local primaryPart = model.PrimaryPart
    if not primaryPart then
        return error("Model requires a PrimaryPart")
    end

    local rootCF = primaryPart.CFrame
    local partOffsets = {}

    if typeof(model) == "Instance" and model:IsA("Model") then
        local children = model:GetDescendants()

        for i = 1, #children do
            local part = children[i]

            if not part:IsA("Part") or part.Id == primaryPart.Id then
                continue
            end

            partOffsets[part] = rootCF:ToObjectSpace(part.CFrame)
        end
    else
        for i = 1, #model.Parts do
            local part = model.Parts[i]
            
            if not part:IsA("Part") or part.Id == primaryPart.Id then
                continue
            end
            
            partOffsets[part] = rootCF:ToObjectSpace(part.CFrame)
        end
    end

    local packagedData = ObbyAPI:WriteToMem(obby, "Welded", groupName, {
        PrimaryPart = primaryPart,
        offsets = partOffsets,
        lastPos = rootCF
    })

<<<<<<< HEAD
    return UpdateService.Register(function()
=======
    UpdateService.Register(function()
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
        local currentCF = packagedData.PrimaryPart.CFrame

        if packagedData.lastPos == currentCF then
            return
        end

        packagedData.lastPos = currentCF

        for part, offset in pairs(packagedData.offsets) do
            if part.Parent then
                part.CFrame = currentCF * offset
            end
        end
    end, -1)
end

return module
