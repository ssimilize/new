-- The cloud with two ears on a small phone, with the real clouds: caught, wrung out, and who sat in it stays.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local ALLOWED = { "^%[Kit%]" }

	local function lines(w)
		local mine = {}
		local Friends = w.c.kernel:Get("Friends")
		for _, id in Friends:List() do
			local one = Friends:Get(id)
			mine[one.way or "?"] = one.line
		end
		return mine
	end

	describe("On the phone, up there", function()
		it("she wrings out the cloud with two ears, and who sat in it shakes itself and stays", function()
			local w = require("./Play")(t, { lights = 8, server = { "clouds" }, client = { "clouds" } })
			w.Big:Play(w.p, 8, "test")
			local Sky, Clouds = w.h:System("Clouds"), nil
			local id
			expect(w.Until(12, function()
				w.Chords:Begin(w.p, "earedCloud")
				Clouds = w.c.kernel:Get("Clouds")
				id = Clouds:Eared("toon")
				return id ~= nil and Clouds:Where(id) ~= nil
			end)).toBe(true)
			w.Size(3)
			w.Live(1)
			local said = "never near it"
			local got = w.Until(40, function()
				local at = Clouds:Where(id)
				if Clouds:Held() == id then
					return true
				elseif not at or Clouds:Near() ~= id then
					at = at or Sky:Eared("toon")
					w.Go(at.X or at.x, (at.Z or at.z) + 26, 0) -- its head is so far in front of its feet
				else
					local tapped = w.Tap()
					w.Live(0.4)
					if Clouds:Held() ~= id then
						local answer = w.h:Invoke(w.p, "Clouds.Take", { id = id }) -- a finger that rests on it does the same
						said =
							`tapped {tapped}, size {w.Big:Size(w.Mount:Lead(w.p))}, server: {answer.ok} {answer.err}`
					end
				end
				return false
			end)
			if not got then
				error(said)
			end
			w.Live(1.5)
			w.h:Call(w.p, "Clouds.Wring")
			expect(w.Until(5, function()
				return w.Things("chords/puddle") > 0 -- its scrap of cloud comes with its body, when the mesh is there
			end)).toBe(true)
			expect(w.Until(12, function()
				return lines(w).earedCloud ~= nil
			end)).toBe(true)
			w.Live(1)
			expect(w.Things("chords/cloudcap") + w.Things("chords/puddle")).toBe(0)
			expect(Sky:Eared("toon")).toBeNil()
			expect(w.c:Problems(ALLOWED)).toEqual({})
		end)
	end)
end
