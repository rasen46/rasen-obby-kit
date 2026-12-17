-- this is the main script, if you want to edit your client objects, they should be located in ReplicatedStorage -> Obbies
-- you could also use the object parser if editing a table isnt your preference, though it may cause some additional loading times (which is why when ur finished with ur obby, converting it into a table format is recommended)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer.PlayerGui

local Modules = ReplicatedStorage:WaitForChild("Modules")
local Client = Modules:WaitForChild("Client")
local Shared = Modules:WaitForChild("Shared")

local Loader = require(Modules:WaitForChild("_Loader"))
Loader.requireDescendants(Client)
Loader.requireDescendants(Shared)

local Main = Loader.Get("Main")
local obey = require(ReplicatedStorage.Obbies.obby1).bro()

Loader.Init()
Loader.Start()

Main.Boot(Loader)

PlayerGui:WaitForChild("_rokGuiMain").Enabled = true

Main:InitNew(obey)

<<<<<<< HEAD
-- task.wait(50)
=======
-- task.wait(10)
>>>>>>> 5ab01a7168fe832a19181abf922d5405710b73cd
-- Main:Deinit("obby1")