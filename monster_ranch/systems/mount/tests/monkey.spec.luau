-- A child with ten fingers: for a while it presses everything there is, at random, with a friend who does the same. Nothing may break, the
-- eye stays near her, she stands on something, both sides agree where she is, no light is lost, and she never sticks.
-- MONKEY=12 lune run scripts/test -- systems/mount/tests/monkey        so many children, a minute each; MONKEY=7:7 only the seventh
local process = require("@lune/process")
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local Rules, Stuffs, Rng = t.Content("Big"), t.Content("Stuffs"), t.Package("Rng")
	local Ground = t.Shared("Land", "Ground")
	local V3 = t.Roblox.Vector3

	local PLACES = {
		{ -445, 330 },
		{ -250, 341 },
		{ 14, -400 },
		{ -375, -310 },
		{ -60, 190 },
		{ -92, 366 },
		{ 190, 460 },
		{ -380, -60 },
	}

	local function child(seed: number, seconds: number)
		local rng = Rng.new(seed)
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
		local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
		local pool = rng:Int(3, 14)
		function Big:Pool()
			return pool
		end
		local p, q = h:Join(), h:Join()
		local c = t.ClientHarness.new(h, p)
		c:Advance(1)
		local mine, lights = c.kernel:Get("Mount"), c.kernel:Get("Big")
		local human = c.character:FindFirstChildOfClass("Humanoid")
		local function run(fn: () -> ())
			c.world:Run(fn)
		end
		local camera = c.world.game:GetService("Workspace").CurrentCamera
		-- the friend's Roblox body, which the engine would bring here
		local root
		run(function()
			local make = c.Instance.new
			local model = make("Model")
			root = make("Part")
			root.Name, root.Size, root.Anchored = "HumanoidRootPart", V3.new(2, 2, 1), true
			root.Parent = model
			make("Humanoid").Parent = model
			model.PrimaryPart = root
			model.Parent = c.world.workspace
			local other = RobloxMock.newInstance(c.world, "Player")
			RobloxMock.rawSet(other, "Name", "Friend")
			RobloxMock.rawSet(other, "UserId", q.UserId)
			RobloxMock.rawSet(other, "Character", model)
			RobloxMock.rawSet(other, "Parent", c.world.game:GetService("Players"))
		end)
		local function friend()
			local at = Mount:Where(q)
			root.CFrame = t.Roblox.CFrame.new(at.x, at.y + 3, at.z)
		end
		friend()
		local did = {}
		local function note(what: string)
			table.insert(did, what)
			if #did > 30 then
				table.remove(did, 1)
			end
		end
		local function bad(what: string)
			local at = mine:Place().Position
			error(
				string.format(
					"child %d: %s; size %d at %.0f %.0f %.0f. Before: %s | %s",
					seed,
					what,
					mine:Size(),
					at.X,
					at.Y,
					at.Z,
					table.concat(did, ", "),
					table.concat(t.warnings, " | ")
				)
			)
		end
		local function thumb(x: number, z: number)
			RobloxMock.rawSet(human, "MoveDirection", V3.new(x, 0, z))
		end
		local function put(who: any)
			local place = PLACES[rng:Int(1, #PLACES)]
			Mount:Put(who, place[1], Land:Height(place[1], place[2]), place[2], "spec", rng:Int(0, 6))
		end
		local held, round = false, false
		local MOVES: { { any } } = {
			{
				30,
				"runs",
				function()
					local a = rng:Int(0, 15) * math.pi / 8
					thumb(math.cos(a), math.sin(a))
				end,
			},
			{
				8,
				"stands",
				function()
					thumb(0, 0)
				end,
			},
			{
				16,
				"jumps",
				function()
					RobloxMock.rawSet(human, "Jump", true)
				end,
			},
			{
				14,
				"size",
				function()
					local size = rng:Int(0, 3)
					note("to " .. size)
					run(function()
						lights:Tap(size)
					end)
				end,
			},
			{
				12,
				"slides a thing",
				function()
					local at = mine:Place().Position
					local near = lights:Near(at.X, at.Z, 60)
					local thing = near[rng:Int(1, math.max(#near, 1))]
					if thing then
						local size = rng:Int(0, 3)
						note(thing.key .. " to " .. size)
						run(function()
							lights:Wish(thing.key, size, thing.natural)
						end)
					end
				end,
			},
			{
				5,
				"gets off or on",
				function()
					run(function()
						mine:Foot(not mine:Afoot())
					end)
				end,
			},
			{
				2,
				"cuddles",
				function()
					run(function()
						mine:Cuddle(true)
					end)
				end,
			},
			{
				6,
				"a bath",
				function()
					local stuff = Stuffs.List[rng:Int(1, #Stuffs.List)].id
					note(stuff)
					Mount:Dip(p, stuff)
				end,
			},
			{
				2,
				"somebody else puts her",
				function()
					put(p)
				end,
			},
			{
				2,
				"somebody has her",
				function()
					held = not held
					if held then
						Mount:Take(p, "monkey")
					else
						Mount:Give(p, "monkey")
					end
				end,
			},
			{
				2,
				"a round",
				function()
					round = not round
					Big:Play(p, if round then rng:Int(1, 8) else nil, "monkey")
				end,
			},
			{
				2,
				"the weather",
				function()
					Land:SetWeather("toon", ({ "clear", "aurora", "frost", "thunder" })[rng:Int(1, 4)], 30)
				end,
			},
			{
				4,
				"the friend climbs up",
				function()
					local at = Mount:Where(p)
					Mount:Put(q, at.x + 3, at.y, at.z, "spec", 0)
					h:Invoke(q, "Mount.Climb", { user = p.UserId })
					run(function()
						mine:Lift(q.UserId)
					end)
				end,
			},
			{
				3,
				"climbs up behind the friend",
				function()
					local at = Mount:Where(p)
					Mount:Put(q, at.x + 3, at.y, at.z, "spec", 0)
					h:Invoke(q, "Big.Size", { key = Mount:Lead(q), size = rng:Int(2, 3) })
					run(function()
						mine:Climb(q.UserId)
					end)
					h:Invoke(q, "Mount.Lift", { user = p.UserId })
				end,
			},
			{
				3,
				"the friend gets off",
				function()
					h:Invoke(q, "Mount.Off", {})
				end,
			},
			{
				3,
				"lends",
				function()
					run(function()
						lights:Lend(q.UserId, rng:Int(1, 2))
					end)
				end,
			},
		}
		local all = 0
		for _, move in MOVES do
			all += move[1]
		end

		local clock, large = 0, { 3, 0 }
		local function look(calm: boolean)
			if #c:Problems() > 0 then
				bad(table.concat(c:Problems(), " | "))
			end
			local at, eye = mine:Place().Position, camera.CFrame.Position
			if at ~= at or eye ~= eye then
				bad("a place that is no number")
			end
			local far = (at - eye).Magnitude
			-- up behind somebody one looks from as far as he does; and the eye has three seconds to come near
			local size = if Mount:Behind(p) then 3 else mine:Size()
			if size >= large[1] or clock - large[2] > 3 then
				large = { size, clock }
			end
			size = large[1]
			if far > 40 + Rules.SIZES[size + 1].studs * 3.2 then
				bad(string.format("the eye is %.0f away", far))
			end
			if at.Y < Ground.Height(at.X, at.Z) - 100 then
				bad("she falls through the ground")
			end
			if calm then
				local there = Mount:Where(p)
				local apart = math.sqrt((there.x - at.X) ^ 2 + (there.z - at.Z) ^ 2)
				if apart > 4 then
					bad(string.format("the server has her %.0f studs away", apart))
				end
			end
		end

		for second = 1, seconds do
			local pick = rng:Int(1, all)
			for _, move in MOVES do
				pick -= move[1]
				if pick <= 0 then
					note(move[2])
					move[3]()
					break
				end
			end
			for _ = 1, 10 do
				friend()
				c:Advance(0.1, 0.05)
				clock += 0.1
				look(false)
			end
			RobloxMock.rawSet(human, "Jump", false)
			if second % 20 == 0 then -- and now: does she still go where the thumb says?
				note("all quiet")
				if held then
					held = false
					Mount:Give(p, "monkey")
				end
				run(function()
					mine:Give("monkey")
				end)
				c:Request("Mount.Off", {}) -- not h:Invoke: news for her travels with the answer
				h:Invoke(q, "Mount.Off", {})
				thumb(0, 0)
				c:Advance(4, 0.05)
				clock += 4
				look(true)
				local most = 0
				for way = 0, 3 do
					local from = mine:Place().Position
					thumb(math.cos(way * math.pi / 2), math.sin(way * math.pi / 2))
					c:Advance(0.8, 0.05)
					most = math.max(most, (mine:Place().Position - from).Magnitude)
				end
				thumb(0, 0)
				if most < 3 then
					bad(
						string.format(
							"she is stuck, %.1f studs in four ways, busy here %s, there %s",
							most,
							tostring(mine:Busy()),
							tostring(Mount:Busy(p))
						)
					)
				end
			end
		end
	end

	-- in the suite one short one: she fell over a jelly bouncing on bare ground (24 Dec)
	local want = process.env.MONKEY or "2:2"
	local from, to = string.match(want, "^(%d+):(%d+)$")
	for seed = tonumber(from) or 1, tonumber(to) or tonumber(want) :: number do
		t.it("child " .. seed .. " presses everything, and nothing breaks", function()
			child(seed, if process.env.MONKEY then 60 else 21)
		end)
	end
end
