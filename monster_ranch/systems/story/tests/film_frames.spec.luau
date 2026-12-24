-- The first minute as a picture: what a cut is about is inside the frame, and large enough to be read on a phone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Film = require("./Film")(t)
	local C = t.Shared("Story", "Config")
	local WIDE = 844 / 390

	describe("the pictures of the first minute", function()
		it("show the thief, his mill, his bag, the washing, and both of them while he pulls", function()
			local w = Film.world()
			local lost: { [string]: string } = {} -- by the first moment; one line each says more than a hundred
			local least, brow = math.huge, math.huge
			local eyes = {}
			local hidden = 0 -- frames in which a tuft of hers stands right before him, who sits behind her crown
			local function inside(what: string, when: string, point: any, most: number)
				local camera = w.c.globals.workspace.CurrentCamera
				local at = camera.CFrame:PointToObjectSpace(point)
				local half = math.tan(math.rad(camera.FieldOfView / 2)) * -at.Z
				local x, y = at.X / (half * WIDE), at.Y / half
				if (at.Z >= 0 or math.abs(x) > most or math.abs(y) > most) and not lost[what] then
					lost[what] = string.format("%s: x %.2f y %.2f", when, x, y)
				end
				return half
			end
			w.until_(nil, 90, function(phase)
				local reel = w.story:Reel()
				local _, time = w.story:Film()
				if not reel or not time then
					return
				end
				local when = string.format("%s %.2f", phase, time)
				local man = reel.most:At("seat").Position + t.Roblox.Vector3.new(0, 4, 0)
				if phase == "wake" and time < 1.2 then
					-- Her face over the whole picture, he on her brow; one eye opens, then the other.
					local half = inside("he who waves", when, reel.sits + t.Roblox.Vector3.new(0, 5, 0), 0.96)
					if time < 0.7 then -- then the eye comes close to the one that opens
						inside("her nose", when, reel.mama.place * reel.mama:Local("mouth").Position, 0.9)
					end
					local face = reel.mama.puppet.face
					if time > 0.15 and face then
						eyes[(if face.eyeL == "shut" then "-" else "o") .. (if face.eyeR == "shut"
							then "-"
							else "o")] =
							true
					end
					brow = math.min(brow, 5 / (2 * half))
				end
				if phase == "wake" or phase == "ride" then
					inside("you", when, reel.sits + t.Roblox.Vector3.new(0, 2, 0), 0.96)
					-- The eye is never inside her.
					local frame = w.c.globals.workspace.CurrentCamera.CFrame
					local eye, before = frame.Position, false
					local him = frame:PointToObjectSpace(reel.sits + t.Roblox.Vector3.new(0, 3, 0))
					for _, point in reel.mama.puppet:Outline() do
						local at = reel.mama.place * point
						local far = (at - eye).Magnitude
						if far < 4 and not lost.eye then
							lost.eye = string.format("%s: %.1f studs from her skin", when, far)
						end
						local there = frame:PointToObjectSpace(at)
						before = before
							or there.Z < -1
								and there.Z > him.Z + 3
								and math.abs(there.X / there.Z - him.X / him.Z) < 0.07
								and there.Y / -there.Z > him.Y / -him.Z
					end
					hidden += if before and phase == "ride" and reel.seated then 1 else 0
				elseif phase == "thief" and time > 0.1 and time < 0.75 then
					inside("the thief beside her", when, man, 0.95)
					inside("his machine", when, reel.most:At("bag").Position, 0.95)
					inside("her head above him", when, reel.sits, 1)
					inside("her feet beside him", when, reel.at, 1)
				elseif phase == "thief" and time > 1.4 and time < 1.85 then
					local half = inside("his face", when, man, 0.85)
					least = math.min(least, 5 / (2 * half)) -- his share of the height
				elseif phase == "thief" and time > 2 and time < 2.95 then
					inside("the mill", when, w.story:Mill():Hub(), 0.9)
				elseif phase == "thief" and time > 3.1 and time < 3.5 then
					inside("the thief below his bag", when, man, 0.95)
					inside("the bag", when, reel.most:At("bag").Position, 0.95)
				elseif phase == "thief" and time > 3.9 and time < 4.35 then
					local cloth = w.story:Mill():Cloth()
					for _, side in { -1, 1 } do
						inside(
							"the washing",
							when,
							cloth + t.Roblox.Vector3.new(side * C.WASHING.posts, 0, 0),
							1
						)
					end
				elseif phase == "thief" and time > 4.5 or phase == "pull" and time > 0.1 then
					inside("he, while he pulls", when, man, 0.95)
					inside(
						"she, while he pulls",
						when,
						reel.at + t.Roblox.Vector3.new(0, reel.tall / 2, 0),
						0.95
					)
					inside("her feet, while he pulls", when, reel.at, 1)
				elseif (phase == "catch" or phase == "sneeze") and time > 0.1 then
					inside("the kitten", when, reel.handsAt.Position, 0.8)
					for _, one in reel.loose do
						if one.at then
							inside("the lights", when, one.at, 1)
						end
					end
				end
			end)
			expect(lost).toEqual({})
			local blind = 0
			for _, long in w.blind do
				blind += long
			end
			if blind > 1 then
				expect(w.blind).toEqual({}) -- one second in sixty, at most
			end
			expect(hidden * Film.FRAME < 0.8).toBe(true) -- of a ride of half a minute
			expect(least > 0.12).toBe(true)
			expect(brow > 0.06).toBe(true)
			expect(eyes["--"] and (eyes["o-"] or eyes["-o"])).toBe(true)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
