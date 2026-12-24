-- Everything that moves by itself on her (hats, wings, things in the hand, crumbs in the air) moves for two seconds in every way she
-- moves, and nothing breaks: a joint that does not exist or a spring that is written over stops her whole figure in the game, and no
-- other spec sees it (24 December: the coat and the hat of the Moon). All pieces of the houses clothes, hair and wings, by set.
-- Four files share the work (moves_1 .. moves_4). Near, because of heroes far away most things do not move by themselves.
return function(t, part: number, parts: number)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Palettes = t.Shared("HeroWings", "Palettes")
	local Poses, Figure, Sway = Wear.Poses, Wear.Figure, Wear.Sway
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 30

	local sets: { [string]: { string } } = {}
	local homes: { [string]: { string } } = {}
	for name, system in { hero_wear = "HeroWear", hero_hair = "HeroHair", hero_wings = "HeroWings" } do
		for place, files in t.Loader.dirs do
			local slot = string.match(place, "/systems/" .. name .. "/src/shared/Wear/(%w+)$")
			for _, file in if slot then files else {} do
				local id = string.match(file, "^(%w+)%.luau$")
				if id then
					local piece = t.Shared(system, "Wear." .. slot .. "." .. id)
					local set = piece.set or "of no set"
					sets[set] = sets[set] or {}
					table.insert(sets[set], slot .. "/" .. id)
					homes[slot .. "/" .. id] = { system, slot, id }
				end
			end
		end
	end
	local names = {}
	for set in sets do
		table.insert(names, set)
	end
	table.sort(names)

	describe("Hero, what moves on her", function()
		for n, set in names do
			if n % parts + 1 ~= part then
				continue
			end
			it(set .. ": every part goes on moving", function()
				local wrong = {}
				for _, path in sets[set] do
					local home = homes[path]
					local piece = t.Shared(home[1], "Wear." .. home[2] .. "." .. home[3])
					local look = Palettes[set] or Palettes.stillwet
					local fine, why = pcall(function()
						local w = Wear.new(look.colours)
						w.far = false
						w:Make(piece, look)
						local hero = w:Finish()
						for _, chain in hero.chains do
							assert(
								chain.above,
								(chain.name or "a chain") .. " hangs on a joint that does not exist"
							)
						end
						for _, name in { "stand", "run", "fly" } do
							local mover, sway = Poses.new("stand"), Sway.new(hero.chains)
							mover:Set(name)
							local out = Figure.rest()
							for step = 1, 24 do
								mover:Step(FRAME)
								Figure.solve(
									mover:Root(CFrame.new(0, 0, if name == "run" then -0.5 * step else 0)),
									mover.angles,
									out
								)
								sway:Step(FRAME, out, {
									wings = mover.wings,
									hands = mover.hands,
									wind = if name == "fly" then Vector3.new(0, 12, 20) else Vector3.zero,
									event = if step >= 8
										then (if name == "stand" then "use" else "star")
										else nil,
									since = (step - 8) * FRAME,
								})
							end
							for _, chain in hero.chains do
								for _, bone in chain.bones do
									local p = sway.warps[bone].Position
									assert(
										p == p and p.Magnitude < 60,
										(chain.name or "a part") .. " flies off in " .. name
									)
								end
							end
						end
					end)
					if not fine then
						table.insert(wrong, path .. ": " .. string.match(tostring(why), "^[^\n]*"))
					end
				end
				expect(table.concat(wrong, "; ")).toBe("")
			end)
		end
	end)
end
