--!native
--[[
	First Snow: a short cape round both shoulders with a thick white rim and little bobbles on it. It is too short for the wind:
	it only hops when she runs, and in the flight it stands up like a collar.
]]
local Build = script.Parent.Parent.Parent.Build
local Cape = require(Build.Cape)

return {
	id = "snowcapelet",
	slot = "cape",
	name = "First Snow",
	tier = 2,
	channels = { "main", "second", "accent" },
	make = function(w)
		local c = w.colours
		local bobs = 6
		local function hem(u: number): number
			return 0.05 * math.cos(u * bobs * math.pi)
		end
		local _, place, bind = Cape.put(w, {
			long = 1.05,
			top = 3,
			wide = 1.0,
			deep = 0.8,
			round = 122,
			folds = 7,
			fold = 0.045,
			strands = 5,
			bones = 2,
			cells = { 18, 3 },
			hem = hem,
			outer = c.main,
			inner = w.Shape.Colour.mix(c.main, c.accent, 0.5),
			paint = {
				-- A row of small flowers of snow above the rim.
				{
					function(u, _, _, down)
						local n = math.floor((u + 1) * 5.5)
						local x, y = ((u + 1) * 5.5 - n - 0.5) * 0.33, down - 0.62
						local a = math.atan2(y, x)
						local r = 0.05 + 0.045 * math.abs(math.cos(a * 3)) ^ 3
						return r - math.sqrt(x * x + y * y)
					end,
					c.second,
					"outer",
				},
			},
			fly = { lift = 34, curl = 16, spread = 16, ripple = 9 },
			collar = { colour = c.second, wide = 0.15, clasp = c.accent },
		})
		-- The rim: a fluffy roll along the hem, and a bobble on every scallop.
		local rim = {}
		for n = 0, 28 do
			rim[n + 1] = place(n / 14 - 1, 0.985)
		end
		w:Put(
			require(Build.Sweep).make({
				path = rim,
				wide = 0.1,
				sides = if w.far then 4 else 6,
				rings = if w.far then 10 else 22,
				ends = { 1, 1 },
				colour = c.second,
				wave = function(t, degrees)
					return 1 + 0.12 * math.sin(t * 95 + math.rad(degrees * 2))
				end,
			}),
			{ name = "rim", finish = "matt", bind = bind, far = true }
		)
		for n = 0, if w.far then -1 else bobs do
			local at = place(math.clamp((n / bobs) * 2 - 1, -0.985, 0.985), 1.13)
			w:Put(
				w.Shape.new():Add(w.Shape.ball(0.105, 1):Paint(c.accent), CFrame.new(at)),
				{ name = "bobble", finish = "matt", bind = bind }
			)
		end
	end,
}
