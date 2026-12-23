-- For those who wait, on two phones: sitting by the fire, the tower of pets, bubble tag, the wall; nothing stays behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")(t)
	local Spots, Config = t.Shared("Together", "Spots"), t.Shared("Together", "Config")
	local CFrame, Vector3 = t.Roblox.CFrame, t.Roblox.Vector3
	local FRAME = 1 / 20

	local function two(options: any?)
		local h, players, a = Phone.world(3, Phone.QUARTER + 60, options)
		for _, line in { "pebblet", "bubblin", "mochibun" } do
			h:System("Pets"):Welcome(players[1], line)
		end
		h.kernel.State:Dirty(players[1], { "profile", "Pets", "pets" })
		local b = t.ClientHarness.new(h, players[2], {
			clients = { "pets", "flight", "seesaw", "ranch", "together" },
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		local follow, back = Phone.see(a, b), Phone.see(b, a)
		-- Both live, and see where the other one is.
		local function run(seconds: number, frame: number?)
			local left = seconds
			while left > 0 do
				follow()
				back()
				a:Advance(math.min(left, 0.1), frame or FRAME)
				left -= 0.1
			end
		end
		run(1.5)
		return h, players, a, b, run
	end
	local function stand(c, at: any)
		c.character:PivotTo(Spots.PLAZA * CFrame.new(at + Vector3.new(0, 3, 0)))
	end
	local function press(c, name: string)
		local button = Phone.button(c, name)
		assert(button, "no button " .. name)
		c:Click(button)
	end
	local function state(h)
		return h.kernel.State:GlobalRoot("Together")
	end

	describe("For those who wait", function()
		it("sit down by the fire, a pet comes, and the next one takes another cushion", function()
			local _, _, a, b, run = two()
			local near = Spots.CIRCLE + Vector3.new(0, 0, Spots.CIRCLE_RADIUS + 2)
			expect(Phone.button(a, "Sit")).toBe(nil)
			stand(a, near)
			run(0.6)
			press(a, "Sit")
			run(0.6)
			expect(a.character:FindFirstChildOfClass("Humanoid").Sit).toBe(true)
			assert(Phone.parts(a).circle.pet, "no pet came")
			stand(b, near)
			run(0.6)
			press(b, "Sit")
			run(0.6)
			local apart = (a.character.PrimaryPart.Position - b.character.PrimaryPart.Position).Magnitude
			expect(apart > 3).toBe(true)
			expect(Phone.parts(a).circle.count).toBe(2)
			-- A jump is enough to get up.
			b.character:FindFirstChildOfClass("Humanoid").Sit = false
			press(a, "Sit")
			run(0.6)
			for _, c in { a, b } do
				expect(c.character:FindFirstChildOfClass("Humanoid").Sit).toBe(false)
				expect(Phone.parts(c).circle.pet).toBe(nil)
				expect(c:Problems()).toEqual({})
			end
			expect(Phone.parts(a).circle.count).toBe(0)
		end)

		it("build a tower that both see, and it falls for both", function()
			local h, players, a, b, run = two()
			for _, c in { a, b } do
				stand(c, Spots.TOWER + Vector3.new(0, 0, -11))
			end
			run(0.6)
			local function put(c, share: number)
				press(c, "Stack")
				local tower = Phone.parts(c).tower
				for _ = 1, 400 do
					run(FRAME)
					if tower.mine.share and math.abs(tower.mine.share - share) < 0.12 then
						break
					end
				end
				press(c, "LetGo")
				run(2.4)
			end
			put(a, 0)
			put(b, 0)
			put(a, 0)
			expect(#state(h).tower.rows).toBe(3)
			for _, c in { a, b } do
				local bodies = Phone.parts(c).tower.bodies
				expect(#bodies).toBe(3)
				for index = 2, 3 do
					expect(bodies[index].high > bodies[index - 1].high + 2).toBe(true)
				end
			end
			-- Who walks away takes the balloon home.
			press(a, "Stack")
			run(0.4)
			stand(a, Vector3.new(0, 0, -30))
			run(2.5)
			expect(Phone.parts(a).tower.mine).toBe(nil)
			expect(Phone.button(a, "LetGo")).toBe(nil)
			h:Call(players[3], "Together.Stack", { line = "budling", x = 100 })
			expect(state(h).tower.state).toBe("fell")
			run(Config.TOWER_FELL + 4)
			for _, c in { a, b } do
				local tower = Phone.parts(c).tower
				expect(#tower.bodies + #tower.leaving).toBe(0)
				expect(c:Problems()).toEqual({})
			end
		end)

		it("play bubble tag by running into each other", function()
			local h, players, a, b, run = two()
			stand(a, Vector3.new(0, 0, 0))
			stand(b, Vector3.new(30, 0, 0))
			run(0.6)
			press(a, "BubbleTag")
			run(0.5)
			expect(a:HasText("Who plays along?")).toBe(true)
			press(b, "BubbleTag")
			run(1.5)
			local it = state(h).tag.it
			local has, other = a, b
			if it == players[2].UserId then
				has, other = b, a
			end
			expect(has:HasText("The bubble is yours. Touch somebody!")).toBe(true)
			local human = has.character:FindFirstChildOfClass("Humanoid")
			expect(human.WalkSpeed > 22).toBe(true)
			has.character:PivotTo(other.character:GetPivot() * CFrame.new(3, 0, 0))
			run(1)
			expect(state(h).tag.it ~= it).toBe(true)
			expect(human.WalkSpeed).toBe(22)
			expect(other:HasText("The bubble is yours. Touch somebody!")).toBe(true)
			has.character:PivotTo(other.character:GetPivot() * CFrame.new(40, 0, 0))
			run(Config.TAG_LASTS, 1 / 15)
			expect(a:HasText("Who plays along?")).toBe(false)
			run(2.5)
			expect(state(h).tag.round).toBe(1)
			expect(a:HasText("The next bubble comes soon!")).toBe(true)
			-- Whoever goes home has stopped playing.
			a.character:PivotTo(CFrame.new(-260, 3, 0))
			run(1.5)
			expect(state(h).tag.players["u" .. players[1].UserId]).toBe(nil)
			expect(b:HasText("Who plays along?")).toBe(true)
			press(b, "BubbleTag")
			run(1)
			expect(state(h).tag).toBe(false)
			for _, c in { a, b } do
				expect(c.world.workspace:FindFirstChild("Together"):FindFirstChild("TagBubble")).toBe(nil)
				expect(c.character:FindFirstChildOfClass("Humanoid").WalkSpeed).toBe(22)
				expect(c:Problems()).toEqual({})
			end
		end)
	end)
end
