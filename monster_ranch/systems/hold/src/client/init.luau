--[[
	Hold, client: it sits in my hands. My finger is answered in the same frame (Lap, shared/Touch); the server hears once how it
	was, and once what becomes of its Big. Cues: shared/Contract.luau.

	  Lap      the picture: two hands, the little one, the lens      Choice   hearts, and the two pictures

	API
	  Hold:Now() -> row | nil         what sits in my hands (session.now)
	  	  Hold:Lap() -> Lap | nil         what one sees of it
	  Hold:Go()                       the ribbon: it hops off early, no hard feelings
	  Hold:Treat(food, id) -> ok, { love } | why      a snack for a friend of mine (the bowl in the album)
	Pad: A holds, the left stick moves the hand, B is the ribbon. Keys: Space holds, the arrows move it, Backspace is the ribbon.
	Choosing: left and right as everywhere.

]]

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Systems.Hold.Config)
local Touch = require(ReplicatedStorage.Systems.Hold.Touch)
local Room = require(ReplicatedStorage.Systems.Ring.Room)
local Side = require(ReplicatedStorage.Systems.Ring.Side)
local Choice = require(script.Choice)
local Lap = require(script.Lap)

local DEEP = -60 -- so far down she stands in a hollow under a Hill
local NEAR = 14 -- studs before the lens
local BESIDE = CFrame.new(-4.4, 0, 1.6) -- of the lens: there she stands herself. Her curls are wide: behind the lens it would look out of them

local Hold = {
	Name = "Hold",
	Dependencies = { "Big" },
	OptionalDependencies = { "Mount", "Land", "Wild", "Hud", "Ring", "Bag" },
}

local ctx: any
local now: any = nil -- the row
local lap: any, choice: any = nil, nil
local held: any = nil -- the finger on the glass that is mine
local unglass: (() -> ())? = nil -- closes it
local finger = { down = false, x = 0, y = 0 }
local stick = { x = 0, y = 0, on = false } -- from a pad or keys, on its body
local over: number? = nil -- seconds until the picture closes
local leaving: any = nil -- the room of the last picture, while the plants hop home
local door: (() -> ())? = nil -- the ribbon goes
local soon = 0 -- seconds until the hands are asked for again: they are made while one bows to her and while they fight
local asked = false -- an answer of the server is on its way

function Hold:Now(): any
	return now
end

function Hold:Lap(): any
	return lap
end

function Hold:Treat(food: string, id: string): (boolean, any)
	return ctx.Net:Request("Treat", { food = food, id = id })
end

-- ─── The finger ──────────────────────────────────────────────────────────────────────

local function at(one: any): (number, number)
	local inset = GuiService:GetGuiInset()
	return one.At.X + inset.X, one.At.Y + inset.Y
end

-- Letters for the chat are no hand on its belly.
local function writes(): boolean
	return UserInputService:GetFocusedTextBox() ~= nil
end

local function down(input: any, taken: boolean?)
	if input.KeyCode == Enum.KeyCode.Space and (taken or writes()) then
		return
	elseif
		lap
		and lap.phase == "play"
		and (input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA)
	then
		stick.on = true
	end
end

local function moved(input: any)
	if input.KeyCode == Enum.KeyCode.Thumbstick1 then
		stick.px, stick.py = input.Position.X, input.Position.Y
	end
end

-- While it is played the whole screen is one glass over everything: also where the stick of the game would be.
local function glass(on: boolean)
	if on == (unglass ~= nil) then
		return
	elseif unglass then
		unglass()
		unglass, held, finger.down = nil, nil, false
		return
	end
	unglass = ctx.UI.Glass({
		Down = function(one)
			if not held then
				held, finger.down = one, true
				finger.x, finger.y = at(one)
			end
		end,
		Move = function(one)
			if one == held then
				finger.x, finger.y = at(one)
			end
		end,
		Up = function(one)
			if one == held then
				held, finger.down = nil, false
			end
		end,
	})
end

local function up(input: any)
	if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
		stick.on = false
	end
end

-- Pad and keys move a finger of their own over its body.
local function other(dt: number): any
	local x, y = stick.px or 0, stick.py or 0
	local typed = writes()
	for key, way in
		{
			[Enum.KeyCode.Left] = { -1, 0 },
			[Enum.KeyCode.Right] = { 1, 0 },
			[Enum.KeyCode.Up] = { 0, 1 },
			[Enum.KeyCode.Down] = { 0, -1 },
		}
	do
		if not typed and UserInputService:IsKeyDown(key) then
			x += way[1]
			y += way[2]
		end
	end
	stick.x += (math.clamp(x, -1, 1) * 1.1 - stick.x) * (1 - math.exp(-dt * 14))
	stick.y += (math.clamp(y, -1, 1) * 1.1 - stick.y) * (1 - math.exp(-dt * 14))
	if not stick.on then
		return nil
	end
	local place = lap.base * Vector3.new(stick.x, Lap.MIDDLE.Y + stick.y, Lap.MIDDLE.Z)
	local point = Workspace.CurrentCamera:WorldToViewportPoint(place)
	return { down = true, x = point.X, y = point.Y }
end

-- ─── From the fight to the good-bye ──────────────────────────────────────────────────

local function wild(): (any, any)
	local Wild = ctx:Get("Wild")
	local key = now and now.key
	return Wild, if Wild and key then key else nil
end

-- Which way she looks: to where it stood, so that it hops home into the same picture.
local function place(): any
	local Mount = ctx:Get("Mount")
	local figure = ctx.Player.Character
	local cframe = if Mount then Mount:Place() elseif figure then figure:GetPivot() else CFrame.new()
	local here, look = cframe.Position, cframe.LookVector
	local Wild, key = wild()
	local there = key and Wild.At and Wild:At(key)
	if there then
		local way = there.Position - here
		if Vector3.new(way.X, 0, way.Z).Magnitude > 6 then
			look = way
		end
	end
	-- The land's own height is that of the Hill above when she is in a hollow, and not that of a roof or a table she stands on.
	local y = if here.Y < DEEP then here.Y else nil
	local solids = Mount and Mount.Solids and Mount:Solids()
	if not y and solids then
		local on = solids:Floor(here.X, here.Z, here.Y + 1, 0)
		if on and on > Room.floor(ctx:Get("Land"), here.X, here.Z) + 0.5 then
			y = on
		end
	end
	return {
		x = here.X,
		z = here.Z,
		y = y,

		yaw = Side.turned(math.atan2(-look.X, -look.Z), Side.light()), -- its face, not its shadow
		there = there and there.Position,
	}
end

local function close(joined: any)
	glass(false)
	lap:Destroy(0.5)
	leaving = lap.room
	choice:Destroy()
	lap, choice, now, over, held, asked = nil, nil, nil, nil, nil, false
	finger.down, stick.on = false, false
	local Hud, Mount = ctx:Get("Hud"), ctx:Get("Mount")
	if door then
		door()
		door = nil
	end
	if Hud then
		Hud:Quiet("hold", false)
	end

	if Mount then
		if Mount.Veil then
			Mount:Veil("hold", nil)
		end
		Mount:Stand(nil)
		Mount:Give("hold")
	end
	local Wild = ctx:Get("Wild")
	if Wild and Wild.Veil then
		Wild:Veil("hold", nil)
	end

	ctx.Stage.Band:RingHold(false)
	ctx.Cue:Publish("Over", joined or false)
end

-- What the server says: hearts, whether that was all, and who came along.
local function said(result: any, back: boolean)
	if not lap then
		return
	end
	choice:Hearts(result.hearts)
	if not result.over then
		return
	end
	choice:Done()
	local joined = result.joined and true or false
	Hold._joined = result.joined
	choice:Ends(joined)
	if now.sure then
		over = lap:Stay()
	elseif back then
		local spot = Hold._spot
		local ahead = lap.base * Vector3.new(4, 0, ({ -12, -20, -44, -120 })[now.size + 1])
		over = lap:Back(spot or ahead, now.size, joined)
	else
		over = lap:Keep(joined)
	end
end

local function request(action: string, args: any, back: boolean, fn: ((any) -> ())?, no: (() -> ())?)
	if asked then
		return
	end
	asked = true
	local mine = lap
	task.spawn(function()
		local ok, result = ctx.Net:Request(action, args)
		asked = false
		if lap ~= mine then
			return
		elseif ok then
			if fn then
				fn(result)
			end
			said(result, back)
		elseif not (ctx.Store:Get("session.Hold.now")) then
			over = over or 0
		elseif no then
			no()
		end
	end)
end

-- Under a sky of candy every treat is its favourite: then the one she has most of.
local function sweet(): boolean
	local Land, mine = ctx:Get("Land"), ctx.Player.Character
	if not Land or not Land.WeatherAt or not mine then
		return false
	end
	local at = mine:GetPivot().Position
	return Land:WeatherAt(at.X, at.Z) == "candy"
end

local function treat(): string?
	local food = Config.favourite(now.line)
	local basket = ctx.Store:Get("profile.Bag.treat") or {}
	local left = (ctx.Store:Get("session.Hold.now") or now).left
	if not now.first or now.fed or left <= 0 then
		return nil
	elseif (basket[food] or 0) > 0 then
		return food
	end
	local best: string? = nil
	if sweet() then
		for id, n in basket do
			local most = if best then basket[best] else 0
			if n > most or n == most and best and id < best then
				best = id
			end
		end
	end
	return best
end

local function ask()
	if lap and not over then
		choice:Ask(if now.hearts < now.need then treat() else nil)
		choice:Wants()
	end
end

-- The game is over. A word that got lost, or came too early, is said again: she does not sit there and wait.
local function full()
	local mine = lap
	if asked then -- "give it back" is still on its way, and may be refused: then this one is said
		task.delay(0.8, function()
			if lap == mine and not over then
				full()
			end
		end)
		return
	end
	request("Done", { share = Touch.share(lap.touch) }, false, function(result)
		now.hearts = result.hearts
		if not result.over then
			task.delay(0.9, ask)
		end
	end, function()
		if (ctx.Store:Get("session.Hold.now") or {}).done then
			ask() -- it had arrived after all
		else
			task.delay(0.8, function()
				if lap == mine then
					full()
				end
			end)
		end
	end)
end

-- Before its game is over: it hops down and waves; one she has won stays all the same. The first friend of all has no ribbon.
function Hold:Go()
	if lap and not over and not now.own then
		request("Give", { back = false }, false)
	end
end

local function begin(row: any)
	now = table.clone(row)
	local where = place()
	Hold._spot, Hold._joined = where.there, false
	local Hud, Mount = ctx:Get("Hud"), ctx:Get("Mount")
	if Hud then
		Hud:Quiet("hold", true)
		door = if now.own
			then nil
			else Hud:Door(function()
				Hold:Go()
			end)
	end

	if Mount then
		Mount:Take("hold")
	end
	if leaving then
		leaving:Destroy()
		leaving = nil
	end
	lap = Lap.new(ctx, now, where)
	local Wild, key = wild()
	if Wild and Wild.Veil then -- it sits in her hands: nothing of it stands in the meadow, not even the rough shape from afar
		Wild:Veil("hold", function(row)
			return row.key == key
				or lap ~= nil and lap:Passes(Vector3.new(row.x, lap.base.Y, row.z), row.studs)
		end)
	end
	if Mount then
		Mount:Stand(lap.ground * BESIDE) -- on her own feet: she is there when the lens goes back
		if Mount.Veil then -- nobody else stands between her eyes and her hands
			local base = lap.base
			Mount:Veil("hold", function(_, where: Vector3)
				local p = base:PointToObjectSpace(where)
				return p.Z < 5 and p.Z > -NEAR and math.abs(p.X) < 4 - p.Z * 0.7
					or lap ~= nil and lap:Passes(where, 8)
			end)
		end
	end

	lap.Full = full
	lap.Heart = function(at: Vector3, n: number)
		choice:Fly(at, n)
	end
	choice = Choice.new(ctx, now, {
		Give = function(back: boolean)
			request("Give", { back = back }, back)
		end,
		Treat = function(food: string)
			request("Treat", { food = food }, false, function(result)
				now.fed, now.hearts = true, result.hearts
				lap:Fed(food)
				choice:Done()
				if not result.over then
					task.delay(1, ask)
				end
			end)
		end,
	})
	ctx.Stage.Band:RingHold(true)
	ctx.Cue:Publish("Taken", now)
end

-- The fight is shown to its end first: the last star, the pop, the lights.
local function step(dt: number)
	local row = ctx.Store:Get("session.Hold.now")
	if not lap then
		if leaving and not leaving:Step(dt) then
			leaving = nil
		end
		local Ring = ctx:Get("Ring")
		local fight = Ring and Ring:Fight()
		if row and not fight then
			begin(row)
		elseif fight or Ring and Ring.Bows and Ring:Bows() then
			soon -= dt
			if soon <= 0 then
				soon = 1
				Lap.Soon(ctx)
			end
		end
		return
	end
	local Wild, key = wild()
	local body = key and Wild:Body(key)
	if body then
		body:Place(CFrame.new(0, -9000, 0))
	end
	glass(lap.phase == "play" and not over)
	lap:Step(dt * ctx.Stage.Time(), if finger.down then finger else other(dt))
	choice:Step(dt)
	if lap.phase == "play" then
		choice:Fill(if now.first then lap.touch.full else 0)
	end
	if over then
		over -= dt
		if over <= 0 then
			close(Hold._joined)
		end
	elseif not row and not asked then
		close(false) -- the server has ended it
	end
end

-- It has beaten her three times today: when the fight is over it comes and is nice to her.
local function comfort(told)
	local Ring, Wild = ctx:Get("Ring"), ctx:Get("Wild")
	for _ = 1, 40 do
		if not (Ring and Ring:Show()) then
			break
		end
		task.wait(0.2)
	end
	task.wait(0.6)
	local body = Wild and told.key and Wild:Body(told.key)
	local mine = ctx.Player.Character
	local at = if body then body.place.Position else mine and mine:GetPivot().Position
	if not at then
		return
	end
	local stage = ctx.Stage
	if body then
		body:Act("cheer", 1.2)
	end
	local tall = if body then body.height or 2 else 2
	stage.Fx:Burst("hearts", at + Vector3.new(0, tall, 0), { size = math.max(1, tall / 6) })
	stage.Sound:Play("heart", { at = at })
	stage.Sound:Voice(told.line, "happy", { at = at })
end

function Hold.Init(context)
	ctx = context
	ctx.Net:On("Comfort", function(told)
		task.spawn(comfort, told)
	end)
end

function Hold.Start()
	ctx.Bin:Add(UserInputService.InputBegan:Connect(down))
	ctx.Bin:Add(UserInputService.InputChanged:Connect(moved))
	ctx.Bin:Add(UserInputService.InputEnded:Connect(up))
	ctx.Bin:Add(
		UserInputService.GamepadDisconnected:Connect(
			function() -- nobody says any more that the stick has gone back
				stick.px, stick.py, stick.on = 0, 0, false
			end
		)
	)
	ctx:OnStep(step, { name = "Hold" })
end

return Hold
