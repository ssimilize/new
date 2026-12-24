--[[
	Board: the forecast on the ranch. On its roof three clouds bob on springs: the weather of now, each over the egg of its world.
	The board has two faces: from the pad three large pictures, which weather over which egg; from close by also the next
	three skies and when they come. Touch a cloud: it jumps, rains and sings its note. Turn the sun: the
	clouds become those of the next sky, three times, and after a while everything snaps back to now.

		local board = Board.new(ctx, cframe)       cframe: on the ground, its front (+z) at the player
		board:Step(dt)      board:Ahead()      board:Poke(1..3)      board:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Coats = require(ReplicatedStorage.Content.Coats)
local Laws = require(ReplicatedStorage.Content.Laws)
local Live = require(ReplicatedStorage.Packages.Live)
local Text = require(ReplicatedStorage.Packages.Text)
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Home = require(ReplicatedStorage.Systems.Eggs.Home)
local Weather = require(ReplicatedStorage.Systems.Eggs.Weather)
local Config = require(ReplicatedStorage.Systems.Eggs.Config)

local Cell = require(script.Parent.Cell)
local Puppet = require(script.Parent.Puppet)
local Sight = require(script.Parent.Parent.Sight)

type Any = any

local Board = {}
Board.__index = Board

local SLOTS = 3 -- skies after this one
local BACK = 6 -- seconds until it snaps back to now
local NEAR, FAR = 45, 130 -- studs: from here on it rains; from there on nothing moves
local PIXELS = 44 -- a stud
local READ, LEAVE = 17, 20 -- studs from the camera: closer it shows everything, further away the large pictures
local CLOUD = 0.62
local SOON = 20 -- seconds before the sky changes its clouds are asked for
local STIFF, LOOSE = 90, 3.4 -- of the springs

-- The storms of a sky from the lowest world to the highest.
local function storms(sky: Any): { { place: number, coat: string } }
	local list = {}
	for place = 1, #Worlds.List do
		if sky[place] then
			table.insert(list, { place = place, coat = sky[place] })
		end
	end
	return list
end

function Board.new(ctx: Any, cframe: CFrame): Any
	local folder = Instance.new("Folder")
	folder.Name = "Forecast"
	folder.Parent = workspace
	local self: Any = setmetatable({
		_ctx = ctx,
		_at = cframe,
		_folder = folder,
		_puppet = Puppet.new(ctx, folder),
		_springs = {}, -- of each cloud: { lean, speed, squash, rush }
		_hosts = {},
		_loops = {},
		_time = 0,
		_sun = 0,
		_ahead = Live.Value(0),
		_left = Live.Value(0),
		_close = Live.Value(false),
		_list = Live.Value({}),
		_stops = {},
		_turn = 0,
	}, Board)
	ctx.World.Kit:Put("toon/forecast", cframe, { parent = folder })
	for index, spot in Home.COILS do
		self._puppet:Set("coil" .. index, "toon/forecast_coil", {})
		self._springs[index] = { lean = 0, speed = 0, long = 0, rush = 0 }
		local host = Instance.new("Part")
		host.Name = "Rain" .. index
		host.Anchored, host.CanCollide, host.CanQuery, host.CanTouch, host.CastShadow =
			true, false, false, false, false
		host.Transparency = 1
		host.Size = Vector3.new(1.4, 0.2, 0.8)
		host.CFrame = cframe * CFrame.new(spot + Vector3.new(0, Home.COIL + 0.2, 0.3))
		host.Parent = folder
		self._hosts[index] = host
		self:_touch(
			function()
				return host.Position
			end,
			"Cloud" .. index,
			2,
			function()
				self:Poke(index)
			end
		)
	end
	self._puppet:Set("sun", "toon/forecast_sun", { rigid = true })
	self:_touch(
		function()
			return (cframe * CFrame.new(Home.SUN)).Position
		end,
		"Sun",
		2.8,
		function()
			self:Ahead()
		end,
		"clock"
	)
	self:_read()
	self:_picture()
	return self
end

function Board:_touch(at: () -> Vector3, name: string, size: number, act: () -> (), icon: string?)
	table.insert(
		self._stops,
		self._ctx.UI.Touch({
			At = at,
			Size = size,
			Do = act,
			Name = "Forecast" .. name,
			Near = 11,
			Icon = icon,
		})
	)
end

-- What the clock says.
function Board:_read()
	local now = self._ctx:Now()
	self._left(math.max(0, math.ceil(Weather.changesAt(now) - now)))
	if self._slot ~= now // Config.SLOT then
		self._slot = now // Config.SLOT
		self._list(Weather.forecast(now, SLOTS))
		self:_dress()
	end
end

local function peek(value: Any): Any
	return Live.Untrack(function()
		return value()
	end)
end

-- The clouds of the next sky, and for whoever stands before it and may turn the sun, of all it can show.
function Board:_soon()
	local names = {}
	for slot = 2, if peek(self._close) then SLOTS + 1 elseif peek(self._left) < SOON then 2 else 1 do
		for _, storm in storms(peek(self._list)[slot].sky) do
			table.insert(names, "toon/cloud_" .. storm.coat)
		end
	end
	self._ctx.World.Kit:Expect(names)
end

-- The clouds on the springs become those of the chosen sky.
function Board:_dress()
	local sky = peek(self._list)[peek(self._ahead) + 1].sky
	for index, storm in storms(sky) do
		if index > #Home.COILS then
			break
		end
		self._puppet:Set("cloud" .. index, "toon/cloud_" .. storm.coat, { scale = CLOUD })
		local spring = self._springs[index]
		spring.coat = storm.coat
		spring.speed += if index % 2 == 0 then 3 else -3
		spring.rush = 6
		if self._loops[index] then
			self._loops[index]:Stop()
			self._loops[index] = nil
		end
	end
end

function Board:Poke(index: number)
	local ctx, spring = self._ctx, self._springs[index]
	local row = Coats.ById[spring.coat]
	spring.rush = -9
	spring.speed += (if index == 3 then -1 else 1) * 7
	for other, neighbour in self._springs do
		if other ~= index then
			neighbour.speed += 1.6 * math.sign(other - index)
		end
	end
	local inside = Cell.INSIDE[spring.coat]
	ctx.Stage.Fx:Burst(if inside[1] == "comet" then "stars" else "sparkle", self._hosts[index], {
		colour = row.glow,
		size = 0.8,
	})
	-- Every weather has its own note: three clouds are a little instrument.
	ctx.Stage.Sound:Play("bounce", { volume = 0.5, pitch = 1.3 })
	ctx.Stage.Sound:Note((table.find(Coats.List, row) or 1) - 1)
	ctx.Stage.Buzz("light")
end

-- One sky further; after the last one it is now again.
function Board:Ahead()
	local to = (peek(self._ahead) + 1) % (SLOTS + 1)
	self._ahead(to)
	self._back = if to > 0 then BACK else nil
	self._turn += 1
	self._ctx.Stage.Sound:Play("tick", { pitch = 0.8 + 0.15 * to })
	self._ctx.Stage.Sound:Play("tap", { pitch = 0.9 + 0.1 * to })
	self._ctx.Stage.Buzz("light")
	self:_dress()
end

-- ─── The picture on the board ───────────────────────────────────────────────────────

function Board:_picture()
	local ctx = self._ctx
	local UI = ctx.UI
	local screen = Instance.new("Part")
	screen.Name = "Screen"
	screen.Anchored, screen.CanCollide, screen.CanQuery, screen.CanTouch, screen.CastShadow =
		true, false, false, false, false
	screen.Transparency = 1
	screen.Size = Vector3.new(Home.SCREEN.size.X, Home.SCREEN.size.Y, 0.05)
	-- The front of a part is -z.
	screen.CFrame = self._at * CFrame.new(Home.SCREEN.at) * CFrame.Angles(0, math.pi, 0)
	screen.Parent = self._folder
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Forecast"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.LightInfluence = 0.2
	gui.MaxDistance = FAR
	gui.Parent = screen
	local wide, tall = Home.SCREEN.size.X * PIXELS, Home.SCREEN.size.Y * PIXELS

	local function label(options: Any): Any
		options.Style = options.Style or "small"
		options.On = "sky"
		options.Wrap = false
		return UI.Text(options)
	end
	local function egg(place: number, size: number, at: UDim2): Any
		return UI.Icon("egg", {
			Size = size,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = at,
			Colour = Worlds.List[place].colours.base,
			Faded = function()
				return place > Sight.open(ctx)
			end,
		})
	end

	self._unmount = UI.Mount(gui, function()
		local function columnsOf(): Any
			local columns = {}
			for slot = 1, SLOTS do
				local left = 6 + (slot - 1) * (wide - 6) / SLOTS
				columns[slot] = UI.Make("Frame", {
					Name = "Next" .. slot,
					BackgroundColor3 = function()
						return if self._ahead() == slot
							then Color3.fromRGB(255, 210, 63)
							else Color3.fromRGB(28, 62, 140)
					end,
					BackgroundTransparency = function()
						return if self._ahead() == slot then 0.1 else 0.35
					end,
					Position = UDim2.fromOffset(left, 122),
					Size = UDim2.fromOffset((wide - 6) / SLOTS - 6, tall - 127),
					Children = {
						UI.Make("UICorner", { CornerRadius = UDim.new(0, 12) }),
						label({
							Text = function()
								local seconds = self._left() + (slot - 1) * Config.SLOT
								return { "in %s min", tostring(math.max(1, math.ceil(seconds / 60))) }
							end,
							Position = UDim2.fromOffset(0, 1),
							Size = UDim2.new(1, 0, 0, 19),
						}),
						function()
							local pairsOf = {}
							for index, storm in storms(self._list()[slot + 1].sky) do
								local x = (index - 0.5) / Config.STORMS
								table.insert(pairsOf, egg(storm.place, 30, UDim2.new(x, 0, 0, 71)))
								table.insert(
									pairsOf,
									UI.Icon(Sight.ICONS[storm.coat], {
										Size = 29,
										AnchorPoint = Vector2.new(0.5, 0.5),
										Position = UDim2.new(x, 0, 0, 38),
										Colour = Coats.ById[storm.coat].colour,
										Ref = function(icon)
											UI.Motion.run(function()
												icon.Rotation = 9
													* math.sin(os.clock() * 2.6 + index * 2 + slot)
												return icon.Parent ~= nil
											end)
										end,
									})
								)
							end
							return pairsOf
						end,
					},
				})
			end
			return columns
		end
		-- The large face: a field in the colour of each world, its egg, and what blows there.
		local function large(): Any
			local fields = {}
			local each = wide / Config.STORMS
			for index, storm in storms(self._list()[self._ahead() + 1].sky) do
				local coat = Coats.ById[storm.coat]
				fields[index] = UI.Make("Frame", {
					Name = "Field" .. index,
					BackgroundColor3 = Color3.fromRGB(28, 62, 140):Lerp(coat.colour, 0.35),
					Position = UDim2.fromOffset((index - 1) * each + 5, 6),
					Size = UDim2.fromOffset(each - 10, tall - 40),
					Children = {
						UI.Make("UICorner", { CornerRadius = UDim.new(0, 18) }),
						egg(storm.place, 136, UDim2.new(0.5, 0, 0, 116)),
						UI.Icon(Sight.ICONS[storm.coat], {
							Name = "Weather",
							Size = 96,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0, 50),
							Colour = coat.colour,
							ZIndex = 3,
							Ref = function(icon)
								UI.Motion.run(function()
									icon.Rotation = 8 * math.sin(os.clock() * 2.6 + index * 2)
									return icon.Parent ~= nil
								end)
							end,
						}),
						label({
							Text = Text.height(Laws.floor(storm.place)),
							Raw = true,
							Style = "title",
							Position = UDim2.new(0, -10, 1, -38),
							Size = UDim2.new(1, 20, 0, 34),
							ZIndex = 4,
						}),
					},
				})
			end
			table.insert(
				fields,
				UI.Bar({
					Name = "Left",
					Value = function()
						return self._left() / Config.SLOT
					end,
					Position = UDim2.fromOffset(8, tall - 30),
					Size = UDim2.fromOffset(wide - 16, 24),
					Tall = 24,
				})
			)
			return fields
		end
		return UI.Make("Frame", {
			Name = "Picture",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Children = function()
				if not self._close() then
					return large()
				end
				return {
					-- Under the springs: whose weather it is.
					function()
						local now = {}
						for index, storm in storms(self._list()[self._ahead() + 1].sky) do
							local x = 0.5 + (index - 2) * Home.COILS[3].X / Home.SCREEN.size.X
							table.insert(now, egg(storm.place, 62, UDim2.new(x, 0, 0, 35)))
							table.insert(
								now,
								label({
									Text = Text.height(Laws.floor(storm.place)),
									Raw = true,
									Style = "body",
									Position = UDim2.new(x, -50, 0, 65),
									Size = UDim2.fromOffset(100, 24),
								})
							)
						end
						return now
					end,
					UI.Bar({
						Name = "Left",
						Value = function()
							return self._left() / Config.SLOT
						end,
						Icon = "clock",
						Position = UDim2.fromOffset(16, 92),
						Size = UDim2.fromOffset(wide - 32, 22),
						Tall = 22,
						Text = function()
							return Text.clock(self._left())
						end,
						Raw = true,
					}),
					columnsOf(),
				}
			end,
		})
	end)
end

-- ─── Moving ─────────────────────────────────────────────────────────────────────────

function Board:Step(dt: number)
	self._time += dt
	self._tick = (self._tick or 0) - dt
	if self._tick <= 0 then
		self._tick = 0.5
		self:_read()
		local camera = workspace.CurrentCamera
		self._far = if camera then (camera.CFrame.Position - self._at.Position).Magnitude else 0
		self._close(self._far < (if peek(self._close) then LEAVE else READ))
		self:_soon()
		for index, spring in self._springs do
			local loop = self._loops[index]
			if self._far < NEAR and not loop and spring.coat then
				local inside = Cell.INSIDE[spring.coat]
				if inside[1] ~= "comet" then
					self._loops[index] = self._ctx.Stage.Fx:Loop(inside[1], self._hosts[index], {
						colour = Coats.ById[spring.coat].glow,
						size = 0.35,
						count = 0.4,
					})
				end
			elseif self._far >= NEAR and loop then
				loop:Stop()
				self._loops[index] = nil
			end
		end
	end
	if self._back then
		self._back -= dt
		if self._back <= 0 then
			self._back = nil
			self._ahead(0)
			self._turn -= 1
			self._ctx.Stage.Sound:Play("tick", { pitch = 0.7, volume = 0.6 })
			self:_dress()
		end
	end
	if self._far >= FAR then
		return
	end
	self._sun += (self._turn - self._sun) * math.min(1, 7 * dt)
	local puppet = self._puppet
	local step = math.min(dt, 1 / 30)
	for index, spring in self._springs do
		-- Two springs: it leans to the side, and it is pressed together.
		spring.speed += (-STIFF * 0.5 * spring.lean - LOOSE * spring.speed) * step
		spring.lean += spring.speed * step
		spring.rush += (-STIFF * 1.6 * spring.long - LOOSE * 1.3 * spring.rush) * step
		spring.long = math.clamp(spring.long + spring.rush * step, -0.6, 0.8)
		local breath = 0.05 * math.sin(self._time * 1.7 + index * 2)
		local long = 1 + spring.long + breath
		local lean = math.clamp(spring.lean, -0.7, 0.7) + 0.05 * math.sin(self._time * 1.1 + index)
		local foot = CFrame.new(Home.COILS[index]) * CFrame.Angles(0, 0, -lean * 0.6)
		local coil = puppet.layers["coil" .. index]
		coil.offset = foot
		local cloud = puppet.layers["cloud" .. index]
		if cloud then
			cloud.offset = foot
				* CFrame.new(0, Home.COIL * long + 0.55, 0)
				* CFrame.Angles(0, 0.25 * math.sin(self._time * 0.8 + index), -lean * 0.8)
			cloud.grown = 1 + 0.12 * spring.long
		end
		coil.long = long
	end
	puppet.layers.sun.offset = CFrame.new(Home.SUN)
		* CFrame.Angles(0, 0, -self._sun * 2 * math.pi + 0.06 * math.sin(self._time * 1.3))
	puppet:Draw(self._at, 1, 1)
end

function Board:Destroy()
	for _, stop in self._stops do
		stop()
	end
	for _, loop in self._loops do
		loop:Stop()
	end
	self._unmount()
	self._puppet:Destroy()
	self._folder:Destroy()
end

return Board
