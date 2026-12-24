-- Scenes, dances and held poses: every one of them plays, ends as it should, and whoever dances the same is in the same beat.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wear = t.Package("Wear")
	local Poses, Figure = Wear.Poses, Wear.Figure
	local FRAME = 1 / 30

	local function sane(mover): boolean
		for _, angle in mover.angles do
			if angle ~= angle or angle.Magnitude > 400 then
				return false
			end
		end
		return mover.high == mover.high and math.abs(mover.high) < 12
	end

	describe("Hero, scenes", function()
		it("every scene plays to its end and leaves her standing or in the pose it says", function()
			local wrong = {}
			for name, act in Poses.ACTS do
				local seconds = Poses.seconds(name)
				local mover = Poses.new("stand")
				mover.Clock = if act.beat then 100 else nil
				mover:Set(name)
				for _ = 1, math.ceil((if seconds == math.huge then 9 else seconds + 0.5) / FRAME) do
					if mover.Clock then
						mover.Clock += FRAME
					end
					mover:Step(FRAME)
					if not sane(mover) then
						table.insert(wrong, name .. " breaks her")
						break
					end
				end
				if seconds ~= math.huge and mover.name == name then
					table.insert(wrong, name .. " never ends")
				end
			end
			expect(wrong).toEqual({})
		end)

		it(
			"a pose for a picture is held for as long as one wants, with both feet, knees or hands on the floor",
			function()
				local wrong = {}
				for _, name in Poses.Stances.LIST do
					local mover = Poses.new("stand")
					mover:Set(name)
					for _ = 1, 90 do
						mover:Step(FRAME)
					end
					if mover.name ~= name or not sane(mover) then
						table.insert(wrong, name)
					end
					local out, low = Figure.rest(), math.huge
					Figure.solve(mover:Root(t.Roblox.CFrame.new()), mover.angles, out)
					for _, cframe in out do
						low = math.min(low, cframe.Position.Y)
					end
					if low < -0.12 then
						table.insert(wrong, name .. " is in the floor")
					end
				end
				expect(wrong).toEqual({})
			end
		)

		it("two who dance the same dance do the same at the same moment, whenever they began", function()
			local wrong, dances = {}, 0
			for name, act in Poses.ACTS do
				if act.beat then
					dances += 1
					local early, late = Poses.new("stand"), Poses.new("run")
					for i = 1, 240 do
						early.Clock, late.Clock = 50 + i * FRAME, 50 + i * FRAME
						if i == 1 then
							early:Set(name)
						elseif i == 97 then
							late:Set(name)
						end
						early:Step(FRAME)
						late:Step(FRAME)
					end
					local far = 0
					for joint, angle in early.angles do
						far = math.max(far, (angle - (late.angles[joint] or angle)).Magnitude)
					end
					if far > 6 then
						table.insert(wrong, `{name}: {math.floor(far)} degrees apart`)
					end
				end
			end
			expect(dances >= 12).toBe(true)
			expect(wrong).toEqual({})
		end)

		it("she steps as far as she goes, leans into it, and comes down with weight", function()
			local slow, fast = Poses.new("walk"), Poses.new("walk")
			slow.Speed, fast.Speed = 2.5, 6
			for _ = 1, 30 do
				slow:Step(FRAME)
				fast:Step(FRAME)
			end
			expect(fast.time > slow.time * 1.5).toBe(true)
			local lands = Poses.new("stand")
			for _ = 1, 20 do
				lands:Step(FRAME)
			end
			-- Her knees give way and her hips come down with them; a second later she stands as before.
			local function hips(): number
				return lands:Root(t.Roblox.CFrame.new()).Y
			end
			local before = hips()
			lands:Press(1)
			local low = before
			for _ = 1, 36 do
				lands:Step(FRAME)
				low = math.min(low, hips())
			end
			expect(low < before - 0.1).toBe(true)
			expect(math.abs(hips() - before) < 0.1).toBe(true)
		end)
	end)
end
