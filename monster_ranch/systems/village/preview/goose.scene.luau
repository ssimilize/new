-- The washer-goose at the gate: her wish from the gate and from afar, the light of a stranger, ten seconds of holding her breath, joy.
-- python tools/shot.py village/goose --strip 3 --size 1136x640
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Rules = require(replicated.Systems.Home.Rules)
	local function zero()
		return 0
	end
	local function noon()
		return 11
	end
	local function none()
		return nil
	end
	local village, big, tub, owner
	local c = s:Play({
		systems = { "big", "bag", "home", "village" },
		clients = { "big", "bag", "home", "folk", "village" },
		stubs = {
			Land = { Height = zero, Hour = noon },
			Mount = {
				Where = none,
				Near = function()
					return true
				end,
				Lead = none,
				Busy = none,
			},
			Friends = {
				List = function()
					return {}
				end,
				Team = function()
					return {}
				end,
				Get = none,
				Remember = function() end,
				Of = function()
					return nil, nil
				end,
			},
		},
	}, function(c, h, player)
		local Home = h:System("Home")
		village, big, owner = h:System("Village"), h:System("Big"), player
		for _, one in
			{
				{ "toon_fountain", 14, 18, 0, 0 },
				{ "toon/cottage", -20, -6, 1, 2 },
				{ "toon_bouncer", -14, 22, 0, 1 },
				{ "toon/sunflower", 28, 6, 0, 1 },
			}
		do
			local slot = Home:Add(player, one[1], one[2], one[3], one[4])
			big:SetSize(player, Rules.key(player.UserId, slot), one[5])
			if one[1] == "toon_fountain" then
				tub = Rules.key(player.UserId, slot)
			end
		end
		h.kernel.State:Dirty(player, { "profile", "Home" })
		village:Call(player)
		h:Advance(2)
		h.kernel.State:FlushAll()
		c:Advance(0.1)
	end)
	local get = c.kernel.Get
	c.kernel.Get = function(self, name)
		if name == "Land" then
			return {
				Height = zero,
				Hour = noon,
				Things = function()
					return {}
				end,
			}
		end
		return get(self, name)
	end
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(6000, 2, 6000), Vector3.new(0, -0.96, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	local Kit = s.Core.World.Kit
	Kit:Ready(Kit:Names("toon"), 100)
	Kit:Ready(Kit:Names("folk"), 60)
	local frame = Rules.frame(c.kernel:Get("Home"):Mine())
	c.character.PrimaryPart.CFrame = frame * CFrame.new(6, 3, 40)
	s:Avatar(frame * CFrame.new(6, 0, 40))
	s:Step(3)
	s:Camera(frame * CFrame.lookAt(Vector3.new(-2, 9, 28), Vector3.new(11, 8, 53)), 55)
	s:Step(6)
	s:Shot("she waits beside the gate")
	s:Camera(frame * CFrame.lookAt(Vector3.new(-26, 26, -44), Vector3.new(8, 6, 40)), 55)
	s:Step(3.4)
	s:Shot("from the other end of the ranch")
	big:SetSize(owner, tub, 1)
	s:Camera(frame * CFrame.lookAt(Vector3.new(-4, 12, 62), Vector3.new(13, 6, 32)), 58)
	local function wish(): any
		local wishes = c.kernel.Core.Store:Get("global.Village.wishes.u" .. owner.UserId)
		return wishes and select(2, next(wishes))
	end
	for _ = 1, 40 do
		local row = wish()
		if row and row.since then
			break
		end
		s:Step(0.1)
	end
	s:Step(0.22)
	s:Shot("it fits: she hops")
	s:Step(5)
	s:Shot("she holds her breath")
	s:Step(7)
	s:Shot("joy")
end
