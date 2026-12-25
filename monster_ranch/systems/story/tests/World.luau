-- The world of the server specs: real story, big, land and bag; the rider, the friends, the ring and the wild ones are played by
-- the test. World(t)(options) -> w, h     options.noRing; w.go(player, spot), w.over(player, won), w.closed = no friend comes
return function(t)
	return function(options)
		options = options or {}
		local w: any = {
			at = {},
			busy = {},
			friends = {},
			spawned = {},
			fights = {},
			put = {},
			sites = {},
			wants = {},
			claims = {},
		}
		local stubs = {
			Mount = {
				Where = function(_, p)
					return w.at[p]
				end,
				Near = function(_, p, x, z, reach)
					local at = w.at[p]
					return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
				end,
				Lead = function(_, p)
					return "m_" .. p.UserId .. "_1"
				end,
				Busy = function(_, p)
					return w.busy[p]
				end,
				Take = function(_, p, why)
					if w.busy[p] then
						return false
					end
					w.busy[p] = why
					return true
				end,
				Give = function(_, p, why)
					if w.busy[p] == why then
						w.busy[p] = nil
					end
				end,
				Lend = function(_, p, move, seconds)
					w.lent = { p = p, studs = move.studs, seconds = seconds }
				end,
				Put = function(_, p, x, y, z, why, r)
					w.at[p] = { x = x, y = y, z = z, r = r, land = "toon" }
					w.put[p] = why
				end,
			},
			Friends = {
				Join = function(_, p, new)
					if w.closed then
						return nil
					end
					local list = w.friends[p] or {}
					w.friends[p] = list
					table.insert(list, new)
					w.h.kernel.Bus:Publish(
						"Friends.Joined",
						p,
						{ id = "m" .. #list + 1, line = new.line, way = new.way }
					)
					return "m" .. #list + 1
				end,
				List = function(_, p)
					local ids = {}
					for n in w.friends[p] or {} do
						table.insert(ids, tostring(n))
					end
					return ids
				end,
				Get = function(_, p, id)
					return w.friends[p][tonumber(string.match(id, "%d+"))]
				end,
				Team = function(_, p)
					return w.friends[p] or {}
				end,
				Of = function(_, key)
					return tonumber(string.match(key, "^m_(%d+)_")), "m1"
				end,
				Remember = function()
					w.remembered = (w.remembered or 0) + 1
					return 1
				end,
			},
			Home = {
				Site = function(_, p)
					return w.sites[p]
				end,
			},
			Hold = {
				Offer = function(_, p, row)
					w.offered = w.offered or {}
					w.offered[p] = row
					return true
				end,
			},
			Plush = {
				Under = function(_, p)
					w.under = p
					return true
				end,
			},
			Hills = {
				Claim = function(_, from, long, who, how)
					w.claims[who] = if long > 0 then { from = from, long = long, how = how } else nil
					return from
				end,
				Want = function(_, _, land, hill, within)
					table.insert(w.wants, { land = land, hill = hill, within = within })
					return 0
				end,
			},
			Wild = {
				Spawn = function(_, row)
					local key = "w_" .. row.only .. (if row.way == "freed" then "f" else "")
					w.spawned[key] = row
					return key
				end,
				Get = function(_, key)
					return w.spawned[key]
				end,
				Remove = function(_, key)
					w.spawned[key] = nil
				end,
				Give = function(_, p, way, who, size)
					w.stubs.Friends.Join(
						nil,
						p,
						{ line = who.line, stuff = who.stuff, way = way, start = size }
					)
				end,
				Face = function() end,
				Tell = function(_, key, act)
					w.told = w.told or {}
					w.told[act] = key
				end,
			},
			Ring = {
				Start = function(_, players, foe)
					w.asked = (w.asked or 0) + 1
					if options.noRing then
						return nil, "Not just now."
					end
					w.fights[players[1]] = { id = "f" .. players[1].UserId, foe = foe }
					for n = 2, #players do -- a friend is a guest in it
						w.fights[players[n]] = { id = "f" .. players[1].UserId, foe = foe, guest = true }
					end
					return "f" .. players[1].UserId
				end,
				Of = function(_, p)
					return w.fights[p]
				end,
			},
		}
		w.stubs = stubs
		w.h = t.TestKernel.new({ systems = { "big", "land", "bag", "story" }, stubs = stubs })
		w.Story, w.Big = w.h:System("Story"), w.h:System("Big")
		w.Big:RegisterKind("m", {
			Look = function(key)
				local user = tonumber(string.match(key, "^m_(%d+)_"))
				return { natural = 0, cap = 3, owner = user, purse = "hand", may = true }
			end,
		})
		function w.go(p, spot)
			w.at[p] = { x = spot.x, y = 0, z = spot.z, land = t.Content("Lands").at(spot.x, spot.z) }
		end
		function w.over(p, won)
			local fight = w.fights[p]
			w.fights[p] = nil
			w.h.kernel.Bus:Publish(
				"Ring.Over",
				p,
				{ fight = fight.id, kind = "wild", won = won, foe = fight.foe }
			)
		end
		return w, w.h
	end
end
