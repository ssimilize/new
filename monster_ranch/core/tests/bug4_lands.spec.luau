-- Faults of the clients of nests, folk, jelly, plush, friends, land, dreams and wild that somebody else has found by reading
-- (previews/reports/bugs_client_lands.md, 25 Dec). Each case says what should be true, so it is red until the fault is mended; the ones
-- called "control" are green and show that the case itself is sound. It lies here because these systems were held by other sessions;
-- whoever mends one may move it to the tests of that system.
-- The whole file takes about four minutes on a busy PC.
local NestWorld = require("../../systems/nests/tests/World")
local FolkWorld = require("../../systems/folk/tests/World")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local V3, CF = t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 30

	local function named(c, name)
		local list = {}
		for _, one in c.world.workspace:GetDescendants() do
			if one.Name == name then
				table.insert(list, one)
			end
		end
		return list
	end

	-- What another system answers on this screen, instead of the true one.
	local function stub(c, name, it)
		local get = c.kernel.Get
		c.kernel.Get = function(self, want)
			return if want == name then it else get(self, want)
		end
	end

	describe("nests", function()
		local function egg(carried)
			local w = NestWorld.new(t)
			local p = w:Join()
			w:Home(p)
			w.at[p] = { x = w.NEST.x, z = w.NEST.z + 12 }
			local id = w.h:Call(p, "Nests.Lay", { a = "m1", b = "m2" }).egg
			w.h:Advance(1)
			if carried then
				w.h:Call(p, "Nests.Carry", { egg = id })
			end
			w:Egg(p, id).warm.toon = 2400
			w:Told(p)
			local c = w:Screen(p)
			c:Advance(2)
			return w, p, c, id
		end

		it("2 control: one egg lies in the nest", function()
			local _, _, c = egg(false)
			expect(#named(c, "NestEgg")).toBe(1)
		end)

		it(
			"2 opened out of the nest it is still one egg, not one in the show and one in the cradle",
			function()
				local _, _, c, id = egg(false)
				local Nests = c.kernel:Get("Nests")
				c.world:Run(function()
					Nests:Open(id)
				end)
				c:Advance(2.5)
				expect(#named(c, "NestEgg")).toBe(1)
			end
		)

		it("8 whoever goes far away takes the egg along, or it is not drawn", function()
			local _, _, c = egg(true)
			local function off()
				local list = named(c, "NestEgg")
				if #list == 0 then
					return 0
				end
				local part = list[1]:FindFirstChildWhichIsA("BasePart", true)
				return (part.Position - c.character.PrimaryPart.Position).Magnitude
			end
			local near = off()
			expect(near < 12).toBe(true)
			-- My eye stays, she walks on.
			for _ = 1, 60 do
				c.character:PivotTo(c.character:GetPivot() + V3.new(0, 0, -5))
				c:Advance(0.1)
			end
			expect(off() < 12).toBe(true)
		end)
	end)

	describe("folk", function()
		it("1 who has joined the cup sees the cross that takes her out, not the trophy again", function()
			local w = FolkWorld.new(t)
			local p = w:Join()
			local spot = t.Shared("Folk", "Rules")
				.square("toon", t.Shared("Land", "Spots").of("toon", "square"))
			w.at[p] = { x = spot.x + 4, z = spot.z }
			local c = t.ClientHarness.new(w.h, p, { clients = { "folk" } })
			local shown = {}
			stub(c, "Hud", {
				Lead = function()
					return { line = "budling" }
				end,
				Offer = function(_, id, row)
					shown[id] = row
					return function()
						if shown[id] == row then
							shown[id] = nil
						end
					end
				end,
			})
			c.character:PivotTo(CF.new(spot.x + 4, 3, spot.z))
			c:Advance(2)
			assert(shown.cup_3, "no button for the small cup")
			expect(shown.cup_3.icon).toBe("trophy")
			c.world:Run(shown.cup_3.fn)
			c:Advance(2)
			local _, cup = next(w.h:Client(p).global.Folk.cups)
			expect(cup ~= nil and cup.who["u" .. p.UserId] ~= nil).toBe(true)
			expect(shown.cup_3 and shown.cup_3.icon).toBe("cross")
		end)
	end)

	describe("jelly", function()
		it("3 the frame does not wait for the server when the frog has heard a tune", function()
			local Place = t.Shared("Jelly", "Place")
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
			local p = h:Join()
			local c =
				t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "jelly" } })
			c:Advance(0.5)
			h:System("Big"):SetSize(p, h:System("Mount"):Lead(p), 0)
			h:Advance(2)
			h:System("Mount"):Put(p, Place.FROG.x + 57, 18, Place.FROG.z - 5, "test")
			c:Advance(1, FRAME)
			local frog = c.kernel:Get("Jelly")._frog
			expect(frog:In()).toBe(true)
			expect(c:Problems()).toEqual({})
			c.network.lag = 0.4
			frog.run.notes = { { 2, 0 }, { 2, 2 }, { 5, 4 }, { 6, 6 } }
			frog.run.last = -1e9 -- long enough ago: he has heard her out
			c:Advance(1.5, FRAME)
			expect(table.find(c.requests or {}, "Jelly.Tune") ~= nil).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
	end)

	describe("plush", function()
		local Config = t.Shared("Plush", "Config")
		local function start(px, pz, quality)
			local h = t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "mount", "plush" } })
			local p = h:Join()
			for _, land in { "friend", "toon", "jelly", "clay", "plush" } do
				h:System("Big"):Grant(p, land)
			end
			local c = t.ClientHarness.new(h, p, {
				clients = { "big", "land", "friends", "mount", "hud", "world_plush", "plush" },
				ground = false,
				quality = quality,
			})
			c:Advance(0.5)
			local w: any = { h = h, p = p, c = c, Land = c.kernel:Get("Land") }
			function w.put(x, z)
				local wx, wz = Config.at(x, z)
				h:System("Mount"):Put(p, wx, h:System("Land"):Height(wx, wz), wz, "test")
				c:Advance(3)
			end
			function w.row(recipe, on)
				for _, row in w.Land:Rows("plush") do
					if row.recipe == recipe and (not on or row.on and row.on.recipe == on) then
						return row
					end
				end
				error("no row " .. recipe)
			end
			-- How far a thing of the land stands from its place; nil = it is not there.
			function w.off(row)
				local root = w.Land:RootOf(row)
				return root and (root:GetPivot().Position - w.Land:Place(row).Position).Magnitude
			end
			w.put(px, pz)
			return w
		end

		it("7 she who sits up has her eyes also when one looks from Toon", function()
			local w = start(200, 0)
			local Wonders, clock = t.Content("Wonders"), w.h.adapters.Clock
			Wonders.Force("plush", clock.Unix() - Config.SEEK.rounds.week[1] - 1)
			w.c:Advance(Config.SLOPE.rises + 1)
			local near = { #named(w.c, "plush/sleeper_sit"), #named(w.c, "plush/sleeper_wake") }
			w.put(850, 0)
			local far = { #named(w.c, "plush/sleeper_sit"), #named(w.c, "plush/sleeper_wake") }
			Wonders.Force(nil)
			expect(near).toEqual({ 1, 1 }) -- control
			expect(far[1]).toBe(1)
			expect(far[2]).toBe(1)
		end)
	end)

	describe("friends", function()
		it("4 two who ride with her sit beside each other, also after another one leads", function()
			local h = t.TestKernel.new({ systems = { "big", "friends" } })
			local p = h:Join()
			local Friends = h:System("Friends")
			Friends:Join(p, { line = "mochibun", stuff = "ink", way = "giveBack", start = 1 })
			Friends:Join(p, { line = "inklet", stuff = "jelly", way = "giveBack", start = 0 })
			local c = t.ClientHarness.new(h, p, { clients = { "big", "friends" } })
			local x = 0
			stub(c, "Mount", {
				Body = function()
					local place = CF.new(x, 0, 0) * CF.Angles(0, -math.pi / 2, 0)
					return {
						place = place,
						height = 8,
						Anchor = function(_, what)
							return { WorldCFrame = place + V3.new(0, if what == "head" then 8 else 6, 0) }
						end,
					}
				end,
			})
			local function gap(seconds)
				for _ = 1, seconds * 30 do
					x += 0.9
					c:Advance(FRAME, FRAME)
				end
				local pack = c.kernel:Get("Friends"):Pack(p.UserId)
				expect(#pack).toBe(2)
				return (pack[1].place.Position - pack[2].place.Position).Magnitude
			end
			expect(Friends:Team(p)).toEqual({ "m1", "m2", "m3" })
			expect(gap(5) > 1).toBe(true) -- control
			-- What "Ride" in the album sends for the third one.
			h:Call(p, "Friends.Team", { ids = { "m3", "m1", "m2" } })
			expect(gap(5) > 1).toBe(true)
		end)
	end)

	describe("land", function()
		it("5 the glass of a golden lantern bows with it", function()
			local h = t.TestKernel.new({ systems = { "big", "land" } })
			local c = t.ClientHarness.new(h, h:Join(), { clients = { "big", "land" }, ground = false })
			local Golden = t.Shared("Land", "Golden")
			local row
			for _, one in Golden.list("toon") do
				row = row or one.recipe == "toon/lantern" and one or nil
			end
			assert(row, "no golden lantern in Toon")
			local y = h:System("Land"):Height(row.x, row.z)
			c.character:PivotTo(CF.new(row.x + 6, y + 3, row.z))
			c.world.workspace.CurrentCamera.CFrame =
				CF.lookAt(V3.new(row.x + 14, y + 10, row.z + 14), V3.new(row.x, y + 4, row.z))
			c:Advance(1)
			local Land = c.kernel:Get("Land")
			local root
			for _ = 1, 150 do -- it comes when the land is read
				for _, one in Land:Rows("toon") do
					root = root or one.key == row.key and Land:RootOf(one) or nil
				end
				if root then
					break
				end
				c:Advance(0.1)
			end
			assert(root, "the lantern is not drawn")
			local glass, far = nil, 30
			for _, name in { "toon/lantern_glass", "toon/lantern_light" } do
				for _, one in named(c, name) do
					local away = (one:GetPivot().Position - root:GetPivot().Position).Magnitude
					if away < far then
						glass, far = one, away
					end
				end
			end
			assert(glass, "the lantern has no glass")
			-- What moves are the parts, not the pivot of a model.
			local function solid(one)
				return if one:IsA("BasePart") then one else one:FindFirstChildWhichIsA("BasePart", true)
			end
			for _ = 1, 200 do -- they have their parts when they are baked
				if solid(root) and solid(glass) then
					break
				end
				c:Advance(0.1)
			end
			assert(solid(root) and solid(glass), "no parts yet")
			c:Advance(2)
			-- The parts are asked for anew each time: the Kit changes them when the true form is here.
			local stood, most, moved = solid(root).CFrame, 0, 0
			local before = solid(glass).Position
			local was = stood:PointToObjectSpace(before)
			c.world:Run(function()
				Land._golden:Play({
					key = row.key,
					user = 1,
					size = row.natural,
					n = 1,
					x = row.x + 6,
					z = row.z,
				})
			end)
			for _ = 1, 40 do
				c:Advance(FRAME, FRAME)
				moved = math.max(moved, (solid(root).CFrame.UpVector - stood.UpVector).Magnitude)
				-- The glass is moved at once and the lantern by Life a frame later, so it is held against the glass of the frame before.
				most = math.max(most, (solid(root).CFrame:PointToObjectSpace(before) - was).Magnitude)
				before = solid(glass).Position
			end
			expect(moved > 0.1).toBe(true) -- control: it bows
			expect(most < 0.5).toBe(true) -- 0.2 of it is the breath of Life; without the glass it is over 2
		end)
	end)

	describe("dreams", function()
		it("9 a friend put down in a dream can be walked on, as the riddles of the rooms need it", function()
			local Config, Make = t.Shared("Dreams", "Config"), t.Shared("Dreams", "Make")
			local h = t.TestKernel.new({
				systems = { "big", "bag", "land", "friends", "mount", "wild", "hold", "dreams" },
			})
			local p = h:Join()
			h.kernel.Data:Get(p)._meta.created -= 15 * 86400 -- her own day 15
			p = h:Rejoin(p)
			local Friends = h:System("Friends")
			local ids = { Friends:Lead(p) }
			for _, line in { "pebblet", "mochibun" } do
				table.insert(
					ids,
					(Friends:Join(p, { line = line, stuff = "clay", way = "visitor", start = 2 }))
				)
			end
			for _, land in { "friend", "toon", "jelly", "clay", "plush" } do
				h:System("Big"):Grant(p, land)
			end
			local c = t.ClientHarness.new(h, p, {
				clients = { "big", "land", "friends", "mount", "hud", "world_halls", "world_sugar", "dreams" },
				ground = false,
			})
			c:Advance(1)
			-- What riding is told of the ground of the dream.
			local Mount, world = c.kernel:Get("Mount"), nil
			local real = Mount.World
			Mount.World = function(self, it, ...)
				world = it or world
				return real(self, it, ...)
			end
			local Client = c.kernel:Get("Dreams")
			c.world:Run(function()
				Client:Fall(ids)
			end)
			c:Advance(1.5)
			local row = h:System("Dreams"):Of(p)
			assert(row and world, "no dream")
			local sx, sz = Config.slot(row.slot)
			local made = Make.floor(row, row.floor, row.door or nil)
			local x, z = Make.point(made.rooms[1], 0, 6)
			h:System("Mount"):Put(p, sx + x, Config.HIGH, sz + z, "dream")
			c:Advance(1)
			local before = world.floor(sx + x, sz + z, Config.HIGH + 40, 1)
			h:Call(p, "Friends.Set", { id = ids[2] })
			c:Advance(1)
			local out = Friends:Out(p)[1]
			assert(out, "nobody is put down")
			expect(c.kernel:Get("Friends"):IsOut(ids[2])).toBe(true) -- control: she sees it stand there
			local top = world.floor(out.x, out.z, Config.HIGH + 40, 1)
			expect(top > before + 1).toBe(true) -- its back; a kitten is two studs high there
		end)
	end)

	describe("wild", function()
		it("6 the string of one that floated is gone while somebody else has it in a ring", function()
			local at = {}
			local h = t.TestKernel.new({
				systems = { "big", "land", "friends", "wild" },
				stubs = {
					Mount = {
						Where = function(_, player)
							return at[player]
						end,
						Lead = function()
							return nil
						end,
						Noticed = function()
							return 0.01
						end,
						Busy = function()
							return nil
						end,
						Within = function()
							return {}
						end,
					},
				},
				startTime = 1_800_000_720,
			})
			local p = h:Join()
			local Wild, Land = h:System("Wild"), h:System("Land")
			h:Advance(((12 - Land:Hour()) % 24) * t.Content("Lands").DAY / 24)
			at[p] = { x = 335, z = 330, r = 0, land = "toon" }
			local c = t.ClientHarness.new(h, p, { clients = { "big", "land", "wild" } })
			local y = Land:Height(335, 330)
			c.character.PrimaryPart.CFrame = CF.new(335, y + 3, 330)
			c.world.workspace.CurrentCamera.CFrame = CF.lookAt(V3.new(335, y + 16, 350), V3.new(335, y, 300))
			local function go(seconds)
				for _ = 1, seconds * 30 do
					c:Advance(FRAME, FRAME)
				end
			end
			local key = Wild:Spawn({ line = "drizzlet", stuff = "ink", size = 1, x = 335, z = 310 })
			go(3)
			Wild:Tell(key, "float", 60)
			go(5)
			expect(#named(c, "wild/string")).toBe(1) -- control: it hangs on its string
			expect(Wild:Hold(key, "ring")).toBe(true)
			go(4)
			expect(#named(c, "wild/string")).toBe(0)
		end)
	end)
end
