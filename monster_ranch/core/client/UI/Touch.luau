--[[
	Touch: fingers on the world. Two ways, both work with finger, mouse, pad and keys.

	A thing of the world: over it lies an invisible button that moves along and is never smaller than a thumb. So a
	touch on it never turns the camera, the nearest thing wins, and nobody casts a ray.

		local stop = UI.Touch({
			At = pet part,             a part, attachment, model or function -> Vector3: the middle of it
			Size = 3,                  studs across, or a function
			Do = fn,                   a short touch
			Hold = fn(on),             held for 0.25 s: true, and false when it ends, wherever the finger is by then
			Stroke = fn(count),        the finger rubs over it: called every 40 px
			Press = fn(on),            the finger came down or left, in the same frame: lean in, squash
			On = Live or function,     false: cannot be touched now
			Order = 0,                 a higher one lies over nearer things (a bubble over its pet)
			Far = 150,                 studs from the camera
			Near = 14,                 studs from the player; closest of these belongs to X on a pad and E on a keyboard, but
			                           not while the HUD shows only something else (Hud:Only without its Name)
			Icon = "bowl",             shown beside that key; without it there is no hint
			Name = "Pet_staticat",     of the button, for specs
		})

	Only in the HUD mode `ranch`; other modes with Modes = { "show" }.

	The whole screen, under the HUD and over the things of the world: a drum, a stick, "tap anywhere".

		local stop = UI.Glass({
			Down = fn(finger), Move = fn(finger), Up = fn(finger),
			Keys = { "Space", "ButtonA" },   these are fingers too: finger.Key is their name
		})
		finger = { Start = Vector2, At = Vector2, Moved = Vector2 in thumb pixels, Seconds = since it came down, Key }

	Several fingers at once are several `finger` tables. The newest glass takes everything. Both end with the scope. What a finger
	holds also ends when the window loses the focus or its pad is unplugged; who reads a stick by herself listens to
	UserInputService.GamepadDisconnected and sets it to zero.
]]

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Live = require(game:GetService("ReplicatedStorage").Packages.Live)

local Env = require(script.Parent.Env)
local Hud = require(script.Parent.Hud)
local Label = require(script.Parent.Label)
local Make = require(script.Parent.Make)
local Sticker = require(script.Parent.Sticker)

local Touch = {}

local THUMB = 44 -- pixels of a 568x320 phone, like everything in the kit
local HOLD = 0.25
local STILL = 14 -- a finger that moved less is still a tap
local RUB = 40
local REST = 0.15 -- seconds between looks at what is out of sight
local AFAR, TURNS = 60, 4 -- what is further away (studs) follows the picture every fourth frame only

local things: { [any]: any } = {}
local fingers: { [any]: any } = {} -- by InputObject, or by the name of a key
local glasses: { any } = {}
local layer: any = nil
local hint: any = nil
local target: any = nil -- what X or E would do now

local function scale(): number
	local camera = Workspace.CurrentCamera
	return Hud.scale(if camera then camera.ViewportSize else Vector2.new(568, 320))
end

local function middle(at: any): Vector3?
	if type(at) == "function" then
		return at()
	elseif typeof(at) == "Vector3" then
		return at
	elseif not at.Parent then
		return nil
	elseif at:IsA("Model") then
		local box = at:GetBoundingBox()
		return box.Position
	elseif at:IsA("Attachment") then
		return at.WorldPosition
	end
	return at.Position
end

local function widthOf(thing: any): number
	local size = thing.Size
	if type(size) == "function" then
		return size()
	elseif size then
		return size
	end
	local at = thing.At
	if typeof(at) == "Instance" then
		local box = if at:IsA("Model") then at:GetExtentsSize() elseif at:IsA("BasePart") then at.Size else nil
		if box then
			return math.max(box.X, box.Y, box.Z)
		end
	end
	return 3
end

-- ─── A press on a thing ─────────────────────────────────────────────────────────────

local function call(thing: any, name: string, ...: any)
	local fn = thing[name]
	if fn then
		Env.Origin = { gui = thing.button, at = os.clock() }
		task.spawn(fn, ...)
	end
end

local function press(thing: any, key: any, at: Vector2)
	if thing.pressed then
		return
	end
	thing.pressed = { key = key, start = at, last = at, path = 0, strokes = 0, clock = 0 }
	thing.long = false
	fingers[key] = thing
	call(thing, "Press", true)
end

local function moved(thing: any, at: Vector2)
	local now = thing.pressed
	now.path += (at - now.last).Magnitude / scale()
	now.last = at
	if thing.Stroke and not now.holding and now.path >= STILL then
		thing.long = true
		now.rubs = true
		local count = math.floor(now.path / RUB)
		if count > now.strokes then
			now.strokes = count
			call(thing, "Stroke", count)
		end
	end
end

local function release(thing: any)
	local now = thing.pressed
	if not now then
		return
	end
	thing.pressed = nil
	fingers[now.key] = nil
	if now.holding then
		call(thing, "Hold", false)
	end
	call(thing, "Press", false)
end

-- ─── Things ─────────────────────────────────────────────────────────────────────────

local function usable(thing: any): boolean
	return table.find(thing.Modes, Env.peek(Hud.Now)) ~= nil and (thing.On == nil or thing.On() == true)
end

function Touch.Thing(thing: any): () -> ()
	assert(type(thing) == "table" and thing.At ~= nil, "UI.Touch needs At")
	thing = table.clone(thing)
	thing.Modes = thing.Modes or { "ranch" }
	thing.Order = thing.Order or 0
	thing.rest = 0
	thing.skip, thing.seen = 0, nil :: Vector3?
	Live.Untrack(function()
		thing.button = Make("TextButton", {
			Name = thing.Name or "Thing",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Selectable = false,
			Visible = false,
			Parent = layer,
			On = {
				InputBegan = function(input: InputObject)
					local kind = input.UserInputType
					if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
						press(thing, input, Vector2.new(input.Position.X, input.Position.Y))
					end
				end,
				Activated = function()
					release(thing)
					-- What was held or rubbed is no tap.
					if not thing.long then
						call(thing, "Do")
					end
					thing.long = false
				end,
			},
		})
		return nil
	end)
	things[thing] = true
	local function stop()
		if things[thing] then
			release(thing)
			things[thing] = nil
			thing.button:Destroy()
			if target == thing then
				target = nil
			end
		end
	end
	if Live.IsOwned() then
		Live.Cleanup(stop)
	end
	return stop
end

local function show(camera: Camera, thing: any, dt: number): Vector3?
	thing.rest -= dt
	if not thing.button.Visible then
		if thing.rest > 0 then
			return nil
		end
	elseif thing.skip > 0 and not thing.pressed then
		thing.skip -= 1
		return thing.seen
	end
	thing.rest = REST
	if not usable(thing) then
		thing.button.Visible = false
		return nil
	end
	local at = middle(thing.At)
	if not at then
		thing.button.Visible = false
		return nil
	end
	local point, seen = camera:WorldToViewportPoint(at)
	local depth = point.Z
	if depth <= 0.5 or depth > (thing.Far or 150) then
		thing.button.Visible = false
		return at
	end
	local view = camera.ViewportSize
	local studs = widthOf(thing)
	local pixels = studs * view.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2) / depth
	-- The first frames have a screen of one pixel.
	local least = THUMB * scale()
	pixels = math.clamp(pixels, least, math.max(least, view.Y * 0.8))
	if
		not seen
		and (
			math.abs(point.X - view.X / 2) > (view.X + pixels) / 2
			or math.abs(point.Y - view.Y / 2) > (view.Y + pixels) / 2
		)
	then
		thing.button.Visible = false
		return at
	end
	thing.seen = at
	thing.skip = if depth > AFAR then TURNS - 1 else 0
	thing.button.Visible = true
	thing.button.Position = UDim2.fromOffset(point.X, point.Y)
	thing.button.Size = UDim2.fromOffset(pixels, pixels)
	thing.button.ZIndex = math.clamp(math.floor(2000 + thing.Order * 1000 - depth * 4), 1, 20000)
	return at
end

-- What a pad or a key would touch: the closest thing the player stands at.
local function choose(places: { [any]: Vector3 })
	local character = Env.Player and Env.Player.Character
	local root = character and character.PrimaryPart
	local best, bestAway = nil, math.huge
	if root and (Env.peek(Env.Pad) or UserInputService.KeyboardEnabled) then
		for thing, at in places do
			local away = (at - root.Position).Magnitude - widthOf(thing) / 2 - thing.Order
			if thing == target then
				away -= 1.5 -- it does not flicker between two
			end
			if away < bestAway and away <= (thing.Near or 14) and Hud.Wants(thing.button.Name) then
				best, bestAway = thing, away
			end
		end
	end
	target = best
end

function Touch.step(dt: number)
	local camera = Workspace.CurrentCamera
	if not camera or not layer then
		return
	end
	local places = {}
	for thing in things do
		local at = show(camera, thing, dt)
		if at and thing.button.Visible then
			places[thing] = at
		end
		local now = thing.pressed
		if now then
			now.clock += dt
			if thing.Hold and not now.holding and not now.rubs and now.clock >= HOLD then
				now.holding = true
				thing.long = true
				call(thing, "Hold", true)
			end
		end
	end
	if not (target and target.pressed) then
		choose(places)
	end
	hint(target, target and places[target], camera)
	for _, finger in fingers do
		if finger.glass then
			finger.Seconds += dt
		end
	end
end

-- The key and what it would do, on a small tag over the thing.
local function buildHint(): any
	local thing = Live.Value(nil :: any)
	local size = Live.Value(1)
	local tag = Make("Frame", {
		Name = "Hint",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(92, 50),
		Visible = function()
			return thing() ~= nil
		end,
		ZIndex = 21000,
		Parent = layer,
		Children = {
			Make("UIScale", { Scale = size }),
			function()
				local now = thing()
				if not now then
					return nil
				end
				return (
					Sticker({
						Kind = "dark",
						Shape = "tag",
						Size = UDim2.fromScale(1, 1),
						Children = {
							Label.Text({
								Text = function()
									return if Env.Pad() then "X" else Touch.Letter(Enum.KeyCode.E)
								end,
								Raw = true,
								Style = "title",
								On = "dark",
								Position = UDim2.fromOffset(12, 2),
								Size = UDim2.fromOffset(26, 42),
								Wrap = false,
							}),
							Label.Icon(
								now.Icon,
								{ Size = 36, Position = UDim2.fromOffset(44, 5), ZIndex = 3 }
							),
						},
					})
				)
			end,
		},
	})
	return function(now: any, at: Vector3?, camera: Camera)
		if now and not now.Icon then
			now = nil
		end
		if Env.peek(thing) ~= now then
			thing(now)
		end
		if now and at then
			local point = camera:WorldToViewportPoint(at + Vector3.new(0, widthOf(now) * 0.6, 0))
			size(scale())
			-- Never so high that it lies on the counter in the middle of the top edge.
			tag.Position = UDim2.fromOffset(point.X, math.max(point.Y - 6, 108 * scale()))
		end
	end
end

-- ─── The whole screen ───────────────────────────────────────────────────────────────

local function put(glass: any, key: any, at: Vector2, name: string?)
	local finger = { Start = at, At = at, Moved = Vector2.zero, Seconds = 0, Key = name, glass = glass }
	fingers[key] = finger
	if glass.Down then
		glass.Down(finger)
	end
end

local function lift(key: any, finger: any)
	fingers[key] = nil
	if finger.glass.Up then
		finger.glass.Up(finger)
	end
end

function Touch.Glass(glass: any): () -> ()
	glass = table.clone(glass)
	Live.Untrack(function()
		glass.button = Make("TextButton", {
			Name = "Glass",
			Size = UDim2.fromScale(1, 1),
			Selectable = false,
			ZIndex = 30000 + #glasses,
			Parent = layer,
			On = {
				InputBegan = function(input: InputObject)
					local kind = input.UserInputType
					if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
						put(glass, input, Vector2.new(input.Position.X, input.Position.Y))
					end
				end,
			},
		})
		return nil
	end)
	table.insert(glasses, glass)
	local function stop()
		local index = table.find(glasses, glass)
		if index then
			table.remove(glasses, index)
			for key, finger in table.clone(fingers) do
				if finger.glass == glass then
					lift(key, finger)
				end
			end
			glass.button:Destroy()
		end
	end
	if Live.IsOwned() then
		Live.Cleanup(stop)
	end
	return stop
end

-- ─── What the devices say ───────────────────────────────────────────────────────────

local keepers: { [string]: { () -> boolean } } = {}

-- Somebody else answers this key ("E", "ButtonX") as long as busy() is true: a prompt that is shown, a power that is ready.
function Touch.Keep(name: string, busy: () -> boolean): () -> ()
	local list = keepers[name] or {}
	keepers[name] = list
	table.insert(list, busy)
	return function()
		local index = table.find(list, busy)
		if index then
			table.remove(list, index)
		end
	end
end

-- What stands on the key of this place on the keyboard of this player: on a French one the letter differs.
function Touch.Letter(key: Enum.KeyCode): string
	local ok, text = pcall(function()
		return UserInputService:GetStringForKeyCode(key)
	end)
	return if ok and type(text) == "string" and text ~= "" then string.upper(text) else key.Name
end

local function heard(input: InputObject, used: boolean)
	local name = input.KeyCode.Name
	if name == "Unknown" or UserInputService:GetFocusedTextBox() then
		return
	end
	local glass = glasses[#glasses]
	if glass then
		if glass.Keys and table.find(glass.Keys, name) and not fingers[name] then
			put(glass, name, Vector2.zero, name)
		end
	elseif not used and (name == "ButtonX" or name == "E") and target then
		for _, busy in keepers[name] or {} do
			if busy() then
				return -- one press, one thing
			end
		end
		press(target, name, Vector2.zero)
	end
end

local function changed(input: InputObject)
	local mouse = input.UserInputType == Enum.UserInputType.MouseMovement
	if not mouse and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end
	local at = Vector2.new(input.Position.X, input.Position.Y)
	for key, finger in fingers do
		local mine = key == input
			or (mouse and typeof(key) == "Instance" and key.UserInputType == Enum.UserInputType.MouseButton1)
		if mine then
			if finger.glass then
				finger.At = at
				finger.Moved = (at - finger.Start) / scale()
				if finger.glass.Move then
					finger.glass.Move(finger)
				end
			else
				moved(finger, at)
			end
		end
	end
end

local function ended(input: InputObject)
	local mouse = input.UserInputType == Enum.UserInputType.MouseButton1
	for key, finger in table.clone(fingers) do
		local mine = key == input
			or key == input.KeyCode.Name
			or (mouse and typeof(key) == "Instance" and key.UserInputType == Enum.UserInputType.MouseButton1)
		if mine then
			if finger.glass then
				lift(key, finger)
			else
				release(finger)
				if type(key) == "string" and not finger.long then
					call(finger, "Do")
				end
			end
		end
	end
end

-- These fingers will not be heard of again; what they held ends, and nothing is taken for a tap.
local function letGo(which: (any) -> boolean)
	for key, finger in table.clone(fingers) do
		if which(key) then
			if finger.glass then
				lift(key, finger)
			else
				release(finger)
			end
		end
	end
end

function Touch.attach(parent: any)
	layer = parent
	Live.Untrack(function()
		hint = buildHint()
		return nil
	end)
	UserInputService.InputBegan:Connect(heard)
	UserInputService.InputChanged:Connect(changed)
	UserInputService.InputEnded:Connect(ended)
	UserInputService.WindowFocusReleased:Connect(function()
		letGo(function()
			return true
		end)
	end)
	-- A pad that goes away says nothing more about the button that was down on it.
	UserInputService.GamepadDisconnected:Connect(function()
		letGo(function(key)
			return type(key) == "string" and string.find(key, "^Button") ~= nil
		end)
	end)
end

-- For specs and hot restarts.
function Touch.reset()
	things, fingers, glasses = {}, {}, {}
	layer, hint, target = nil, nil, nil
end

return Touch
