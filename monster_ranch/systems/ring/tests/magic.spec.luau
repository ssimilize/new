-- What one sees of powers, stuffs and all sixteen pairs of bodies: nothing throws, nothing stays behind.
return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Tricks = t.Shared("Ring", "Tricks")
	local FRAME = 1 / 30

	-- The powers are here only to be drawn with: that their own client half has no Mount is meant.
	local function problems(c)
		local list = {}
		for _, one in c:Problems() do
			if not string.find(one, "Powers disabled", 1, true) then
				table.insert(list, one)
			end
		end
		return list
	end

	local function fight()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" } }, 12)
		local c = t.ClientHarness.new(m.h, p, {
			viewport = t.Roblox.Vector2.new(568, 320),
			clients = { "big", "ring", "powers" },
		})
		c:Advance(0.3)
		local scripts = c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems
		local Play = c:require(scripts.Powers.Play)
		local function nothing() end
		c.kernel._systems.Powers = {
			state = "ready",
			module = {
				Stage = function(_, options)
					options.say = function(text)
						return text
					end
					options.thing, options.root = nothing, nothing
					return Play.new(options)
				end,
			},
		}
		-- Nobody taps here, so a fight is lost after some twelve seconds: whoever shows more than that asks for the next one.
		local function again()
			local Ring = c.kernel:Get("Ring")
			if Ring:Show() then
				c.world:Run(function()
					Ring:Leave()
				end)
				for _ = 1, 60 do -- she takes her leave first
					if not Ring:Show() then
						break
					end
					c:Advance(0.1, FRAME)
				end
			end
			m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 2 }) })
			c:Advance(0.3)
			local show = Ring:Show()
			expect(show ~= nil).toBe(true)
			return show, show.people["u" .. p.UserId].fighter
		end
		local show, me = again()
		return c, show, me, again
	end

	local function drawings(c, show)
		local signs = {}
		for name in c:require(c.world.game:GetService("ReplicatedStorage").Systems.Ring.Kit.Signs) do
			table.insert(signs, name)
		end
		require("./Drawings")(show.ctx.World.Kit, signs, function()
			c:Advance(FRAME, FRAME)
		end)
	end

	it("shows the twelve powers", function()
		local c, show, me, again = fight()
		for power in Tricks.Powers do
			show, me = again()
			for _, told in { { won = true }, { won = false, slid = true }, { won = false } } do
				c.world:Run(function()
					show.magic:Ready(me, power, show.it)
				end)
				c:Advance(0.2, FRAME)
				expect(show.magic.ready[me] ~= nil).toBe(true)
				c.world:Run(function()
					show.magic:Use(power, me, show.it, told)
				end)
				c:Advance(0.4, FRAME)
				c.world:Run(function()
					show.magic:Beat()
				end)
				c:Advance(0.1, FRAME)
			end
		end
		c.world:Run(function()
			show.magic:Clear()
		end)
		c:Advance(0.1, FRAME)
		expect(next(show.magic.uses) == nil).toBe(true)
		expect(show.magic:Count()).toBe(0)
		expect(problems(c)).toEqual({})
	end)

	it("shows the nine stuffs, echoes and wonders", function()
		local c, show, me = fight()
		c.world:Run(function()
			for stuff in Tricks.Traits do
				show.magic:Shows(stuff, me, show.it)
				show.magic:Shows(stuff, show.it, me)
			end
			show.magic:_trap(me, t.Roblox.Color3.new(1, 1, 1))
			show.magic:Duet("bolt", "cloud", show.it)
			show.magic:Duet("bolt", "slam", show.it) -- no pair
			show.magic:Beat()
		end)
		c:Advance(0.4, FRAME)
		expect(show.magic.traps[me] ~= nil).toBe(true)
		c.world:Run(function()
			show.magic:Sprung(me, show.it)
			show.magic:Beat() -- what wool, drops and paint hold begins with the beat after the clash
		end)
		c:Advance(0.2, FRAME)
		expect(next(show.magic.holds) ~= nil).toBe(true)
		c.world:Run(function()
			show.magic:Beat()
		end)
		expect(show.magic.traps[me] == nil).toBe(true)
		expect(next(show.magic.holds) == nil).toBe(true)
		c:Advance(0.2, FRAME)
		expect(problems(c)).toEqual({})
	end)

	it("stays inside forty parts, and two seconds later nothing of it is left", function()
		local c, show, me, again = fight()
		local magic = show.magic
		local Traits =
			c:require(c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring.Traits)
		local function play(name, start, use)
			show, me = again()
			magic = show.magic
			c.world:Run(start)
			c:Advance(0.2, FRAME)
			c.world:Run(use)
			local most, drawn = 0, false
			for _ = 1, 60 do
				c:Advance(FRAME, FRAME)
				most = math.max(most, (magic:Count()))
				drawn = drawn or magic.signs:Count() > 0
			end
			assert(drawn, name .. ": nothing was drawn")
			assert(most <= 40, name .. ": " .. most .. " parts at once")
			c.world:Run(function()
				for _ = 1, 3 do
					magic:Beat()
				end
			end)
			c:Advance(2 * FRAME, FRAME)
			local parts, rims = magic:Count()
			assert(parts == 0 and rims == 0, name .. ": left " .. parts .. " parts, " .. rims .. " rims")
			assert(magic.lamp == nil, name .. ": its light is still on")
			assert(next(magic.acts) == nil, name .. ": a body is still held")
		end
		drawings(c, show)
		c:Advance(1, FRAME)
		for power in Tricks.Powers do
			play(power, function()
				magic:Ready(me, power, show.it)
			end, function()
				magic:Use(power, me, show.it, { won = true })
			end)
		end
		for stuff in Traits.of do
			play(stuff, function() end, function()
				magic:Shows(stuff, me, show.it)
			end)
		end
		expect(problems(c)).toEqual({})
	end)

	it("every pair of bodies has a meeting, and both are home when it ends", function()
		local c, show, me = fight()
		local Clashes =
			c:require(c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring.Clashes)
		local V = t.Roblox.Vector3.new
		c.world:Run(function()
			for w = 0, 3 do
				for l = 0, 3 do
					local row = Clashes.of(w, l)
					assert(row, w .. " against " .. l)
					local hw, hl = V(-5, 0, -30), V(8, 0, -40)
					local case = {
						w = me,
						l = show.it,
						hw = hw,
						hl = hl,
						m = hl:Lerp(hw, row.meet or 0.5),
						tw = 40,
						tl = -40,
						dw = ({ 2, 8, 26, 96 })[w + 1],
						dl = ({ 2, 8, 26, 96 })[l + 1],
						side = 1,
						stage = show.stand.stage,
						gone = {},
					}
					for step = -6, row.long / FRAME do
						row.pose(case, step * FRAME)
					end
					for _, cue in row.cues do
						cue[2](case)
					end
					local a, b = row.pose(case, row.long)
					assert(
						(a.at - hw).Magnitude < 0.06 * case.dw + 0.1,
						row.name .. ": the winner is not home"
					)
					assert(
						(b.at - hl).Magnitude < 0.06 * case.dl + 0.1,
						row.name .. ": the loser is not home"
					)
				end
			end
		end)
		expect(problems(c)).toEqual({})
	end)

	it("her power goes from the key to the clash, and holds the other one", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" } }, 12)
		local c = t.ClientHarness.new(m.h, p, { viewport = t.Roblox.Vector2.new(568, 320) })
		c:Advance(0.3)
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 3 }) })
		c:Advance(0.3)
		local show = c.kernel:Get("Ring"):Show()
		local me = show.people["u" .. p.UserId].fighter
		local pressed, held = false, false
		for _ = 1, 40 / FRAME do
			local plan = show.plans[show.beat]
			if plan and plan.turned and not show.answer and show.phase == "wait" then
				if not pressed and show:CanPower() then
					c:Press("Q")
					pressed = true
					expect(show.power).toBe(true)
					expect(show.magic.ready[me].power).toBe("bolt")
				end
				c.world:Run(function()
					c.kernel:Get("Big"):Tap(m:Right(p))
				end)
			end
			c:Advance(FRAME)
			held = held or show.magic.holds[show.it] ~= nil
			if held then
				break
			end
		end
		expect(pressed).toBe(true)
		expect(held).toBe(true)
		expect(show.magic.ready[me] == nil).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("film: it is seen the wrong way, runs backwards, and comes out right", function()
		local c, show = fight()
		local person = show.people[show.uid]
		c.world:Run(function()
			show.clashes[99] = { beat = 99, sides = { [show.uid] = { won = 1, shows = "film" } } }
			show:_meet(person, true, { beat = 99, ends = show.now + 0.2 })
		end)
		local words = {}
		for _ = 1, 3 / FRAME do
			c:Advance(FRAME)
			local now = show.meeting
			if not now or now.beat ~= 99 then
				break
			end
			local word = (if now.wins then "won" else "lost") .. (if now.back then " back" else "")
			if words[#words] ~= word then
				table.insert(words, word)
			end
		end
		expect(words).toEqual({ "lost", "lost back", "won" })
	end)
end
