-- Flight, the phone: what each trick show at full strength and each finale costs. Writes build/effects/costs_shows.md for the README.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fs = require("@lune/fs")
	local Lines = t.Content("Lines")
	local phone = require("./Phone")(t)

	local PAIRS = {
		{ "tempestray", "mochibun" },
		{ "cometkit", "castlet" },
		{ "budling", "mossbun" },
		{ "aurowl", "prismite" },
		{ "nullkit", "lanternling" },
		{ "pebblet", "jellow" },
		{ "gravitoad", "mudpuff" },
		{ "bubblin", "floelet" },
		{ "eclipsette", "drizzlet" },
		{ "brassling", "cindlet" },
		{ "orbiton", "yetikit" },
		{ "scarabit", "tinselkit" },
	}

	-- Follows the tricks of a running flight until all are home. Parts are those the show itself has out.
	local function follow(c, flight, seconds: number): { [string]: number }
		local tricks, fx = flight._now().tricks, c.kernel.Core.Stage.Fx
		local row = { parts = 0, sent = fx.Sent, chunks = 0, emitters = 0, ms = 0, frames = 0 }
		local step = tricks.Step
		tricks.Step = function(...)
			local from = os.clock()
			step(...)
			row.ms += (os.clock() - from) * 1000
			row.frames += 1
		end
		local at = 0
		while at < seconds and (at < 0.3 or tricks:Count() > 0) do
			c:Advance(1 / 30, 1 / 30)
			at += 1 / 30
			local out = 0
			for _, part in tricks._folder:GetDescendants() do
				if part:IsA("BasePart") and part.Position.Y > -4000 then
					out += 1
				end
			end
			for _, act in tricks._acts do
				for _, entry in act._props do
					out += if entry.at and entry.thing then #entry.thing.parts else 0
				end
			end
			row.parts = math.max(row.parts, out)
			local busy, flying = 0, 0
			for _, entry in fx._emitters do
				busy += if entry.loop or entry.ends > fx._time then 1 else 0
			end
			for _, chunk in fx._chunks do
				flying += if chunk.ends > fx._time then 1 else 0
			end
			row.emitters, row.chunks = math.max(row.emitters, busy), math.max(row.chunks, flying)
		end
		tricks.Step = nil
		row.sent = fx.Sent - row.sent
		row.ms /= math.max(row.frames, 1)
		return row
	end

	local HEAD =
		"| %s | Parts at once | Particles in all | Debris | Emitters | Script a frame, ms |\n|---|---|---|---|---|---|"
	local function sheet(title: string)
		local lines, over = { string.format(HEAD, title) }, {}
		return function(name: string, row: any)
			table.insert(
				lines,
				string.format(
					"| %s | %d | %d | %d | %d | %.2f |",
					name,
					row.parts,
					row.sent,
					row.chunks,
					row.emitters,
					row.ms
				)
			)
			if row.parts > 120 or row.sent > 420 or row.emitters > 40 or row.ms > 4 then
				table.insert(over, lines[#lines])
			end
		end, function(file: string)
			fs.writeDir(t.Root .. "/build/effects")
			fs.writeFile(t.Root .. "/build/effects/" .. file, table.concat(lines, "\n") .. "\n")
			expect(over).toEqual({})
		end
	end
	local function climb()
		local h, p, c, flight = phone.start({ lines = { "staticat", "budling" } })
		local plan = phone.launch(
			h,
			p,
			c,
			flight,
			{ base = 420, crew = { "budling", "inklet" }, seconds = { climb = 400 } }
		)
		phone.answer(c, flight, plan)
		c:Advance(1, 1 / 30)
		return c, flight
	end

	describe("Flight, what shows cost", function()
		it("a show at full strength", function()
			local c, flight = climb()
			local put, done = sheet("Show at strength 4")
			for index, line in Lines.List do
				if index == 19 then
					c, flight = climb()
				end
				c.world:Run(function()
					flight._show(line.id, 4)
				end)
				put(line.name .. " (" .. line.trick .. ")", follow(c, flight, 5))
				c:Advance(0.3, 1 / 10)
			end
			done("costs_shows.md")
			expect(c:Problems()).toEqual({})
		end)

		it("a finale", function()
			local c, flight = climb()
			local put, done = sheet("Finale")
			for _, pair in PAIRS do
				c.world:Run(function()
					flight._now().plan.crew[2] = { line = pair[2], trick = "bolt", strength = 4 }
					flight._show(pair[1], 4, 1)
				end)
				c:Advance(0.8, 1 / 30)
				c.world:Run(function()
					flight._show(pair[2], 4, 2, true)
				end)
				local acts = flight._now().tricks._acts
				put(acts[#acts].finale.name, follow(c, flight, 6))
				c:Advance(0.3, 1 / 10)
			end
			done("costs_finales.md")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
