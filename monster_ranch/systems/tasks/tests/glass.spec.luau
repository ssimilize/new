-- Under a prism sky one player does what needs two: the body she leaves stands on the other print, and weighs on the scales. With the real
-- clouds, mount, big and land.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Fit, Big = t.Shared("Tasks", "Fit"), t.Content("Big")
	local Pair = t.Shared("Tasks", "Kinds.Pair")

	local function game(): any
		local h = t.TestKernel.new({
			systems = { "bag", "big", "land", "friends", "mount", "story", "clouds", "tasks" },
		})
		local p = h:Join()
		local g = {
			h = h,
			p = p,
			Tasks = h:System("Tasks"),
			Mount = h:System("Mount"),
			Big = h:System("Big"),
		} :: any
		for _, why in { "friend", "toon", "jelly", "clay", "plush" } do
			g.Big:Grant(p, why)
		end
		h:Advance(1)
		function g.go(x: number, z: number)
			g.Mount:Put(p, x, h:System("Land"):Height(x, z), z, "test")
		end
		function g.size(size: number)
			if g.Big:Size(g.Mount:Lead(p)) ~= size then
				local fine, why = g.Big:SetSize(p, g.Mount:Lead(p), size)
				assert(fine, why)
			end
		end
		-- she was so large there, and is another size now
		function g.leaves(x: number, z: number, size: number, after: number)
			g.go(x, z)
			g.size(size)
			g.size(after)
		end
		function g.rain(land: string)
			expect((h:System("Clouds"):Rain(land, "prism", { p }))).toBe(true)
			h:Advance(12) -- its front has passed
		end
		function g.wait(seconds: number)
			for _ = 1, math.ceil(seconds / 0.2) do
				h:Advance(0.2)
			end
		end
		function g.state(id: string): any
			return h.kernel.State:GlobalRoot("Tasks").open[id]
		end
		function g.used(): boolean
			return h:Section(p, "Clouds").used.prism == true
		end
		return g
	end

	-- small at one print and strong at the other, all by herself
	local function pulls(g: any, id: string): boolean
		local place, spots = g.Tasks:Place(id), Pair.spots("zip")
		for _, want in Pair.make(g.state(id).now.seed, "zip") do
			local strong = if want[1] > want[2] then 1 else 2
			local n = g.state(id).now.n
			local x, z = Fit.out(place, spots[strong].x, spots[strong].z)
			g.leaves(x, z, want[strong], 0)
			g.go(Fit.out(place, spots[3 - strong].x, spots[3 - strong].z))
			g.wait(Pair.HOLD.zip + 0.6)
			if g.state(id).till == false and g.state(id).now.n == n then
				return false
			end
		end
		return g.state(id).till ~= false
	end

	describe("A body of glass", function()
		it("stands on the other print: one alone opens the stuck zip, under a prism sky only", function()
			local g = game()
			expect(pulls(g, "stuck_zip")).toBe(false)
			expect(g.used()).toBe(false)
			g.rain("plush")
			expect(pulls(g, "stuck_zip")).toBe(true)
			expect(g.used()).toBe(true)
			expect(g.h:Section(g.p, "Tasks").done.stuck_zip ~= nil).toBe(true)
		end)

		it("weighs on the scales what she weighed, for ten seconds, and can level them", function()
			local g, id = game(), "snail_scale"
			local place = g.Tasks:Place(id)
			local function away()
				g.go(Fit.out(place, 0, 30))
			end
			local function off(): number
				return g.state(id).now.want - g.state(id).now.right
			end
			g.size(0)
			away()
			g.wait(1)
			g.rain("toon")
			local x, z = Fit.out(place, 20, 0)
			local before = g.state(id).now.right
			g.leaves(x, z, 2, 0)
			away()
			g.wait(0.6)
			expect(g.state(id).now.right).toBe(before + Big.cost(2))
			g.wait(11)
			expect(g.state(id).now.right).toBe(before)
			for _ = 1, 2 do -- a bird may sit down on it once
				if g.state(id).till ~= false then
					break
				end
				local short = off()
				if short == 1 or short == 3 then
					g.leaves(x, z, if short == 1 then 1 else 2, 0)
					away()
				elseif short == -1 then
					local lx, lz = Fit.out(place, -20, 0)
					g.leaves(lx, lz, 1, 0)
					away()
				else -- 2 or 4: the glass of a house, and she as a horse on this side or on the other
					g.leaves(x, z, 2, 1)
					g.go(Fit.out(place, if short == 4 then 24 else -20, 0))
				end
				g.wait(2)
				if g.state(id).till == false then
					g.size(0)
					away()
					g.wait(11)
				end
			end
			expect(g.state(id).till ~= false).toBe(true)
			expect(g.used()).toBe(true)
		end)

		it("does not make a horse small enough for the thread, and nobody is thanked for that", function()
			local g = game()
			g.rain("plush")
			local place, spots = g.Tasks:Place("stuck_zip"), Pair.spots("zip")
			local want = Pair.make(g.state("stuck_zip").now.seed, "zip")[1]
			local strong = if want[1] > want[2] then 1 else 2
			local x, z = Fit.out(place, spots[strong].x, spots[strong].z)
			g.leaves(x, z, 2, 1)
			g.go(Fit.out(place, spots[3 - strong].x, spots[3 - strong].z))
			g.wait(4)
			expect(g.state("stuck_zip").now.n).toBe(1)
			expect(g.used()).toBe(false)
		end)
	end)
end
