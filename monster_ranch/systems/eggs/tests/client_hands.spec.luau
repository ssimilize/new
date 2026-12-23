-- Eggs, the phone: hands and keys, reduced motion, a bad line.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local nest = require("./Nest")(t)
	local start, draw, land, till, tap, count =
		nest.start, nest.draw, nest.land, nest.till, nest.tap, nest.count

	local function fine(w)
		expect(table.concat(w.c:Problems(), "\n")).toBe("")
	end

	describe("Eggs client, hands and lines", function()
		it("the frame she comes out in paints no portrait: that was done before", function()
			local w = start({})
			local critters = w.c.kernel.Core.Critters
			local portrait, state, painted = critters.Portrait, nil, {}
			critters.Portrait = function(...)
				state = w.Eggs.Show().Now and w.Eggs.Show().Now.state
				table.insert(painted, state)
				return portrait(...)
			end
			land(w, true)(draw(w, { new = true }))
			till(w, "love")
			w.c:Advance(0.2)
			critters.Portrait = portrait
			expect(#painted).toBe(1)
			expect(painted[1] ~= "love" and painted[1] ~= "glow").toBe(true)
			local born = w.c.playerGui:FindFirstChild("Born", true)
			expect(born ~= nil and born.Visible).toBe(true)
			till(w, nil)
			fine(w)
		end)

		it("somebody else may knock: one tap each, only on an egg that lies there", function()
			local w = start()
			expect(w.Eggs:Knock()).toBe(false)
			expect(w.Eggs:Waiting()).toBe(nil)
			land(w)(draw(w, { new = true }))
			expect(w.Eggs:Knock()).toBe(false) -- it rolls
			expect(w.Eggs:Waiting()).toBe(nil)
			till(w, "sit")
			for level = 1, 3 do
				expect((w.Eggs:Waiting() - nest.show(w).egg.Host.Position).Magnitude < 0.01).toBe(true)
				expect(w.Eggs:Knock()).toBe(true)
				expect(count(w, "Cracked")).toBe(level)
				w.c:Advance(0.1)
			end
			for _, state in { "glow", "love" } do
				till(w, state)
				local time = nest.show(w).time
				expect(w.Eggs:Knock()).toBe(false)
				expect(w.Eggs:Waiting()).toBe(nil)
				expect({ nest.show(w).state, nest.show(w).time }).toEqual({ state, time }) -- nothing was skipped
			end
			till(w, nil)
			expect(w.Eggs:Knock()).toBe(false)
			expect(count(w, "Hatched")).toBe(1)
			fine(w)
		end)

		it("every part of the show is heard, and the picture goes to the newborn", function()
			local w = start()
			local Sound = w.c.kernel.Core.Stage.Sound
			local play, voice, heard = Sound.Play, Sound.Voice, {}
			Sound.Play = function(self, name, ...)
				heard[name] = (heard[name] or 0) + 1
				return play(self, name, ...)
			end
			Sound.Voice = function(self, line, what, ...)
				heard[what] = (heard[what] or 0) + 1
				return voice(self, line, what, ...)
			end
			for index, case in { { "roll", "roll" }, { "spin", "spin" }, { "hat", "flick" } } do
				table.clear(heard)
				w.Eggs.Show().Ending = case[1]
				local shell = draw(w, { new = true, nest = index })
				land(w, true)(shell)
				till(w, "love")
				w.c:Advance(2.4)
				if case[1] == "spin" then
					nest.show(w).lid.Still = true -- how long it rolls before that is chance
				end
				w.c:Advance(0.2)
				local body = w.c.kernel:Get("Pets"):Body(shell.line)
				local eye = w.c.globals.workspace.CurrentCamera.CFrame
				local to = body.place.Position - eye.Position
				expect(to.Unit:Dot(eye.LookVector) > 0.9).toBe(true)
				expect(to.Magnitude < 13).toBe(true)
				till(w, nil)
				w.c:Advance(1)
				expect({ case[1], heard[case[2]], heard.surprised }).toEqual({ case[1], 1, 1 })
				expect((heard.happy or 0) >= 1).toBe(true) -- her cheer, said by Critters
			end
			Sound.Play, Sound.Voice = play, voice
			fine(w)
		end)

		it("keys, pad and mouse crack it too", function()
			for _, how in { "Space", "ButtonA", "mouse" } do
				local w = start({ touch = false })
				land(w)(draw(w))
				till(w, "sit")
				for _ = 1, 3 do
					if how == "mouse" then
						tap(w)
					else
						w.c:Press(how)
						w.c:Advance(0.1)
					end
				end
				expect({ how, count(w, "Cracked") }).toEqual({ how, 3 })
				till(w, nil)
				fine(w)
			end
		end)

		it("reduced motion shows the same story", function()
			local w = start()
			w.c.kernel.Prefs.Motion(false)
			land(w)(draw(w, { new = true }))
			till(w, "sit")
			for _ = 1, 3 do
				tap(w)
			end
			till(w, nil)
			expect(count(w, "Hatched")).toBe(1)
			fine(w)
		end)

		it("on a slow line that loses every third message the shell is opened in the end", function()
			local w = start({ network = { lag = 0.6, loss = 0.33, seed = 5 } })
			for _ = 1, 4 do
				land(w, true)(draw(w))
				till(w, nil)
				w.c:Advance(3)
			end
			expect(count(w, "Hatched")).toBe(4)
			w.c.network.loss, w.c.network.lag = 0, 0
			land(w, true)(draw(w))
			till(w, nil)
			w.c:Advance(3)
			expect(nest.saved(w)).toBe(false)
			fine(w)
		end)
	end)
end
