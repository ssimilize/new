--[[
	Preview: for pictures only, nothing in the game asks for it. A hand that steers along the ring line of a real
	flight, and a plain sky to fly past. A scene cannot share code with another one in any other way.

		s:Play({ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } }, function(c, h, player)
			film = c.kernel:Get("Flight").Preview(s, c, h, player, { base = 420, crew = { "budling" } })
		end)
		film:To(6.5, "a gate")       flies on to this second after the bang; with a label it takes a picture
		film:Until("ladder")         flies on until this phase; "home" = the player stands on the ranch
		film:On(0.5, "label")        half a second more
		film.Still = true            the hand stays where it is
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = ReplicatedStorage.Content
local Laws, Ranch, Sky, Worlds =
	require(Content.Laws), require(Content.Ranch), require(Content.Sky), require(Content.Worlds)
local Course = require(ReplicatedStorage.Systems.Flight.Course)

local Preview = {}
Preview.__index = Preview

local FRAME = 1 / 60

local function block(name: string, size: Vector3, cframe: CFrame, colour: Color3)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.Size, part.CFrame, part.Color = size, cframe, colour
	part.Parent = workspace
end

-- Floors with a hole, a tower, some islands: as much as one needs to judge speed and colours.
local function sky(top: number)
	for place = 1, math.min(9, math.floor(top) + 2) do
		local colours = Worlds.List[place].colours
		local y = Laws.floorStuds(place)
		local high = Laws.floorStuds(place + 1) - y
		for side = 0, 11 do
			local round = CFrame.Angles(0, side / 12 * math.pi * 2, 0)
			block("Floor", Vector3.new(66, 5, 90), round * CFrame.new(0, y - 3, -118), colours.base)
			for step, name in { "second", "third", "accent" } do
				local far = if step == 2 then 350 else 158
				local at = round * CFrame.Angles(0, step * 0.17, 0) * CFrame.new(0, y + step * high / 4, -far)
				block("Isle", Vector3.new(26, 9, 20), at, colours[name])
			end
		end
		block("Tower", Vector3.new(50, high, 50), CFrame.new(0, y + high / 2, 0), colours.third)
	end
end

function Preview.new(flight: any, s: any, c: any, h: any, player: any, options: any): any
	for _, line in { "staticat", table.unpack(options.crew or {}) } do
		h:System("Pets"):Welcome(player, line)
	end
	if options.eaten then -- real weight for the crew
		for _, line in options.crew do
			h:System("Pets"):AddStars(player, options.eaten, "picture")
			h:System("Pets")._Feed(player, { line = line, stars = options.eaten })
		end
	end
	c:Advance(0.3)
	local launch: any = { by = "jump", base = options.base or 180, jumpers = { "staticat" }, crew = {} }
	for slot, line in options.crew or {} do
		launch.crew[slot] = { line = line, strength = options.strength }
	end
	for _, key in { "full", "chain", "rule", "script", "seconds" } do
		launch[key] = options[key]
	end
	local plan = assert(h:System("Flight"):Fly(player, launch))
	c.kernel.Core.Stage.World(options.world or "toon", 0)
	if options.sky ~= false then
		sky(plan.top)
	end
	local feet = Sky.plot(1) * CFrame.new((Ranch.ends(4)))
	workspace.CurrentCamera.CFrame = CFrame.lookAt(feet * Vector3.new(3, 3, 14), feet * Vector3.new(0, 4, 0))
	flight:Flyer()
	flight:Begin({
		id = plan.id,
		seed = plan.seed,
		by = "jump",
		base = plan.base,
		jumpers = launch.jumpers,
		crew = options.crew or {},
		grades = {},
		full = options.full == true,
		from = Sky.plot(1) * CFrame.new((Ranch.ends(4))),
		more = {
			rule = options.rule,
			script = options.script,
			seconds = options.seconds,
			chain = options.chain,
			crew = plan.crew,
		},
	})
	flight:Answer(plan.id, true, { grades = {}, beat = 1, full = false, flight = plan })
	return setmetatable({
		Plan = plan,
		Flight = flight,
		Clock = 0,
		Still = false,
		_s = s,
		_c = c,
		_middle = Vector2.new(s.size.X * 0.7, s.size.Y * 0.6),
		_scale = c.kernel.Core.UI.Hud.scale(s.size),
	}, Preview)
end

function Preview:Phase(): string
	local now = self.Flight._now()
	return if now then now.phase else "home"
end

function Preview:_frame()
	local now = self.Flight._now()
	if now and (now.phase == "climb" or now.phase == "dive") then
		self._finger = self._finger or self._c:Finger(self._middle)
		if not self.Still then
			local x, y = Course.lineAt(now.leg.Course, math.min(now.leg.Now + 0.07, now.leg.Finish))
			if now.over then -- on its head: the thumb goes where the picture goes
				x, y = -x, -y
			end
			self._finger:Move(self._middle + Vector2.new(x, -y) * self._scale / 0.17)
		end
	elseif self._finger then
		self._finger:Up()
		self._finger = nil
	end
	self._s:Step(FRAME, FRAME)
	self.Clock += FRAME
end

function Preview:To(second: number, label: string?)
	while self.Clock < second - 1e-6 do
		self:_frame()
	end
	if label then
		self._s:Shot(label)
	end
end

function Preview:On(seconds: number, label: string?)
	self:To(self.Clock + seconds, label)
end

function Preview:Until(phase: string, most: number?)
	local last = self.Clock + (most or 60)
	while self:Phase() ~= phase and self.Clock < last do
		self:_frame()
	end
end

return Preview
