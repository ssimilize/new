-- A server with the real story and land, and a rider the test plays: what film.spec and the pictures of the first minute share.
return function()
	local w: any = { at = {}, busy = {}, joined = {} }
	w.stubs = {
		Mount = {
			Where = function(_, p)
				return w.at[p]
			end,
			Near = function()
				return false
			end,
			Lead = function(_, p)
				return "m_" .. p.UserId .. "_1"
			end,
			Busy = function(_, p)
				return w.busy[p]
			end,
			Take = function(_, p, why)
				w.busy[p] = why
				return true
			end,
			Give = function(_, p)
				w.busy[p] = nil
			end,
			Put = function(_, p, x, y, z)
				w.at[p] = { x = x, y = y, z = z, land = "toon" }
			end,
		},
		Friends = {
			Join = function(_, p, new)
				table.insert(w.joined, { p, new })
				return "m2"
			end,
			List = function()
				return {}
			end,
			Team = function()
				return {}
			end,
			Of = function()
				return nil
			end,
			Remember = function()
				return 1
			end,
		},
		Bag = {},
	}
	w.options = { systems = { "big", "land", "story" }, stubs = w.stubs }
	return w
end
