-- Who still sleeps for her (content/Firsts, system caps) is not offered, does not move, and only snores for a small body. A house wakes it,
-- somebody who plays there takes her along, and what she has finished before is awake from the first day.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")

	local function start()
		local w = World.make()
		local awake: any = {}
		w.awake, w.woken = awake, 0
		w.stubs.Caps = {
			Awake = function(_, player, kind)
				return kind ~= "race" and kind ~= "lamps" or (awake[player] or {})[kind] == true
			end,
			Wake = function(_, player, kind)
				awake[player] = awake[player] or {}
				awake[player][kind] = true
				w.woken += 1
				return true
			end,
		}
		w:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = w.stubs }))
		return w
	end
	local function offered(w: any, player: any?, id: string): boolean
		for _, row in w.Tasks:Open("toon", player) do
			if row.id == id then
				return true
			end
		end
		return false
	end
	local function begin(w: any, p: any): (boolean, any)
		w.h:Advance(1)
		return w.h:Call(p, "Tasks.Begin", { task = "round_dog" })
	end
	local function stand(w: any, id: string, size: number): (any, any)
		local p, place = w:Join(3), w.Tasks:Place(id)
		w:Go(p, place.x, place.z)
		w:Size(p, size)
		return p, place
	end

	describe("Asleep", function()
		it("is offered to nobody, but it is there", function()
			local w = start()
			local p = stand(w, "round_dog", 0)
			expect(offered(w, p, "round_dog")).toBe(false)
			expect(offered(w, nil, "round_dog")).toBe(true)
			expect(offered(w, p, "west_bridge")).toBe(true)
		end)

		it("snores for a kitten and a horse, wakes for a house, and then it begins", function()
			local w = start()
			local p = stand(w, "round_dog", 0)
			for size = 0, 1 do
				w:Size(p, size)
				local ok, answer = begin(w, p)
				expect({ ok, answer and answer.fit }).toEqual({ true, "asleep" })
				expect(w.h:LastEvent(p, "Tasks.Oops").payload.what).toBe("asleep")
			end
			expect(w.woken).toBe(0)
			w:Size(p, 2)
			local _, woke = begin(w, p)
			expect(woke.fit).toBe("woke")
			expect(w.h:Session(p, "Tasks").now).toBe(false)
			begin(w, p)
			expect(w.h:Session(p, "Tasks").now.task).toBe("round_dog")
			expect(w.woken).toBe(1)
		end)

		it("is awake for whoever joins somebody who plays there", function()
			local w = start()
			local a, b = stand(w, "round_dog", 2), stand(w, "round_dog", 0)
			begin(w, a)
			begin(w, a)
			begin(w, b)
			expect(w.h:Session(b, "Tasks").now.task).toBe("round_dog")
		end)

		it("does not begin from far away, however large one is", function()
			local w = start()
			local p, place = stand(w, "round_dog", 2)
			w:Go(p, place.x + Config.NEAR * 5, place.z)
			expect((begin(w, p))).toBe(false)
			expect(w.woken).toBe(0)
		end)

		it("lies still while only those stand there for whom it sleeps", function()
			local w = start()
			local p = stand(w, "sun_shade", 0)
			w.h:Advance(5)
			expect(w:State("sun_shade").till).toBe(false)
			w.awake[p] = { lamps = true }
			w:Play(p, "sun_shade", 60)
			expect(w.paid.star).toBe(Config.KINDS.lamps.stars)
		end)
	end)

	describe("Tasks:Ever", function()
		it("knows what she has finished once", function()
			local w = start()
			local p = stand(w, "round_dog", 0)
			expect(w.Tasks:Ever(p, "race")).toBe(false)
			w.Tasks:Finish(p, "round_dog")
			expect(w.Tasks:Ever(p, "race")).toBe(true)
			expect(w.Tasks:Ever(p, "herd")).toBe(false)
		end)
	end)
end
