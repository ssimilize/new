--[[
	Lab of lane body, client: plays set moves, so that two films of the same thing can be laid beside each other, and says what the
	body does.   workspace:SetAttribute("Lab", "sizes kitten 2") on the client in Play, or in Edit before it: one after the other
	(a number is a new order with the same names). LabState says "ready", the name, or "done"; LabReport how long the frames
	of each play were; LabBad the first number that was none.

	A play is a list of { second, word, ... }:
	  go x z        the thumb: a way in the world, or `go "turn" radians a second` in a circle        stop
	  jump seconds  size n     thing key size      put x z yaw       eye yaw pitch      tap x y (share of the screen)
]]
local Players = game:GetService("Players")
local Where = require(game:GetService("ReplicatedStorage").Systems.Lab.Where)

local Lab = { Name = "Lab", Dependencies = { "Big", "Mount", "Land" } }

local PLAYS: { [string]: { { any } } } = {
	-- all four, one after the other, on the same line
	sizes = {
		{ 0, "size", 0 },
		{ 0, "put", 110, 100, -1.57 },
		{ 0.6, "go", 1, 0 },
		{ 2, "size", 1 },
		{ 4, "jump", 0.3 },
		{ 5, "size", 2 },
		{ 7.4, "size", 3 },
		{ 11, "go", -1, 0 },
		{ 14, "size", 0 },
		{ 16, "stop" },
		{ 17, "end" },
	},
	kitten = {
		{ 0, "size", 0 },
		{ 0, "put", 140, 70, -1.57 },
		{ 0.6, "go", 1, 0 },
		{ 1.2, "jump", 0.3 },
		{ 1.8, "go", 0.5, -1 },
		{ 2.4, "go", 1, 0.6 },
		{ 3, "jump", 0.1 },
		{ 3.4, "go", -0.2, 1 },
		{ 4.2, "jump", 0.3 },
		{ 4.8, "go", "turn", 3 },
		{ 7, "stop" },
		{ 8, "end" },
	},
	horse = {
		{ 0, "size", 1 },
		{ 0, "put", 60, 128, -1.57 },
		{ 0.6, "go", 1, 0 },
		{ 2.2, "jump", 0.3 },
		{ 3.6, "go", 0, -1 },
		{ 5, "go", -1, -0.3 },
		{ 6, "jump", 0.4 },
		{ 7, "go", "turn", 1.6 },
		{ 10, "size", 0 },
		{ 11.4, "stop" },
		{ 12.4, "end" },
	},
	house = {
		{ 0, "size", 2 },
		{ 0, "put", 90, 70, -1.57 },
		{ 0.8, "go", 1, 0 },
		{ 3, "jump", 0.4 },
		{ 5, "go", 0.3, 1 },
		{ 6.5, "stop" },
		{ 7.5, "end" },
	},
	hill = {
		{ 0, "size", 3 },
		{ 0, "put", -60, 90, -1.57 },
		{ 1, "go", 1, 0 },
		{ 5, "jump", 0.5 },
		{ 8, "go", 0, -1 },
		{ 11, "stop" },
		{ 12, "end" },
	},
	-- changing as a move
	moves = {
		{ 0, "size", 0 },
		{ 0, "put", 128, 60, -1.57 },
		{ 0.6, "go", 1, 0 },
		{ 1.1, "jump", 0.4 },
		{ 1.45, "size", 2 },
		{ 1.6, "stop" },
		{ 3, "size", 1 },
		{ 3.2, "go", 1, 0.2 },
		{ 4.4, "size", 0 },
		{ 6, "size", 3 },
		{ 7.6, "jump", 0.6 },
		{ 8.4, "size", 0 },
		{ 12, "end" },
	},
	-- the laws: into the bath, and then what it is good for
	ink = {
		{ 0, "size", 1 },
		{ 0, "put", 100, 172, 0 },
		{ 1.2, "jump", 0.4 },
		{ 1.4, "go", 1, 0 },
		{ 5, "stop" },
		{ 6, "end" },
	},
	jelly = {
		{ 0, "size", 1 },
		{ 0, "put", 145, 172, 3.14 },
		{ 1.2, "go", 0, 1 },
		{ 1.4, "jump", 6 },
		{ 2.6, "stop" },
		{ 7, "end" },
	},
	clay = {
		{ 0, "size", 1 },
		{ 0, "put", 198, 172, 0 },
		{ 0.8, "go", -1, 0 },
		{ 1.3, "go", 0.35, -1 },
		{ 4, "stop" },
		{ 5, "end" },
	},
	plush = {
		{ 0, "size", 1 },
		{ 0, "put", 240, 172, 0 },
		{ 1, "go", 0.3, -1 },
		{ 5, "stop" },
		{ 6, "end" },
	},
	foil = {
		{ 0, "size", 3 },
		{ 0, "put", 280, 172, 0 },
		{ 1, "jump", 0.6 },
		{ 1.7, "size", 0 },
		{ 1.9, "jump", 8 },
		{ 2, "go", 0, -1 },
		{ 8, "stop" },
		{ 9, "end" },
	},
	paint = {
		{ 0, "size", 1 },
		{ 0, "put", 100, 217, 0 },
		{ 1, "go", "turn", 1.4 },
		{ 9, "stop" },
		{ 10, "end" },
	},
	film = {
		{ 0, "size", 1 },
		{ 0, "put", 145, 217, 0 },
		{ 1, "go", 1, 0 },
		{ 5, "jump", 0.2 },
		{ 5.5, "jump", 0.1 },
		{ 6.5, "stop" },
		{ 8, "end" },
	},
	fluff = {
		{ 0, "size", 1 },
		{ 0, "put", 190, 217, 0 },
		{ 1, "go", 0.4, -1 },
		{ 3, "go", "turn", 1.6 },
		{ 5, "stop" },
		{ 6, "end" },
	},
	moon = {
		{ 0, "size", 1 },
		{ 0, "put", 235, 217, 0 },
		{ 1, "jump", 1 },
		{ 1.2, "go", -1, 0 },
		{ 5, "stop" },
		{ 6, "end" },
	},
	-- a mushroom, a bale and a cottage, with the lights
	things = {
		{ 0, "size", 0 },
		{ 0, "put", 152, 76, 0.5 },
		{ 0, "eye", 0.5, 0 },
		{ 1, "thing", "near", 1 },
		{ 2, "thing", "near", 1 },
		{ 3.4, "thing", "near", -1 },
		{ 4.4, "thing", "near", -1 },
		{ 5.6, "thing", "near", 1 },
		{ 8, "end" },
	},
}

local ctx: any
local play: any, at, began, index = nil, 0, 0, 1
local way: any = nil
local jump = 0
local near: any = nil
local line: { string } = {} -- plays still to come
local frames, longest, sum = 0, 0, 0

local function follow()
	local name = table.remove(line, 1)
	if name then
		frames, longest, sum, at = 0, 0, 0, 0
		play, began, index = PLAYS[name], os.clock(), 1
		workspace:SetAttribute("LabState", name)
	else
		workspace:SetAttribute("LabState", "done")
	end
end

local function human(): any
	local char = Players.LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function free(on: boolean)
	local ok, module = pcall(function()
		return (require :: any)(Players.LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 3))
	end)
	if ok and module then
		local controls = module:GetControls()
		if on then
			controls:Enable()
		else
			controls:Disable()
		end
	end
end

local DO = {
	go = function(row)
		way = row
	end,
	stop = function()
		way = nil
	end,
	jump = function(row)
		jump = at + row[3]
	end,
	size = function(row)
		ctx:Get("Big"):Tap(row[3])
	end,
	put = function(row)
		task.spawn(function()
			ctx.Net:Request("Go", { x = row[3] + Where.x, z = row[4] + Where.z, r = row[5] })
		end)
	end,
	eye = function(row)
		local eye = ctx:Get("Mount"):Eye()
		eye.yaw, eye.pitch, eye.idle = row[3], row[4], 0
	end,
	thing = function(row)
		local Mount, Big = ctx:Get("Mount"), ctx:Get("Big")
		if row[3] == "near" and not near then
			local place, best = Mount:Place().Position, math.huge
			for _, thing in Big:Near(place.X, place.Z, 40) do
				local far = (thing.at - place).Magnitude
				if far < best then
					near, best = thing, far
				end
			end
		end
		if near then
			Big:Wish(near.key, math.clamp(Big:Size(near.key, near.natural) + row[4], 0, 3), near.natural)
		end
	end,
	["end"] = function()
		play, way, near = nil, nil, nil
		local told = workspace:GetAttribute("LabReport") or ""
		workspace:SetAttribute(
			"LabReport",
			string.format(
				"%s%s: %d frames, %.1f ms, longest %.0f\n",
				told,
				workspace:GetAttribute("LabState"),
				frames,
				sum / math.max(frames, 1) * 1000,
				longest * 1000
			)
		)
		if #line == 0 then
			free(true)
		end
		follow()
	end,
}

function Lab.Init(context)
	ctx = context
end

function Lab.Start()
	ctx.Store:WhenReady(function()
		local function read()
			table.clear(line)
			for name in string.gmatch(workspace:GetAttribute("Lab") or "", "%a+") do
				if PLAYS[name] then
					table.insert(line, name)
				end
			end
			if #line > 0 then
				free(false)
				near, way = nil, nil
				follow()
			end
		end
		workspace:GetAttributeChangedSignal("Lab"):Connect(read)
		-- No hero in this place: the account's own avatar would stand on the monster.
		local char = Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()
		local function hide(part: any)
			if part:IsA("BasePart") or part:IsA("Decal") then
				part.LocalTransparencyModifier = 1
				part.Transparency = 1
			end
		end
		for _, part in char:GetDescendants() do
			hide(part)
		end
		char.DescendantAdded:Connect(hide)
		-- A number that is none makes a body vanish for good: say which one came first.
		local bad = false
		ctx:OnStep(function()
			local body = ctx:Get("Mount"):Body()
			local critter = body and body.critter
			if bad or not critter then
				return
			end
			local b = critter.body
			local list = {
				place = critter.place.X
					+ critter.place.Y
					+ critter.place.LookVector.X
					+ critter.place.UpVector.X,
				pitch = body.pitch,
				roll = body.roll,
				speed = critter.speed,
				turn = critter.turn,
				gait = critter.gait,
				phase = b.phase,
				run = b.run,
				k = b.k,
				height = critter.height,
				part = critter.count > 0 and critter.locals[1].X or 0,
			}
			local found = {}
			for name, value in list do
				if value ~= value or math.abs(value) > 1e7 then
					table.insert(found, name .. " = " .. tostring(value))
				end
			end
			if #found > 0 then
				bad = true
				workspace:SetAttribute(
					"LabBad",
					string.format(
						"%.2f s of %s: %s",
						at,
						tostring(workspace:GetAttribute("LabState")),
						table.concat(found, ", ")
					)
				)
			end
		end, { name = "Lab.Numbers" })
		-- before Mount reads the thumb
		game:GetService("RunService")
			:BindToRenderStep("LabThumb", Enum.RenderPriority.Input.Value + 5, function(dt)
				frames, longest, sum = frames + 1, math.max(longest, dt), sum + dt
				local body = human()
				if not play or not body then
					return
				end
				at = os.clock() - began
				while play and play[index] and play[index][1] <= at do
					local row = play[index]
					index += 1
					DO[row[2]](row)
				end
				local dir = Vector3.zero
				if way and way[3] == "turn" then
					dir = Vector3.new(math.cos(at * way[4]), 0, math.sin(at * way[4]))
				elseif way then
					dir = Vector3.new(way[3], 0, way[4])
				end
				body:Move(if dir.Magnitude > 1 then dir.Unit else dir, false)
				body.Jump = at < jump
			end)
		workspace:SetAttribute("LabState", "ready")
		if workspace:GetAttribute("Lab") then
			task.wait(workspace:GetAttribute("LabWait") or 4) -- the land grows around her first
			read()
		end
	end)
end

return Lab
