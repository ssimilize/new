-- A meadow for specs of the ring: Mount, Friends, Wild and Bag as small tables, everything else real.
--		local Meadow = require("./Meadow")(t)
--		local m = Meadow.new({ systems = { "ring" } })      m.h, m.Ring, m.at, m.log, m.held, m.bag
--		local p = m:Join({ { line, stuff, start } })        a player at 0, 0 with this team
--		local key = m:Wild({ line, stuff, size, x, z })
--		m:Beat(player, size?)                               answers in the running beat and waits for the next one
return function(t)
	local Big = t.Content("Big")
	local Meadow = {}
	Meadow.__index = Meadow

	function Meadow.new(options)
		options = options or {}
		local self = setmetatable({
			at = {}, -- [player] = { x, z }
			busy = {}, -- [player] = why
			teams = {}, -- [player] = { row }
			wild = {}, -- [key] = row
			held = {}, -- [key] = why
			met = {},
			memories = {}, -- "u1 m1 fight"
			dew = {}, -- "u1 ring" = n
			bag = {}, -- "u1 star all" = n
			log = {}, -- what Ring published: { topic, player, detail }
			shove = {},
			shoved = {},
			count = 0,
			strangers = options.strangers == true, -- nobody is a friend of anybody
			weather = options.weather, -- the sky, if there is one
			used = {}, -- { player, coat }: a law was good for her
		}, Meadow)

		local stubs = {
			Mount = {
				Where = function(_, player)
					return self.at[player]
				end,
				Near = function(_, player, x, z, reach)
					local at = self.at[player]
					return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
				end,
				Take = function(_, player, why)
					if self.busy[player] then
						return false
					end
					self.busy[player] = why
					return true
				end,
				Give = function(_, player, why)
					assert(self.busy[player] == why, "given back what was not taken: " .. why)
					self.busy[player] = nil
				end,
				Busy = function(_, player)
					return self.busy[player]
				end,
			},
			Friends = {
				Team = function(_, player)
					local ids = {}
					for index in self.teams[player] or {} do
						ids[index] = "m" .. index
					end
					return ids
				end,
				Get = function(_, player, id)
					return self.teams[player][tonumber(string.sub(id, 2))]
				end,
				Key = function(_, player, id)
					return "m_" .. player.UserId .. "_" .. string.sub(id, 2)
				end,

				Remember = function(_, player, kind, id)
					self.memories["u" .. player.UserId .. " " .. id .. " " .. kind] = true
					return 1
				end,
			},
			Wild = {
				Get = function(_, key)
					local row = self.wild[key]
					return row and table.clone(row)
				end,
				Hold = function(_, key, why)
					if self.held[key] or not self.wild[key] then
						return false
					end
					self.held[key] = why
					return true
				end,
				Free = function(_, key)
					self.held[key] = nil
				end,
				Meet = function(_, player, key)
					local name = player.UserId .. key
					local new = not self.met[name]
					self.met[name] = true
					return new
				end,
			},
			Bag = {
				Add = function(_, player, kind, id, n)
					local name = "u" .. player.UserId .. " " .. kind .. " " .. id
					self.bag[name] = (self.bag[name] or 0) + n
					return n
				end,
			},
		}
		if options.dew then
			stubs.Dew = {
				Take = function(_, player, kind)
					local name = "u" .. player.UserId .. " " .. kind
					self.dew[name] = (self.dew[name] or 0) + 1
					return true
				end,
			}
		end
		stubs.Folk = options.folk
		if options.weather then
			stubs.Land = {
				WeatherAt = function()
					return self.weather
				end,
			}
			stubs.Clouds = {
				Use = function(_, player, coat)
					table.insert(self.used, { player = player, coat = coat })
				end,
			}
		end

		self.h = t.TestKernel.new({ systems = options.systems or { "big", "ring" }, stubs = stubs })
		self.Ring = self.h:System("Ring")
		local big = self.h:System("Big")
		self.Big = big
		big:RegisterKind("w", {
			Look = function(key)
				local row = self.wild[key]
				return row and { natural = row.size, cap = 3, owner = false, may = false }
			end,
		})
		big:RegisterKind("m", {
			Look = function(key)
				local user, n = string.match(key, "^m_(%d+)_(%d+)$")
				for player, team in self.teams do
					if tostring(player.UserId) == user then
						return {
							natural = 0,
							cap = 3,

							owner = player.UserId,
							may = true,
						}
					end
				end
				return nil
			end,
		})
		for _, topic in { "Began", "Over", "Trick" } do
			self.h.kernel.Bus:Subscribe("Ring." .. topic, function(player, detail)
				table.insert(self.log, { topic = topic, player = player, detail = detail })
			end)
		end
		return self
	end

	function Meadow:Join(team: { any }?, lights: number?)
		local p = self.h:Join()
		self.at[p] = { x = 0, z = 0 }
		if not self.strangers then -- all of them are friends of Roblox
			local friends = self.h.adapters.friends
			friends[p.UserId] = friends[p.UserId] or {}
			for other in self.at do
				friends[other.UserId] = friends[other.UserId] or {}
				friends[p.UserId][other.UserId], friends[other.UserId][p.UserId] = true, true
			end
		end

		self.teams[p] = {}
		for index, row in team or { { line = "staticat", stuff = "ink", start = 3 } } do
			self.teams[p][index] = {
				line = row.line or "staticat",
				stuff = row.stuff or "ink",
				start = row.start or 3,
				memories = {},
			}
		end
		local grants =
			{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
		for _, reason in grants do
			if self.Big:Pool(p) < (lights or 1) then
				self.Big:Grant(p, reason)
			end
		end
		return p
	end

	function Meadow:Wild(row)
		self.count += 1
		local key = "w_" .. self.count
		self.wild[key] = {
			key = key,
			line = row.line or "budling",
			stuff = row.stuff or "ink",
			coat = false,
			size = row.size or 2,
			x = row.x or 20,
			z = row.z or 0,
			only = row.only or false,
		}
		return key
	end

	function Meadow:Row(player)
		return self.Ring:Of(player)
	end

	-- What beats the foe now, if this one may become it; else what ties, else anything.
	function Meadow:Right(player): number
		local row = self:Row(player)
		local mine = row.sides["u" .. player.UserId]
		local best, value = 0, -9
		for size = 0, 3 do
			if bit32.band(mine.may, 2 ^ size) ~= 0 then
				local v = Big.clash(size, row.foe.body)
				if v > value then
					best, value = size, v
				end
			end
		end
		return best
	end

	-- What loses against it.
	function Meadow:Wrong(player): number
		local row = self:Row(player)
		local mine = row.sides["u" .. player.UserId]
		for size = 0, 3 do
			if bit32.band(mine.may, 2 ^ size) ~= 0 and Big.clash(size, row.foe.body) < 0 then
				return size
			end
		end
		return self:Right(player)
	end

	-- Whoever stands nose to nose taps when the ring touches them: m.shove[player] = milliseconds beside it, false = not at all.
	function Meadow:Shoves()
		for player in self.teams do
			local told = self.h:LastEvent(player, "Ring.Nose")
			local nose = told and told.payload
			local off = self.shove[player]
			if
				nose
				and off ~= false
				and self.shoved[player] ~= nose
				and nose.who["u" .. player.UserId]
				and self.h.kernel.Clock.Unix() >= nose.at
			then
				self.shoved[player] = nose
				self.h:Invoke(player, "Ring.Shove", { fight = nose.fight, beat = nose.beat, off = off or 20 })
			end
		end
	end

	-- Until the beat that runs now has been decided.
	function Meadow:Next(player)
		local row = self:Row(player)
		local beat = row and row.beat
		for _ = 1, 200 do
			row = self:Row(player)
			if not row or row.over or row.beat > beat then
				return
			end
			self:Shoves()
			self.h:Advance(0.05)
		end
	end

	-- Until the wild one has changed for this beat.
	function Meadow:Seen(player)
		for _ = 1, 200 do
			self:Shoves()
			local row = self:Row(player)
			if not row or row.foe.turn == row.beat and row.beat > 0 then
				return row
			end
			self.h:Advance(0.05)
		end
		error("it never changes")
	end

	return Meadow
end
