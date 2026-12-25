--[[
	World: a server with the train and everything it needs.
		local w = require("./World")(t).new()        w.h, w.Train, w.Mount, w.Big, w.Land
		w:Join(lights) -> player                      w:Go(p, x, z)   w:Size(p, size)
		w:Off()                                       only Come brings him, not his timetable
		w:Beside(p, part, right)                      beside the train, `part` studs behind the middle of the engine
		w:Ride(p, most?) -> seconds                   does what the hint says until it pops
]]
return function(t)
	local World = {}
	World.__index = World
	World.SYSTEMS = {
		"big",
		"land",
		"friends",
		"mount",
		"wild",
		"bag",
		"story",
		"hold",
		"home",
		"nests",
		"hills",
		"powers",
		"train",
	}
	local Visit = t.Shared("Train", "Visit")

	function World.new()
		local h = t.TestKernel.new({ systems = World.SYSTEMS })
		local self = setmetatable({ h = h }, World)
		for _, name in { "Train", "Mount", "Big", "Land", "Bag" } do
			self[name] = h:System(name)
		end
		return self
	end

	-- He has no timetable: only `Come` brings him.
	function World:Off()
		local Hills = self.h:System("Hills")
		local claim = Hills.Claim
		function Hills:Claim(from, long, who, how)
			if who == "train" and long > 0 and how then
				return from + 1e6
			end
			return claim(self, from, long, who, how)
		end
	end

	function World:Join(lights)
		local p = self.h:Join()
		self.h:Advance(1)
		self.h:Call(p, "Story.Seen", { step = "mama" })
		self.h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
		self.h:Advance(1)
		for _, why in { "friend", "toon", "jelly", "clay", "plush", "foil" } do
			if self.Big:Pool(p) < (lights or 1) then
				self.Big:Grant(p, why)
			end
		end
		return p
	end

	function World:Go(p, x, z)
		self.Mount:Put(p, x, self.Land:Height(x, z), z, "test")
	end

	function World:Size(p, size)
		local fine, why = self.Big:SetSize(p, self.Mount:Lead(p), size)
		assert(fine, why)
	end

	function World:Now()
		return self.h.kernel.Clock.Unix()
	end

	function World:Beside(p, part, right)
		local at = Visit.place(self.Train:Now(), self:Now(), part) * t.Roblox.CFrame.new(right or 0, 0, 0)
		self:Go(p, at.X, at.Z)
	end

	function World:Live(seconds)
		for _ = 1, math.round(seconds * 10) do
			self.h:Advance(0.1)
		end
	end

	function World:Until(fn, most)
		for passed = 0, most or 60, 0.2 do
			if fn() then
				return passed
			end
			self.h:Advance(0.2)
		end
		error("that did not happen in time")
	end

	function World:Ride(p, most)
		for passed = 0, most or 200, 0.25 do
			local see = self.Train:Now()
			if not see or see.phase ~= "rides" or not self.Train:Inside(p) then
				return passed
			end
			local hint = self.Train:Hint(p)
			local key = self.Mount:Lead(p)
			if hint and hint.key then
				self.h:Call(p, "Big.Size", { key = hint.key, size = hint.to })
			elseif hint and hint.size and self.Big:Size(key) ~= hint.size then
				self:Size(p, hint.size)
			elseif hint then
				local at = self.Mount:Where(p)
				local dx, dz = hint.x - at.x, hint.z - at.z
				local far = math.sqrt(dx * dx + dz * dz)
				if far > 0.1 then
					local step = math.min(far, 3)
					self.Mount:Put(p, at.x + dx / far * step, at.y, at.z + dz / far * step, "test")
				elseif hint.cast and self.h:Session(p, "Powers").ready <= self:Now() then
					self.h:Call(p, "Powers.Cast", { x = at.x, z = at.z + 10 })
				end
			end
			self.h:Advance(0.25)
		end
		error("did not come through")
	end

	return World
end
