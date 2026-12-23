-- What the snapshot tool sees (scripts/lib/scene_dump, scene_live) and the parts of the mock engine made for it.
local fs = require("@lune/fs")

local Dump = require("../../scripts/lib/scene_dump")
local Live = require("../../scripts/lib/scene_live")
local RobloxMock = require("../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- An empty world: g its globals, make(class, props, parent), shot() what is on the screen, run(seconds).
	local function world()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		local g = c.globals
		local live = Live.new(c.world, RobloxMock.records)
		local dump = Dump.new(c.world, RobloxMock.records, live)
		local function make(class: string, props, parent)
			local thing = g.Instance.new(class)
			for key, value in props do
				thing[key] = value
			end
			thing.Parent = parent
			return thing
		end
		local function run(seconds: number)
			for _ = 1, math.round(seconds * 60) do
				c:Advance(1 / 60, 1 / 60)
				live:Step(1 / 60)
			end
		end
		return g, make, function()
			return dump:Shot()
		end, run, c, dump
	end

	local function near(a: number, b: number, room: number?)
		if math.abs(a - b) > (room or 1e-3) then
			error(string.format("expected %f to be near %f", a, b), 2)
		end
	end

	describe("Scene: the world", function()
		it("lists parts as they look, and leaves out what cannot be seen", function()
			local g, make, shot = world()
			local before = #shot().parts
			local ball = make("Part", {
				Shape = g.Enum.PartType.Ball,
				Size = g.Vector3.new(2, 2, 2),
				Color = g.Color3.new(1, 0, 0),
				Material = g.Enum.Material.Neon,
				CFrame = g.CFrame.new(1, 2, 3),
			}, g.workspace)
			make("Part", { Transparency = 1 }, g.workspace)
			make("Part", {}, nil)
			local parts = shot().parts
			expect(#parts).toBe(before + 1)
			local part = parts[#parts]
			expect(part.k).toBe("ball")
			expect(part.m).toBe("Neon")
			expect({ part.cf[1], part.cf[2], part.cf[3] }).toEqual({ 1, 2, 3 })
			expect(part.c).toEqual({ 1, 0, 0 })
			ball:Destroy()
			expect(#shot().parts).toBe(before)
		end)

		it("keeps the triangles and colours of a mesh made at run time", function()
			local g, _, shot, _, _, dump = world()
			local assets = g.game:GetService("AssetService")
			local mesh = assets:CreateEditableMesh()
			local a = mesh:AddVertex(g.Vector3.new(0, 0, 0))
			local b = mesh:AddVertex(g.Vector3.new(2, 0, 0))
			local c = mesh:AddVertex(g.Vector3.new(0, 4, 0))
			local face = mesh:AddTriangle(a, b, c)
			local red = mesh:AddColor(g.Color3.new(1, 0, 0), 1)
			mesh:SetFaceColors(face, { red, red, red })
			local part = assets:CreateMeshPartAsync(g.Content.fromObject(mesh))
			part.Parent = g.workspace
			local copy = part:Clone()
			copy.Parent = g.workspace
			local parts = shot().parts
			local one, two = parts[#parts - 1], parts[#parts]
			expect(one.k).toBe("mesh")
			expect(one.mesh.i).toBe(two.mesh.i) -- written once
			local files, blob = dump:Finish()
			local made = files.meshes[one.mesh.i + 1]
			expect(made.n).toBe(3)
			expect(made.max[2] - made.min[2]).toBe(4)
			expect(buffer.readu8(blob, made.c)).toBe(255)
			expect(buffer.readu8(blob, made.c + 1)).toBe(0)
		end)

		it("moves what hangs on a moving part: welds, attachments, bones", function()
			local g, make, shot = world()
			local base = make("Part", { Anchored = true, CFrame = g.CFrame.new(0, 5, 0) }, g.workspace)
			local arm = make("Part", { CFrame = g.CFrame.new(3, 5, 0) }, g.workspace)
			make("WeldConstraint", { Part0 = base, Part1 = arm }, base)
			local tip = make("Attachment", { Position = g.Vector3.new(0, 1, 0) }, arm)
			local bone = make("Bone", { CFrame = g.CFrame.new(0, 2, 0) }, base)
			bone.Transform = g.CFrame.new(0, 1, 0)
			base.CFrame = g.CFrame.new(0, 5, 0) * g.CFrame.Angles(0, math.pi / 2, 0)
			near(arm.Position.Z, -3)
			near(tip.WorldPosition.Y, 6)
			near(bone.TransformedWorldCFrame.Position.Y, 8)
			expect(#shot().parts > 2).toBe(true)
		end)

		it("shows a Highlight only on what it marks", function()
			local g, make, shot = world()
			local model = make("Model", {}, g.workspace)
			make("Part", {}, model)
			make("Part", {}, model)
			make("Part", {}, g.workspace)
			make("Highlight", { DepthMode = g.Enum.HighlightDepthMode.Occluded }, model)
			local marks = shot().highlights
			expect(#marks).toBe(1)
			expect(#marks[1].parts).toBe(2)
			expect(marks[1].top == true).toBe(false)
		end)
	end)

	describe("Scene: things that move by themselves", function()
		it("bursts, flies, slows down and dies", function()
			local g, make, shot, run = world()
			local emitter = make("ParticleEmitter", {
				Enabled = false,
				Lifetime = g.NumberRange.new(1),
				Speed = g.NumberRange.new(10),
				SpreadAngle = g.Vector2.new(0, 0),
				EmissionDirection = g.Enum.NormalId.Top,
			}, make("Attachment", {}, g.workspace.Ground))
			run(0.1)
			expect(#shot().emitters).toBe(0)
			emitter:Emit(7)
			run(0.5)
			local list = shot().emitters[1].ps
			expect(#list).toBe(7)
			near(list[1][2] - emitter.Parent.WorldPosition.Y, 5, 0.4)
			run(0.7)
			expect(#shot().emitters).toBe(0)
		end)

		it("emits at its Rate while it is on", function()
			local g, make, shot, run = world()
			local emitter =
				make("ParticleEmitter", { Rate = 20, Lifetime = g.NumberRange.new(1) }, g.workspace.Ground)
			run(3)
			near(#shot().emitters[1].ps, 20, 2)
			emitter.Enabled = false
			run(1.1)
			expect(#shot().emitters).toBe(0)
		end)

		it("draws a trail as long as its Lifetime", function()
			local g, make, shot, run = world()
			local part = make("Part", { Anchored = true }, g.workspace)
			make("Trail", {
				Lifetime = 0.5,
				Attachment0 = make("Attachment", { Position = g.Vector3.yAxis }, part),
				Attachment1 = make("Attachment", {}, part),
			}, part)
			for step = 1, 60 do
				part.CFrame = g.CFrame.new(step / 6, 0, 0) -- 10 studs a second
				run(1 / 60)
			end
			local points = shot().trails[1].pts
			near(math.abs(points[1][1][1] - points[#points][1][1]), 5, 0.6)
		end)

		it("plays tweens on the clock of the world", function()
			local g, make, _, run = world()
			local part = make("Part", { Anchored = true }, g.workspace)
			local tween = g.game
				:GetService("TweenService")
				:Create(part, g.TweenInfo.new(1, g.Enum.EasingStyle.Linear), { Transparency = 1 })
			tween:Play()
			run(0.5)
			near(part.Transparency, 0.5, 0.05)
			run(0.6)
			expect(part.Transparency).toBe(1)
		end)
	end)

	describe("Scene: the interface", function()
		it("works out sizes, layouts and scales like the engine", function()
			local g, make, shot, _, c = world()
			local gui = make("ScreenGui", { IgnoreGuiInset = true }, c.playerGui)
			local box = make("Frame", {
				Size = g.UDim2.new(0.5, 0, 0, 100),
				AnchorPoint = g.Vector2.new(0.5, 0),
				Position = g.UDim2.fromScale(0.5, 0),
			}, gui)
			make("UIPadding", { PaddingLeft = g.UDim.new(0, 10) }, box)
			make(
				"UIListLayout",
				{ FillDirection = g.Enum.FillDirection.Horizontal, Padding = g.UDim.new(0, 5) },
				box
			)
			local first = make("Frame", { Size = g.UDim2.fromOffset(20, 20) }, box)
			local second = make("Frame", { Size = g.UDim2.fromOffset(20, 20) }, box)
			local wide = gui.AbsoluteSize.X
			expect(box.AbsoluteSize.X).toBe(wide / 2)
			expect(first.AbsolutePosition.X).toBe(wide / 4 + 10)
			expect(second.AbsolutePosition.X).toBe(wide / 4 + 35)
			make("UIScale", { Scale = 2 }, box)
			expect(box.AbsoluteSize.Y).toBe(200)
			expect(second.AbsoluteSize.X).toBe(40)
			local layer = shot().gui[1]
			expect(#layer.kids[1].kids).toBe(2)
			gui.Enabled = false
			expect(#shot().gui).toBe(0)
		end)

		it("breaks and measures text with the widths of the real fonts", function()
			local g, make, shot, _, c = world()
			local gui = make("ScreenGui", {}, c.playerGui)
			local label = make("TextLabel", {
				Size = g.UDim2.fromOffset(90, 80),
				Text = "Many words here",
				TextSize = 20,
				TextWrapped = true,
				FontFace = g.Font.fromEnum(g.Enum.Font.FredokaOne),
			}, gui)
			expect(#shot().gui[1].kids[1].text.lines > 1).toBe(true)
			local tall = label.TextBounds.Y
			label.TextWrapped = false
			expect(#shot().gui[1].kids[1].text.lines).toBe(1)
			expect(label.TextBounds.Y < tall).toBe(true)
			expect(label.TextBounds.X > 90).toBe(true)
		end)
	end)

	describe("Scene: the self-test scenes", function()
		it("are all there and are written for the helper", function()
			local found = 0
			for _, file in fs.readDir(t.Root .. "/core/tests/scenes") do
				if string.match(file, "^selftest_.*%.luau$") then
					found += 1
					local source = fs.readFile(t.Root .. "/core/tests/scenes/" .. file)
					expect(string.find(source, "s:Shot(", 1, true) ~= nil).toBe(true)
				end
			end
			expect(found >= 6).toBe(true)
		end)
	end)
end
