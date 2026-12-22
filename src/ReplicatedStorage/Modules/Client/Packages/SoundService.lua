local SoundService = game:GetService("SoundService")

const module = {
    Sounds = {
        Music = {},
        SFX = {}
    }
}

function module.InitSound(id, SType)
    if not id then return error("[SoundService/ERROR] Got invaild sound id (got nil)") end
    if not module.Sounds[SType] then return error("[SoundService/ERROR] Got invaild SType (got invalid, should either be Music or SFX)") end
    local shouldFormat = typeof(id) ~= "number"
    local sanitizedId

    if shouldFormat then
        sanitizedId = '/sound/'..id
    else
        if typeof(id) == "string" then
            local gId = string.split(id, "/")[3]

            if typeof(gId) == "number" then
                sanitizedId = '/sound/'..gid
            else
                 return error("[SoundService/ERROR] Got invaild sound id (got malformed string)")
            end
        else
            return error("[SoundService/ERROR] Got invaild sound id (got other type other than number/string)")
        end
    end

    local newSound = Instance.new("Sound")
    newSound.SoundId = sanitizedId
    newSound.Parent = SoundService

    module.Sounds[SType][id] = newSound
    
end

function module.PlaySound(id, SType)

end

function module:GetSounds(SType)
    return self.Sounds[SType]
end

return module