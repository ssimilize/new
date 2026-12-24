--[[
	Every effect of this system is played, not read: for the player's own hero and for others, at all three qualities, standing
	and flying, and an awakening in its three versions and with what stays of it (Build/Glory). What is measured is what is alive: particles, lights, trails, beams,
	triangles, flashes, and that ten seconds after its end nothing of it is left. A new piece needs no line here.

		return require("../tools/measure")(slot, first?, last?)      a spec for the pieces of one slot, by the first letter
		FX_ONLY=foxlantern                                           only pieces with that name
		FX_SAY=1                                                     prints what was measured
]]
local process = require("@lune/process")
local stdio = require("@lune/stdio")
local make = require("./stub")
local CFrame = require("../../../scripts/runtime/FixedCFrame")

local function measure(t: any, of: string, low: string, high: string)
	local describe, it, expect = t.describe, t.it, t.expect
	local world = make(t.Root, true)
	local s = world.scene
	local Hero = world.hero()
	local Preview = world.get("Systems.HeroFx.Preview")
	local Versions = world.get("Systems.HeroFx.Versions")
	local Away = world.get("Systems.HeroFx.Build.Away")

	local SECONDS = { aura = 6, trail = 3, steps = 3, entrance = 4, awakening = 9 }
	-- Triangles of one effect: own, others.
	local MOST = {
		aura = { 9000, 6000 },
		trail = { 5000, 3000 },
		steps = { 5000, 3000 },
		entrance = { 16000, 16000 },
		awakening = { 40000, 9000 },
		glory = { 15000, 9000 },
	}
	local PARTS = { aura = 45, trail = 40, steps = 40, entrance = 50, awakening = 75, glory = 70 }

	local paths = {}
	local only = process.env.FX_ONLY
	for _, file in t.Loader.dirs[t.Root .. "/systems/hero_fx/src/shared/Wear/" .. of] or {} do
		local id = string.match(file, "^(%w+)%.luau$") :: string
		local letter = string.sub(id, 1, 1)
		if letter >= low and letter <= high and (not only or only == id) then
			table.insert(paths, of .. "/" .. id)
		end
	end
	table.sort(paths)

	local function living(): number
		local n = 0
		for _, spray in world.sprays() do
			n += #spray._alive
		end
		return n
	end

	-- The name of a film stands in the picture, all of it, and never over her face. (Its letters are 0.15 of the picture tall.)
	local function named(show: any, hero: any, path: string)
		local title = show._title
		if not title or not show._camera or title.time < 0.4 or title.time > title.long - 0.2 then
			return
		end
		local from, at, lens = show._camera(show._cut, hero)
		local view = CFrame.lookAt(from, at)
		local function high(place: Vector3): number
			local p = view:PointToObjectSpace(place)
			return p.Y / (-p.Z * math.tan(math.rad(lens / 2)))
		end
		local name = high((Away.at(hero) * CFrame.new(0, (title.up or 0) - 0.35, 0)).Position)
		local stands = hero:Feet() * (hero.Shift or CFrame.new())
		local face = high((stands * CFrame.new(0, 3.5 + (hero.Lift or 0), 0)).Position)
		if process.env.FX_SAY then
			stdio.ewrite(string.format("%s name %.2f face %.2f\n", path, name, face))
		end
		assert(math.abs(name) < 0.86, string.format("%s: its name is cut off (%.2f of 1)", path, name))
		assert(math.abs(name - face) > 0.24, path .. ": its name lies over her face")
	end

	local function play(path: string, own: boolean, quality: number, as: string?)
		local slot = of
		local piece = Hero.Make.piece(path)
		local flying = as == "flight" or slot == "trail"
		local hero = Preview.hero(s, { set = piece.set or "surge", own = own })
		local most =
			{ particles = 0, lights = 0, trails = 0, beams = 0, parts = 0, triangles = 0, flashes = 0 }
		local z = 0
		-- At the full quality as fast as a phone; what is only thinner needs fewer steps.
		local dt = if quality == 3 then 1 / 20 else 1 / 12
		local function step(speed: number, long: number?)
			local d = long or dt
			z -= speed * d
			hero:Place(CFrame.new(0, if flying then 12 else 0, z))
			s:Camera(CFrame.new(0, 14, z + 14), 60)
			s:Step(d)
			hero:Step(d)
		end
		-- What her clothes do by themselves (a helmet breathes) is measured where the clothes are.
		function hero._lively() end
		hero.Floor = if flying then nil else 0
		hero:Pose(if flying then "fly" elseif slot == "steps" then "run" else "stand")
		step(0)
		local before = {}
		for _, one in hero.Model:GetDescendants() do
			before[one] = true
		end
		local first = #world.sounds
		local show, effect
		local stays = as == "glory"
		local mine = if stays then piece.aura else Versions.of(piece, as, quality)
		if slot == "awakening" and not stays then
			show = hero:Awaken(mine, { film = as == "film", say = "NAME" })
			effect = show.effect
			-- The aura that comes with it is measured by itself.
			if show.aura then
				show.aura:Stop(true)
				show.aura = nil
			end
		else
			effect = hero:Effect(mine)
			effect.kit.strength = if stays then 0.6 else 1
		end
		local tries = 0
		while not effect.state and tries < 400 do
			step(0)
			tries += 1
		end
		assert(effect.state, path .. " never began")
		local speed = if flying then 26 elseif slot == "steps" then 11 else 0
		local seconds = if stays then 5 elseif as and as ~= "film" then mine.seconds else SECONDS[slot]
		for count = 1, math.ceil(seconds / dt) + 1 do
			step(speed)
			-- In a film she is where the pictures are, also when somebody carries her: a ride once left her out of her own film.
			if as == "film" and hero.Shift then
				local off = (hero.Shift.Position - Away.UP.Position).Magnitude
				assert(off < 60, `{path}: she is {off // 1} studs away from the pictures of her film`)
			end
			if as == "film" and show then
				named(show, hero, path)
			end
			most.particles = math.max(most.particles, living())
			if count % 4 > 0 then
				continue
			end
			local triangles, parts = 0, 0
			for _, part in effect.kit._folder:GetDescendants() do
				if part._group then
					parts += 1
					if part.CFrame.Position.Y > -300 then
						triangles += #part._group.face / 3
					end
				end
			end
			most.lights = math.max(most.lights, #world.lights())
			most.trails = math.max(most.trails, #world.trails())
			most.beams = math.max(most.beams, #world.each("Beam"))
			most.parts, most.triangles = math.max(most.parts, parts), math.max(most.triangles, triangles)
			for _, light in world.lights() do
				expect(light.Shadows).toBe(false)
			end
		end
		local last = {}
		for i = first + 1, #world.sounds do
			if world.sounds[i][2] == "FLASH" then
				most.flashes += 1
				table.insert(last, world.sounds[i][1])
				if #last > 3 then
					assert(
						last[#last] - last[#last - 3] >= 1,
						path .. ": more than three flashes in a second"
					)
				end
			end
		end
		if show and not show.Done then
			error(path .. " takes longer than it says")
		end
		-- An error while it begins is only a line in the log, and then nothing at all stands behind her.
		if stays then
			assert(effect.state.film and effect.state.open, path .. ": nothing stays of it")
		end
		effect:Stop()
		for _ = 1, 50 do
			step(0, 0.2)
		end
		expect(living()).toBe(0)
		expect(#world.lights() + #world.trails()).toBe(0)
		expect(effect.kit._folder.Parent).toBe(nil)
		expect(hero.Shift).toBe(nil)
		hero:Destroy()
		expect(#world.parts()).toBe(0)
		return most, mine
	end

	for _, path in paths do
		local slot = of
		describe(path, function()
			local function check(own: boolean, quality: number, as: string?)
				local most, piece = play(path, own, quality, as)
				local limit = math.min(if own then 150 else 40, piece.budget.particles)
				assert(most.particles <= limit, `{most.particles} particles of {limit}, quality {quality}`)
				expect(most.lights <= 1).toBe(true)
				expect(most.trails <= 2).toBe(true)
				expect(most.beams <= 1).toBe(true)
				local kind = if as == "glory" then as else slot
				local triangles = MOST[kind][if own and as ~= "flight" then 1 else 2]
				assert(most.triangles <= triangles, `{most.triangles} triangles of {triangles}`)
				assert(most.parts <= PARTS[kind], `{most.parts} parts of {PARTS[kind]}`)
				if process.env.FX_SAY then
					local row = `{path} {if own then "own" else "others"} {as or ""} quality {quality}: {most.particles} particles, `
						.. `{most.lights} lights, {most.parts} drawings, {math.floor(most.triangles)} triangles\n`
					stdio.ewrite(row)
				end
				return most.particles
			end
			-- FX_CASE=film: only the film, for a quick look at all of them.
			if slot == "awakening" and process.env.FX_CASE == "film" then
				it("the film", function()
					check(true, 3, "film")
				end)
			elseif slot == "awakening" then
				it("the film", function()
					local full, few = check(true, 3, "film"), check(true, 1, "film")
					assert(few < full or full < 6, `{few} particles at quality 1, {full} at 3`)
				end)
				it("in the flight", function()
					check(true, 3, "flight")
					check(true, 1, "flight")
				end)
				it("for the others", function()
					check(false, 3, "far")
					check(false, 1, "far")
				end)
				it("what stays of it", function()
					check(true, 3, "glory")
					check(false, 3, "glory")
				end)
			else
				it("own", function()
					local full, few = check(true, 3), check(true, 1)
					assert(few < full or full < 6, `{few} particles at quality 1, {full} at 3`)
				end)
				it("others", function()
					check(false, 3)
					check(false, 1)
				end)
			end
		end)
	end
end

return function(of: string, low: string?, high: string?)
	return function(t: any)
		measure(t, of, low or "a", high or "z")
	end
end
