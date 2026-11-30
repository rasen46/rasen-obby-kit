-- this is the main script, if you want to edit your client objects, they should be located in ReplicatedStorage -> Obbies

local StarterPlayerScripts = script.Parent
local Kit = StarterPlayerScripts.Kit

local Loader = require(Kit.Loader)

Loader.requireDescendants(StarterPlayerScripts.Packages)

Loader.requireDescendants(Kit.Class)
Loader.requireDescendants(Kit.Group)
Loader.requireDescendants(Kit.Type)

local Main = Loader.requireModule(Kit.Main)

Loader.Init()
Loader.Start()

Main.Boot(Loader)

Main:InitNew(require(game:GetService("ReplicatedStorage").Obbies.obby1).bro())