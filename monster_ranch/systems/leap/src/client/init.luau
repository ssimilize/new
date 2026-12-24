--[[
	Leap, client: the seesaws at the seams, the one prompt beside them, and the flight. The flight itself: Flight.luau; its course: Rules.

	  Leap:Flying() -> flight | nil
	  Leap:Go(seesaw)              what the prompt does; seesaw = a row of Leap:Boards()
	  Leap:Boards() -> { { x, y, z, seam, to, land } }
	Cues  Leapt (flight), Landed ({ to, stars })
	A tap, the space bar or A: now! before the throw, a trick in the air. Steering is walking to the left and right.

	Mount draws both bodies where Mount:Carry says. The landing is told half a second early, so that the server has put her there
	when the hands are free again; she runs on at the speed of her size.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local BigRows = require(ReplicatedStorage.Content.Big)
local Lands = require(ReplicatedStorage.Content.Lands)
local Rules = require(ReplicatedStorage.Systems.Leap.Rules)
local Board = require(script.Board)
local Flight = require(script.Flight)

local Leap = { Name = "Leap", Dependencies = { "Big", "Mount", "Land", "Hud" } }

local NEAR, SHOWN = 34, 620 -- studs: the prompt; where a seesaw stands

local ctx: any
local boards: { any }? = nil
local standing: { [any]: any } = {} -- [seesaw row] = { board, remove }
local leap: any = nil
local own = 0

function Leap:Flying(): any
	return leap and leap.flight
end

function Leap:Boards(): { any }
	if not boards then
		local Land, list = ctx:Get("Land"), {}
		for _, row in Lands.List do
			for _, spot in Land:Spots(row.id, "seesaw") do
				table.insert(list, {
					x = spot.x,
					y = Land:Height(spot.x, spot.z),
					z = spot.z,
					seam = spot.seam,
					to = spot.to,
					land = row.id,
				})
			end
		end
		boards = list
	end
	return boards :: { any }
end

-- The end of the monster looks at where it will throw.
local function base(row: any): CFrame
	local dx, dz = Rules.way(row.land, row.to)
	return CFrame.lookAlong(Vector3.new(row.x, row.y, row.z), Vector3.new(-dz, 0, dx))
end

local function host(): any
	local Mount = ctx:Get("Mount")
	local carry = { hero = nil :: any, pose = "ready", body = nil :: any, studs = 2, speed = nil :: number? }
	local one = {}
	function one.Player(_, cframe, pose)
		carry.hero, carry.pose = cframe, pose
		Mount:Carry(carry)
	end
	function one.Pet(_, cframe, studs, speed)
		carry.body, carry.studs, carry.speed = cframe, studs, speed
		local pet = Mount:Body()
		if pet and speed then
			pet:Drive(speed, 0)
		end
	end
	function one.Who()
		return Mount:Body()
	end
	function one.Seat()
		local pet = Mount:Body()
		return pet and pet:Local(if Mount:Size() == 3 then "head" else "back")
	end
	function one.Act(_, name, options)
		local pet = Mount:Body()
		if not pet then
			return
		end
		if name == "jump" and carry.body then -- she starts there and jumps by herself: nobody places her on the way
			pet:Resize(carry.studs, 0)
			pet:Place(carry.body)
			carry.body = nil
		end
		pet:Do(name, options)
	end
	return one
end

local function steer(): number
	local character = ctx.Player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	return if human and leap and leap.right then human.MoveDirection:Dot(leap.right) * 1.2 else 0
end

local function aim(row: any): string?
	-- Where the camera looks, seen from the way over the seam.
	local ahead = -base(row).RightVector
	local look = Workspace.CurrentCamera.CFrame.LookVector
	local side = look:Dot(Vector3.new(-ahead.Z, 0, ahead.X))
	return if side > 0.35 then "right" elseif side < -0.35 then "left" else nil
end

function Leap:Go(row: any)
	local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	local stand = standing[row]
	if leap or not stand or Mount:Busy() then
		return
	end
	own += 1
	local size, seed, way = Mount:Size(), own * 131 + math.floor(ctx:Now()) % 9973, aim(row)
	local ground = {
		Height = function(x, z)
			return Land:Height(x, z)
		end,
		free = function(x, z)
			return Rules.free(Land, x, z)
		end,
	}
	Mount:Take("leap")
	local told = false
	local function land(flight, stars)
		if not told and flight.id ~= 0 then
			told = true
			task.spawn(function()
				-- A line whose delay jumps may tell it a moment too early: then once more, and once more.
				for _ = 1, 3 do
					if ctx.Net:Request("Land", { flight = flight.id, stars = math.min(stars, 60) }) then
						return
					end
					task.wait(1.1)
				end
			end)
		end
	end
	local mine
	mine = Flight.new(
		{
			stage = ctx.Stage,
			kit = ctx.World.Kit,
			ground = ground,
			steer = steer,
			host = host(),
		},
		stand.board,
		{
			size = size,
			studs = BigRows.SIZES[size + 1].studs,
			speed = BigRows.SIZES[size + 1].speed,
			plan = function(off)
				return Rules.flight({
					seesaw = row,
					size = size,
					off = off,
					aim = way,
					seed = seed,
					ground = ground,
				})
			end,
			thrown = function(flight, off)
				ctx.Cue:Publish("Leapt", flight)
				task.spawn(function()
					local ok, answer = ctx.Net:Request("Jump", { seam = row.seam, off = off, aim = way })
					if leap ~= mine then -- the answer took longer than the flight
						if ok then
							land(answer.flight, mine.stars)
						end
					elseif ok then
						mine:Goal(answer.flight)
					else -- the server knows better: back beside the seesaw, softly
						mine:Stop()
						leap = nil
						Mount:Give("leap")
					end
				end)
			end,
			soon = land,
			done = function(flight, stars)
				ctx.Cue:Publish("Landed", { to = flight.land, stars = stars })
				Mount:Give("leap")
				land(flight, stars)
			end,
		}
	)
	leap = mine
end

local function look()
	local at = ctx:Get("Mount"):Place().Position
	for _, row in Leap:Boards() do
		local far = math.sqrt((row.x - at.X) ^ 2 + (row.z - at.Z) ^ 2)
		local stand = standing[row]
		if far < SHOWN and not stand then
			local board = Board.new(ctx.World.Kit, base(row))
			standing[row] = {
				board = board,
				remove = ctx:Get("Hud"):Offer("leap." .. row.land .. "." .. row.to, {
					icon = "feather",
					x = row.x,
					z = row.z,
					reach = NEAR,
					order = 40,
					fn = function()
						Leap:Go(row)
					end,
				}),
			}
		elseif stand and far > SHOWN * 1.2 and not (leap and leap.board == stand.board) then
			stand.remove()
			stand.board:Destroy()
			standing[row] = nil
		elseif stand and far < 90 and not leap then
			stand.board:Size(BigRows.SIZES[ctx:Get("Mount"):Size() + 1].studs)
		end
	end
end

function Leap.Init(context)
	ctx = context
end

-- On the side of the glass that does not hold the stick (as Mount's Eye has it).
local function lookside(input: any): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and input.Position.X > camera.ViewportSize.X * 0.42
end

function Leap.Start()
	ctx.Store:WhenReady(function()
		ctx:OnStep(look, { name = "Boards", hz = 2 })
		ctx:OnStep(function(dt)
			local time = dt * ctx.Stage.Time()
			for _, stand in standing do
				if not (leap and leap.board == stand.board) then
					stand.board:Step(time)
				end
			end
			if leap and not leap:Step(time) then
				leap = nil
			end
		end, { name = "Flight" })
		ctx.Bin:Add(UserInputService.JumpRequest:Connect(function()
			if leap then
				leap:Tap()
			end
		end))
		ctx.Bin:Add(UserInputService.InputBegan:Connect(function(input)
			if
				leap
				and (
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
						and (leap.phase == "jump" or lookside(input)) -- in the air the left thumb steers
				)
			then
				leap:Tap()
			end
		end))
	end)
end

return Leap
