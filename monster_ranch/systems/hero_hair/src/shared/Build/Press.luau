--!native
--[[
	Press: a hat on any hair. What would stick out through it is pushed down onto the head, as a real hat does. Called in the
	`make` of the hat; hair is made after all other pieces, so it finds the hat already on.

		Press(w, over, keep?)      over(a, b, c) -> studs a place sticks out where the hat covers it (below 0: it is well inside, or the
		                    hat does not reach there). Places count from the middle of the head
	Things on the hair (buns, bows, clips) that the hat covers or cuts are left out, unless `keep` (a thin band goes between
	them and the hair). So are locks it would tear apart (a big wave, the end of a bun: half pulled under, half in the air),
	and what grew out of something that is gone. Hair on the scalp always stays; so does what is put with
	`lies = true` (a curl that lies on the head): it is pressed flat.
]]

local KEEP = 0.06 -- so far apart (studs) stay the locks that are pressed down
local AIR = 0.75 -- farther than this from her skin nothing lies under a hat
local HELD, FREE = -0.22, -0.46 -- as near to the cloth as this a lock lies still with the head; so far from it, it swings

local CUT = 0.34 -- so large a share of a bun may stick into the hat; of a bead or an ember nothing
local SCALP = 0.3 -- a piece with more than this share of it on the scalp is the hair itself, not a lock that stands off
local TEAR = 0.3 -- studs a hat may pull two neighbours apart
local PULLED = 0.05 -- where a hat pulls the outline of a lock farther than this, it has none
local SMALL = 1.2 -- a bow or the end of a bun is smaller than this; a tail is not, and stays when its band is gone

local function press(w: any, cloth: (number, number, number) -> number, keep: boolean?)
	local HEAD, near = w.M.head, w.Head.near
	local hx, hy, hz = HEAD.X, HEAD.Y, HEAD.Z
	-- Beyond the hat is covered as well: a flame that stands high above it would come out of its crown.
	local function over(a: number, b: number, c: number): number
		local most = cloth(a, b, c)
		-- From afar the hat has few corners: between them it lies deeper than the form it was built on.
		if most > 0 and w.far and not keep then
			most += 0.12
		end
		if most <= 0 and not keep and b > 0.9 then
			for i = 1, 6 do
				local t = 1 - i * 0.08
				most = math.max(most, math.min(cloth(a * t, b * t, c * t), 0.3))
			end
		end
		return most
	end
	local function inside(a: number, b: number, c: number, more: number): number
		-- The share of the way from the middle at which it no longer sticks out.
		local low, high = 0, 1
		for _ = 1, 9 do
			local t = (low + high) / 2
			if over(a * t, b * t, c * t) + more > 0 then
				high = t
			else
				low = t
			end
		end
		-- Never into the skin.
		while low < 1 and near(a * low, b * low, c * low) < 0.02 do
			low += 0.03
		end
		return math.min(low, 1)
	end
	-- What the hat holds does not swing: a lock would come out through it in the first turn. Below the hat it hangs as before.
	local function held(bind: any): any
		local swing = if type(bind) == "function" then bind else w.Bind.chain(bind, bind.up)
		local neck = w.Figure.INDEX.neck
		return function(x: number, y: number, z: number, out: { number }): number
			local n = swing(x, y, z, out)
			local a, b, c = x - hx, y - hy, z - hz
			local out_ = over(a, b, c)
			local much = math.clamp((out_ - FREE) / (HELD - FREE), 0, 1)
			if much > 0 then
				-- Only what lies between the hat and her head: a tail that stands in the air beside the brim swings as it likes (one
				-- ring of it stayed at the crown in flight, and the tail was drawn out into a plank).
				local lies = math.clamp((AIR - near(a, b, c)) / 0.25, 0, 1)
				much = math.max(much * lies, math.clamp(out_ / 0.08 + 1, 0, 1))
			end
			if much > 0 then
				for i = 1, n do
					out[i * 2] *= 1 - much
				end
				for i = 1, n do
					if out[i * 2 - 1] == neck then
						out[i * 2] += much
						return n
					end
				end
				n += 1
				out[n * 2 - 1], out[n * 2] = neck, much
			end
			return n
		end
	end
	-- What went under the hat as a whole: { middle, radius }.
	local gone: { { any } } = {}
	local function gather(shape: any, place: CFrame?): { number }
		local list, x, y, z = {}, shape.x, shape.y, shape.z
		for i = 1, #x do
			local p = Vector3.new(x[i], y[i], z[i])
			if place then
				p = place * p
			end
			list[i * 3 - 2], list[i * 3 - 1], list[i * 3] = p.X - hx, p.Y - hy, p.Z - hz
		end
		return list
	end
	local function size(list: { number }): (number, number, number, number)
		local n = #list / 3
		local a, b, c = 0, 0, 0
		for i = 1, #list, 3 do
			a, b, c = a + list[i] / n, b + list[i + 1] / n, c + list[i + 2] / n
		end
		local far = 0
		for i = 1, #list, 3 do
			far = math.max(far, (list[i] - a) ^ 2 + (list[i + 1] - b) ^ 2 + (list[i + 2] - c) ^ 2)
		end
		return a, b, c, math.sqrt(far)
	end
	local function leave(list: { number })
		table.insert(gone, { size(list) })
	end
	-- Does it stand on the scalp, or only on something that is no longer there?
	local function orphan(list: { number }): boolean
		if #gone == 0 then
			return false
		end
		local least, held_ = 9, false
		for i = 1, #list, 3 do
			local a, b, c = list[i], list[i + 1], list[i + 2]
			least = math.min(least, near(a, b, c))
			for _, one in gone do
				held_ = held_ or (a - one[1]) ^ 2 + (b - one[2]) ^ 2 + (c - one[3]) ^ 2 < (one[4] + 0.12) ^ 2
			end
		end
		return held_ and least > 0.3 and select(4, size(list)) < SMALL
	end
	-- Would the hat pull it apart: one half under it, the other far outside?
	local function torn(shape: any, list: { number }): boolean
		local scalp, n = 0, #list / 3
		local right, left, behind = 0, 0, 0
		for i = 1, #list, 3 do
			right, left, behind =
				math.max(right, list[i]), math.max(left, -list[i]), math.max(behind, list[i + 2])
			if near(list[i], list[i + 1], list[i + 2]) < 0.3 then
				scalp += 1
			end
		end
		-- Hair that goes around the head is no lock either, however far it stands off.
		if scalp > n * SCALP or math.min(right, left, behind) > 0.75 then
			return false
		end
		local share = {}
		for i = 1, n do
			local a, b, c = list[i * 3 - 2], list[i * 3 - 1], list[i * 3]
			share[i] = if over(a, b, c) > 0 then inside(a, b, c, 0) else 1
		end
		-- What hangs out for the most part is a tail: it comes from under the hat.
		local free, low = 0, 0
		for i, s in share do
			if s >= 1 then
				free += 1
				low = math.min(low, list[i * 3 - 1])
			end
		end
		if free > n * 0.55 and low < -0.5 then
			return false
		end
		local f = shape.f
		for k = 1, #f, 3 do
			for e = 0, 2 do
				local i, j = f[k + e], f[k + (e + 1) % 3]
				local s, t = share[i], share[j]
				if math.abs(s - t) > 0.12 then
					local a, b, c = list[i * 3 - 2], list[i * 3 - 1], list[i * 3]
					local g, h, l = list[j * 3 - 2], list[j * 3 - 1], list[j * 3]
					local before = math.sqrt((a - g) ^ 2 + (b - h) ^ 2 + (c - l) ^ 2)
					local after = math.sqrt((a * s - g * t) ^ 2 + (b * s - h * t) ^ 2 + (c * s - l * t) ^ 2)
					if after > before * 1.8 and after > before + TEAR then
						return true
					end
				end
			end
		end
		return false
	end
	local make = w.Make
	w.Make = function(self: any, piece: any, look: any, back: any)
		if not piece.front then
			return make(self, piece, look, back)
		end
		local put = self.Put
		self.Put = function(me: any, shape: any, options: any)
			-- Where a covered place goes: down to the hat's inside.
			local function under(a: number, b: number, c: number, more: number): number
				local t = inside(a, b, c, more)
				-- What stood out most still lies on top, or the locks would shred each other.
				local far = math.sqrt(a * a + b * b + c * c)
				return t + KEEP * (1 - math.exp(-(1 - t) * far / 0.25)) / far
			end
			if options.at then
				if keep then
					return put(me, shape, options)
				end
				local place = w.Figure.bind(options.on or "neck") * options.at
				local list = gather(shape, place)
				local many, out = #list / 3, 0
				for i = 1, #list, 3 do
					if over(list[i], list[i + 1], list[i + 2]) > 0 then
						out += 1
					end
				end
				if options.lies then
					-- A curl that lies on the head is pressed flat like a lock.
					if out == many then
						return nil
					elseif out > 0 then
						local back = place:Inverse()
						for i = 1, many do
							local a, b, c = list[i * 3 - 2], list[i * 3 - 1], list[i * 3]
							if over(a, b, c) > 0 then
								local t = under(a, b, c, 0)
								local p = back * Vector3.new(hx + a * t, hy + b * t, hz + c * t)
								shape.x[i], shape.y[i], shape.z[i] = p.X, p.Y, p.Z
							end
						end
						shape:Touch()
					end
					return put(me, shape, options)
				end
				local _, high, _, far = size(list)
				local small = far < 0.3
				-- What stands on top of the head would come out of the crown.
				if out > many * (if small then 0.02 elseif high > 1.25 then 0.1 else CUT) then
					if not small then
						leave(list)
					end
					return nil
				elseif small and orphan(list) then
					return nil
				end
				return put(me, shape, options)
			end
			if keep then
				-- A band does not catch what hangs in the air beside it.
				local list, least = gather(shape), 9
				for i = 1, #list, 3 do
					least = math.min(least, near(list[i], list[i + 1], list[i + 2]))
				end
				if least > 0.4 then
					return put(me, shape, options)
				end
			else
				local list = gather(shape)
				if orphan(list) then
					return nil
				elseif torn(shape, list) then
					leave(list)
					return nil
				end
			end
			local function down(what: any, more: number): any
				local x, y, z = what.x, what.y, what.z
				for i = 1, #x do
					local a, b, c = x[i] - hx, y[i] - hy, z[i] - hz
					if over(a, b, c) > 0 then
						local t = under(a, b, c, more)
						x[i], y[i], z[i] = hx + a * t, hy + b * t, hz + c * t
					end
				end
				what:Touch()
				return what
			end
			-- The outline of what lies under the hat is not needed, and at the rim, half pressed, it stood out of the lock as black splinters.
			local function bare(ink: any, more: number): any
				local x, y, z, f = ink.x, ink.y, ink.z, ink.f
				local before = { table.clone(x), table.clone(y), table.clone(z) }
				down(ink, more)
				local gone_ = {}
				for i = 1, #x do
					local far = (x[i] - before[1][i]) ^ 2
						+ (y[i] - before[2][i]) ^ 2
						+ (z[i] - before[3][i]) ^ 2
					gone_[i] = far > PULLED * PULLED
				end
				local n = 0
				for t = 1, #f // 3 do
					if gone_[f[t * 3 - 2]] or gone_[f[t * 3 - 1]] or gone_[f[t * 3]] then
						continue
					end
					n += 1
					for e = 2, 0, -1 do
						f[n * 3 - e], ink.c[n * 3 - e] = f[t * 3 - e], ink.c[t * 3 - e]
					end
					ink.k[n], ink.g[n], ink.o[n] = ink.k[t], ink.g[t], ink.o[t]
				end
				for t = #f // 3, n + 1, -1 do
					for e = 2, 0, -1 do
						f[t * 3 - e], ink.c[t * 3 - e] = nil, nil
					end
					ink.k[t], ink.g[t], ink.o[t] = nil, nil, nil
				end
				ink:Touch()
				return ink
			end
			down(shape, 0)
			-- A lock brings its own outline.
			local hull = shape._hull
			if hull then
				shape._hull = function(line)
					return bare(hull(line), 0.04) -- a little deeper, or it would come through
				end
			end
			local bind = options.bind
			if type(bind) == "function" then -- a heap of curls, a hem
				options = table.clone(options)
				options.bind, options.home = held(bind), options.home or "neck"
			elseif type(bind) == "table" and not bind.rigid and not bind.pair then
				options = table.clone(options)
				options.bind, options.home = held(bind), options.home or bind.joint
			end
			return put(me, shape, options)
		end
		-- Given back whatever happens: hair that failed left it in place, and the hands put on afterwards broke the whole hero.
		local fine, why = pcall(make, self, piece, look, back)
		self.Put = nil
		if not fine then
			error(why, 0)
		end
		return nil
	end
end

return press
