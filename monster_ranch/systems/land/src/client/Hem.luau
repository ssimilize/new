--[[
	Hem, client: the pictures on the fold of the next land (shared/Hem, shared/Sampler), and the finger that sews at them.

	A picture is one live mesh, made anew when somebody has sewn at it: at most two in a second, and with thick threads only the nearest. What
	is hers flies there as a light first, out of her hand or from under her finger, and only when it has arrived does the thread lie there.

		Hem.new(ctx) -> hem      hem:Step(eye, dt)  ten times a second      hem:Count() -> pictures shown, still wanted      hem:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Config = require(ReplicatedStorage.Systems.Land.Config)
local Rules = require(ReplicatedStorage.Systems.Land.Hem)
local Sampler = require(ReplicatedStorage.Systems.Land.Sampler)
local Mesh = require(script.Parent.Mesh)
local Cover = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Cover)

local C = Config.HEM
local PACE = 0.5 -- seconds between two new meshes
local LIGHTS = 10 -- at once
local APART = 0.07 -- seconds between two of them
local EVERY = 0.25 -- seconds between two words to the server
local HELD = 6 -- a picture waits at most so long for a light

local Hem = {}
Hem.__index = Hem

local function mouse(input: any): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.MouseMovement
end

function Hem.new(ctx: any): any
	local folder = Instance.new("Folder")
	folder.Name = "Hem"
	folder.Parent = workspace
	local self = setmetatable({
		_ctx = ctx,
		_folder = folder,
		_shown = {}, -- [block] = { part, text, fine }
		_held = {}, -- [block] = until when it waits for a light
		_middles = {}, -- [block] = Vector3
		_wanted = 0,
		_made = 0,
		_busy = false,
		_time = 0,
		_flying = 0,
		_finger = nil, -- { input, at = Vector3, walked, n = not told yet }
		_told = 0,
	}, Hem) :: any
	local bin = ctx.Bin
	bin:Add(UserInputService.InputBegan:Connect(function(input, taken)
		if not taken and (input.UserInputType == Enum.UserInputType.Touch or mouse(input)) then
			self:_down(input)
		end
	end))
	bin:Add(UserInputService.InputChanged:Connect(function(input)
		self:_move(input)
	end))
	bin:Add(UserInputService.InputEnded:Connect(function(input)
		self:_up(input)
	end))
	ctx.Net:On("Stitched", function(fact)
		self:_fly(fact.first, fact.n)
	end)
	return self
end

function Hem:_land(): string?
	return self._ctx.Store:Get("global.Land.hem.land")
end

function Hem:_middle(land: string, block: number): Vector3
	if self._of ~= land then -- another land is the next one: everything begins anew
		self._of = land
		for _, one in self._shown do
			one.part:Destroy()
		end
		table.clear(self._shown)
		table.clear(self._middles)
	end
	local at = self._middles[block]
	if not at then
		at = Rules.at(land, block, (Rules.COLS - 1) / 2, (Rules.ROWS - 1) / 2).Position
		self._middles[block] = at
	end
	return at
end

-- ─── The pictures ───────────────────────────────────────────────────────────────────

function Hem:_make(land: string, block: number, text: string, fine: boolean)
	self._busy = true
	task.spawn(function()
		local more = Cover.Work(0.001, 0.006)
		local function rest()
			if not more() then
				task.wait()
				more = Cover.Work(0.001, 0.006)
			end
		end
		local ok, part = pcall(function()
			local it, middle = Sampler.mesh(land, block, text, fine)
			rest()
			local part = Mesh.make(it, rest)
			part.CFrame += middle
			return part
		end)
		self._busy = false
		if not ok then
			warn("[land] a picture of the hem did not come: " .. tostring(part))
			self._made = self._time + 3
			return
		end
		if self._over or self._of ~= land then
			part:Destroy()
			return
		end
		local was = self._shown[block]
		part.Name = "Sampler" .. block
		part.Parent = self._folder
		if was then
			was.part:Destroy()
		end
		self._shown[block] = { part = part, text = text, fine = fine }
	end)
end

function Hem:Step(eye: Vector3, dt: number)
	self._time += dt
	self:_tell()
	local hem = self._ctx.Store:Get("global.Land.hem")
	local land = hem and hem.land
	if not land then
		return
	end
	local quality = self._ctx.Prefs.Quality()
	local best, near, fine = nil, math.huge, false
	self._wanted = 0
	for block = 1, Rules.BLOCKS do
		local far = (self:_middle(land, block) - eye).Magnitude
		local one = self._shown[block]
		if far > (C.sight[quality] or C.sight[2]) * (if one then 1.15 else 1) then
			if one then
				one.part:Destroy()
				self._shown[block] = nil
			end
			continue
		end
		local text = hem["b" .. block]
		local thick = far < (C.thick[quality] or C.thick[2]) * (if one and one.fine then 1.2 else 1)
		if text and not (one and one.text == text and one.fine == thick) then
			self._wanted += 1
			if one and (self._held[block] or 0) > self._time then
				continue
			end
			if far < near then
				best, near, fine = block, far, thick
			end
		end
	end
	if best and not self._busy and self._time >= self._made + PACE then
		self._made = self._time
		self:_make(land, best, hem["b" .. best], fine)
	end
end

function Hem:Count(): (number, number)
	local many = 0
	for _ in self._shown do
		many += 1
	end
	return many, self._wanted
end

-- ─── Her stitches ───────────────────────────────────────────────────────────────────

-- A light goes up out of her hand, over in a bow, and dives into its place on the cloth.
function Hem:_light(from: Vector3, to: CFrame, colour: Color3, index: number, done: () -> ())
	local ctx = self._ctx
	local part = Instance.new("Part")
	part.Name = "Stitch"
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Color = colour
	part.Size = Vector3.one * 1.1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Position = from
	part.Parent = self._folder
	local trail = ctx.Stage.Fx:Trail(part, { colour = colour, width = 0.9, life = 0.35, glow = 1 })
	local far = (to.Position - from).Magnitude
	local long = math.clamp(far / 170, 0.35, 1.5)
	local over = (from + to.Position) / 2 + Vector3.new(0, math.clamp(far * 0.3, 6, 70), 0)
	-- from far away nobody sees it arrive: it goes out on its way there
	local ends = if far > C.sight[3] then 0.5 else 1
	local t = 0
	local stop
	stop = ctx:OnStep(function(dt)
		t += dt / long
		local u = math.min(t, ends)
		u = u * u * (3 - 2 * u)
		part.Position = from:Lerp(over, u):Lerp(over:Lerp(to.Position, u), u)
		if t < ends then
			return
		end
		stop:Disconnect()
		trail.Stop()
		if ends == 1 then
			ctx.Stage.Sound:Play("stitch", { count = index, at = to.Position })
			ctx.Stage.Fx:Burst("sparkle", to, { size = 0.8, colour = colour })
		end
		part.Position = to.Position
		TweenService:Create(part, TweenInfo.new(0.2), { Size = Vector3.one * 0.05, Transparency = 1 }):Play()
		task.delay(0.4, part.Destroy, part)
		done()
	end, { name = "Stitch" })
end

function Hem:_fly(first: number, n: number)
	local ctx, land = self._ctx, self:_land()
	if not land then
		return
	end
	local colour = Rules.THREADS[Rules.thread(ctx.Player.UserId)]
	local from = self._finger and self._finger.at
	if not from then
		local Mount = ctx:Get("Mount")
		local at = Mount and Mount:Place()
		if not at then
			return
		end
		from = at.Position + Vector3.new(0, 4 + 5 * Mount:Size(), 0)
	end
	local many = math.min(n, LIGHTS - self._flying)
	for i = 1, many do
		-- when there are more stitches than lights they are spread over all of them
		local block, cell = Rules.place(first + (i - 1) * n // many)
		self._held[block] = self._time + HELD
		self._flying += 1
		task.delay((i - 1) * APART, function()
			if self._over then
				return
			end
			self:_light(from, Rules.spot(land, block, cell), colour, i, function()
				self._flying -= 1
				self._held[block] = nil
			end)
		end)
	end
end

-- ─── The finger ─────────────────────────────────────────────────────────────────────

function Hem:_under(input: any): Vector3?
	local camera, land = workspace.CurrentCamera, self:_land()
	if not camera or not land then
		return nil
	end
	local inset = game:GetService("GuiService"):GetGuiInset()
	local ray = camera:ViewportPointToRay(input.Position.X + inset.X, input.Position.Y + inset.Y)
	return Rules.under(land, ray.Origin, ray.Direction.Unit, C.reach * 1.6)
end

function Hem:_down(input: any)
	local ctx, land = self._ctx, self:_land()
	if self._finger or not land then
		return
	end
	local Mount = ctx:Get("Mount")
	if not Mount or Mount:Busy() then
		return
	end
	local here = Mount:Place().Position
	if (Rules.near(land, here.X, here.Z)) > C.reach then
		return
	end
	local eye = Mount:Eye()
	if not mouse(input) and eye and eye.Walks and eye.Walks(input.Position) then
		return
	end
	local at = self:_under(input)
	if not at then
		return
	end
	self._finger = { input = input, mouse = mouse(input), at = at, walked = 0, n = 1 }
	self._said = nil
	if eye and not mouse(input) then
		eye:Claim(input)
	end
end

function Hem:_move(input: any)
	local finger = self._finger
	if not finger or not (input == finger.input or finger.mouse and mouse(input)) then
		return
	end
	local at = self:_under(input)
	if not at then
		return
	end
	finger.walked += (at - finger.at).Magnitude
	finger.at = at
	while finger.walked >= Rules.PITCH do
		finger.walked -= Rules.PITCH
		finger.n = math.min(finger.n + 1, LIGHTS)
	end
end

function Hem:_up(input: any)
	local finger = self._finger
	if finger and (input == finger.input or finger.mouse and mouse(input)) then
		self._told = 0
		self:_tell()
		self._finger = nil
	end
end

local SAYS = {
	["too early"] = "Your home has to grow a little before you can sew here.",
	enough = "Enough sewn for today. Come back tomorrow!",
	stars = "A stitch costs %d stars, and your home needs the ones you have.",
}

function Hem:_tell()
	local finger = self._finger
	if not finger or finger.n == 0 or self._time < self._told or self._said then
		return
	end
	local n = finger.n
	finger.n = 0
	self._told = self._time + EVERY
	task.spawn(function()
		local ok, said = self._ctx.Net:Request("Sew", { n = n })
		if ok and not said.ok and not self._said then
			self._said = said.why
			local text = SAYS[said.why]
			if text then
				self._ctx.UI.Toast({ Text = string.format(text, C.price), Icon = "star" })
			end
		end
	end)
end

function Hem:Destroy()
	self._over = true
	self._folder:Destroy()
	table.clear(self._shown)
end

return Hem
