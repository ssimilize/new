-- Building on the real ground of the land: a tower, a row out of a tail, a hill, a house from inside, evening.
-- python tools/shot.py home/hands --strip 3 --size 568x320
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local Rules = require(replicated.Systems.Home.Rules)
	local host: any, me: any
	local slots: { [string]: string } = {}
	local c = s:Play({
		systems = { "big", "land", "bag", "home" },
		clients = { "big", "land", "bag", "home", "hud" },
		stubs = {
			Mount = {
				Where = function()
					return nil
				end,
				Near = function()
					return true
				end,
				Busy = function()
					return nil
				end,
			},
			Friends = {
				List = function()
					return {}
				end,
				Team = function()
					return {}
				end,
				Get = function()
					return nil
				end,
				Key = function(_, p, id)
					return "m_" .. p.UserId .. "_" .. id
				end,
			},
		},
	}, function(c, h, player)
		host, me = h, player
		local Bag, Home, Big = h:System("Bag"), h:System("Home"), h:System("Big")
		h:Section(player, "Home").step = 5
		Home:RegisterLights("scene", function()
			return 26
		end)
		Bag:Add(player, "star", "all", 5000, "test")
		Bag:Add(player, "thing", "toon/sheep", 9, "test")
		Bag:Add(player, "thing", "plush_bed", 1, "test")
		Bag:Add(player, "thing", "toon/cottage", 2, "test")
		local function add(name, recipe, x, z, turn, size)
			local slot = Home:Add(player, recipe, x, z, turn)
			slots[name] = slot
			if size then
				Big:SetSize(player, Rules.key(player.UserId, slot), size)
			end
		end
		add("house", "toon/cottage", -8, 2, 0, 2)
		add("bouncer", "toon_bouncer", 20, 16, 0)
		add("fountain", "toon_fountain", -30, 22, 0)
		add("snail", "toon_snail", 24, -8, 6)
		add("box", "toon_box", -34, -8, 1)
		add("sheep", "toon/sheep", 6, 24, 1)
		for index = 1, 5 do
			add("flower" .. index, "toon/sunflower", -20 + 9 * index, -22 - index % 2 * 4, index, 1)
		end
		local function put(recipe, at, n)
			h:Advance(1.2)
			h:Call(
				player,
				"Home.Place",
				{ recipe = recipe, x = 0, z = 0, turn = 0, on = slots.house, at = at, n = n }
			)
		end
		put("plush_bed", "heart")
		for n = 1, 4 do
			put("toon/sheep", "shelf", n * 2)
		end
		h.kernel.State:FlushAll()
		c:Advance(0.1)
	end)
	local Ground = require(replicated.Systems.Land.Ground)
	local Far = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Land.Far)
	local Land, home = c.kernel:Get("Land"), c.kernel:Get("Home")
	local site = home:Mine()
	local frame = Rules.frame(site)
	s:PaintedSky()
	for x = -4, 3 do
		for z = -4, 3 do
			local x0, z0 = 256 * math.floor(site.x / 256) + 256 * x, 256 * math.floor(site.z / 256) + 256 * z
			local tile = Far.tile(x0, z0, 256, if math.max(math.abs(x), math.abs(z)) < 2 then 64 else 20)
			tile.CastShadow = true
			tile.Parent = workspace
		end
	end
	local function stand(x, z)
		local at = frame * Vector3.new(x, 0, z)
		c.character.PrimaryPart.CFrame = frame.Rotation
			+ Vector3.new(at.X, Ground.Height(at.X, at.Z) + 3, at.Z)
	end
	local function settle()
		for _ = 1, 80 do
			s:Step(0.1)
			if Land:Settled() then
				break
			end
		end
		s.Core.World.Kit:Ready(nil, 30)
		s:Step(0.1)
	end
	local function look(from, to, wide)
		local low = Ground.Height(site.x, site.z)
		s:Camera(frame * CFrame.lookAt(from, to) + Vector3.new(0, low, 0), wide or 60)
		s:Step(0.05)
	end
	Land:Ask(11, "clear")
	stand(4, 34)
	s:Step(3)
	look(Vector3.new(6, 24, 66), Vector3.new(-2, 6, 0))
	settle()
	s:Shot("home on its hill")
	c:Click(s.gui:FindFirstChild("HomeBuild", true) or error("no hammer"))
	s:Step(1.5)
	local build = home:_parts().build
	build:Choose(slots.sheep)
	s:Step(0.8)
	s:Shot("chosen: a ring, and a tail to pull")
	build.most = 9
	for step = 1, 12 do
		build:_string(6 + step * 1.6, 24 - math.sin(step / 3) * 5)
		s:Step(0.1)
	end
	s:Step(0.4)
	s:Shot("more of them come out of the tail")
	build:_strung()
	s:Step(1)
	host:Advance(1)
	host:Call(me, "Home.Move", { slot = slots.sheep, x = 0, z = 0, turn = 0, on = slots.house, at = "top" })
	host:Advance(1.2)
	host:Call(me, "Home.Move", { slot = slots.bouncer, x = 1, z = 1, turn = 0, on = slots.house, at = "top" })
	s:Step(1)
	build:Choose(slots.house)
	s:Step(1.4)
	s:Shot("a tower")
	c:Click(s.gui:FindFirstChild("HomeInto", true))
	s:Step(1.4)
	settle()
	s:Shot("into it from above")
	c:Click(s.gui:FindFirstChild("HomeInto", true))
	s:Step(0.5)
	c:Click(s.gui:FindFirstChild("HomeSize3", true))
	s:Step(1.8)
	s:Shot("a hill, and all of it in the picture")
	c:Click(s.gui:FindFirstChild("HomeSize2", true))
	s:Step(1.8)
	build:Close()
	s:Step(1.5)
	-- On foot through the door.
	stand(-8, 2 + 9)
	s:Step(2)
	settle()
	s:Shot("in through the door")
	stand(-8, 40)
	s:Step(2)
	local DAY = require(replicated.Content.Lands).DAY -- the lamps go by the clock of the server, not by the painted sky
	host.adapters.advance((21 / 24 * DAY - host.adapters.Clock.Unix() % DAY) % DAY)
	host:Advance(1)
	Land:Ask(nil, "clear")
	look(Vector3.new(30, 16, 60), Vector3.new(-4, 8, 0))
	settle()
	s:Shot("evening")
end
