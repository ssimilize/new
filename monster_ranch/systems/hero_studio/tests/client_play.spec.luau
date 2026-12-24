-- HeroStudio, client: trying on is play. Clothes fly, a rare one has its moment, she can be tickled, one piece gets paint of its own.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rows, Look = t.Shared("HeroStudio", "Rows"), t.Shared("HeroStudio", "Look")
	local start, FRAME = require("./lib/Client")(t), 1 / 15

	local function rare(slot: string): any
		for _, row in Rows.Slot[slot] do
			if row.tier >= 4 then
				return row
			end
		end
		error("no rare " .. slot)
	end

	describe("HeroStudio client, play", function()
		it("a rare piece has its moment once; then she only looks at it", function()
			local w = start()
			w.own:Open("outfit")
			w.c:Advance(1, FRAME)
			local row = rare("top")
			local name = "Piece_top_" .. row.id
			w.pull(name)
			w.click(name, 0.2)
			w.c:Advance(1, FRAME)
			expect(w.find("Moment") ~= nil).toBe(true)
			expect(w.own.Shown[row.path]).toBe(true)
			w.c:Advance(3, FRAME)
			expect(w.find("Moment")).toBeNil()
			expect(w.own.Room.moment).toBeNil()
			expect(w.own.Room.folder:FindFirstChild("Beam")).toBeNil()
			w.c.world:Run(function()
				w.own.State:Put(Rows.Slot.top[1].path) -- another one
			end)
			w.c:Advance(0.6, FRAME)
			w.click(name, 1.2) -- and this one again
			expect(w.find("Moment")).toBeNil()
			expect(w.own.Room.Hero._mover.name).toBe("trytop")
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("only this piece: one pot for the coat, the trousers stay as they are", function()
			local w = start()
			w.own:Open("outfit")
			w.c:Advance(1, FRAME)
			local slot = w.own.State.Slot()
			w.click("Paint")
			local before = w.own.State.Look()
			w.click("OnlyThis")
			w.click("Palette_5")
			local look = w.own.State.Look()
			expect(look.main).toBe(before.main)
			expect(look.paint[slot] ~= nil).toBe(true)
			w.click("Pot_3")
			expect(w.own.State.Look().paint[slot].main).toBe(3)
			-- And of gold: only this one, borrowed until it is hers.
			w.click("Fabrics")
			w.click("Fabric_gold")
			expect(w.own.State.Look().paint[slot].fabric).toBe("gold")
			expect(w.own.State.Look().wear.fabric).toBeNil()
			expect(w.find("Borrowed") ~= nil).toBe(true)
			w.click("Fabric_dots")
			w.click("OnlyThis")
			w.click("Fabric_stripes")
			w.click("Fabrics")
			w.click("Pot_7")
			expect(w.own.State.Look().main).toBe(7)
			expect(w.own.State.Look().paint[slot].main).toBe(3)
			w.click("Close", 1.4)
			local kept = Look.read(w.h:System("HeroStudio"):Code(w.p))
			expect(kept.main).toBe(7)
			expect(kept.paint[slot].main).toBe(3)
			expect(kept.paint[slot].fabric).toBe("dots")
			expect(kept.wear.fabric).toBe("stripes")
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("she can be tickled, and Gulp too; round and round makes her dizzy", function()
			local w = start()
			w.own:Open("outfit")
			w.c:Advance(2.5, FRAME) -- the camera has come in
			local room = w.own.Room
			local answers = {}
			w.c.world:Run(function()
				local head, feet = room:Aim(room.Hero:Head().Position), room:Aim(room.Hero:Feet().Position)
				answers.head = room:Poke(head)
				answers.belly = room:Poke(head:Lerp(feet, 0.5))
				answers.feet = room:Poke(head:Lerp(feet, 0.95))
				answers.beside = room:Poke(head + (feet - head).Magnitude * t.Roblox.Vector2.new(2, 0))
			end)
			expect(answers.head).toBe("head")
			expect(answers.belly).toBe("belly")
			expect(answers.feet).toBe("feet")
			expect(answers.beside).toBeNil()
			w.c.world:Run(function()
				for _ = 1, 30 do
					room:Turn(70)
				end
				room:Free()
			end)
			w.c:Advance(2.2, FRAME)
			expect(room.Hero._mover.name).toBe("dizzy")
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("a finger on what she holds: she uses it, and it answers", function()
			local w = start()
			w.own:Open("outfit")
			w.c:Advance(1, FRAME)
			w.c.world:Run(function()
				w.own.State:Put("hand/hammer")
			end)
			w.c:Advance(4.5, FRAME) -- made, tried on, the camera has come in
			local room = w.own.Room
			expect(room.Hero.Holds).toBe(true)
			local what, face
			w.c.world:Run(function()
				local fist = room.Hero:At("rightwrist").Position
				what = room:Poke(room:Aim(fist + t.Roblox.Vector3.new(0, 0.9, 0)))
				face = room:Poke(room:Aim(room.Hero:Head().Position))
			end)
			expect(what).toBe("hand")
			expect(face).toBe("head")
			w.c.world:Run(function()
				room:Poke(room:Aim(room.Hero:At("rightwrist").Position))
			end)
			w.c:Advance(0.3, FRAME)
			expect(room.Hero._mover.name).toBe("use")
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it("a finger on her companion: it whirls, she laughs; her head is still her head", function()
			local w = start()
			w.own:Open("back")
			w.c:Advance(1, FRAME)
			w.c.world:Run(function()
				w.own.State:Put("friend/crumb")
			end)
			w.c:Advance(4.5, FRAME)
			local room = w.own.Room
			expect(room.Hero.Friend).toBe(true)
			local what, face
			w.c.world:Run(function()
				face = room:Poke(room:Aim(room.Hero:Head().Position))
				what = room:Poke(room:Aim(room.Hero:Beside()))
			end)
			expect(face).toBe("head")
			expect(what).toBe("friend")
			w.c:Advance(0.3, FRAME)
			expect(room.Hero._mover.name).toBe("tryfriend")
			expect(w.c:Problems({ "left out" })).toEqual({})
		end)

		it(
			"the show runs to its last picture, then the photo studio; its sky and its Gulp are given back",
			function()
				local w = start()
				w.own:Open("outfit")
				w.c:Advance(1, FRAME)
				local light = w.c.kernel.Core.Stage.Light
				w.c.world:Run(function()
					w.c.kernel.Core.Stage.World(t.Content("Worlds").List[1].id)
				end)
				local sky = light:Which()
				expect(sky ~= nil).toBe(true)
				w.c.world:Run(function()
					w.own.State:Put("hand/stick")
				end)
				w.c:Advance(1, FRAME)
				w.click("Show", 0.5)
				local room = w.own.Room
				expect(room.director ~= nil).toBe(true)
				expect(w.find("Desk").Visible).toBe(false)
				w.c:Advance(5, FRAME)
				w.click("SkipShow", 1)
				expect(w.find("Star") ~= nil).toBe(true)
				w.c:Advance(4, FRAME)
				expect(w.find("Shutter") ~= nil).toBe(true)
				expect(w.find("Pose_buddy")).toBeNil() -- she is alone
				w.click("Pose_showoff", 0.5)
				expect(room.Hero._mover.name).toBe("showoff")
				w.click("Tray_face")
				w.click("Face_wink")
				w.click("Tray_sky")
				w.click("Sky_1")
				w.click("Tray_frame")
				for _, frame in { "instant", "cover", "card", "none" } do
					w.click("Frame_" .. frame)
				end
				expect(room.folder:FindFirstChild("Masthead")).toBeNil()
				w.click("Near")
				w.click("Shutter", 3)
				expect(w.find("Taken") ~= nil).toBe(true)
				w.click("Photo_Again")
				expect(w.find("Taken")).toBeNil()
				w.click("Back", 1)
				expect(room.director).toBeNil()
				expect(w.find("Desk").Visible).toBe(true)
				expect(light:Which()).toBe(sky)
				expect(w.c:Problems({ "left out" })).toEqual({})
			end
		)
	end)
end
