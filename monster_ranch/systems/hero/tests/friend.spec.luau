-- Companions beside her left shoulder: each is whole, keeps out of her head whatever she does, is glad when something nice happens
-- and hides behind her when something frightens it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Looks = t.Shared("Hero", "Looks")
	local Poses, Figure, Sway = Wear.Poses, Wear.Figure, Wear.Sway
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 30

	local ids = {}
	for _, file in t.Loader.dirs[t.Root .. "/systems/hero/src/shared/Wear/friend"] do
		local id = string.match(file, "^(%w+)%.luau$")
		if id then
			table.insert(ids, id)
		end
	end
	table.sort(ids)

	local function piece(path: string): any
		return t.Shared("Hero", "Wear." .. (string.gsub(path, "/", ".")))
	end
	local function friend(id: string): any
		local w = Wear.new(Looks.storm.colours)
		w:Make(piece("friend/" .. id), Looks.storm)
		local hero = w:Finish()
		local own
		for _, chain in hero.chains do
			own = if chain.name == "held" then chain else own
		end
		return hero, own
	end
	local WIND = {
		walk = Vector3.new(0, 0, 9),
		run = Vector3.new(0, 0, 22),
		fly = Vector3.new(0, 12, 40),
		fall = Vector3.new(0, 34, 0),
	}
	local function play(
		hero: any,
		name: string,
		seconds: number,
		event: string?,
		each: (any, any, number) -> ()
	)
		local mover, sway = Poses.new("stand"), Sway.new(hero.chains)
		mover:Set(name)
		local out = Figure.rest()
		for step = 1, math.floor(seconds / FRAME) do
			mover:Step(FRAME)
			Figure.solve(mover:Root(CFrame.new()), mover.angles, out)
			sway:Step(FRAME, out, {
				wings = mover.wings,
				hands = mover.hands,
				wind = WIND[name] or Vector3.zero,
				event = if step >= 15 then event else nil,
				since = (step - 15) * FRAME,
			})
			each(sway, out, step)
		end
	end

	describe("Hero, companions", function()
		it("there are sixteen, and the look knows that she has one", function()
			expect(#ids >= 16).toBe(true)
			local look = table.clone(Looks.storm)
			look.pieces = { "friend/crumb" }
			local hero = Wear.dress(look, piece, true)
			expect(hero.failed).toEqual({})
			expect(hero.friend).toBe(true)
			expect(hero.holds == true).toBe(false)
		end)

		for _, id in ids do
			it(id .. " floats beside her, whole, and never into her head", function()
				local hero, own = friend(id)
				local head = Figure.M.head
				for name, event in
					{ stand = false, run = false, fly = false, fall = false, cheer = "love", bump = "fright" }
				do
					if not (Poses.ROWS[name] or Poses.ACTS[name]) then
						continue
					end
					local deep, when = 0, 0
					play(hero, name, if name == "stand" then 7 else 3, event or nil, function(sway, out, step)
						local at = sway.warps[own.bones[1]] * own.points[1]
						if at ~= at or (at - out[Figure.INDEX.neck].Position).Magnitude > 5 then
							error(name .. ": it is lost")
						end
						if step < 20 or step % 5 ~= 0 then
							return
						end
						local skull = Figure.warp(out, CFrame.identity, Figure.INDEX.neck) * head
						for _, group in hero.groups do
							if group.ink or (group.transparency or 0) > 0.4 then
								continue
							end
							local v, c = group.vertices, group.centre
							for n = 1, #v // 3, 5 do
								local x = Vector3.new(v[n * 3 - 2] + c.X, v[n * 3 - 1] + c.Y, v[n * 3] + c.Z)
								local sum = Vector3.zero
								for k, bone in group.ids[n] do
									local warp = sway.warps[bone]
									if warp then
										sum += warp * x * group.shares[n][k]
									end
								end
								local inside = 0.8 - (sum - skull).Magnitude
								if inside > deep then
									deep, when = inside, step * FRAME
								end
							end
						end
					end)
					if deep > 0 then
						error(string.format("%s: %.2f studs into her head after %.1f s", name, deep, when))
					end
				end
			end)
		end

		it("turns once around for joy, and goes behind her when something frightens it", function()
			local hero, own = friend("crumb")
			local function film(event: string?): { any }
				local seen = {}
				play(hero, "stand", 2.4, event, function(sway, _, step)
					seen[step] = sway.warps[own.bones[1]]
				end)
				return seen
			end
			local calm, glad, scared = film(nil), film("love"), film("fright")
			local back, behind = 1, 0
			for step = 15, #calm do
				back = math.min(back, calm[step].LookVector:Dot(glad[step].LookVector))
				local at = own.points[1]
				behind = math.max(behind, (scared[step] * at).Z - (calm[step] * at).Z)
			end
			expect(back < -0.8).toBe(true) -- its back was towards one once
			expect(behind > 0.6).toBe(true)
			expect((glad[#glad].Position - calm[#calm].Position).Magnitude < 0.12).toBe(true)
			expect((scared[#scared].Position - calm[#calm].Position).Magnitude < 0.12).toBe(true)
		end)
	end)
end
