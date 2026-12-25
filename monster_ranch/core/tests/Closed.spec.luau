-- scripts/lib/closed: a built place has everything the open world can ask for by name. Here the names come out of the content itself, not
-- out of the text of the files as the lib reads them, so that the two watch each other.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Loader = t.Loader
	local closed = require("../../scripts/lib/closed")
	local reads = require("../../scripts/lib/reads")

	local gone, about
	local function lib(): (any, any)
		if not gone then
			gone, about = closed(Loader)
		end
		return gone, about
	end
	local Lands, Release = t.Content("Lands"), t.Content("Release")
	local function shared(name: string): any
		return Loader.get("Systems." .. name)
	end

	describe("What is left out of a place", function()
		it("is nothing that a file in it requires", function()
			local out, all = lib()
			local wrong = {}
			for key in all.stays do
				for to in reads(Loader.files[all.files[key]], key) do
					if out[to] then
						table.insert(wrong, key .. " requires " .. to)
					end
				end
			end
			expect(wrong).toEqual({})
		end)

		it("is no name the open world can ask for", function()
			local out, all = lib()
			local wrong, count = {}, 0
			local function need(key: string?, who: string)
				count += 1
				if not key or not all.files[key] or out[key] then
					table.insert(wrong, who .. ": " .. tostring(key))
				end
			end
			local function recipe(name: string, who: string)
				need(all.recipes[string.match(name, "^[^@]+") :: string], who .. " " .. name)
			end

			-- everything that stands in an open land
			for _, land in Lands.List do
				if Lands.open(land.id) then
					for _, thing in shared("Land.Things").of(land.id) do
						recipe(thing.recipe, land.id)
					end
					need("~Core.Stage.Sky.Painters." .. land.id, "the sky of " .. land.id)
				end
			end
			need("~Core.Stage.Sky.Painters.night", "the night")

			-- the furniture she can have, and what it does
			local Decor, Rig, Rules = t.Content("Decor"), shared("Decor.Rig"), shared("Home.Rules")
			local function furniture(row: any)
				for _, name in Rig.Names(row.id) do
					recipe(name, row.id)
				end
				if all.files["Systems.Decor.Acts." .. row.world] then
					need("Systems.Decor.Acts." .. row.world, row.id)
				end
			end
			for _, row in Decor.List do
				if Lands.open(row.world) and Rules.price(row.id) then
					furniture(row)
				end
			end
			for _, row in Decor.Season do
				furniture(row)
			end

			-- the clothes that somebody gives her
			local Rows, Wardrobe = shared("HeroStudio.Rows"), t.Content("Wardrobe")
			local where = {}
			for key in all.files do
				local slot, id = string.match(key, "^Systems%.Hero%w*%.Wear%.(%w+)%.([%w_]+)$")
				if slot then
					where[slot .. "/" .. id] = key
				end
			end
			local shut = {}
			for _, from in Wardrobe.List do
				if
					(from.land and not Lands.open(from.land)) or (from.kind == "dream" and Release.Off.Dreams)
				then
					for _, row in Rows.From[from.id] do
						shut[row.path] = true
					end
				end
			end
			for _, row in Rows.List do
				local set = row.wild.kind == "set" and Wardrobe.Sets[row.set]
				if
					where[row.path]
					and not shut[row.path]
					and not (set and set.land and not Lands.open(set.land))
					and not (set and set.kind == "dream" and Release.Off.Dreams)
				then
					need(where[row.path], "the wardrobe, " .. row.path)
				end
			end

			-- the monsters: every one of the 36 comes as a guest, in a dream or as a toy
			for _, line in t.Content("Lines").List do
				local many, mark = 0, "~Core.Critters.Kit.lines." .. line.id
				for key in all.files do
					if key == mark or string.sub(key, 1, #mark + 1) == mark .. "." then
						many += 1
						need(key, line.id)
					end
				end
				if many == 0 then
					need(nil, line.id)
				end
				need("~Core.Hero.Fur." .. line.id, line.id)
			end

			-- the giants
			for _, row in shared("Hills.Config").Hills or {} do
				if Lands.open(row.land) then
					recipe(row.land .. "/" .. row.form .. "_body", "a Hill")
				end
			end

			-- the places of dreams
			for _, place in if Release.Off.Dreams then {} else shared("Dreams.Places").List do
				need("~Core.Stage.Sky.Painters." .. place.world, "the sky of a dream")
				local function all(value: any)
					if type(value) == "table" then
						for _, one in value do
							all(one)
						end
					elseif type(value) == "string" then
						recipe(place.world .. "/" .. value, "a dream")
					end
				end
				for _, what in { "tall", "near", "far", "toy", "folk", "nap", "guard", "boat" } do
					all(place[what])
				end
			end
			expect(wrong).toEqual({})
			expect(count > 1500).toBe(true)
		end)

		it("is what opens later as well, in the place for players", function()
			local whole = lib()
			local was = Release.Late
			local out, all = closed(Loader, { late = false })
			expect(Release.Late).toBe(was)
			expect(Release.Off.Dreams == true).toBe(not was)
			for key in whole do
				if not out[key] then
					error(key .. " is left out of the whole place, and not of the smaller one")
				end
			end
			expect(out["Systems.Dreams.Places"] ~= nil).toBe(true)
			expect(out["Systems.Dreams.Contract"]).toBeNil()
			-- Whoever stays and requires what is gone has to look first whether it is there.
			local wrong = {}
			for key in all.stays do
				local source = Loader.files[all.files[key]]
				for to in reads(source, key) do
					local other = string.match(to, "^Systems%.(%w+)")
					if out[to] and not string.find(source, `FindFirstChild("{other}")`, 1, true) then
						table.insert(wrong, key .. " requires " .. to)
					end
				end
			end
			expect(wrong).toEqual({})
		end)

		it("comes back by itself when its land opens", function()
			local out = lib()
			local then_, all = closed(Loader, {
				open = function(land)
					return land == "painted" or Lands.open(land)
				end,
			})
			local Rows = shared("HeroStudio.Rows")
			local back =
				{ "Systems.Land.Rows.painted", "Systems.Decor.Acts.painted", "Systems.Toys.Works.painted" }
			for _, row in Rows.Set.nearlydone do
				for key in all.files do
					local slot, id = string.match(key, "^Systems%.Hero%w*%.Wear%.(%w+)%.([%w_]+)$")
					if slot and row.path == slot .. "/" .. id then
						table.insert(back, key)
					end
				end
			end
			expect(#back > 10).toBe(true)
			for _, key in back do
				expect(`{key} {out[key] ~= nil} {then_[key] == nil}`).toBe(`{key} true true`)
			end
			expect(then_["Systems.Land.Rows.foil"] ~= nil).toBe(true)
		end)
	end)
end
