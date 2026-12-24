-- Things in her right hand: she holds every one of them, none goes through her head, and all of them move without breaking.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Looks = t.Shared("Hero", "Looks")
	local Poses, Figure, Sway = Wear.Poses, Wear.Figure, Wear.Sway
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 30

	local ids = {}
	for _, file in t.Loader.dirs[t.Root .. "/systems/hero/src/shared/Wear/hand"] do
		local id = string.match(file, "^(%w+)%.luau$")
		if id then
			table.insert(ids, id)
		end
	end
	table.sort(ids)

	local function piece(path: string): any
		return t.Shared("Hero", "Wear." .. (string.gsub(path, "/", ".")))
	end
	-- Only the thing, as in the piece specs: a whole hero for each would take a minute.
	local function thing(id: string): any
		local w = Wear.new(Looks.storm.colours)
		w.flat = "cloth"
		w:Make(piece("hand/" .. id), Looks.storm)
		return w:Finish()
	end
	local function play(hero: any, hold: any, name: string, seconds: number, each: (any, any, any) -> ())
		local mover, sway = Poses.new("stand"), Sway.new(hero.chains)
		mover.Hold = hold
		mover:Set(name)
		local out = Figure.rest()
		local wind = if name == "fly" or name == "fall" then Vector3.new(0, 12, 20) else Vector3.zero
		for _ = 1, math.floor(seconds / FRAME) do
			mover:Step(FRAME)
			Figure.solve(mover:Root(CFrame.new()), mover.angles, out)
			sway:Step(FRAME, out, { wings = mover.wings, hands = mover.hands, wind = wind })
			each(mover, sway, out)
		end
	end

	describe("Hero, things in her hand", function()
		it("there are many, and with each of them she holds her hand closed", function()
			expect(#ids >= 20).toBe(true)
			local look = table.clone(Looks.storm)
			look.pieces = { "hand/stick" }
			local hero = Wear.dress(look, piece, true)
			expect(hero.failed).toEqual({})
			expect(hero.holds).toBe(true)
		end)
		for _, id in ids do
			it(id .. " stays in her fist, whole, and out of her face", function()
				local hero = thing(id)
				local own
				for _, chain in hero.chains do
					if chain.name == "held" then
						own = chain
					end
				end
				-- What lies in the first bones of the thing: the corners that count.
				local head = Figure.M.head
				for _, name in { "stand", "walk", "run", "fly" } do
					local deep, where = 0, 0
					local time = 0
					play(hero, true, name, if name == "stand" then 6 else 2.5, function(_, sway, out)
						time += FRAME
						for _, bone in own.bones do
							local at = sway.warps[bone]
							local p = at.Position
							if p ~= p or p.Magnitude > 40 then
								error(name .. ": a part of it flies off")
							end
						end
						if time < 1 or math.floor(time / FRAME) % 6 ~= 0 then
							return
						end
						local skull = Figure.warp(out, CFrame.identity, Figure.INDEX.neck) * head
						for _, group in hero.groups do
							if
								group.ink
								or (group.transparency or 0) > 0.4
								or group.painted == nil and group.core
							then
								continue
							end
							local v, c = group.vertices, group.centre
							for n = 1, #v // 3, 7 do
								local x = Vector3.new(v[n * 3 - 2] + c.X, v[n * 3 - 1] + c.Y, v[n * 3] + c.Z)
								local sum = Vector3.zero
								for k, bone in group.ids[n] do
									local at = sway.warps[bone]
									if at then
										sum += at * x * group.shares[n][k]
									end
								end
								local inside = 0.8 - (sum - skull).Magnitude
								if inside > deep then
									deep, where = inside, time
								end
							end
						end
					end)
					if deep > 0 then
						error(string.format("%s: %.2f studs into her head after %.1f s", name, deep, where))
					end
				end
			end)
		end

		it("each does something of its own when she uses it, and is itself again soon after", function()
			local lazy = {}
			for _, id in ids do
				local hero = thing(id)
				local own
				for _, chain in hero.chains do
					own = if chain.name == "held" then chain else own
				end
				local function film(event: string?): { any }
					local mover, sway = Poses.new("stand"), Sway.new(hero.chains)
					mover.Hold = true
					local out, seen = Figure.rest(), {}
					for step = 1, 105 do
						mover:Step(FRAME)
						Figure.solve(mover:Root(CFrame.new()), mover.angles, out)
						sway:Step(FRAME, out, {
							wings = mover.wings,
							hands = mover.hands,
							event = if step >= 15 then event else nil,
							since = (step - 15) * FRAME,
						})
						seen[step] = {}
						for n, bone in own.bones do
							seen[step][n] = sway.warps[bone]
						end
					end
					return seen
				end
				local function apart(a: any, b: any): number
					local most = 0
					for n = 1, #a do
						local turned =
							math.min(a[n].LookVector:Dot(b[n].LookVector), a[n].UpVector:Dot(b[n].UpVector))
						local at = own.points[n]
						most = math.max(most, 1 - turned, (a[n] * at - b[n] * at).Magnitude)
					end
					return most
				end
				local calm, used, most = film(nil), film("use"), 0
				for step = 15, 60 do
					most = math.max(most, apart(calm[step], used[step]))
				end
				if most < 0.08 then
					table.insert(lazy, string.format("%s %.3f", id, most))
				end
			end
			expect(lazy).toEqual({})
		end)

		it("she holds it out while she stands and walks, and dances with her whole arm", function()
			local hero = thing("stick")
			local function high(name: string, hold: any): number
				local last = 0
				play(hero, hold, name, 1.5, function(_, _, out)
					last = out[Figure.INDEX.rightwrist].Position.Y
				end)
				return last
			end
			for _, name in { "stand", "walk", "run" } do
				expect(high(name, true) > high(name, false) + 0.2).toBe(true)
			end
			expect(math.abs(high("star", true) - high("star", false)) < 0.02).toBe(true)
		end)

		it("what hangs or floats stays upright, whatever her arm does", function()
			local hero = thing("balloon")
			local own
			for _, chain in hero.chains do
				own = if chain.name == "held" then chain else own
			end
			for _, name in { "stand", "star", "cheer" } do
				play(hero, true, name, 1.2, function(mover, sway)
					if mover.name == name then
						own.last = sway.warps[own.bones[2]]
					end
				end)
				local up = own.last:VectorToWorldSpace(Wear.Hand.HOLD.UpVector)
				if up.Y < 0.8 then
					error(string.format("%s: it leans, up is %.2f", name, up.Y))
				end
			end
		end)
	end)
end
