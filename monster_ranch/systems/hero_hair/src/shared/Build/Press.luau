--!native
--[[
	Press: a hat on any hair. What would stick out through it is pushed down onto the head, as a real hat does. Called in the
	`make` of the hat; hair is made after all other pieces, so it finds the hat already on.

		Press(w, over, keep?)      over(a, b, c) -> studs a place sticks out where the hat covers it (below 0: it is well inside, or the
		                    hat does not reach there). Places count from the middle of the head
	Things on the hair (bows, clips) that lie under the hat are left out, unless `keep` (a thin band goes between them and the hair).
]]

local KEEP = 0.06 -- so far apart (studs) stay the locks that are pressed down
local HELD, FREE = -0.22, -0.46 -- as near to the cloth as this a lock lies still with the head; so far from it, it swings

local function press(w: any, over: (number, number, number) -> number, keep: boolean?)
	local HEAD, near = w.M.head, w.Head.near
	local hx, hy, hz = HEAD.X, HEAD.Y, HEAD.Z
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
		local swing, neck = w.Bind.chain(bind, bind.up), w.Figure.INDEX.neck
		return function(x: number, y: number, z: number, out: { number }): number
			local n = swing(x, y, z, out)
			local much = math.clamp((over(x - hx, y - hy, z - hz) - FREE) / (HELD - FREE), 0, 1)
			if much > 0 then
				for i = 1, n do
					out[i * 2] *= 1 - much
				end
				n += 1
				out[n * 2 - 1], out[n * 2] = neck, much
			end
			return n
		end
	end
	local make = w.Make
	w.Make = function(self: any, piece: any, look: any, back: any)
		if not piece.front then
			return make(self, piece, look, back)
		end
		local put = self.Put
		self.Put = function(me: any, shape: any, options: any)
			if options.at then
				local place = (w.Figure.bind(options.on or "neck") * options.at).Position - HEAD
				if not keep and over(place.X, place.Y, place.Z) > -0.05 then
					return nil
				end
				return put(me, shape, options)
			end
			local function down(what: any, more: number): any
				local x, y, z = what.x, what.y, what.z
				for i = 1, #x do
					local a, b, c = x[i] - hx, y[i] - hy, z[i] - hz
					if over(a, b, c) > 0 then
						local t = inside(a, b, c, more)
						-- What stood out most still lies on top, or the locks would shred each other.
						local far = math.sqrt(a * a + b * b + c * c)
						local out = (1 - t) * far
						t += KEEP * (1 - math.exp(-out / 0.25)) / far
						x[i], y[i], z[i] = hx + a * t, hy + b * t, hz + c * t
					end
				end
				what:Touch()
				return what
			end
			down(shape, 0)
			-- A lock brings its own outline.
			local hull = shape._hull
			if hull then
				shape._hull = function(line)
					return down(hull(line), 0.04) -- a little deeper, or it would come through
				end
			end
			local bind = options.bind
			if type(bind) == "table" and not bind.rigid and not bind.pair then
				options = table.clone(options)
				options.bind, options.home = held(bind), options.home or bind.joint
			end
			return put(me, shape, options)
		end
		make(self, piece, look, back)
		self.Put = nil
		return nil
	end
end

return press
