-- How long does she wait, warm, until she calls? On the real clock, warm after so many minutes, one player and twelve. (labs only)
return function(t)
	t.describe("Warm waits", function()
		t.it("measured", function()
			local Config = t.Shared("Warm", "Config")
			local out = {}
			for _, many in { 1, 12, -1 } do -- -1: one who has never been under a Hill
				for _, minutes in { 3, 10, 45 } do
					local due = math.ceil(1_800_000_720 / Config.EVERY) * Config.EVERY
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
						startTime = due - 900,
					})
					local first
					for n = 1, math.abs(many) do
						local p = h:Join()
						first = first or p
						h:System("Friends")
							:Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
						if many > 0 then
							local save = h:Section(p, "Story")
							save.seen.hill, save.under = true, true
						end
					end
					local Warm, Hills = h:System("Warm"), h:System("Hills")
					local waited = 0
					while not Warm:Now() and waited < 4000 do
						h:Advance(5)
						waited += 5
					end
					h:Advance(minutes * 60)
					local see = Warm:Now()
					local phase = see and see.phase
					see = Warm:Come(see and see.land or "jelly", 1)
					local awake = Hills:Awake() and true or false
					local g = h:Client(first).global.Hills
					local w, now = g.wonder, h.kernel.Clock.Unix()
					local state =
						`{phase}, awake {awake}, gong in {math.floor((g.next or 0) - now)}, wonder {if w
							then `{math.floor(w.at - now)} to {math.floor(w.till - now)}`
							else "none"}`
					local long, clash = 0, 0
					while see.phase ~= "call" and long < 4000 do
						h:Advance(1)
						long += 1
					end
					while Warm:Now() and Warm:Now().phase ~= "nap" and long < 6000 do -- does anything great fall into her ride?
						h:Advance(5)
						clash += if Hills:Awake() then 5 else 0
					end
					table.insert(
						out,
						`{many} players, {minutes} min ({state}): calls after {long} s, a giant up during it {clash} s`
					)
				end
			end
			error(table.concat(out, "\n"))
		end)
	end)
end
