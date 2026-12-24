-- The leaf on a hill's back at the tail and on the head, in the water as a house, and what it looks like from near.
-- python tools/shot.py stowaway/bath --strip 2 --size 1136x640
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local c = s:Play({ systems = {}, clients = { "folk", "stowaway" } })
	local Rules = c:require(replicated.Systems.Stowaway.Rules)
	local at = Vector3.new(0, 0, 0)
	local function floor(_, z)
		return if z < 60 then 2 else -8
	end
	local pet = s.Core.Critters.New({ line = "budling", form = 4, size = 96, own = true, still = true })
	local size = 3
	local get = c.kernel.Get
	c.kernel.Get = function(self, name)
		if name == "Mount" then
			return {
				Body = function()
					return pet
				end,
				Size = function()
					return size
				end,
				Place = function()
					return pet.place
				end,
			}
		elseif name == "Land" then
			return {
				Floor = function(_, x, z)
					return floor(x, z)
				end,
				Height = function(_, x, z)
					return floor(x, z)
				end,
				Hour = function()
					return 11
				end,
			}
		end
		return get(self, name)
	end
	-- The kernel has shut it down, because no Mount is there: now there is one.
	c.kernel._systems.Stowaway.state = "added"
	c.kernel:_init("Stowaway")
	c.kernel:Get("Stowaway").Start()
	for index, look in { { "6FD35A", 2, 0 }, { "4FC3F7", 0, 400 } } do
		local part = Instance.new("Part")
		part.Anchored, part.Size = true, Vector3.new(1600, 2, if index == 1 then 500 else 400)
		part.Position = Vector3.new(0, look[2] - 1, look[3] - 200)
		part.Color, part.Material = Color3.fromHex(look[1]), Enum.Material.SmoothPlastic
		part.Parent = workspace
	end
	local Kit = s.Core.World.Kit
	Kit:Ready(Kit:Names("folk"), 60)
	pet:Place(CFrame.new(at + Vector3.new(0, 2, -60)) * CFrame.Angles(0, 0.9, 0))
	local row = { line = "silklet", from = c.kernel:Now(), slips = 0, level = 3, wet = false }
	c.kernel.Store:ApplyPatches({ { "session.Stowaway.row", row } })
	local function wait(share)
		for _ = 1, 400 do
			if math.abs(Rules.at(row, c.kernel:Now()) - share) < 0.06 then
				return
			end
			s:Step(1 / 30)
		end
	end
	s:Camera(CFrame.lookAt(at + Vector3.new(120, 80, 40), at + Vector3.new(0, 45, -60)), 50)
	s:Step(2)
	wait(0.6)
	s:Shot("over the back of a hill")
	wait(0)
	s:Camera(CFrame.lookAt(at + Vector3.new(-34, 104, -112), at + Vector3.new(-8, 84, -72)), 50)
	s:Step(0.1)
	s:Shot("between the ears, from near")
end
