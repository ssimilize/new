--[[
	Hud, client: the edge of the screen, the one prompt, the marks, and the Kit: the cloth everything on the glass is sewn
	from. Get it with ctx:Get("Hud"). Cues: shared/Contract.luau. With pictures: README.md.

	API
	  Hud.Kit
	      the parts for every page and control (Kit/init.luau)
	  Hud:Put(id, build: (info) -> gui) -> () -> ()
	      a control into its place (Places.luau); -> takes it away. info = { mirror, centre }: is the thumb on the left, and
	      where the middle of its bow is, in points from its corner. Built again when that changes
	  Hud:Offer(id, offer) -> () -> ()
	      { icon, x, z, y?, at = fn() -> Vector3?, up?, reach?, order?, fn, new? }: one prompt is shown, highest order, then nearest
	  Hud:Mark(id, mark) -> () -> ()
	      { icon, x, z, y?, at?, up?, till?, order?, colour? }: three at most
	  Hud:Quiet(why, on)
	      a film, a fight, a page, "build": only what Places says stays. "fight", "film", "dream", "hold", "build" have own rules
	  Hud:Find(id) -> gui?
	      the control in this place, for what flies into it
	  Hud:Where() -> Vector3?      where I am        Hud:Lead() -> { id, line, ... }?     whom I ride
	  Hud:Marks() -> { { x, z, icon, colour } }      the pins that are shown, for the map
	  Hud:Knows(land) -> boolean   have I been there, or found somebody who lives there?   Hud:Found(line) -> boolean
	  Hud:Lit(size)
	      the great moment of the ladder: this size glows for the first time (0 to 3). It glows until it is taken
	  Hud:Heart(size | nil, foe?)
	      a wild fight: this silhouette wears the small beating heart, so it would love to be beaten; nil: nobody does.
	      foe = { Left = fn() -> number, Got = fn() -> number, Over = fn() -> Vector2? }: over its head (pixels) hang as many
	      dark hearts as it has Bigs to lose, and those it has got (Wishes.luau)
	  Hud:Love(where: () -> Vector2?, done?)
	      a hit in that body: the heart jumps off the ladder and flies there (pixels, as AbsolutePosition), then done();
	      from there it hops into the first dark one over its head
	  Hud:Finger(kind, where?, wait?) -> () -> ()
	      a finger of light shows "drag" or "tap" to somebody who does nothing. where: 0 to 3 = that silhouette,
	      fn() -> Vector2? = pixels, nothing = where the steering thumb lies. Gone while anything moves (Finger.luau)
	  Hud:Toast{ Text, Icon?, Seconds? }
	      a woven label comes down for a moment; the same words twice are one
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Live = require(ReplicatedStorage.Packages.Live)

local Kit = require(script.Kit) :: any
local Places = require(script.Places) :: any
local World = require(script.World) :: any
local Finger = require(script.Finger) :: any
local Wishes = require(script.Wishes) :: any

local Lands = require(ReplicatedStorage.Content.Lands) :: any
local Stuffs = require(script.Kit.Stuffs) :: any

local Hud = { Name = "Hud", Kit = Kit, Screens = { "Map", "Settings", "Photo" } }

local ctx: any
local Env: any, Make: any, Motion: any
local layer: any
local world: any
local finger: any, wishes: any
local puts: { [string]: any } = {}
local quiet: { [string]: boolean } = {}
local info = Live.Value(nil :: any) -- { mirror, centre }

-- A piece of the hud belongs to the hud, not to the effect that happens to ask for it.
local function free(fn: () -> ())
	task.spawn(fn)
end

local function scaleOf(): number
	return layer.UIScale.Scale
end

local function sizeOf(): Vector2
	return layer.AbsoluteSize / scaleOf()
end

-- Nobody to ride and nobody who waits: then there are no sizes either. In a fight and in the first film the ladder is lent.
local function alone(): boolean
	local Friends, Mount = ctx:Get("Friends"), ctx:Get("Mount")
	if not Friends or quiet.fight or quiet.dream then
		return false
	end
	return #Friends:Team() == 0 and not (Mount and Mount:Lead())
end

local function hushed(id: string): boolean
	local place = Places[id]
	if place and place.friend and alone() then
		return true
	end
	for why in quiet do
		if not (place and place.stays and place.stays[why]) then
			return true
		end
	end
	return false
end

-- Where the middle of the thumb's bow is, from its corner: on Roblox's own jump button, when there is one.
local function centreOf(): Vector2
	local screen = layer.AbsoluteSize
	if not UserInputService.TouchEnabled then
		return Vector2.new(52, 46)
	elseif math.min(screen.X, screen.Y) <= 500 then
		return Vector2.new(60, 55) / scaleOf()
	end
	return Vector2.new(110, 150) / scaleOf()
end

local function thumb(): Rect?
	local put = puts.ladder
	if not put or put.out > 0.5 then
		return nil
	end
	local size, whole = put.root.Size, sizeOf()
	local wide, high = size.X.Offset, size.Y.Offset
	local power = puts.power
	if power and power.root and power.out < 0.5 then -- it sits on top
		high += power.root.Size.Y.Offset + 4
	end
	local x = if info().mirror then 0 else whole.X - wide
	return Rect.new(x, whole.Y - high, x + wide, whole.Y)
end

local function arrange(put: any)
	local place = Places[put.id]
	local root = put.root
	if not root then
		return
	end
	local at, off, hides = place.at, place.off, place.hides
	if place.thumb and Env.peek(info).mirror then
		at, hides = Vector2.new(1 - at.X, at.Y), Vector2.new(-hides.X, hides.Y)
	end
	local inward = Vector2.new(if at.X > 0.5 then -1 else 1, if at.Y > 0.5 then -1 else 1)
	if place.over then
		local ladder = puts.ladder
		off += Vector2.new(0, if ladder and ladder.root then ladder.root.Size.Y.Offset - 4 else 8)
	end
	if place.bar then -- beside Roblox's own buttons
		off += Vector2.new((Env.topbar().Min.X - layer.AbsolutePosition.X) / scaleOf(), 0)
	end
	local p = off * inward + hides * put.out
	root.AnchorPoint = at
	root.Position = UDim2.new(at.X, p.X, at.Y, p.Y)
	root.Visible = put.out < 0.98
end

local function everything()
	for _, put in puts do
		arrange(put)
	end
end

local function fit()
	Kit.Fit(layer.AbsoluteSize, scaleOf())
	local mirror = ctx.Prefs.LeftHanded() == true
	local centre = centreOf()
	local now = Env.peek(info)
	if not now or now.mirror ~= mirror or (now.centre - centre).Magnitude > 0.5 then
		info({ mirror = mirror, centre = centre })
	end
	everything()
end

-- everything goes where it belongs now
local function settle()
	for id, put in puts do
		local out = if hushed(id) then 1 else 0
		if put.spring and put.goal ~= out then
			put.goal = out
			put.spring:To(out)
		end
	end
end

function Hud:Put(id: string, build: (any) -> any): () -> ()
	assert(
		Places[id],
		"Hud:Put: there is no place called " .. tostring(id) .. " (systems/hud/src/client/Places.luau)"
	)
	if puts[id] then
		puts[id].remove()
	end
	local put: any = { id = id, out = 1 }
	local destroy: (() -> ())?
	function put.remove()
		if puts[id] == put then
			puts[id] = nil
		end
		if destroy then
			destroy()
			destroy = nil
		end
		everything()
	end
	puts[id] = put
	free(function()
		destroy = Make.mount(nil, function()
			put.spring = Motion.spring(1, 2.4, 0.66, function(out)
				put.out = out
				arrange(put)
			end)
			Live.Effect(function()
				local how = info()
				Live.Untrack(function()
					put.root = build(how)
					put.root.ZIndex = 2
					put.root.Parent = layer
					return nil
				end)
				put.root:GetPropertyChangedSignal("Size"):Connect(everything)
				arrange(put)
			end)
			return nil
		end)
		settle()
		everything()
	end)
	return put.remove
end

function Hud:Find(id: string): any
	return puts[id] and puts[id].root
end

function Hud:Offer(id: string, offer: any): () -> ()
	return world.Offer(id, offer)
end

function Hud:Mark(id: string, mark: any): () -> ()
	return world.Mark(id, mark)
end

function Hud:Quiet(why: string, on: boolean)
	if (quiet[why] or false) == (on == true) then
		return
	end
	quiet[why] = if on then true else nil
	settle()
	world.step()
end

function Hud:Lit(size: number)
	Kit.Lit(size)
end

local loved: number? = nil

function Hud:Heart(size: number?, foe: any?)
	loved = size
	Kit.Loved(size)
	if size == nil then
		wishes.Hide()
	elseif foe then
		wishes.Show(foe)
	end
end

function Hud:Love(where: () -> Vector2?, done: (() -> ())?)
	local size = loved
	local put = puts.ladder
	local from = size and put and put.root and put.root:FindFirstChild("Size" .. size, true)
	Kit.Loved(nil)
	if not from or Env.calm() then
		Kit.Loved(size)
		if done then
			done()
		end
		return
	end
	wishes.Fly(true)
	free(function()
		Live.Scope(function()
			local function points(at: Vector2): Vector2
				return (at - layer.AbsolutePosition) / scaleOf()
			end
			local start = points(from.AbsolutePosition + from.AbsoluteSize * 0.2)
			local goal = start - Vector2.new(0, 80)
			local love =
				Kit.Heart({ Name = "Love", Size = 34, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 55 })
			local grown = Make("UIScale", { Parent = love, Scale = 0.62 })
			love.Position = UDim2.fromOffset(start.X, start.Y)
			love.Parent = layer
			Env.buzz("light")
			local function over()
				love:Destroy()
				wishes.Fly(false)
			end
			Motion.tween(0.62, function(u)
				local at = where()
				goal = if at then points(at) else goal
				-- a hop off the ladder, a moment large and near, then into the chest
				local k = u * u * (3 - 2 * u)
				local p = start:Lerp(goal, k) - Vector2.new(0, math.sin(u * math.pi) * 46)
				love.Position = UDim2.fromOffset(p.X, p.Y)
				love.Rotation = math.sin(u * 9) * 14 * (1 - u)
				grown.Scale = 0.62 + math.sin(math.min(1, u * 1.15) * math.pi) * 0.75
			end, function()
				if loved == nil and size then -- the fight has ended meanwhile
					over()
				else
					if loved == size then -- a new one grows, unless somebody has said another body
						Kit.Loved(size)
					end
					-- and from the chest up into its hole
					local last = goal
					if wishes.Next() then
						Motion.tween(0.34, function(u)
							last = wishes.Next() or last
							local p = goal:Lerp(last, u * u * (3 - 2 * u))
								- Vector2.new(0, math.sin(u * math.pi) * 14)
							love.Position = UDim2.fromOffset(p.X, p.Y)
							grown.Scale = 0.62 + math.sin(u * math.pi) * 0.3 + 0.18 * u
						end, over)
					else
						over()
					end
				end
				if done then
					done()
				end
			end)
		end)
	end)
end

function Hud:Finger(kind: string, where: any, wait: number?): () -> ()
	return finger.Show(kind, where, wait)
end

-- ─── The map ─────────────────────────────────────────────────────────────────────────

local been: { [string]: boolean } = { toon = true }

function Hud:Where(): Vector3?
	return world.Me()
end

function Hud:Marks(): { any }
	return world.Shown()
end

function Hud:Lead(): any
	local Friends = ctx:Get("Friends")
	local id = Friends and Friends:Team()[1]
	return id and Friends:Get(id)
end

function Hud:Found(line: string): boolean
	local Friends = ctx:Get("Friends")
	for id in ctx.Store:Get("profile.Friends.book") or {} do
		if string.match(id, "^([^_]+)_") == line then
			return true
		end
	end
	for _, id in if Friends and Friends.List then Friends:List() else {} do
		local one = Friends:Get(id)
		if one and one.line == line then
			return true
		end
	end
	return false
end

function Hud:Knows(land: string): boolean
	if been[land] then
		return true
	end
	for _, line in Lands.ById[land].homes do
		if Hud:Found(line) then
			return true
		end
	end
	return false
end

local function map()
	local colours = {}
	for _, row in Lands.List do
		local colour = Stuffs.ById[row.stuff].main.base
		colours[(row.at[2] + 1) * 3 + row.at[1] + 2] = if Lands.open(row.id)
			then colour
			else colour:Lerp(Color3.fromRGB(233, 236, 246), 0.78) -- folded, under cloud
	end
	local at = Live.Value(Vector2.new(0.5, 0.5))
	Hud:Put("map", function()
		return Kit.Pressable({
			Do = function()
				ctx.Router:Open("Hud.Map")
			end,
		}, function(on)
			local art = Make("Frame", {
				Name = "Art",
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(52, 52),
				Rotation = 4,
				Children = {
					Kit.Quilt({ Size = 52, Colours = colours }),
					Kit.Pin({
						Size = 26,
						Position = function()
							return UDim2.fromScale(at().X, at().Y)
						end,
						ZIndex = 2,
					}),
				},
			})
			return Make("TextButton", {
				Name = "Map",
				Size = UDim2.fromOffset(56, 56),
				SelectionImageObject = Env.ClothRing,
				On = on,
				Children = {
					art,
					function()
						if
							Env.Pad()
							or not UserInputService.KeyboardEnabled
							or UserInputService.TouchEnabled
						then
							return nil
						end
						return Kit.Label({
							Name = "Key",
							Text = "M",
							Raw = true,
							Tall = 10,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromOffset(6, 48),
							ZIndex = 4,
						})
					end,
				},
			}),
				art
		end)
	end)
	ctx:OnStep(function()
		local here = world.Me()
		if here then
			been[Lands.at(here.X, here.Z)] = true
			local u = math.clamp((here.X / 1300 + 1.5) / 3, 0.08, 0.92)
			local v = math.clamp((here.Z / 1300 + 1.5) / 3, 0.08, 0.92)
			at(Vector2.new(math.floor(u * 60) / 60, math.floor(v * 60) / 60))
		end
	end, { name = "Map", hz = 2 })
end

-- ─── Toasts ──────────────────────────────────────────────────────────────────────────

local waiting: { any } = {}
local toast: any = nil

local function nextToast()
	local one = table.remove(waiting, 1)
	toast = one
	if not one then
		return
	end
	free(function()
		local destroy
		local spring
		destroy = Make.mount(layer, function()
			local label = Kit.Label({
				Name = "Toast",
				Text = one.Text,
				Raw = one.Raw,
				Icon = one.Icon,
				Tall = 12,
				Most = sizeOf().X * 0.62,
				AnchorPoint = Vector2.new(0.5, 0),
				ZIndex = 12,
			})
			-- between the team and the map when there is room, else below them
			local whole = sizeOf()
			local from = if puts.team and puts.team.root
				then puts.team.root.Position.X.Offset + puts.team.root.Size.X.Offset
				else 0
			local to = whole.X - 76
			local wide = label.Size.X.Offset
			local x, y = whole.X / 2, 16
			if x - wide / 2 < from + 8 then
				x = (from + to) / 2
				if to - from < wide + 16 then
					x, y = whole.X / 2, 92
				end
			end
			spring = Motion.spring(0, 2.8, 0.5, function(p)
				label.Position = UDim2.fromOffset(x, -50 + p * (y + 50))
				label.Rotation = (1 - p) * -8
			end)
			return label
		end)
		Env.sound("toast")
		spring:To(1)
		Motion.after(one.Seconds or 2.6, function()
			spring:To(-0.1)
			Motion.after(0.3, function()
				destroy()
				nextToast()
			end)
		end)
	end)
end

function Hud:Toast(one: any)
	local new = if type(one) == "string" then { Text = one } else one
	for _, old in { toast, table.unpack(waiting) } do
		if old and old.Text == new.Text then
			return
		end
	end
	if #waiting < 4 then
		table.insert(waiting, new)
	end
	if not toast then
		nextToast()
	end
end

-- ─── The team ────────────────────────────────────────────────────────────────────────

local function team()
	local tick = Live.Value(0)
	local function rows(): { any }
		tick()
		local list = {}
		local Friends, Sizes = ctx:Get("Friends"), ctx:Get("Big")
		for index, id in if Friends then Friends:Team() else {} do
			local one = Friends:Get(id)
			if one and index <= 3 then
				table.insert(list, {
					id = id,
					line = one.line,
					size = if Sizes then Sizes:Size(Friends:Key(id), 0) else 0,
					away = index > 1 and Friends.IsOut ~= nil and Friends:IsOut(id),
				})
			end
		end
		return list
	end
	local last = ""
	Hud:Put("team", function()
		return Kit.Team({
			Rows = rows,
			Do = function(id)
				if id == ctx:Get("Friends"):Team()[1] then
					ctx.Router:Open("Friends.Album", { id = id }) -- the one under you needs no whistle
				else
					local ok, why = ctx:Get("Friends"):Place(id) -- it stays where I stand, or comes back
					if not ok and why then
						Hud:Toast({ Text = tostring(why) })
					end
				end
			end,
			Hold = function(id)
				ctx.Router:Open("Friends.Album", { id = id })
			end,
		})
	end)
	ctx:OnStep(function()
		local text = {}
		for _, one in Live.Untrack(rows) do
			table.insert(text, one.id .. one.line .. one.size .. tostring(one.away))
		end
		local now = table.concat(text, ",")
		if now ~= last then
			last = now
			tick(Env.peek(tick) + 1)
		end
	end, { name = "Team", hz = 4 })
end

function Hud.Init(context)
	ctx = context
	local Core = Players.LocalPlayer.PlayerScripts:WaitForChild("Core") :: any
	Env, Make, Motion = require(Core.UI.Env), require(Core.UI.Make), require(Core.UI.Motion)
	layer = Env.Layer.Hud
	Kit.Attach(ctx)
	fit()
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	Live.Effect(function()
		ctx.Prefs.LeftHanded()
		Live.Untrack(function()
			fit()
			return nil
		end)
	end)

	world = World(ctx, Kit, {
		Live = Live,
		Make = Make,
		Motion = Motion,
		Env = Env,
		free = free,
		scale = scaleOf,
		size = sizeOf,
		thumb = thumb,
		layer = function()
			return layer
		end,
		quiet = function()
			return next(quiet) ~= nil
		end,
		keys = function()
			return UserInputService.KeyboardEnabled or Env.Pad()
		end,
		pad = function()
			return UserInputService.GamepadEnabled
		end,
	})
	finger = Finger({
		Live = Live,
		Make = Make,
		Motion = Motion,
		Env = Env,
		Kit = Kit,
		free = free,
		scale = scaleOf,
		size = sizeOf,
		mirror = function()
			return ctx.Prefs.LeftHanded() == true
		end,
		ladder = function()
			local put = puts.ladder
			return put and put.out < 0.5 and put.root
		end,
		layer = function()
			return layer
		end,
	})
	wishes = Wishes({
		Live = Live,
		Make = Make,
		Motion = Motion,
		Env = Env,
		Kit = Kit,
		free = free,
		scale = scaleOf,
		size = sizeOf,
		layer = function()
			return layer
		end,
	})
	ctx:OnStep(function()
		settle()
		world.step()
	end, { name = "World", hz = 8 })

	-- M or right on the cross: the map. T or left: whom I ride. A question or a page that is open keeps its keys.
	local function key(code: Enum.KeyCode)
		if code == Enum.KeyCode.M or code == Enum.KeyCode.DPadRight then
			if ctx.Router:Current() == "Hud.Map" and code == Enum.KeyCode.M then
				ctx.Router:Close()
			elseif next(quiet) == nil then
				ctx.Router:Open("Hud.Map")
			end
		elseif (code == Enum.KeyCode.T or code == Enum.KeyCode.DPadLeft) and next(quiet) == nil then
			local Friends = ctx:Get("Friends")
			local lead = Friends and Friends:Team()[1]
			if lead then
				ctx.Router:Open("Friends.Album", { id = lead })
			end
		end
	end
	UserInputService.InputBegan:Connect(function(input, taken)
		if not taken then
			key(input.KeyCode)
		end
		if not taken and (input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonY) then
			world.Press(true)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonY then
			world.Press(false)
		end
	end)
	ctx.Router.Opened:Connect(function()
		if ctx.Router:Current() then
			Hud:Quiet("page", true)
		end
	end)
	ctx.Router.Closed:Connect(function()
		if not ctx.Router:Current() then
			Hud:Quiet("page", false)
		end
	end)
end

function Hud.Start()
	team()
	map()
end

return Hud
