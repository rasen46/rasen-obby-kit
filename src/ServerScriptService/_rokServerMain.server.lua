local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Loader = require(ReplicatedStorage.Modules._Loader)

Loader.requireDescendants(ReplicatedStorage.Modules.Shared)

local RemoteHandler = Loader.Get("RemoteHandler")

RemoteHandler.Remotes.PlayerEvent.OnServerEvent:Connect(function(Player, EType, ...)
    local args = {...}
    
    if EType == "killbrick" then
        local hum = Player.Character:FindFirstChildOfClass("Humanoid")
        
        if hum then
            hum:TakeDamage(args[1])
        end
    end
end)

