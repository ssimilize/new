-- Not the same spot every day: which one it is, that nobody sees it go or come, and that the one who plays there keeps it.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config, Rules = t.Shared("Tasks", "Config"), t.Shared("Tasks", "Rules")
	local Lands = t.Content("Lands")
	local ID = "sun_shade"

	local function away(w: any, p: any)
		w:Go(p, 5000, 5000)
	end

	describe("The spots of a place", function()
		it("are never the same two days running, and each has its turn", function()
			for _, place in Rules.places() do
				local seen = {}
				for day = 1, if place.all then 60 else 0 do
					local spot = Rules.spot(place, day) :: number
					expect(spot ~= Rules.spot(place, day - 1)).toBe(true)
					seen[spot] = true
				end
				expect(#seen).toBe(if place.all then #place.all else 0)
				if not place.all then
					expect(Rules.spot(place, 7)).toBeNil()
				end
			end
		end)

		it("change with the day, on the row, in the state and in the list of what is open", function()
			local w = World.new()
			local p = w:Join(3)
			away(w, p)
			local place = w.Tasks:Place(ID)
			local x, z, seed = place.x, place.z, w:State(ID).seed
			w.h:Advance(Lands.DAY)
			local state = w:State(ID)
			expect(place.x ~= x or place.z ~= z).toBe(true)
			expect({ state.x, state.z, state.spot }).toEqual({ place.x, place.z, place.spot })
			expect(place.all[place.spot].x).toBe(place.x)
			expect(state.seed ~= seed).toBe(true)
		end)

		it("stay while somebody stands near the old one or the new one", function()
			local w = World.new()
			local p = w:Join(3)
			local place = w.Tasks:Place(ID)
			local x, spot = place.x, place.spot
			w:Go(p, place.x + Config.UNSEEN - 20, place.z)
			w.h:Advance(Lands.DAY)
			expect({ place.x, place.spot }).toEqual({ x, spot })
			local to = place.all[Rules.spot(place, Rules.day(w.h.adapters.Clock.Unix()))]
			w:Go(p, to.x, to.z)
			w.h:Advance(5)
			expect({ place.x, place.spot }).toEqual({ x, spot })
			away(w, p)
			w.h:Advance(5)
			expect(place.spot ~= spot).toBe(true)
		end)

		it("stay for whoever is on her way there, and move once nobody is", function()
			local w = World.make()
			local coming, asked = true, {}
			w.stubs.Caps = {
				Awake = function()
					return true
				end,
				Wake = function() end,
				Coming = function(_, id: string, x: number, z: number): boolean
					asked[id] = { x, z }
					return coming
				end,
			}
			w = w:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = w.stubs }))
			local p = w:Join(3)
			away(w, p)
			local place = w.Tasks:Place(ID)
			local x, z, spot = place.x, place.z, place.spot
			w.h:Advance(Lands.DAY)
			expect({ place.x, place.spot, w:State(ID).spot }).toEqual({ x, spot, spot })
			local ids = 0
			for id, at in asked do
				if string.find(id, ID, 1, true) then
					ids += 1
					expect(at).toEqual({ x, z }) -- asked for where it stands, not for where it goes
				end
			end
			expect(ids).toBe(1) -- one and the same thing all the while: Caps counts its ninety seconds once
			coming = false
			w.h:Advance(5)
			expect(place.spot ~= spot).toBe(true)
			expect(w:State(ID).spot).toBe(place.spot)
		end)

		it("can be played wherever they are", function()
			local w = World.new()
			local p = w:Join(3)
			local place = w.Tasks:Place(ID)
			for _ = 1, #place.all do
				away(w, p)
				w.h:Advance(Lands.DAY)
				w:Go(p, place.x, place.z)
				local paid = w.paid.star or 0
				w:Play(p, ID, 60)
				expect((w.paid.star or 0) - paid).toBe(Config.KINDS.lamps.stars)
			end
		end)
	end)
end
