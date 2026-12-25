-- The things of the lands in her right hand (Wear/hand): whole, out of her head, and each does something when she uses it. The same
-- questions as systems/hero/tests/held.spec asks of the things that live there.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Palettes = t.Shared("HeroWings", "Palettes")
	local Poses, Figure, Sway = Wear.Poses, Wear.Figure, Wear.Sway
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 30

	local ids = {}
	for _, file in t.Loader.dirs[t.Root .. "/systems/hero_wear/src/shared/Wear/hand"] do
		local id = string.match(file, "^(%w+)%.luau$")
		if id then
			table.insert(ids, id)
		end
	end
	table.sort(ids)

	local function thing(id: string): (any, any)
		local piece = t.Shared("HeroWear", "Wear.hand." .. id)
		local look = Palettes[piece.set] or Palettes.stillwet -- (what one wins from a champion belongs to no set)
		local w = Wear.new(look.colours)
		w.flat = "cloth"
		w:Make(piece, look)
		local hero = w:Finish()
		for _, chain in hero.chains do
			if chain.name == "held" then
				return hero, chain
			end
		end
		error(id .. " has no bones of its own")
	end
	local function play(
		hero: any,
		name: string,
		steps: number,
		event: string?,
		each: (number, any, any) -> ()
	)
		local mover, sway = Poses.new("stand"), Sway.new(hero.chains)
		mover.Hold = true
		mover:Set(name)
		local out = Figure.rest()
		for step = 1, steps do
			mover:Step(FRAME)
			Figure.solve(mover:Root(CFrame.new()), mover.angles, out)
			sway:Step(FRAME, out, {
				wings = mover.wings,
				hands = mover.hands,
				wind = if name == "fly" then Vector3.new(0, 12, 20) else Vector3.zero,
				event = if step >= 15 then event else nil,
				since = (step - 15) * FRAME,
			})
			each(step, sway, out)
		end
	end

	describe("Hero, the things of the lands in her hand", function()
		for _, id in ids do
			it(id .. " stays whole and out of her face", function()
				local hero, own = thing(id)
				for _, name in { "stand", "walk", "run", "fly" } do
					local deep = 0
					play(hero, name, 75, nil, function(step, sway, out)
						for _, bone in own.bones do
							local p = sway.warps[bone].Position
							if p ~= p or p.Magnitude > 40 then
								error(name .. ": a part of it flies off")
							end
						end
						if step < 30 or step % 6 ~= 0 then
							return
						end
						local skull = Figure.warp(out, CFrame.identity, Figure.INDEX.neck) * Figure.M.head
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
								deep = math.max(deep, 0.8 - (sum - skull).Magnitude)
							end
						end
					end)
					if deep > 0 then
						error(string.format("%s: %.2f studs into her head", name, deep))
					end
				end
			end)

			it(id .. " does something of its own when she uses it", function()
				local hero, own = thing(id)
				local function film(event: string?): { any }
					local seen = {}
					play(hero, "stand", 60, event, function(step, sway)
						seen[step] = {}
						for n, bone in own.bones do
							seen[step][n] = sway.warps[bone]
						end
					end)
					return seen
				end
				local calm, used, most = film(nil), film("use"), 0
				for step = 15, 60 do
					for n = 1, #calm[step] do
						local a, b, at = calm[step][n], used[step][n], own.points[n]
						most = math.max(most, 1 - a.LookVector:Dot(b.LookVector), (a * at - b * at).Magnitude)
					end
				end
				expect(most > 0.08).toBe(true)
			end)
		end
	end)
end
