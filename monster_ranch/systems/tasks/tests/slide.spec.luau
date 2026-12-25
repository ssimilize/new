-- From hole to hole: only with the silver piece of that land, only as a kitten, only from where she stands; whoever is quick comes along.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config = t.Shared("Tasks", "Config")
	local Slide = t.Shared("Tasks", "Slide")

	local function at(w: any, p: any): { number }
		local here = w.where[p]
		return { here.x, here.z }
	end
	local function stand(lights: number?): (any, any, any)
		local w = World.new()
		local p, place = w:Join(lights or 3), w.Tasks:Place("drain")
		w:Go(p, place.x, place.z)
		w:Size(p, 0)
		w.h:Advance(1)
		return w, p, place
	end

	describe("The slide", function()
		it("joins the holes of each land, and each has its own picture", function()
			for _, places in Config.PLACES do
				local seen = {}
				for _, place in places do
					if place.kind == "hole" then
						expect(#Slide.others(place.id)).toBe(5)
						expect(Slide.may(place.id, place.id)).toBe(false)
						expect(place.by ~= nil and seen[place.by] == nil).toBe(true)
						seen[place.by] = true
					end
				end
			end
			expect(Slide.may("drain", "zip")).toBe(false)
			expect(#Slide.others("round_dog")).toBe(0)
		end)

		it("brings her out at the other one, and a friend who goes in right behind her", function()
			local w, p, place = stand()
			local pal = w:Join(1)
			w:Go(pal, place.x, place.z)
			table.insert(w.paid.sewn, "toon run")
			expect(w.h:Call(p, "Tasks.Slide", { from = "drain", to = "tail_hole" }).fit).toBe("fits")
			expect(w.Mount:Busy(p)).toBe("slide")
			expect(w.h:Call(pal, "Tasks.Slide", { from = "drain" }).fit).toBe("fits")
			w.h:Advance(Slide.SECONDS + 0.5)
			local to = w.Tasks:Place("tail_hole")
			for _, who in { p, pal } do
				local here = at(w, who)
				expect((here[1] - to.x) ^ 2 + (here[2] - to.z) ^ 2 < 200).toBe(true)
				expect(w.Mount:Busy(who)).toBeNil()
				expect(w.h:Session(who, "Tasks").slide).toBe(false)
			end
			expect(w.paid.star).toBe(0)
		end)

		it(
			"is refused without the piece, from afar, into another land, too large, twice, and when the friend is late",
			function()
				local w, p, place = stand()
				local function no(args: any): string
					w.h:Advance(1)
					return w.h:Reject(p, "Tasks.Slide", args)
				end
				expect(no({ from = "drain", to = "tail_hole" })).toBe("Not just now.")
				expect(no({ from = "drain" })).toBe("Not just now.")
				table.insert(w.paid.sewn, "toon run")
				expect(no({ from = "drain", to = "zip" })).toBe("Not just now.")
				expect(no({ from = "drain", to = "drain" })).toBe("Not just now.")
				expect(no({ from = "round_dog", to = "drain" })).toBe("Not just now.")
				w:Go(p, place.x + 80, place.z)
				expect(no({ from = "drain", to = "tail_hole" })).toBe("Go a little closer.")
				w:Go(p, place.x, place.z)
				w:Size(p, 1)
				w.h:Advance(1)
				expect(w.h:Call(p, "Tasks.Slide", { from = "drain", to = "tail_hole" }).fit).toBe("big")
				expect(at(w, p)).toEqual({ place.x, place.z })
				w:Size(p, 0)
				w.h:Advance(1)
				w.h:Call(p, "Tasks.Slide", { from = "drain", to = "tail_hole" })
				expect(no({ from = "drain", to = "tail_hole" })).toBe("Not just now.")
				w.h:Advance(Slide.BEHIND + 1)
				local late = w:Join(1)
				w:Go(late, place.x, place.z)
				expect(w.h:Reject(late, "Tasks.Slide", { from = "drain" })).toBe("Not just now.")
			end
		)
	end)
end
