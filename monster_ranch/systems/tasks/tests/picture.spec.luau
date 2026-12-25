-- The wrong-size picture: in it near is large; every one can be taken with a single light, and nobody gets into it by riding past.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Plan = t.Shared("Tasks", "Kinds.Picture")
	local Big = t.Content("Big")
	local World = require("./World")(t)
	local PLACE = { x = 100, z = 50, turn = 0.7 }

	local function top(part)
		return (Big.SIZES[part.size + 1].studs - Plan.EYE) / part.far
	end

	describe("A picture", function()
		it("lies to the eye: a kitten as tall as a house, or with it on its head", function()
			local ideas = {}
			for seed = 1, 300 do
				local plan = Plan.make(seed)
				local size = Plan.NATURAL
				for _, picture in plan.pictures do
					local me, pal = picture.me, picture.pal
					local near, far = me, pal
					if near.far > far.far then
						near, far = far, near
					end
					ideas[picture.idea] = (ideas[picture.idea] or 0) + 1
					expect(near.size < far.size).toBe(true)
					expect(pal.size ~= size).toBe(true) -- there is always something for the finger to do
					expect(me.size <= 1).toBe(true) -- one light is enough
					size = pal.size
					local _, a = Plan.line(near, Big.SIZES[near.size + 1].studs, 0)
					local _, b = Plan.line(far, Big.SIZES[far.size + 1].studs, 0)
					if picture.idea == "same" then
						expect(math.abs(a - b) < 0.12 * b).toBe(true)
					elseif picture.idea == "over" then
						expect(a > b * 1.5).toBe(true)
					else
						expect(math.abs(top(near) - Plan.line(far, 1, 0)) < 0.02).toBe(true)
						expect(near.side == 0 and far.side == 0).toBe(true)
					end
				end
			end
			expect(ideas.same > 100 and ideas.over > 100 and ideas.head > 100).toBe(true)
		end)

		it("wants the right size at the right distance and nothing else", function()
			for seed = 1, 60 do
				for _, picture in Plan.make(seed).pictures do
					for _, part in { picture.me, picture.pal } do
						local x, z = Plan.at(PLACE, part)
						expect(Plan.fits(PLACE, part, x, z, part.size)).toBe(true)
						expect(Plan.fits(PLACE, part, x, z, (part.size + 1) % 3)).toBe(false)
						local wrong = { size = part.size, far = part.far * 1.4 + 1, side = part.side }
						local fx, fz = Plan.at(PLACE, wrong)
						expect(Plan.fits(PLACE, part, fx, fz, part.size)).toBe(false)
					end
					local mx, mz = Plan.at(PLACE, picture.pal)
					expect(Plan.fits(PLACE, picture.me, mx, mz, picture.me.size)).toBe(false)
				end
			end
		end)
	end)

	-- She rides up to the camera and looks through it; then as the hint says.
	local function play(w, p, task)
		local place = w.Tasks:Place(task)
		w:Go(p, place.x, place.z)
		w.h:Advance(2)
		w.h:Call(p, "Tasks.Begin", { task = task })
		w:Play(p, task, 30)
	end

	describe("The camera", function()
		it("takes three pictures of somebody with one light, and pays once a day", function()
			local w = World.new()
			local p = w:Join(1)
			for _, task in { "brook_picture", "belly_picture", "shore_picture" } do
				local before = w.paid.star
				play(w, p, task)
				expect(w.paid.star - before).toBe(110)
				expect(w.h:Session(p, "Tasks").now).toBe(false)
			end
			w.h:Advance(75)
			play(w, p, "brook_picture")
			expect(w.paid.star).toBe(330)
		end)

		it("sees nobody who only stands there, and nobody moves the pal without it", function()
			local w = World.new()
			local p, thief = w:Join(3), w:Join(3)
			local place = w.Tasks:Place("brook_picture")
			local now = w:State("brook_picture").now
			w:Go(p, place.x, place.z)
			expect(w.h:Reject(p, "Big.Size", { key = now.key, size = 1 }) ~= nil).toBe(true)
			w.h:Call(p, "Tasks.Begin", { task = "brook_picture" })
			local picture = Plan.make(now.seed).pictures[1]
			w.h:Call(p, "Big.Size", { key = now.key, size = picture.pal.size })
			w:Size(p, 1) -- the wrong one, in the right place
			local x, z = Plan.at(place, picture.me)
			w:Go(p, x, z)
			w.h:Advance(4)
			expect(w:State("brook_picture").now.n).toBe(1)
			-- away in the middle: the pal is itself again for whoever comes next, and nothing was paid
			w:Go(p, place.x + 300, place.z)
			w.h:Advance(1)
			expect(w.h:Session(p, "Tasks").now).toBe(false)
			w:Go(thief, x, z)
			w:Size(thief, 0)
			w.h:Advance(4)
			expect(w:State("brook_picture").now.n).toBe(1)
			expect(w.paid.star).toBe(0)
		end)
	end)
end
