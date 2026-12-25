-- Nobody blocks a place for the others, and nobody is kept: whoever sleeps, forgets or rides away is let go, and it lies there anew.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")
	local Cork = t.Shared("Tasks", "Kinds.Cork")
	local Fit = t.Shared("Tasks", "Fit")

	local function begin(w, p, task)
		w.h:Advance(1)
		return w.h:Call(p, "Tasks.Begin", { task = task })
	end
	local function now(w, p)
		return w.h:Session(p, "Tasks").now
	end

	describe("A place for everybody", function()
		it("the bridge: whoever lies there and does nothing gets up, and the next one may", function()
			local w = World.new()
			local lazy, other = w:Join(3), w:Join(3)
			local place = w.Tasks:Place("sheep_bridge")
			for _, p in { lazy, other } do
				w:Go(p, place.x, place.z)
				w:Size(p, 2)
			end
			begin(w, lazy, place.id)
			w.h:Advance(10)
			expect(w.h:Reject(other, "Tasks.Begin", { task = place.id })).toBe("Somebody lies there already.")
			w.h:Advance(9)
			expect({ now(w, lazy), w:State(place.id).now.by }).toEqual({ false, false })
			begin(w, other, place.id)
			expect(w:State(place.id).now.by).toBe(other.UserId)
		end)

		it("the bridge: whoever plays is never sent away", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place("sheep_bridge")
			w:Go(p, place.x, place.z)
			w:Size(p, 2)
			begin(w, p, place.id)
			w:Play(p, place.id, 60)
			expect(w.paid.star).toBe(100)
		end)

		it("the cork: a hand that never lets go is not a hand that pulls", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place("stuck_giant")
			w:Go(p, Fit.out(place, 0, Cork.STAND))
			w:Size(p, 1) -- alone too small: nothing ever happens
			begin(w, p, place.id)
			w.h:Call(p, "Tasks.Act", { task = place.id, what = "hold" })
			w.h:Advance(6)
			expect(now(w, p) ~= false).toBe(true)
			w.h:Advance(9)
			expect({ now(w, p), next(w:State(place.id).now.rope) }).toEqual({ false, nil })
		end)

		it(
			"the wardrobe: whoever rides away with it loses it, and it stands before the house again",
			function()
				local w = World.new()
				local thief, other = w:Join(3), w:Join(3)
				local place = w.Tasks:Place("mouse_house")
				local thing = w:State(place.id).now.things.a1
				local x, z = thing.x, thing.z
				w:Go(other, place.x, place.z + 80)
				w:Size(thief, 0)
				w:Go(thief, x, z)
				w.Big:SetSize(thief, thing.key, 0)
				w.h:Advance(0.6)
				expect(thing.at).toBe("back")
				w:Go(thief, place.x + 230, place.z)
				w.h:Advance(0.6)
				thing = w:State(place.id).now.things.a1
				expect({ thing.at, thing.user, thing.x, thing.z }).toEqual({ "out", false, x, z })
			end
		)

		it("the wardrobe and the sleeper lie there anew when everybody has gone", function()
			local w = World.new()
			local p = w:Join(3)
			for _, id in { "mouse_house", "snore" } do
				local place = w.Tasks:Place(id)
				local first = w:State(id).now
				local key = if id == "snore" then first.key else first.things.a1.key
				w:Go(p, place.x, place.z + 90)
				w.h:Advance(1)
				expect(w:State(id).now).toBe(first)
				local made = w.Big:SetSize(p, key, 0)
				for _ = 1, 40 do -- the sleeper can only be made small while it breathes in
					if made then
						break
					end
					w.h:Advance(0.2)
					made = w.Big:SetSize(p, key, 0)
				end
				expect({ id, made }).toEqual({ id, true })
				w.h:Advance(0.6)
				w:Go(p, place.x - 900, place.z)
				w.h:Advance(1)
				expect({ id, w:State(id).now ~= first }).toEqual({ id, true })
				expect(w.Big:Size(key)).toBe(0) -- the old one is gone from the ledger
			end
		end)
	end)

	describe("Whoever goes away", function()
		it("runs no race any more, and may begin something else at once", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place("round_dog")
			w:Go(p, place.x, place.z)
			begin(w, p, place.id)
			expect(now(w, p).gate).toBe(1)
			w:Go(p, -418, -376)
			w.h:Advance(1)
			expect(now(w, p)).toBe(false)
		end)

		it("is still in the race between two gates that lie far apart", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place("round_dog")
			w:Go(p, place.x, place.z)
			begin(w, p, place.id)
			w:State(place.id).now.gates[1] = { x = place.x + 440, z = place.z, size = 2, turn = 0 }
			for step = 1, 8 do
				w:Go(p, place.x + step * 50, place.z + 60)
				w.h:Advance(0.4)
				expect(now(w, p) ~= false).toBe(true)
			end
			w:Go(p, place.x + 220, place.z + 260)
			w.h:Advance(0.4)
			expect(now(w, p)).toBe(false)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("away")
		end)

		it("is lost only when she has done nothing for so long, and somebody yawns before that", function()
			local w = World.new()
			local p, place = w:Join(3), w.Tasks:Place("drain")
			w:Go(p, place.x, place.z)
			w:Size(p, 0)
			begin(w, p, place.id)
			local key = w:State(place.id).now.rooms.r1.key
			w.h:Advance(Config.LOST - 40)
			w.h:Call(p, "Big.Size", { key = key, size = 1 - w.Big:Size(key) })
			w.h:Advance(60)
			expect(now(w, p) ~= false).toBe(true)
			w.h:Advance(Config.LOST - 60 - Config.YAWN + 2)
			expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("yawn")
			expect(now(w, p) ~= false).toBe(true)
			w.h:Advance(Config.YAWN)
			expect(now(w, p)).toBe(false)
		end)
	end)
end
