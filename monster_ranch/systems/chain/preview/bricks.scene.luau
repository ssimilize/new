-- Four bricks from kitten to hill on a bare yard, touched once; then a row of fifteen round a curve, seen from the side.
-- python tools/shot.py chain/bricks --size 568x320 --scale 1 --strip 6
return function(s)
	local replicated = game:GetService("ReplicatedStorage")
	local slots = {}
	local none = function()
		return nil
	end
	local c = s:Play({
		systems = { "big", "bag", "home", "chain" },
		clients = { "big", "bag", "home", "chain" },
		stubs = {
			Land = {
				Height = function()
					return 0
				end,
				Hour = function()
					return 13
				end,
			},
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
				Of = none,
			},
		},
	}, function(c, h, player)
		local Home = h:System("Home")
		h:Section(player, "Home").step = 6
		table.clear(Home:Pieces(player)) -- the cottage of the first day stands where the camera is
		Home:RegisterLights("scene", function()
			return 60
		end)
		local function put(x, z, size, turn)
			local slot = Home:Add(player, "home_brick", x, z)
			local piece = Home:Pieces(player)[slot]
			piece.x, piece.z, piece.turn = x, z, turn or 0
			if size ~= piece.size then
				local key = replicated.Systems.Home.Rules
				assert(h:System("Big"):SetSize(player, require(key).key(player.UserId, slot), size))
			end
			return slot
		end
		for index, x in { -34, -32, -26, -6 } do
			slots[index] = put(x, 0, index - 1, 2)
		end
		for index = 1, 15 do
			local a = index / 15 * math.pi * 1.6
			slots[4 + index] = put(
				math.round(math.cos(a) * 14) - 20,
				math.round(math.sin(a) * 14) + 34,
				1,
				math.round(-a / math.pi * 4) % 8
			)
		end
		h.kernel.State:Dirty(player, { "profile", "Home" })
		h.kernel.State:FlushAll()
		c:Advance(0.1)
	end)
	local Rules = require(replicated.Systems.Home.Rules)
	local get = c.kernel.Get
	c.kernel.Get = function(self, name)
		if name == "Land" then
			return {
				Height = function()
					return 0
				end,
				Hour = function()
					return 13
				end,
				Things = function()
					return {}
				end,
			}
		end
		return get(self, name)
	end
	local Kit = s.Core.World.Kit
	local ground = Instance.new("Part")
	ground.Anchored, ground.Size, ground.Position = true, Vector3.new(4000, 2, 4000), Vector3.new(0, -0.96, 0)
	ground.Color, ground.Material = Color3.fromHex("7FCF62"), Enum.Material.SmoothPlastic
	ground.Parent = workspace
	Kit:Ready(Kit:Names("toon"), 100)
	local Home = c.kernel:Get("Home")
	local frame = Rules.frame(Home:Mine())
	local function look(from, to, lens)
		s:Camera(CFrame.lookAt(frame * from, frame * to), lens)
	end
	local Chain = c.kernel:Get("Chain")
	local function film(slot, name, stops, along)
		Home:Yard():Act(slot)
		local at = 0
		for _, stop in stops do
			s:Step(stop - at)
			at = stop
			local eye = along and Chain:Film()
			if eye then
				s:Camera(CFrame.lookAt(eye.seen or eye.from, eye.to), 62) -- what the player sees
			end
			s:Shot(string.format("%s %.2f s", name, stop))
		end
	end
	c.character.PrimaryPart.CFrame = frame * CFrame.new(-40, 3, 14)
	look(Vector3.new(-36, 6, 15), Vector3.new(-31, 4, 0), 60)
	s:Step(3)
	s:Shot("asleep")
	film(slots[1], "near", { 0.12, 0.3, 0.6, 1.1, 2.6, 5.4 })
	s:Step(3)
	look(Vector3.new(-60, 60, 170), Vector3.new(0, 34, 0), 50)
	film(slots[1], "all", { 0.9, 1.9, 3.2, 5.1 })
	s:Step(3)
	look(Vector3.new(-20, 40, 86), Vector3.new(-20, 0, 34), 50)
	film(slots[5], "row", { 1, 3, 5, 7 })
	s:Step(5)
	film(slots[5], "along the row", { 0.4, 1, 1.6, 2.2, 2.8, 3.4, 4 }, true)
	s:Step(8)
	film(slots[1], "along the four", { 0.3, 0.8, 1.3, 1.8, 2.4, 3 }, true)
	s:Step(8)
	-- the paw from the side: it comes, it catches, it pushes the hill up again
	look(Vector3.new(30, 26, 120), Vector3.new(34, 26, 0), 60)
	film(slots[1], "the paw", { 1.6, 2, 2.4, 3, 5.2, 5.6 })
	s:Step(6)
	look(Vector3.new(-37, 3, 9), Vector3.new(-33, 2, 0), 50)
	s:Shot("the bow of the first")
	look(Vector3.new(4, 9, 78), Vector3.new(0, 11, 46), 50)
	s:Shot("one flag over the gate")
	local store, id = c.kernel.Store, "u" .. Home:Yard().user
	local kinds = {}
	for n = 1, 21 do
		kinds[n] = "toon/thing_" .. n
	end
	local all = store.Get
	store.Get = function(self, path)
		if path == "global.Chain.best." .. id then
			return { slot = slots[1], kinds = kinds }
		end
		return all(self, path)
	end
	s:Step(1)
	s:Shot("twenty-one flags, and the golden brick")
end
