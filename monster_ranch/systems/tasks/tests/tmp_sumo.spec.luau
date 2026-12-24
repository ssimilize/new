return function(t)
	t.describe("tmp", function()
		t.it("log", function()
			local World = require("./World")(t)
			local Plan = t.Shared("Tasks", "Kinds.Sumo")
			local w = World.new()
			local p = w:Join(8)
			local place, now = w.Tasks:Place("big_pan"), w:State("big_pan").now
			w:Go(p, place.x + 16, place.z)
			local text = {}
			for n = 1, 80 do
				w:Size(p, math.max(0, now.size - 1))
				w.h:Advance(0.1)
				local time = w.h.adapters.Clock.Unix()
				local x, z, phase, share = Plan.at(now, time)
				local news = w.h:LastEvent(p, "Tasks.Oops")
				table.insert(
					text,
					string.format(
						"%d %s %.2f x%.0f z%.0f far%.0f n%d his%d she%d lost%d won%d same%s %s",
						n,
						phase,
						share,
						x,
						z,
						now.far,
						now.n,
						now.size,
						w.Big:Size("m_" .. p.UserId .. "_1"),
						now.lost,
						now.won,
						tostring(w:State("big_pan").now == now),
						news and news.payload.what or "-"
					)
				)
			end
			error("\n" .. table.concat(text, "\n"))
		end)
	end)
end
