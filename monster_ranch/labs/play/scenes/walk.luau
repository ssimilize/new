--# selene: allow(mixed_table)
--[[
	Day 1 of the system walk (design/wild/home/TOGETHER.md 3, lane hills): 300 pieces of decor stand on one frame that walks, somebody runs about
	on it, at the weakest quality. One client. What does it cost to carry them? The goal is under 4 ms on the weakest phone; if not, he only
	falls asleep here and wakes there.

	  1 empty            2 the ranch stands still          3 it walks: 8 sectors, each welded to one anchored root, one BulkMoveTo
	  4 the four far sectors only every second picture     5 the small third has gone inside         6 every part by itself, no welds
	`carry` is what our own lines need, with one read of a welded part behind them: the engine has to have moved it by then.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local PIECES, SECTORS = 300, 8
local WIDE, LONG = 104, 150
local WORLDS = { toon = true, plush = true, jelly = true }

-- 15 across and 20 along; sectors 2 across and 4 along.
local function build(Kit: any, ready: boolean?)
	local Decor = require(ReplicatedStorage.Content.Decor) :: any
	local Rig = require(ReplicatedStorage.Systems.Decor.Rig) :: any
	local ids, names = {}, {}
	for _, row in Decor.List do
		if WORLDS[row.world] then
			table.insert(ids, row.id)
			for _, name in Rig.Names(row.id) do
				table.insert(names, name)
			end
		end
	end
	if ready then
		Kit:Ready(names, 60)
	end
	local folder = Instance.new("Folder")
	folder.Name = "WalkLab"
	folder.Parent = workspace
	local deck: any = { folder = folder, sectors = {}, parts = 0, pieces = 0 }
	for i = 1, SECTORS do
		local mid = CFrame.new(((i - 1) % 2 - 0.5) * WIDE / 2, 0, ((i - 1) // 2 - 1.5) * LONG / 4)
		local root = Instance.new("Part")
		root.Name, root.Size, root.Transparency = "Sector" .. i, Vector3.one, 1
		root.Anchored, root.CanCollide, root.CanQuery, root.CanTouch = true, false, false, false
		root.CFrame, root.Parent = mid, folder
		deck.sectors[i] = { root = root, rest = mid, small = {}, parts = {} }
	end
	local floor = Instance.new("Part")
	floor.Name, floor.Size, floor.Color = "Back", Vector3.new(WIDE, 4, LONG), Color3.fromRGB(120, 200, 90)
	floor.Anchored, floor.CanCollide, floor.CFrame, floor.Parent = true, false, CFrame.new(0, -2, 0), folder
	deck.floor = floor
	for n = 0, PIECES - 1 do
		local across, along = n % 15, n // 15
		local at = CFrame.new((across - 7) * WIDE / 15, 0, (along - 9.5) * LONG / 20)
			* CFrame.Angles(0, n * 2.4, 0)
		local sector = deck.sectors[(if across < 7 then 1 else 2) + along // 5 * 2]
		local scale = if n % 3 == 0 then 0.5 else 0.9
		local put = Rig.Put(Kit, ids[n % #ids + 1], at, { parent = folder, scale = scale })
		deck.pieces += 1
		for _, thing in put do
			local list = thing:GetDescendants()
			table.insert(list, thing)
			for _, part in list do
				if part:IsA("BasePart") then
					deck.parts += 1
					part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, true
					local weld = Instance.new("WeldConstraint")
					weld.Part0, weld.Part1, weld.Parent = sector.root, part, part
					part.Anchored = false
					local one = { part = part, rest = part.CFrame, weld = weld }
					table.insert(sector.parts, one)
					if n % 3 == 0 then
						table.insert(sector.small, part)
					end
				end
			end
		end
		if n % 6 == 0 then
			task.wait()
		end
	end
	return deck
end

return {
	seconds = 180, -- the pieces may need a minute until they are here
	Build = build,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local core = Players.LocalPlayer.PlayerScripts.Core
		local Critters = require(core.Critters) :: any
		local Kit = (require(core.World) :: any).Kit
		local Play = require(ReplicatedStorage.PlayLab.Play)
		stage.call("pref", { name = "Auto", value = false })
		stage.call("pref", { name = "Quality", value = 1 })
		local character = Players.LocalPlayer.Character :: Model
		local mid = character:GetPivot().Position + Vector3.new(0, 70, 0)

		local deck, rider
		local mode, frame, picture, angle = "still", CFrame.new(mid), 0, 0
		local carry, carried = 0, 0
		local parts, rests, goals = {}, {}, {}
		local walk = RunService.PreRender:Connect(function(dt)
			if not deck then
				return
			end
			picture += 1
			if mode ~= "still" then
				angle += 12 / 120 * dt -- 12 studs a second on a circle of 120
			end
			local t = os.clock()
			frame = CFrame.new(mid)
				* CFrame.Angles(0, angle, 0)
				* CFrame.new(120, math.sin(t * 2.6) * 0.6, 0)
				* CFrame.Angles(0, 0, math.rad(2) * math.sin(t * 1.3))
			-- Somebody runs round on it, 20 studs a second, and jumps.
			local run = t * 20 / 40
			local place =
				Vector3.new(math.sin(run) * 40, math.max(0, math.sin(t * 5)) * 5, math.cos(run) * 40)
			if mode ~= "still" or picture < 3 then
				local began = os.clock()
				if mode == "loose" then
					for i, rest in rests do
						goals[i] = frame * rest
					end
					workspace:BulkMoveTo(parts, goals, Enum.BulkMoveMode.FireCFrameChanged)
				else
					local roots, to = {}, {}
					for i, sector in deck.sectors do
						local far = math.abs(sector.rest.Z - place.Z) > LONG / 4
						if mode ~= "half" or not far or (picture + i) % 2 == 0 then
							table.insert(roots, sector.root)
							table.insert(to, frame * sector.rest)
						end
					end
					workspace:BulkMoveTo(roots, to, Enum.BulkMoveMode.FireCFrameChanged)
					for _, sector in deck.sectors do
						local _ = sector.parts[#sector.parts].part.CFrame
					end
				end
				deck.floor.CFrame = frame * CFrame.new(0, -2, 0)
				carry += os.clock() - began
				carried += 1
			end
			local ahead = Vector3.new(math.cos(run), 0, -math.sin(run))
			rider:Place(frame * CFrame.lookAt(place, place + ahead))
			local eye = frame * (place - ahead * 22 + Vector3.new(0, 12, 0))
			workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
			workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, frame * (place + Vector3.new(0, 3, 0)))
		end)

		local function look(name: string)
			workspace:SetAttribute("PlayStep", name)
			task.wait(4)
			carry, carried = 0, 0
			local stop = Play.Frames()
			local cpu, gpu, beat, physics, draws, triangles, n = 0, 0, 0, 0, 0, 0, 0
			local till = os.clock() + 9
			while os.clock() < till do
				task.wait(0.25)
				pcall(function()
					local s = Stats :: any
					cpu += s.RenderCPUFrameTime
					gpu += s.RenderGPUFrameTime
					beat += s.HeartbeatTimeMs
					physics += s.PhysicsStepTimeMs
					draws += s.SceneDrawcallCount
					triangles += s.SceneTriangleCount
					n += 1
				end)
			end
			n = math.max(n, 1)
			local frames, memory = stop(), Play.Memory()
			stage.note(
				name,
				string.format(
					"carry %.2f ms; %.0f fps, median %.1f ms, 95 %% %.1f, worst %.0f; cpu %.2f ms, gpu %.2f ms, heartbeat %.2f ms, physics %.2f ms; draws %.0f, triangles %.0f k; whole %.0f MB",
					carry / math.max(carried, 1) * 1000,
					frames.fps,
					frames.ms or 0,
					frames.p95 or 0,
					frames.worst or 0,
					cpu / n * 1000,
					gpu / n * 1000,
					beat / n,
					physics / n,
					draws / n,
					triangles / n / 1000,
					memory.total
				)
			)
		end

		look("1 empty")
		rider = Critters.New({ line = "mossbun", form = 2, size = 8, own = true })
		deck = build(Kit, true)
		stage.note("deck", string.format("%d pieces, %d parts, %d sectors", deck.pieces, deck.parts, SECTORS))
		look("2 stands still")
		mode = "walk"
		look("3 walks")
		mode = "half"
		look("4 far sectors every second picture")
		mode = "walk"
		for _, sector in deck.sectors do
			for _, part in sector.small do
				part:Destroy()
			end
			for i = #sector.parts, 1, -1 do
				if not sector.parts[i].part.Parent then
					table.remove(sector.parts, i)
				end
			end
		end
		look("5 the small third inside")
		for _, sector in deck.sectors do
			for _, one in sector.parts do
				one.part.Anchored = true
				one.weld:Destroy()
				table.insert(parts, one.part)
				table.insert(rests, one.rest)
			end
		end
		mode = "loose"
		look("6 every part by itself")
		walk:Disconnect()
		rider:Destroy()
		deck.folder:Destroy()
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end,
}
