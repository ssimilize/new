-- The mouse hole: every burrow can be solved with a single light, together or alone, and keeps nobody.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")
	local Fit = t.Shared("Tasks", "Fit")
	local Plan = t.Shared("Tasks", "Kinds.Hole")
	local ID = "drain"

	local function inside(lights)
		local w = World.new()
		local p, place = w:Join(lights), w.Tasks:Place(ID)
		w:Go(p, place.x, place.z)
		w:Size(p, 0)
		w.h:Call(p, "Tasks.Begin", { task = ID })
		return w, p, place
	end

	describe("A mouse hole", function()
		it("is for kittens; a burrow is solved with one light, whatever lies in it", function()
			local w, p, place = inside(1)
			local kinds = {}
			for round = 1, 8 do
				for _, room in Plan.make(w:State(ID).now.seed).rooms do
					kinds[room.kind] = true
				end
				expect(w.where[p].y).toBe(Config.UNDER)
				local before = w:State(ID).now.seed
				w:Play(p, ID, 40)
				if round == 2 then
					expect(w.paid.star).toBe(90) -- once a game day
				end
				expect(w.where[p].y > -20).toBe(true)
				expect(w:State(ID).now.seed ~= before).toBe(true) -- another one lies there now
				w:Go(p, place.x, place.z)
				w:Size(p, 0)
				w.h:Advance(95) -- the lights fly home
				w.h:Call(p, "Tasks.Begin", { task = ID })
			end
			expect(kinds).toEqual({ cork = true, mole = true, lamp = true, ants = true })
		end)

		it("lets no horse in, and nobody through a door that is shut", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place(ID)
			w:Go(p, place.x, place.z)
			w:Size(p, 1)
			expect(w.h:Call(p, "Tasks.Begin", { task = ID }).fit).toBe("big")
			w:Size(p, 0)
			w.h:Advance(1)
			w.h:Call(p, "Tasks.Begin", { task = ID })
			w:Go(p, Fit.out(place, 0, Plan.OUT)) -- as if walls were nothing
			w.h:Advance(3)
			expect(w.paid.star).toBe(0)
			expect(w.h:Session(p, "Tasks").now ~= false).toBe(true)
		end)

		it("keeps nobody: Leave, or time, brings her up again", function()
			local w, p = inside(3)
			w.h:Call(p, "Tasks.Leave")
			expect({ w.h:Session(p, "Tasks").now, w.where[p].y > -20 }).toEqual({ false, true })
			w.h:Advance(1)
			w.h:Call(p, "Tasks.Begin", { task = ID })
			w.h:Advance(Config.LOST + 2)
			expect({ w.h:Session(p, "Tasks").now, w.where[p].y > -20 }).toEqual({ false, true })
			expect(w.paid.star).toBe(0)
		end)

		it("are six in every land, and all six in one go are a piece of silver", function()
			local w = World.new()
			local p, ids = w:Join(1), {}
			for land, rows in Config.PLACES do
				ids[land] = {}
				for _, row in rows do
					if row.kind == "hole" then
						table.insert(ids[land], row.id)
					end
				end
				expect({ land, #ids[land] }).toEqual({ land, 6 })
			end
			for n = 1, 5 do
				w.Tasks:Finish(p, ids.toon[n])
			end
			w.h:Advance(Config.RUN + 1)
			w.Tasks:Finish(p, ids.toon[6])
			expect(table.find(w.paid.sewn, "toon run")).toBeNil() -- that was not one go
			for n = 1, 5 do
				w.Tasks:Finish(p, ids.toon[n])
			end
			expect(table.find(w.paid.sewn, "toon run") ~= nil).toBe(true)
		end)

		it("is somebody's home, and in every land live at least four different ones", function()
			local all = {}
			for land, rows in Config.PLACES do
				local kinds, n = {}, 0
				for _, row in rows do
					if row.kind == "hole" then
						local who = row.through or row.inside or "dig"
						n += if kinds[who] then 0 else 1
						kinds[who], all[who] = true, true
						expect({ row.id, row.through == nil or row.out ~= nil }).toEqual({ row.id, true })
					end
				end
				expect({ land, n >= 4 }).toEqual({ land, true })
			end
			for _, who in { "dig", "parlour", "library", "socks" } do
				expect({ who, all[who] }).toEqual({ who, true })
			end
		end)

		it("no two burrows touch", function()
			local holes = {}
			for _, row in t.Shared("Tasks", "Rules").places() do
				if row.kind == "hole" then
					table.insert(holes, row)
				end
			end
			for i, a in holes do
				for j = i + 1, #holes do
					for n = 0, Plan.OUT, 4 do
						local x, z = Fit.out(Plan.frame(a), 0, n)
						local right, ahead = Fit.into(Plan.frame(holes[j]), x, z)
						local far = math.abs(right) > Plan.WIDE + 6
							or ahead < -Plan.WIDE
							or ahead > Plan.OUT + Plan.WIDE
						expect({ a.id, holes[j].id, n, far }).toEqual({ a.id, holes[j].id, n, true })
					end
				end
			end
		end)
	end)
end
