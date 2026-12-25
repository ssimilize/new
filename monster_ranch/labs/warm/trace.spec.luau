-- What Hills:Claim answers her while a newcomer is about, and who else books. (labs only)
return function(t)
	t.describe("Warm asks", function()
		t.it("traced", function()
			local h = t.TestKernel.new({
				systems = {
					"big",
					"bag",
					"land",
					"friends",
					"mount",
					"wild",
					"hold",
					"story",
					"home",
					"nests",
					"hills",
					"warm",
				},
				startTime = 1_800_000_720,
			})
			local p = h:Join()
			h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
			local Hills, Warm, out = h:System("Hills"), h:System("Warm"), {}
			local t0 = h.kernel.Clock.Unix()
			local claim, before = Hills.Claim, {}
			Hills.Claim = function(self, from, long, who, how)
				local at = claim(self, from, long, who, how)
				if math.abs(at - (before[who] or 0)) > 1 then
					before[who] = at
					local g = h:Client(p).global.Hills
					local w = g.wonder
					table.insert(
						out,
						`{math.floor(h.kernel.Clock.Unix() - t0)} s: {who} asks {math.floor(from - t0)} long {long} gets {math.floor(
							at - t0
						)}; gong {math.floor((g.next or 0) - t0)}, awake {Hills:Awake() and true}, wonder {w and math.floor(
							w.at - t0
						)} {w and w.land}`
					)
				end
				return at
			end
			h:Advance(203)
			local see = Warm:Come("toon", 1)
			local long = 0
			while see.phase ~= "call" and long < 6000 do
				h:Advance(1)
				long += 1
			end
			table.insert(out, `calls after {long} s`)
			Hills.Claim = claim
			error(table.concat(out, "\n"))
		end)
	end)
end
