-- The hero in the open world: Mount moves the monster, she rides it by herself, nobody tells her how (src/client/Saddle);
-- what happens to the light goes through her hands (Door), and each word of the door is a movement.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local FRAME = 1 / 30

	-- What carries her and nobody else: with the whole world this took longer than anybody waits for it.
	local WORLD = { "big", "land", "friends", "mount", "hero" }

	local function world(): any
		local h = t.TestKernel.new({ systems = WORLD })
		local Big = h:System("Big")
		function Big:Pool()
			return 12
		end
		local p = h:Join()
		h:Advance(1)
		local c = t.ClientHarness.new(h, p, { ground = false })
		local plain = table.clone(t.Shared("Hero", "Looks").storm)
		plain.pieces = {}
		c.kernel._systems.HeroStudio = {
			state = "ready",
			module = {
				Look = function()
					return plain
				end,
			},
		}
		local w: any = { h = h, c = c, p = p, V3 = t.Roblox.Vector3 }
		w.Mount, w.Hero, w.Big = c.kernel:Get("Mount"), c.kernel:Get("Hero"), c.kernel:Get("Big")
		for _ = 1, 80 do -- she is dressed when her pieces are there
			c:Advance(0.1)
			w.walker = w.Hero:Of()
			if w.walker and w.walker.Hero:Ready() then
				break
			end
		end
		expect(w.walker ~= nil).toBe(true)
		w.hero = w.walker.Hero
		local human = c.character:FindFirstChildOfClass("Humanoid")
		function w.push(x: number, z: number)
			RobloxMock.rawSet(human, "MoveDirection", w.V3.new(x, 0, z))
		end
		function w.go(seconds: number, each: (() -> ())?)
			for _ = 1, math.ceil(seconds / FRAME - 0.001) do
				c:Advance(FRAME, FRAME)
				if each then
					each()
				end
			end
		end
		-- What she has in her hands for a job.
		function w.tools(): { any }
			local found = {}
			for _, one in c.world.game:GetService("Workspace"):GetDescendants() do
				if string.find(one.Name, "tool_", 1, true) then
					table.insert(found, one)
				end
			end
			return found
		end
		function w.run(fn: () -> ())
			c.world:Run(fn)
		end
		-- What went wrong, but for what the kits of other systems say about themselves: their own specs ask for that.
		function w.wrong(): { string }
			local mine = {}
			for _, line in c:Problems() do
				if not string.find(line, "[Kit]", 1, true) and not string.find(line, "[Things]", 1, true) then
					table.insert(mine, line)
				end
			end
			return mine
		end
		-- How far she is in front of the monster as it was drawn in this frame.
		function w.before(): number
			local critter = w.Mount:Body()
			local drawn = critter.parts[1].CFrame * critter.locals[1]:Inverse()
			return (w.hero._place.Position - drawn.Position):Dot(drawn.LookVector)
		end
		return w
	end

	describe("Hero in the open world", function()
		it(
			"rides what Mount moves: in the same frame as one sees it, thrown by a pop and back again",
			function()
				local w = world()
				w.go(1)
				expect(w.walker:Riding()).toBe(true)
				expect(w.hero.Bond.now.size).toBe(w.Mount:Size())
				w.run(function()
					w.Big:Tap(1)
				end)
				local flew = false
				w.go(2, function()
					flew = flew or w.hero.Bond ~= nil and w.hero.Bond.Flying ~= nil
				end)
				expect(flew).toBe(true)
				expect(w.Mount:Size()).toBe(1)
				local still = w.before()
				-- At a gallop a horse makes two studs a frame: a rider who is a frame late or early is that far from her saddle.
				-- To the south of the first gate lie 120 studs without water.
				w.push(0, 1)
				for _ = 1, 8 do
					w.go(0.4)
					if w.hero.Bond.now.speed > 40 then
						break
					end
				end
				local ride = w.hero.Bond.now
				if ride.speed <= 40 then
					local at = w.Mount:Body().place.Position
					error(
						string.format(
							"only %.1f studs a second at %.0f %.0f %.0f",
							ride.speed,
							at.X,
							at.Y,
							at.Z
						)
					)
				end
				expect(ride.air).toBe(false)
				local sum, n = 0, 0
				w.go(0.7, function()
					sum += w.before()
					n += 1
				end)
				expect(math.abs(sum / n - still)).toBeLessThan(0.9)
				w.push(0, 0)
				w.go(1)
				expect(w.hero.Bond.now.speed).toBeLessThan(3)
				-- Up to its middle in water it swims, and her feet come up; when the water has gone she sits as before.
				local Land = w.c.kernel:Get("Land")
				local wet = w.Mount:Body().place.Position.Y + 0.6 * w.Mount:Body().height
				local was, weather = Land.Water, Land.Weather
				function Land.Water()
					return wet
				end
				-- In frost it would stand on the ice.
				function Land.Weather()
					return "clear"
				end
				w.go(1.5)
				if w.hero.Bond.now.swim <= 0.9 then
					local now, at = w.hero.Bond.now, w.Mount:Body().place.Position
					error(
						string.format(
							"swims only %.2f (told %s): she is at %.1f, the water at %.1f, falls %.1f, air %s",
							now.swim,
							tostring(w.walker:Carried().ride.swim),
							at.Y,
							wet,
							w.walker:Carried().ride.vy,
							tostring(w.walker:Carried().ride.air)
						)
					)
				end
				expect(w.hero.Bond:_name(w.hero.Bond.now, 0, FRAME)).toBe("rideswim")
				Land.Water, Land.Weather = was, weather
				w.go(1.5)
				expect(w.hero.Bond.now.swim).toBe(0)
				-- Flat in a gap she lies on its neck; on her own paint, faster than anybody runs, she takes her hands off.
				local bond = w.hero.Bond
				expect(bond:_name({ size = 1, flat = true, turn = 0, vy = 0 }, 0, FRAME)).toBe("rideduck")
				expect(bond:_name({ size = 1, turn = 0, vy = 0 }, 1.8, FRAME)).toBe("rideslide")
				expect(bond:_name({ size = 2, turn = 0, vy = 0 }, 1.8, FRAME)).toBe("towerslide")
				-- Thrown by a trampoline: she knows that she flies, and that she is down again.
				w.run(function()
					w.Mount:Fling(90)
				end)
				local air, out = false, 0
				w.go(3, function()
					air = air or w.hero.Bond.now.air
					out += if w.hero.Bond.Flying then 1 else 0
				end)
				expect(air).toBe(true)
				expect(out > 8).toBe(true) -- out of the saddle, as by a pop
				expect(w.hero.Bond.Flying).toBe(nil)
				-- A jump of its own does not do that.
				w.run(function()
					w.Mount:Fling(60)
				end)
				w.go(2.5, function()
					expect(w.hero.Bond.Flying).toBe(nil)
				end)
				expect(w.hero.Bond.now.air).toBe(false)
				expect(w.wrong()).toEqual({})
			end
		)

		it("moves the light with her hands, and knows every word that is asked of her", function()
			local w = world()
			w.go(1)
			-- Into the one she rides: both palms go down before it throws her.
			local fed = false
			w.run(function()
				w.Big:Tap(1)
			end)
			w.go(0.4, function()
				fed = fed or w.hero:Deeds() == "feed"
			end)
			expect(fed).toBe(true)
			w.go(2)
			-- Out of something that stands there, and into it again.
			local thing = { at = w.V3.new(20, 0, 0), tall = 8 }
			function w.Big:Find()
				return thing
			end
			-- Somebody else did it, or nobody: my hands stay where they are.
			local whose = nil
			function w.Big:Giver()
				return whose
			end
			w.run(function()
				w.c.kernel:_cue("Big.Sized"):Fire("somewhere", 0, 1)
			end)
			w.go(0.1)
			expect(w.hero:Deeds()).toBe(nil)
			whose = w.c.localPlayer.UserId
			-- { it was, it is now, what her hands do }
			for _, row in { { 1, 0, "pull1" }, { 0, 1, "pour1" }, { 1, 2, "pour3" } } do
				w.run(function()
					w.c.kernel:_cue("Big.Sized"):Fire("somewhere", row[2], row[1])
				end)
				w.go(0.1)
				expect({ row[3], w.hero:Deeds() }).toEqual({ row[3], row[3] })
				w.go(3)
				expect(w.hero:Deeds()).toBe(nil)
			end
			-- A finger on it: she has it by its light until it lets go.
			w.run(function()
				w.Hero:Held("somewhere", nil, nil, 0.4)
			end)
			w.go(0.4)
			expect(string.sub(w.hero:Deeds() or "", 1, 5)).toBe("reach")
			w.run(function()
				w.Hero:Held(false)
			end)
			w.go(0.4)
			expect(w.hero:Deeds()).toBe(nil)
			-- Big says it by itself, nobody has to call.
			w.run(function()
				w.c.kernel:_cue("Big.Held"):Fire("somewhere", thing.at, thing.tall, 0.5)
			end)
			w.go(0.2)
			expect(string.sub(w.hero:Deeds() or "", 1, 5)).toBe("reach")
			w.run(function()
				w.c.kernel:_cue("Big.Held"):Fire(false)
			end)
			w.go(0.4)
			expect(w.hero:Deeds()).toBe(nil)
			local critter = w.Mount:Body()
			local at = w.V3.new(10, 3, 5)
			local words = {
				{ "reach", { at = at, want = 0.5 } },
				{ "reach", { at = at, want = 0.5, size = 3 } },
				{ "haul", { at = at } },
			}
			for count in { 1, 3, 8 } do
				table.insert(words, { "pull", { at = at, count = count } })
				table.insert(words, { "pour", { at = at, count = count } })
			end
			for size = 0, 3 do
				table.insert(words, { "call", { size = size } })
			end
			for _, power in t.Content("Powers").List do
				table.insert(words, { "power", { id = power.id } })
			end
			for _, game in
				{ "", "rub", "scratch", "rock", "lift", "still", "tickle", "hum", "look", "sneeze", "cheek" }
			do
				table.insert(words, { "hold", { critter = critter, game = game } })
			end
			for place in w.c:require(w.c.world.game:GetService("ReplicatedStorage").Systems.Work.Places).of do
				table.insert(words, { "job", { id = place } })
			end
			for id in { wave = 1, laugh = 1, dance = 1, sit = 1, cheer = 1, help = 1, thank = 1, hide = 1 } do
				table.insert(words, { "feel", { id = id } })
			end
			for _, word in words do
				local took
				w.run(function()
					took = w.Hero:Do(word[1], word[2])
				end)
				expect({ word[1], word[2].id or word[2].game or word[2].size, took }).toEqual({
					word[1],
					word[2].id or word[2].game or word[2].size,
					true,
				})
				w.go(0.2)
				w.run(function()
					w.Hero:Do("stop")
				end)
				w.go(0.2)
			end
			expect(w.walker:Riding()).toBe(true)
			-- For a job she has its tool, near her hands and nowhere else; it is gone with the job, and with a job cut short.
			for _, cut in { false, true } do
				w.run(function()
					w.Hero:Do("job", { id = "dye" })
				end)
				w.go(0.5)
				local have = w.tools()
				expect(#have > 0).toBe(true)
				local hand = w.hero:At("rightwrist").Position
				expect((have[1]:GetPivot().Position - hand).Magnitude).toBeLessThan(3)
				if cut then
					w.run(function()
						w.Hero:Do("stop")
					end)
					w.go(0.3)
				else
					w.go(2.5)
				end
				expect(#w.tools()).toBe(0)
			end
			-- Six ways to win, never the same twice in a row.
			local last
			for _ = 1, 12 do
				w.run(function()
					w.Hero:Do("won")
				end)
				w.go(0.1)
				local now = w.hero:Deeds()
				expect(now ~= nil and now ~= last).toBe(true)
				last = now
			end
			-- Every power of a monster has its own call, and she makes it when the power is used; a machine calls nobody.
			local Calls = t.Package("Wear").Poses.Calls
			local function cast(power: string, from: boolean)
				w.run(function()
					w.Hero:Do("stop")
					w.c.kernel
						:_cue("Powers.Cast")
						:Fire({ power = power, user = w.p.UserId, step = 1, from = from })
				end)
				return w.hero:Deeds()
			end
			for _, power in t.Content("Powers").List do
				expect(cast(power.id, true)).toBe(nil)
				expect(Calls.POWER[power.id] ~= nil).toBe(true)
				expect(cast(power.id, false)).toBe(Calls.POWER[power.id])
			end
			-- For a minute one sees on her how it went; a fight that nobody has shown yet she shows by herself.
			expect(w.hero._spirit).toBe("won")
			w.run(function()
				w.Hero:Do("stop")
			end)
			w.go(9)
			w.walker.shown = nil -- a minute has gone by: this is another fight
			w.run(function()
				w.c.kernel:_cue("Ring.Ended"):Fire(false)
			end)
			w.go(0.1)
			expect(string.sub(w.hero:Deeds() or "", 1, 4)).toBe("lost")
			expect(w.hero._spirit).toBe("lost")
			local down = 0
			w.go(7, function()
				down = math.min(down, w.hero._pride or 0)
			end)
			expect(down < -0.7).toBe(true) -- and in her back, when she has shown it
			-- A feeling of the wheel is told to everybody; one that stays ends when it is chosen again.
			local before = #w.h:Events(w.p, "Hero.Felt")
			w.run(function()
				expect(w.Hero:Feel("sit")).toBe(true)
			end)
			w.go(0.6)
			local sits = w.hero:Deeds() or w.walker._gesture
			expect(sits == "doze" or sits == "rest").toBe(true)
			w.run(function()
				w.Hero:Feel("sit")
			end)
			w.go(0.6)
			expect(w.hero:Deeds()).toBe(nil)
			local told = w.h:Events(w.p, "Hero.Felt")
			expect(#told - before).toBe(2)
			expect(told[#told].payload).toEqual({ user = w.p.UserId, id = "none", n = 1 })
			expect(w.Hero:Feel("hungry")).toBe(false)
			expect(w.Hero:Do("no such word")).toBe(false)
			expect(w.Hero:Do("won", nil, 987654)).toBe(false)
			w.go(4)
			expect(w.wrong()).toEqual({})
		end)
	end)
end
