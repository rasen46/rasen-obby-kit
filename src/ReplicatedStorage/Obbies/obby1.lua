local obbyData = {
	src = {
		-- Class = {
			-- Spinner = {
			    -- [workspace.spin] = {Axis = Vector3.new(0,180,0)},
			    -- [workspace.spin2] = {Axis = Vector3.new(0,180,0), AxisOffset = Vector3.new(0,20,0)},
			    -- [workspace.spin3] = {Axis = Vector3.new(0,180,0), AxisOffset = Vector3.new(0,70,0)}
			-- },
			-- Obriter = {
			    -- [workspace.orbit] = {Axis = Vector3.new(0,0,1), AngularSpeed = 180, Distance = 5, FaceOrigin = false},
			    -- [workspace.orbit2] = {Axis = Vector3.new(0,0,1), AxisOffset = Vector3.new(0,20,100), AngularSpeed = 180, Distance = 5, FaceOrigin = true},
			    -- [workspace.orbit3] = {Axis = Vector3.new(0,0,1), AxisOffset = Vector3.new(0,70,0), AngularSpeed = 180, Distance = 5, FaceOrigin = true}
			-- },
			-- OnTouch = {
			    -- [workspace.fade] = {
			        -- Duration = 3,
			        -- TargetProperties = {
			            -- Transparency = 1,
			            -- CanCollide = false,
			            -- Position = workspace.fade.Position - Vector3.new(0,5,0)
			        -- },
			        -- BillboardGui = {
			            -- Rounding = 2
			        -- },
			        -- Tween = {Duration = 0.5, EasingDirection = "inout", EasingExponent = 2}
			    -- },
			    -- [workspace.fade2] = {
			        -- Duration = 2,
			        -- TargetProperties = {
			            -- Transparency = 1,
			            -- CanCollide = false,
			            -- Position = workspace.fade2.Position - Vector3.new(0,5,0)
			        -- },
			        -- BillboardGui = {
			            -- Rounding = 2
			        -- },
			        -- TweenIn = {Duration = 0.5},
			        -- TweenOut = {Duration = 0}
			    -- },
			    -- [workspace.fade3] = {
			        -- Duration = 2,
			        -- TargetProperties = {
			            -- Transparency = 1,
			            -- CanCollide = false,
			        -- },
			        -- BillboardGui = {
			            -- Rounding = 2
			        -- },
			        -- TweenIn = {Duration = 0.5},
			        -- TweenOut = {Duration = 0.5}
			    -- },
			-- },
			-- Damager = {},
			-- Mover = {
			    -- [workspace.move] = {TargetPositions = {workspace.move1.Position, workspace.move2.Position}, Tweens = {
			        -- {EasingDirection = "out", Duration = 2, EasingExponent = 1},
			        -- {EasingDirection = "in", Duration = 3, EasingExponent = 2},
			        -- {EasingDirection = "inout", Duration = 5, EasingExponent = 7},
			    -- }}
			-- },
			-- Spawner = {},
			-- Morpher = {},
			-- Button = {
			    -- [workspace.button] = {
			        -- Duration = 4,
			        -- ActivateOnPart = false,
			        -- TargetParts = {
			            -- [workspace.b] = {
			                -- Transparency = 0,
			                -- CanCollide = true
			            -- },
			        -- },
			        -- ScreenGui = {
			            -- Rounding = 1,
			            -- Text = {
			                -- TextColor3 = Color3.new(1,1,0)
			            -- }
			        -- },
			        -- SurfaceGui = {
			            -- Rounding = 3,
			            -- Text = {
			                -- TextColor3 = Color3.new(1,1,0)
			            -- }
			        -- },
			        
			        -- Tween = {Duration = 0.5, EasingDirection = "inout", EasingExponent = 2}
			    -- },
			    -- [workspace.button2] = {
			        -- Duration = 3,
			        -- ActivateOnPlayer = false,
			        -- TargetParts = {
			            -- [workspace.b2] = {
			                -- Transparency = 0,
			                -- CanCollide = true
			            -- },
			            -- [workspace.b21] = {
			                -- Transparency = 0,
			                -- CanCollide = true
			            -- },
			        -- },
			        -- ScreenGui = {
			            -- Rounding = 3
			        -- },
			        
			        -- Tween = {Duration = 0.5, EasingDirection = "out", EasingExponent = 2}
			    -- },
			    -- [workspace.button3] = {
			        -- Duration = 5,
			        -- TargetParts = {
			            -- [workspace.b3] = {
			                -- Transparency = 1,
			                -- CanCollide = false
			            -- },
			            -- [workspace.b31] = {
			                -- Transparency = 1,
			                -- CanCollide = false
			            -- },
			            -- [workspace.b32] = {
			                -- Transparency = 1,
			                -- CanCollide = false
			            -- },
			        -- },
			        -- ScreenGui = {
			            -- Rounding = 2
			        -- },
			        -- SurfaceGui = {
			            -- Rounding = 2
			        -- },
			        -- BillboardGui = {
			            -- Rounding = 5
			        -- },
			        
			        -- Tween = {Duration = 0.5, EasingDirection = "in", EasingExponent = 2}
			    -- }
			-- },
			-- Pusher = {
			    -- [workspace.conveyor] = {
			        -- Speed = 10,
			    -- },
			    -- [workspace.elavator] = {
			        -- Speed = 20,
			        -- Direction = Vector3.new(0,1,0),
			        -- BasedOnRotation = false
			    -- }
			-- },
			-- ButtonDeactivate = {},
			-- PlayerProperty = {},
		-- },
		-- Group = {
			-- BeatBlock = {
			    -- ["beatblockgroup1"] = {
                    -- BeatInterval = 1,

                    -- BeatBlocks = {
                        -- [1] = {workspace.bb1},
                        -- [2] = {workspace.bb2},
                        -- [3] = {workspace.bb3},
                    -- },

                    -- ActiveBeatBlocks = {
                        -- Default = {
                            -- Transparency = 0,
                            -- CanCollide = true,

                            -- Tween = {
                                -- Duration = 0.3,
                                -- EasingDirection = "out",
                                -- EasingExponent = 2,
                            -- },
                        -- },

                        -- [1] = {
                            -- [workspace.bb1] = {
                                -- Size = Vector3.new(10, 10, 10),
                            -- },
                        -- },
                    -- },

                    -- InactiveBeatBlocks = {
                        -- Default = {
                            -- Transparency = 0.5,
                            -- CanCollide = false,

                            -- Tween = {
                                -- Duration = 0.3,
                                -- EasingDirection = "out",
                                -- EasingExponent = 2,
                            -- },
                        -- },

                        -- [1] = {
                            -- [workspace.bb1] = {
                                -- Size = Vector3.zero,
                            -- },
                        -- },
                    -- },
                -- }
			-- },
			-- Welded = {
			    -- ["xpusher1"] = {
			        -- PrimaryPart = workspace.xpusher1.Model.Interact,
			        -- Parts = workspace.xpusher1.Model:GetDescendants()
			    -- },
			    -- ["xpusher"] = {
			        -- PrimaryPart = workspace.xpusher.Model.Interact,
			        -- Parts = workspace.xpusher.Model:GetDescendants()
			    -- },
			-- },
			-- Zipline = {
			    -- ["zipline"] = {
			        -- Path = workspace.zipline.Path,
			        -- TriggerOn = workspace.zipline.zipline,
			        -- VisiblePath = {
			            -- Resolution = 10
			        -- }
			    -- }
			-- },
			-- XPusher = {
			    -- ["xpusher"] = {
			       -- Pusher = workspace.xpusher.Model.Interact,
			       -- PathFolder = workspace.xpusher.Path,
			       
			       -- VisiblePath = {
			           -- Resolution = 1,
			           -- Transparency = 0.5
			       -- }
			    -- },
			    -- ["xpusher1"] = {
			       -- Pusher = workspace.xpusher1.Model.Interact,
			       -- PathFolder = workspace.xpusher1.Path,
			       -- CurveResolution = 100,
			       -- Acceleration = 40,
			       -- ReturnAcceleration = 40,
			       -- MaxSpeed = 20,
			       -- RotateOnX = true,
			       
			       -- VisiblePath = {
			           -- Resolution = 10,
			           -- Transparency = 0.5
			       -- }
			    -- },
			-- },
		-- },
		-- Type = {
		    -- Desync = {
		        -- workspace.pushable
		    -- }
            -- -- PlayerWeld = {
                -- -- workspace.xpusher.Model.Part,
                -- -- workspace.xpusher1.Model.Part,
                -- -- workspace.spin,
                -- -- workspace.spin2,
                -- -- workspace.spin3,
                -- -- workspace.orbit,
                -- -- workspace.orbit2,
                -- -- workspace.orbit3,
            -- -- },
        -- },
	},

	_meta = {
		Name = "obby1",
		Author = "ThatHaloDeveloper",

		-- dont touch anything past this unless you know what ur doing
		BuildVersion = "1.0.67 indev (private)",
        WarnIncompatitbility = true,

        FFlags = {

        }
	},
}

function obbyData.bro()
    -- for i = 1, 2500 do
        -- local newPart = Instance.new("Part")
        -- repeat
            -- task.wait()
        -- until newPart
        -- newPart.Parent = workspace
        -- newPart.Position = workspace.as.Position
        -- obbyData.src.Class.Button[newPart] = {
            -- Duration = math.random(0,10),
            -- TargetParts = {
			            -- [newPart] = {
			                -- Transparency = 1,
			                -- CanCollide = false
			            -- },
			-- },
            -- ScreenGui = {
			     -- Rounding = math.random(0,10)
			-- },
			-- Tween = {Duration = 0.5, EasingDirection = "inout", EasingExponent = 2}
        -- }
    -- end
    
    return obbyData
end

return obbyData
