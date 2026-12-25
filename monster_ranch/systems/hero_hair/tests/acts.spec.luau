-- Hats, glasses, halos and horns that move: each is taken through a minute of her life (stands, runs, flies, dives, lands,
-- awakens, catches stars) and has to stay on her head, the same way on every screen. And no hairstyle is a helmet: each has
-- bones enough to move in the wind, not so many that a dressed hero gets too many, and its heap of curls stays on her too.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Looks = t.Shared("Hero", "Looks")
	local Files = t.Loader.dirs
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local Figure, Sway = Wear.Figure, Wear.Sway

	-- How far a bone may take what hangs on it from where it was modelled, in studs; more for those that are thrown.
	local FAR = {
		default = 1.05,
		ceilinglight = 3.6,
		pixelshades = 1.7,
		propcap = 1.3,
		toadcap = 4.2,
		newshat = 5, -- a drop of ink lets go and falls past her
		ontheminute = 1.6, -- one puff of steam rises out of it
		rubberduck = 1.6, -- one bubble leaves the foam and rises
		earsup = 2.4, -- two hare's ears lie and shoot up
		justmissed = 1.3, -- a dart pulls itself out, flies and misses
		hairlift = 3.6, -- two tails hang and are a rotor in the air
		anyquestions = 2, -- a question mark as tall as her head shoots up straight
		periscope = 2.4, -- the pipe goes under until only its glass peeps out
		donotlick = 1.3, -- soft serve: the higher a round, the more it sways
		squeakytwist = 1.3, -- eight sausages stand up and sway like corks in water
	}
	-- seconds, how fast ahead, how fast up, awakening, what happens to her at the beginning
	local LIFE = {
		{ 26, 0, 0, 0, nil },
		{ 2.5, 0, 0, 0, "star" },
		{ 2.5, 0, 0, 0, "gift" },
		{ 2.5, 0, 0, 0, "pet" },
		{ 3, 16, 0, 0, nil },
		{ 1, 0, 0, 0, "bump" },
		{ 3, 20, 30, 0, "launch" },
		{ 2, 34, 4, 0, "star" },
		{ 2, 20, -64, 0, nil },
		{ 2, 0, 0, 0, "land" },
		{ 3, 0, 0, 1, nil },
		{ 2, 0, 0, 0, "proud" },
	}
	local STEP = 1 / 20
	local OFF = Vector3.new(0.3, 0.25, 0.3) -- a place beside the middle of a bone, so that a turn counts too

	local rest = setmetatable({}, {
		__index = function()
			return Vector3.zero
		end,
	})

	local function life(hero: any, see: (any, { CFrame }) -> ()): any
		local sway, out = Sway.new(hero.chains), {}
		local at, lift, since, event = Vector3.zero, 0, 99, nil
		for _, one in LIFE do
			if one[5] then
				event, since = one[5], 0
			end
			for _ = 1, math.ceil(one[1] / STEP) do
				at += Vector3.new(0, one[3], -one[2]) * STEP
				since += STEP
				lift += (one[4] - lift) * 0.2
				Figure.solve(CFrame.new(at), rest, out)
				sway:Step(STEP, out, { lift = lift, event = event, since = since })
				see(sway, out)
			end
		end
		return sway
	end

	local pieces = {}
	for _, slot in { "hat", "glasses", "halo", "horns", "ears", "mask" } do
		for _, file in Files[t.Root .. "/systems/hero_hair/src/shared/Wear/" .. slot] or {} do
			local id = string.match(file, "^(%w+)%.luau$")
			if id then
				table.insert(pieces, {
					path = slot .. "/" .. id,
					id = id,
					of = t.Shared("HeroHair", "Wear." .. slot .. "." .. id),
				})
			end
		end
	end

	describe("What acts on her head", function()
		for _, one in pieces do
			it(one.path .. " moves, stays on, and is the same twice", function()
				local look = { colours = Looks.storm.colours, face = Looks.storm.face, pieces = { one.path } }
				local function find()
					return one.of
				end
				local near = Wear.dress(look, find)
				if #near.failed > 0 then
					error(near.failed[1])
				end
				local own = {}
				for _, chain in near.chains do
					if chain.kind == "own" then
						table.insert(own, chain)
					end
				end
				local most, first = FAR[one.id] or FAR.default, {}
				local moved, n = 0, 0
				life(near, function(sway, out)
					local neck = Figure.warp(out, CFrame.identity, Figure.INDEX.neck)
					n += 1
					for c, chain in own do
						for i, id in chain.bones do
							local p = chain.points[i]
							for k, q in { p, p + OFF } do
								local now = neck:PointToObjectSpace(sway.warps[id] * q)
								local far = (now - q).Magnitude
								if far ~= far or far > most then
									error(
										string.format(
											"bone %d is %.2f studs away after %.1f s",
											i,
											far,
											n * STEP
										)
									)
								end
								moved = math.max(moved, far)
								if k == 2 and n % 37 == 0 then
									table.insert(first, now)
								end
							end
							_ = c
						end
					end
				end)
				if #own > 0 then
					expect(moved > 0.01).toBe(true)
					local k, same = 0, true
					n = 0
					life(near, function(sway, out)
						local neck = Figure.warp(out, CFrame.identity, Figure.INDEX.neck)
						n += 1
						if n % 37 == 0 then
							for _, chain in own do
								for i, id in chain.bones do
									k += 1
									local now =
										neck:PointToObjectSpace(sway.warps[id] * (chain.points[i] + OFF))
									same = same and (now - first[k]).Magnitude < 1e-3
								end
							end
						end
					end)
					expect(same).toBe(true)
				end
				-- What lives on it finds its places.
				if one.of.live then
					local count = 0
					for name, list in near.spots do
						for _, spot in list do
							count += 1
							if (spot.at - Figure.M.head).Magnitude > 3.4 then
								error(name .. " is not at her head")
							end
						end
					end
					expect(count > 0).toBe(true)
				end
				-- From afar nothing of it is worth a bone.
				for _, chain in Wear.dress(look, find, true).chains do
					expect(chain.kind == "own").toBe(false)
				end
			end)
		end
	end)

	-- Bones of one hairstyle, front and back together: fewer is a helmet, more would be a hero with more than she may have.
	local LEAST, MOST = 7, 66
	-- A hood of wax with one wick; two puffs; a cloud, that is one heap with four parts that quiver.
	-- (permanentwave is pressed flat to the head with water: nothing of it hangs.)
	local FEW = {
		candle = 3,
		twopuffs = 4,
		cloudcrown = 5,
		cloudhair = 5,
		garlicpress = 5,
		undercut = 6,
		periscope = 6, -- one pipe with a corner
		permanentwave = 0,
	}
	describe("Hair in the wind", function()
		local bare = Wear.dress(
			{ colours = Looks.storm.colours, face = Looks.storm.face, pieces = {} },
			function() end
		).bones
		for _, file in Files[t.Root .. "/systems/hero_hair/src/shared/Wear/hair"] or {} do
			local id = string.match(file, "^(%w+)%.luau$")
			if not id then
				continue
			end
			it(id .. " moves and stays on", function()
				local style = t.Shared("HeroHair", "Wear.hair." .. id)
				local near = Wear.dress(
					{ colours = Looks.storm.colours, face = Looks.storm.face, pieces = { "hair/" .. id } },
					function()
						return style
					end
				)
				if #near.failed > 0 then
					error(near.failed[1])
				end
				local many = near.bones - bare
				if many < (FEW[id] or LEAST) or many > MOST then
					error(many .. " bones")
				end
				local own = {}
				for _, chain in near.chains do
					if chain.kind == "own" then
						table.insert(own, chain)
					end
				end
				if #own == 0 then
					return
				end
				life(near, function(sway, out)
					local neck = Figure.warp(out, CFrame.identity, Figure.INDEX.neck)
					for _, chain in own do
						for i, bone in chain.bones do
							local q = chain.points[i] + OFF
							local far = (neck:PointToObjectSpace(sway.warps[bone] * q) - q).Magnitude
							if far ~= far or far > (FAR[id] or FAR.default) then
								error(string.format("bone %d is %.2f studs away", i, far))
							end
						end
					end
				end)
			end)
		end
	end)
end
