return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Config = t.Shared("Ring", "Config")
	local FRAME = 1 / 30

	-- A phone in a fight against a wild one of this size.
	local function phone(size: number, lights: number, options: any?)
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat", stuff = "ink", start = 3 } }, lights)
		local c = t.ClientHarness.new(m.h, p)
		c:Advance(0.3)
		local key = m:Wild({ line = "budling", stuff = "ink", size = size, x = 20, z = 0 })
		local ring = c.kernel:Get("Ring")
		if not (options and options.later) then
			m.h:Call(p, "Ring.Challenge", { key = key })
			c:Advance(0.2)
		end
		return m, p, c, ring, key
	end

	local function until_(c, seconds: number, fn: () -> boolean): boolean
		for _ = 1, seconds / FRAME do
			if fn() then
				return true
			end
			c:Advance(FRAME)
		end
		return false
	end

	-- Taps what beats the foe as soon as it has changed.
	local function player(m, p, c, ring)
		local show = ring:Show()
		local plan = show and show.plans[show.beat]
		if plan and plan.turned and not show.answer and show.phase == "wait" then
			local best = m:Right(p)
			if show:May(best) then
				c.world:Run(function()
					c.kernel:Get("Big"):Tap(best)
				end)
			end
		end
	end

	it(
		"whoever grows is whole in the picture from the first moment on: the lens goes back before the body does",
		function()
			local Places = t.Shared("Ring", "Places")
			local up = t.Roblox.Vector3.yAxis
			local _, _, c, ring = phone(3, 15)
			local show = ring:Show()
			until_(c, 6, function()
				return show.plans[1] ~= nil and show.plans[1].turned == true
			end)
			local me, it_ = show:_me(), show.it
			local function put(fighter, who: string, size: number, mine: number, its: number)
				local home, turn = Places.home(who, mine, its)
				fighter.size, fighter.tall, fighter.pop = size, Places.studs(size), nil
				fighter.home, fighter.at, fighter.turn = home, home, turn
			end
			local cut = {}
			c.world:Run(function()
				for its = 0, 3 do
					for was = 0, 2 do
						for size = was + 1, 3 do
							put(it_, "it", its, was, its)
							put(me.fighter, "me", was, was, its)
							show.its, show.mine, me.size = its, was, was
							show.lens:Go(was, its, true)
							show:_pop(me, size)
							for _ = 1, 30 do
								show:Step(1 / 60, show.now) -- the music stands still, only the pop goes on
								local body = me.fighter
								local top = body.at + up * body.tall * (body.body.press or 1)
								local _, y = Places.see(show.lens.at, top, 1)
								if y > 1 and body.pop then
									table.insert(cut, `{was} to {size} against {its}: {y}`)
								end
							end
							expect(me.fighter.tall).toBe(Places.studs(size))
						end
					end
				end
			end)
			expect(c.world.errors).toEqual({}) -- the runner swallows a fault, and then nothing was looked at
			expect(cut).toEqual({})
		end
	)

	it(
		"with reduced motion the lens never travels: it cuts, with a short shade, and never flickers",
		function()
			local m, p, c, ring = phone(2, 15, { later = true })
			c.kernel.Prefs.Motion(false)
			local shades, clock = {}, 0
			c.kernel.Core.Stage.Camera.Soften = function()
				table.insert(shades, clock)
			end
			for key in m.wild do
				m.h:Call(p, "Ring.Challenge", { key = key })
			end
			c:Advance(0.2)
			local Places = t.Shared("Ring", "Places")
			local stands = {}
			for mine = 0, 3 do
				for its = 0, 3 do
					local at = Places.lens(mine, its)
					stands[`{at.y} {at.z} {at.pitch}`] = true
				end
			end
			local travels, seen, beats = 0, {}, 0
			until_(c, 20, function()
				clock += FRAME
				local show = ring:Show()
				if show then
					local at = show.lens.at
					local name = `{at.y} {at.z} {at.pitch}`
					travels += if stands[name] then 0 else 1
					seen[name], beats = true, show.beat
					player(m, p, c, ring)
				end
				return show == nil and beats > 0
			end)
			expect(travels).toBe(0)
			local cuts = 0
			for _ in seen do
				cuts += 1
			end
			expect(cuts > 1).toBe(true)
			expect(#shades > 0).toBe(true)
			for n = 2, #shades do
				expect(shades[n] - shades[n - 1] >= 0.45).toBe(true)
			end
			expect(c:Problems()).toEqual({})
		end
	)

	it("answers my thumb in the same frame, and the server agrees", function()
		local m, p, c, ring = phone(2, 1)
		expect(ring:Fight() ~= nil).toBe(true)
		expect(until_(c, 5, function()
			return ring:Show().plans[1].turned == true
		end)).toBe(true)
		local show = ring:Show()
		expect(show.its).toBe(m:Row(p).foe.body)
		expect(show:May(0)).toBe(true)
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(0)
		end)
		expect(show.mine).toBe(0)
		expect(show.people["u" .. p.UserId].fighter.pop ~= nil).toBe(true)
		-- she thinks better of it, twice: the last word counts
		for _, size in { 1, 0 } do
			c:Advance(0.2)
			c.world:Run(function()
				c.kernel:Get("Big"):Tap(size)
			end)
			expect(show.mine).toBe(size)
		end
		c:Advance(0.1)
		expect(m:Row(p).beat).toBe(1) -- nothing is decided before the beat closes
		expect(show.stars).toBe(0)
		expect(until_(c, 3, function()
			return show.beat == 2
		end)).toBe(true)
		expect(show.stars).toBe(1)
		expect(c:Problems()).toEqual({})
	end)

	it("plays a whole fight to the lights in my hand, and leaves nothing behind", function()
		local m, p, c, ring = phone(2, 4)
		c.kernel.Core.Critters.Floor(function()
			return 0
		end)
		local eyes = require("../../../core/tests/BlindHelp")(c)
		local shrunk = 0

		local last = 2
		local seen = {}
		-- The lights are Big's: every one it has lent comes back to it.
		local lent, Big = 0, c.kernel:Get("Big")
		local most = 0
		local glow = Big.Glow
		Big.Glow = function(self, size)
			local light = glow(self, size)
			if light then
				lent += 1
				most = math.max(most, lent)
				local stop = light.Stop
				light.Stop = function(one)
					lent -= 1
					one.Stop = nil
					stop(one)
				end
			end
			return light
		end
		expect(until_(c, 60, function()
			local show = ring:Show()
			if show then
				eyes.look(FRAME)
				player(m, p, c, ring)

				seen[show.phase] = true
				if show.max < last then
					shrunk += last - show.max
					last = show.max
				end
			end
			return show == nil
		end)).toBe(true)
		eyes.good()
		expect(shrunk).toBe(2)
		expect(seen.over).toBe(true)

		expect(m.log[#m.log].detail.won).toBe(true)
		c:Advance(1)
		expect(c.world.workspace:FindFirstChild("Ring")).toBe(nil)
		expect(ring:Fight()).toBe(nil)
		expect(most > 0).toBe(true)
		expect(lent).toBe(0)
		expect(c:Problems()).toEqual({})
	end)

	it("the grass lies down, somebody small looks on, and what flies is a piece of this ground", function()
		local m, p, c, ring = phone(2, 3)
		c:Advance(4.4) -- it begins to lie down when both have landed; with the first question the guests duck once
		local show = ring:Show()
		local stand = show.stand
		local field, clods, folder = stand.field, stand.clods, stand.folder
		expect(#field.things > 35).toBe(true)
		expect(#field.guests).toBe(4)
		for _, one in field.things do
			expect(one.t > 0.27 and one.thing:GetPivot().Position.Y > -200).toBe(true)
		end
		expect(until_(c, 3, function() -- they come up: the bow has waited for all bodies
			for _, one in field.guests do
				if one.guest.down >= 0.1 then
					return false
				end
			end
			return true
		end)).toBe(true)
		-- Dust and flat things are small for their distance, and nothing cracks right before the lens.
		local place = { cframe = stand:Frame(t.Roblox.CFrame.new(0, 0, -40)), size = 9, count = 1 }
		local done, small = stand:_burst(place, { sprite = "wave", lie = true, size = 19 })
		expect(done).toBe(false)
		expect(small.size * 19 < 40 and place.size == 9).toBe(true)
		expect((stand:_burst(place, { sprite = "crack", lie = true }))).toBe(true)
		expect(select(2, stand:_burst(place, { sprite = "star" }))).toBeNil()
		-- The star of a hit between house and hill: 0.28 of the picture high, no more; and nothing else is touched.
		local camera = c.world.game:GetService("Workspace").CurrentCamera
		local away = (camera.CFrame.Position - place.cframe.Position).Magnitude
		local high = 2 * away * math.tan(math.rad(camera.FieldOfView) / 2)
		local rays = { sprite = "rays", size = { { 0, 2 }, { 0.3, 6 }, { 1, 6.5 } } }
		local star = select(2, stand:_burst({ cframe = place.cframe, size = 14 }, rays))
		expect(math.abs(star.size * 6.5 / high - 0.28) < 0.001).toBe(true)
		local little = high * 0.2 / 6.5
		expect(select(2, stand:_burst({ cframe = place.cframe, size = little }, rays))).toBeNil()
		local ducked, cheered, most, blocks = false, false, 0, 0
		expect(until_(c, 40, function()
			player(m, p, c, ring)
			for _, one in field.guests do
				ducked = ducked or one.guest.down > 0.5
				cheered = cheered or one.guest.cheer > 0
			end
			most = math.max(most, #clods.list)
			for _, part in c.world.workspace.StageFx:GetChildren() do
				blocks += if part.Name == "Debris" then 1 else 0
			end
			expect(#folder:GetDescendants() < 200).toBe(true) -- a flower that is not baked yet stands there in rough pieces
			return ring:Show() == nil
		end)).toBe(true)
		expect(ducked and cheered).toBe(true)
		expect(most > 3 and most <= 8).toBe(true)
		expect(blocks).toBe(0)
		expect(until_(c, 5, function()
			return folder.Parent == nil
		end)).toBe(true) -- it gets up again when they have gone
		expect(#field.things + #clods.list).toBe(0)
		expect(c:Problems()).toEqual({})
	end)

	it("comes back in the middle of a fight", function()
		local m, p, c, ring, key = phone(3, 12, { later = true })
		m.h:Call(p, "Ring.Challenge", { key = key })
		-- The phone was away for three beats: only now does it look at the fight.
		m.h:Advance(6.3)
		c:Advance(0.1)
		local show = ring:Show()
		expect(show ~= nil).toBe(true)
		expect(until_(c, 4, function()
			return show.plans[show.beat] ~= nil and show.plans[show.beat].turned == true
		end)).toBe(true)
		expect(show.beat).toBe(m:Row(p).beat)
		player(m, p, c, ring)
		c:Advance(0.2)
		expect(show.answer ~= nil).toBe(true)
		expect(c:Problems()).toEqual({})
	end)

	it("the bow waits while a body is still an egg on this phone, and goes on when it has hatched", function()
		local m, p, c, ring, key = phone(2, 1, { later = true })
		local Fighter =
			c:require(c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring.Fighter)
		local egg, ready = true, Fighter.Ready
		Fighter.Ready = function(self)
			return not egg and ready(self)
		end
		m.h:Call(p, "Ring.Challenge", { key = key })
		local at = m:Row(p).at -- when it would change without this
		c:Advance(1.7)
		local show = ring:Show()
		expect(math.abs(m:Row(p).at - at - Config.STAY) < 0.01).toBe(true) -- put off, on the server too
		expect(show.beat).toBe(1)
		expect(show.plans[1].turned).toBeNil()
		-- Meanwhile they sniff at each other and circle, both on the ground and in the picture.
		local far, low = 0, 0
		until_(c, 1.2, function()
			for _, fighter in { show.it, show.people["u" .. p.UserId].fighter } do
				far = math.max(far, (fighter.at - fighter.home).Magnitude / fighter.tall)
				low = math.min(low, fighter.pose and fighter.pose.pitch or 0)
			end
			return false
		end)
		expect(far > 0.05 and far < 0.6).toBe(true)
		expect(low < -5).toBe(true)
		egg = false
		expect(until_(c, 5, function()
			return show.plans[1].turned == true
		end)).toBe(true)
		for _, fighter in { show.it, show.people["u" .. p.UserId].fighter } do
			expect(fighter.pose).toBeNil() -- each in its place again
		end
		local late = m:Row(p).at - at
		expect(late > 2.8 and late < 3.4).toBe(true) -- and no longer than it took
		Fighter.Ready = ready
		expect(c:Problems()).toEqual({})
	end)

	it("the beat waits for the first tap of somebody new, on both sides alike", function()
		local m, p, c, ring = phone(2, 1)
		local show = ring:Show()
		expect(until_(c, 6, function()
			return show.plans[1] ~= nil and show.plans[1].held > 0.5
		end)).toBe(true)
		expect(show.phase).toBe("wait")
		c.world:Run(function()
			c.kernel:Get("Big"):Tap(0)
		end)
		expect(until_(c, 2, function()
			return show.stars == 1
		end)).toBe(true)
		expect(m:Row(p).beat).toBe(2)
		expect(c:Problems()).toEqual({})
	end)

	it(
		"begins so that nobody misses it: both hop in, the grass lies down, and the first question comes near",
		function()
			local _, _, c, ring = phone(2, 1)
			local show = ring:Show()
			local me, it = show:_me().fighter, show.it
			expect(show.enters ~= nil).toBe(true)
			expect(math.abs(me.at.X) > math.abs(me.home.X) + me.tall).toBe(true) -- not there yet, each on its side
			expect(it.at.X > it.home.X + it.tall / 2).toBe(true)
			expect(show.stand.field.size < 0).toBe(true)
			until_(c, 3, function()
				return show.enters == nil
			end)
			c:Advance(0.1)
			expect((me.at - me.home).Magnitude < 0.3 * me.tall).toBe(true)
			expect(show.stand.field.size >= 0).toBe(true)
			local near = 0
			until_(c, 2.5, function()
				near = math.max(near, it.near or 0)
				return false
			end)
			expect(near > 0.1).toBe(true)
			expect((it.near or 0) < 0.05).toBe(true) -- and it has gone back again
			expect(show:_quiet() > 0).toBe(true) -- the fight waits for me
			expect(c:Problems()).toEqual({})
		end
	)

	it("says nothing, and the other one waves its paw, yawns, sits down, and trots off", function()
		local m, _, c, ring = phone(2, 1)
		local show = ring:Show()
		local did, seen = {}, {}
		local real = show.it.Act
		show.it.Act = function(self, name, ...)
			table.insert(did, { name, show:_quiet() })
			return real(self, name, ...)
		end
		expect(until_(c, 110, function()
			if show:_quiet() > Config.WAVE then
				seen.hint = show:Hint() or seen.hint
				seen.near = math.max(seen.near or 0, show.it.near or 0)
			end
			seen.trots = seen.trots or show.trots ~= nil
			seen.far = math.max(seen.far or 0, show.it.at.X - show.it.home.X)
			return ring:Show() == nil
		end)).toBe(true)
		local first = {}
		for _, one in did do
			first[one[1]] = first[one[1]] or one[2]
		end
		expect(math.abs(first.wave - Config.WAVE) < 0.2).toBe(true)
		expect(math.abs(first.yawn - Config.YAWN) < 0.2).toBe(true)
		expect(math.abs(first.sit - Config.SITS) < 0.2).toBe(true)
		expect(seen.hint).toBe(0) -- what tickles a house breathes meanwhile
		expect(seen.near > 0.1).toBe(true)
		expect(seen.trots).toBe(true)
		expect(seen.far > show.it.tall).toBe(true)
		expect(m.log[#m.log].topic).toBe("Over")
		expect(m.log[#m.log].detail.draw).toBe(true)
		expect(m.log[#m.log].detail.beats).toBe(1)
		expect(m.held).toEqual({})
		expect(c:Problems()).toEqual({})
	end)

	it("a tap wakes it, however long it has waited", function()
		local m, p, c, ring = phone(2, 1)
		local show = ring:Show()
		until_(c, 40, function()
			return show:_quiet() > Config.YAWN + 4
		end)
		expect(show.lulls ~= nil).toBe(true)
		expect(until_(c, 12, function()
			player(m, p, c, ring)
			return show.beat >= 2
		end)).toBe(true)
		expect(show.lulls).toBeNil()
		expect(show.stars).toBe(1)
		expect(c:Problems()).toEqual({})
	end)

	it("an old hill feints: it pops twice, and what clashes is what stands there", function()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat", stuff = "ink", start = 3 } }, 8)
		m.at[p] = { x = 1300, z = -1300 }
		local c = t.ClientHarness.new(m.h, p)
		c:Advance(0.3)
		m.h:Call(p, "Ring.Challenge", { key = m:Wild({ line = "budling", size = 3, x = 1320, z = -1300 }) })
		c:Advance(0.2)
		local show, popped, twice = c.kernel:Get("Ring"):Show(), {}, 0
		until_(c, 40, function()
			player(m, p, c, c.kernel:Get("Ring"))
			local plan, beat = show.plans[show.beat], show.beat
			if show.over or not plan then
				return show.over ~= nil
			end
			if plan.turned and show.phase == "wait" and popped[beat] ~= show.its then
				twice += if popped[beat] then 1 else 0
				popped[beat] = show.its
			end
			local meets = show.clashes[beat]
			if show.meeting and meets and meets.foe then
				expect(show.its).toBe(meets.foe)
			end
			return twice >= 1 and beat > 3
		end)
		expect(twice >= 1).toBe(true)
		expect(c:Problems()).toEqual({})
	end)
end
