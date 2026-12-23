-- Flight, the phone: whoever else is in the air, and avatars of both rigs as flyers.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local phone = require("./Phone")(t)
	local start = phone.start

	-- A character with the joints of R6 (Motor6D) or R15 (Motor6D or AnimationConstraint).
	local function avatar(c, rig: string)
		local New, V, C = c.Instance.new, t.Roblox.Vector3.new, t.Roblox.CFrame.new
		local model = New("Model")
		local parts = {}
		local function part(name, size, at)
			local one = New("Part")
			one.Name, one.Size, one.CFrame = name, size, C(at)
			one.Parent = model
			parts[name] = one
		end
		local function joint(name, a, b, at)
			local p0, p1 = parts[a], parts[b]
			local world = C(at)
			if rig == "constraint" and name ~= "Root" then
				local from, to = New("Attachment"), New("Attachment")
				from.CFrame, to.CFrame = p0.CFrame:Inverse() * world, p1.CFrame:Inverse() * world
				from.Parent, to.Parent = p0, p1
				local one = New("AnimationConstraint")
				one.Name, one.Attachment0, one.Attachment1 = name, from, to
				one.Parent = p1
			else
				local one = New("Motor6D")
				one.Name, one.Part0, one.Part1 = name, p0, p1
				one.C0, one.C1 = p0.CFrame:Inverse() * world, p1.CFrame:Inverse() * world
				one.Parent = p1
			end
		end
		part("HumanoidRootPart", V(2, 2, 1), V(0, 3, 0))
		if rig == "R6" then
			part("Torso", V(2, 2, 1), V(0, 3, 0))
			part("Head", V(1, 1, 1), V(0, 4.5, 0))
			joint("RootJoint", "HumanoidRootPart", "Torso", V(0, 3, 0))
			joint("Neck", "Torso", "Head", V(0, 4, 0))
			for side, x in { Left = -1, Right = 1 } do
				part(side .. " Arm", V(1, 2, 1), V(1.5 * x, 3, 0))
				part(side .. " Leg", V(1, 2, 1), V(0.5 * x, 1, 0))
				joint(side .. " Shoulder", "Torso", side .. " Arm", V(1 * x, 3.5, 0))
				joint(side .. " Hip", "Torso", side .. " Leg", V(0.5 * x, 2, 0))
			end
		else
			part("LowerTorso", V(2, 0.4, 1), V(0, 2.2, 0))
			part("UpperTorso", V(2, 1.6, 1), V(0, 3.2, 0))
			part("Head", V(1.2, 1.2, 1.2), V(0, 4.6, 0))
			joint("Root", "HumanoidRootPart", "LowerTorso", V(0, 2.2, 0))
			joint("Waist", "LowerTorso", "UpperTorso", V(0, 2.4, 0))
			joint("Neck", "UpperTorso", "Head", V(0, 4, 0))
			for side, x in { Left = -1, Right = 1 } do
				part(side .. "UpperArm", V(1, 1.2, 1), V(1.5 * x, 3.4, 0))
				part(side .. "LowerArm", V(1, 1.1, 1), V(1.5 * x, 2.5, 0))
				part(side .. "Hand", V(1, 0.3, 1), V(1.5 * x, 1.8, 0))
				part(side .. "UpperLeg", V(1, 1.2, 1), V(0.5 * x, 1.5, 0))
				part(side .. "LowerLeg", V(1, 1.2, 1), V(0.5 * x, 0.7, 0))
				part(side .. "Foot", V(1, 0.3, 1), V(0.5 * x, 0.15, 0))
				joint(side .. "Shoulder", "UpperTorso", side .. "UpperArm", V(1 * x, 3.8, 0))
				joint(side .. "Elbow", side .. "UpperArm", side .. "LowerArm", V(1.5 * x, 2.9, 0))
				joint(side .. "Wrist", side .. "LowerArm", side .. "Hand", V(1.5 * x, 1.95, 0))
				joint(side .. "Hip", "LowerTorso", side .. "UpperLeg", V(0.5 * x, 2, 0))
				joint(side .. "Knee", side .. "UpperLeg", side .. "LowerLeg", V(0.5 * x, 1.1, 0))
				joint(side .. "Ankle", side .. "LowerLeg", side .. "Foot", V(0.5 * x, 0.3, 0))
			end
		end
		-- Hair in the three ways Roblox holds it, and one that hangs on nothing but the name of its place.
		local place = New("Attachment")
		place.Name, place.CFrame, place.Parent = "HatAttachment", t.Roblox.CFrame.new(0, 0.6, 0), parts.Head
		for number, how in { "Weld", "WeldConstraint", "RigidConstraint", "none" } do
			local hat, handle, mine = New("Accessory"), New("Part"), New("Attachment")
			hat.Name = how
			handle.Name, handle.Size = how .. "Hair", V(1, 0.4, 1)
			handle.CFrame = parts.Head.CFrame * t.Roblox.CFrame.new(0, 0.8, 0)
			handle.Parent = hat
			mine.Name, mine.CFrame, mine.Parent = "HatAttachment", t.Roblox.CFrame.new(0, -0.2, 0), handle
			hat.Parent = model
			if number <= 2 then
				local weld = New(how)
				weld.Name, weld.Part0, weld.Part1 = "AccessoryWeld", handle, parts.Head
				if how == "Weld" then
					weld.C0, weld.C1 = mine.CFrame, place.CFrame
				end
				weld.Parent = handle
			elseif number == 3 then
				local rigid = New(how)
				rigid.Attachment0, rigid.Attachment1, rigid.Parent = mine, place, handle
			end
		end
		local humanoid = New("Humanoid")
		humanoid.Parent = model
		model.Parent = c.world.workspace
		return model, parts
	end

	describe("Flight client, others", function()
		it("an avatar of either rig keeps its shape and is posed joint by joint", function()
			for _, rig in { "R6", "R15", "constraint" } do
				local _, _, c, flight = start()
				local model = avatar(c, rig)
				c.world:Run(function()
					local flyer = flight._flyer(model)
					expect({ rig, flyer.Doll.Own }).toEqual({ rig, true })
					expect({ rig, #flyer.Doll.Parts >= 6 }).toEqual({ rig, true })
					flyer:Pose("stand")
					local spot = t.Roblox.CFrame.new(100, 50, 20)
					local function lay(seconds)
						for _ = 1, seconds * 30 do
							flyer:Pass(1 / 30)
							flyer:Wind(t.Roblox.Vector3.new(0, -1, 0), 0, 0)
							flyer:Place(spot)
						end
						local all = {}
						for index, part in flyer.Doll.Parts do
							all[part.Name] = flyer.Doll.CFrames[index].Position
						end
						for _, how in { "Weld", "WeldConstraint", "RigidConstraint", "none" } do
							local hair = all[how .. "Hair"]
							expect({ rig, how, hair ~= nil }).toEqual({ rig, how, true })
							local far = (hair - all.Head).Magnitude
							expect({ rig, how, math.abs(far - 0.8) < 0.02 }).toEqual({ rig, how, true })
						end
						return all
					end
					local stand = lay(1)
					expect({ rig, (stand.Head - spot.Position).Magnitude > 3 }).toEqual({ rig, true })
					expect({ rig, (stand.Head - spot.Position).Magnitude < 6 }).toEqual({ rig, true })
					flyer:Pose("cheer")
					local cheer = lay(1)
					local hand = if rig == "R6" then "Left Arm" else "LeftHand"
					expect({ rig, cheer[hand].Y > stand[hand].Y + 0.4 }).toEqual({ rig, true })
					flyer:Destroy()
				end)
				expect({ rig, c:Problems() }).toEqual({ rig, {} })
			end
		end)

		it("another player flies: a flyer with a ribbon around the tower, and gone again", function()
			local h, _, c, _ = start()
			local other = h:Join()
			h:System("Pets"):Welcome(other, "staticat")
			c:Advance(0.5)
			local folder = c.world.workspace.Flight
			local before = #folder:GetDescendants()
			assert(
				h:System("Flight")
					:Fly(other, { by = "jump", base = 180, jumpers = { "staticat" }, crew = {} })
			)
			local function pass(seconds) -- the server's state is sent along once a second
				for _ = 1, seconds do
					h.kernel.State:FlushAll()
					c:Advance(1, 1 / 20)
				end
			end
			pass(1)
			expect(#folder:GetDescendants() > before).toBe(true)
			local head = folder:FindFirstChildWhichIsA("BasePart", true)
			local first = head.Position
			pass(2)
			expect(head.Position.Y > first.Y + 40).toBe(true)
			pass(65) -- nobody holds the other phone: the server lands the flight
			expect(#folder:GetDescendants()).toBe(before)
			expect(c:Problems()).toEqual({})
		end)
	end)
end
