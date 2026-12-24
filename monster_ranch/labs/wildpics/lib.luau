-- Shared by all pictures of labs/wildpics; shot.py puts it in front of a scene. `W` is all there is.
local W: any = {}
local V = Vector3.new
local rad, sin, cos, max, min, abs, sqrt, pi =
	math.rad, math.sin, math.cos, math.max, math.min, math.abs, math.sqrt, math.pi

function W.open(s)
	W.s, W.Kit, W.C, W.Stage = s, s.Core.World.Kit, s.Core.Critters, s.Core.Stage
	W.names, W.heroes = {}, {}
	W.Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	W.Looks = require(game:GetService("ReplicatedStorage").Systems.Hero.Looks)
	W.Shape = require(game:GetService("ReplicatedStorage").Packages.Shape)
	W.Craft = require(game:GetService("ReplicatedStorage").Packages.Craft)
end

-- A thing of my own, made with the game's own shapes and crafts: name "toon/x", make(make) -> pieces
function W.recipe(name: string, make)
	local all = W.Kit:_all()
	all[name] = {
		name = name,
		system = "Wildpics",
		world = string.match(name, "^[^/]+"),
		make = make,
		landmark = true,
		order = 0,
		open = {},
		used = -math.huge,
	}
	table.insert(W.Kit._order, name)
end

function W.put(name: string, x, y, z, turn, scale, more)
	local o = more or {}
	local at = if typeof(x) == "CFrame" then x else CFrame.new(x, y, z) * CFrame.Angles(0, rad(turn or 0), 0)
	if o.tilt then
		at *= CFrame.Angles(rad(o.tilt[1]), 0, rad(o.tilt[2]))
	end
	table.insert(W.names, name)
	return W.Kit:Put(name, at, { scale = scale or 1, colour = o.colour, shadow = o.shadow })
end

function W.pet(line: string, form: number, size: number, at: CFrame, more)
	local o = more or {}
	local pet = W.C.New({
		line = line,
		form = form,
		size = size,
		still = o.still ~= false,
		own = true,
		detail = "full",
		coat = o.coat,
		outfit = o.outfit,
		mood = o.mood,
		quiet = true,
	})
	pet:Place(at)
	return pet
end

function W.hero(at: CFrame, pose: string?, more)
	local o = more or {}
	local hero = W.Hero.New({ look = o.look or W.Looks.storm, now = true, own = true, stage = W.Stage })
	if o.floor ~= false then
		hero.Floor = o.floor or at.Y + 0.05
	end
	hero:Place(at)
	if pose then
		hero:Pose(pose)
	end
	table.insert(W.heroes, hero)
	return hero
end

function W.run(seconds: number)
	for _ = 1, math.ceil(seconds * 30) do
		for _, hero in W.heroes do
			hero:Step(1 / 30)
		end
		W.s:Step(1 / 30, 1 / 30)
	end
end

function W.ready()
	W.Kit:Ready(W.names, 200)
end

function W.part(size, at, colour, material, more)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Anchored = size, at, colour, true
	p.Material = material or Enum.Material.SmoothPlastic
	for key, value in more or {} do
		(p :: any)[key] = value
	end
	p.Parent = W.s.workspace
	return p
end

function W.hex(h: number): Color3
	return Color3.fromRGB(h // 65536, h // 256 % 256, h % 256)
end

function W.cam(eye, look, fov, roll)
	W.s:Camera(CFrame.lookAt(eye, look) * CFrame.Angles(0, 0, rad(roll or 0)), fov)
end

-- The empty place of the engine has a grey floor: away with it.
function W.bare()
	for _, d in W.s.workspace:GetDescendants() do
		if d:IsA("BasePart") and (d.Name == "Baseplate" or d.Size.X > 400) then
			d.Transparency, d.CanQuery, d.CastShadow = 1, false, false
			d.CFrame = CFrame.new(0, -3000, 0)
		end
	end
end

-- Soft noise from sines: the same everywhere. About -1 to 1
function W.soft(x: number, z: number, wave: number, seed: number?): number
	local k, o = 2 * pi / wave, (seed or 0) * 1.7
	return (
		sin(x * k + o)
		+ sin(z * k * 0.9 + o * 2.1)
		+ sin((x + z) * k * 0.63 + o * 0.7)
		+ sin((x - z) * k * 0.71 + o * 1.3)
	) / 4
end

-- Meadow of a piece: height(x, z), colours in crisp patches.
function W.meadow(name: string, size: number, cells: number, height, o)
	o = o or {}
	local cx, cz = o.x or 0, o.z or 0
	W.recipe(name, function(make)
		local Shape, Craft = make.Shape, make.Craft
		local deep = o.deep or size
		local g = Shape.sheet(size, deep, {
			cells = { cells, math.floor(cells * deep / size) },
			at = function(u, v)
				local x, z = (u - 0.5) * size, (v - 0.5) * deep
				return x, height(x + cx, z + cz), z
			end,
			colour = o.grass or 0x5FC843,
			soft = 180,
		})
		if o.patches ~= false then
			g:Split(function(x, _, z)
				return W.soft(x + cx, z + cz, o.wave or 60, 3) - 0.16
			end, o.light or 0x86DD4E)
			g:Split(function(x, _, z)
				return W.soft(x + cx, z + cz, (o.wave or 60) * 0.8, 8) - 0.2
			end, o.dark or 0x45B042)
		end
		if o.after then
			o.after(g, Shape)
		end
		return { Craft.piece(g, "SmoothPlastic", { tile = false }) }
	end)
	return W.put(name, cx, 0, cz)
end

-- Grass in a clump: fat blades that bend outwards.
function W.tufts()
	W.recipe("toon/wp_tuft", function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for i = 1, 9 do
			local a, h = i * 2.4, 1.1 + (i * 0.37 % 1) * 1.1
			local out = 0.25 + (i * 0.61 % 1) * 0.6
			local blade = Shape.tube(
				{ { 0, 0, 0 }, { out * 0.4, h * 0.6, 0 }, { out * 1.3, h, 0 } },
				function(t)
					return 0.17 * (1 - t) + 0.02
				end,
				{ sides = 5, smooth = 2, cap = "point", colour = if i % 3 == 0 then 0x9BE85A else 0x3FA63C }
			)
			all:Add(blade:Turn(0, math.deg(a), 0), cos(a) * 0.35, -0.1, sin(a) * 0.35)
		end
		return { make.Craft.piece(all, "SmoothPlastic", { tile = false }) }
	end)
end

-- A place where the ground is known
function W.on(height, x, z, turn)
	return CFrame.new(x, height(x, z), z) * CFrame.Angles(0, rad(turn or 0), 0)
end

-- A picture of the stage that hangs still in the air.
function W.sprite(
	at: Vector3,
	size: number,
	name: string,
	colour: number,
	clear: number?,
	glow: number?,
	turn: number?
)
	local p = W.part(
		V(0.1, 0.1, 0.1),
		CFrame.new(at),
		W.hex(0xFFFFFF),
		nil,
		{ Transparency = 1, CastShadow = false }
	)
	local e = Instance.new("ParticleEmitter")
	W.Stage.Fx:Sprite(e, name)
	e.Rate, e.Speed, e.Lifetime = 0, NumberRange.new(0), NumberRange.new(500)
	e.Size, e.Transparency = NumberSequence.new(size), NumberSequence.new(clear or 0)
	e.LightEmission, e.LightInfluence, e.Brightness = glow or 1, 0, 1
	e.Rotation, e.RotSpeed, e.Color =
		NumberRange.new(turn or 0), NumberRange.new(0), ColorSequence.new(W.hex(colour))
	e.Parent = p
	e:Emit(1)
	return e
end

-- One golden light: a warm core in a soft glow.
function W.light(at: Vector3, size: number, more)
	local o = more or {}
	W.part(
		V(size, size, size),
		CFrame.new(at),
		W.hex(o.core or 0xC86400),
		Enum.Material.Neon,
		{ Shape = Enum.PartType.Ball, CastShadow = false }
	)
	W.sprite(at, size * 2.6, "glow", o.glow or 0xFFA010, 0.25, 0.7)
	W.sprite(at, size * 2.4, "spark", 0xFFE9A0, 0.1, 1, 12)
	if o.lamp then
		local p = W.part(
			V(0.1, 0.1, 0.1),
			CFrame.new(at),
			W.hex(0xFFFFFF),
			nil,
			{ Transparency = 1, CastShadow = false }
		)
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness = W.hex(0xFFC04A), size * 14, o.lamp
		lamp.Parent = p
	end
end

-- So many lights in a ring around somebody.
function W.ring(at: Vector3, radius: number, count: number, size: number, o)
	o = o or {}
	for i = 1, count do
		local a = i / count * 2 * pi + (o.turn or 0)
		W.light(
			at
				+ V(
					cos(a) * radius,
					sin(a * 2 + 1) * radius * (o.wave or 0.12),
					sin(a) * radius * (o.flat or 1)
				),
			size,
			o
		)
	end
end

-- Lights on an arc that stands upright, in degrees from the right side over the top.
function W.halo(
	at: Vector3,
	wide: number,
	high: number,
	count: number,
	from: number,
	to: number,
	size: number,
	o
)
	for i = 1, count do
		local a = rad(from + (to - from) * (if count == 1 then 0.5 else (i - 1) / (count - 1)))
		W.light(at + V(cos(a) * wide, sin(a) * high, (o and o.z or 0)), size, o)
	end
end

-- A round hill with an ink line, its top `high` above its foot.
function W.hills()
	for i, colour in { 0x6FD04B, 0x57BE4A, 0x84D957 } do
		W.recipe("toon/wp_hill" .. i, function(make)
			local Shape = make.Shape
			local b = Shape.ball(V(120, 70, 90), 7):Paint(colour)
			b:Lumps(5, 50, i)
			b:Split(function(x, y, z)
				return W.soft(x + y, z, 40, i) - 0.2
			end, ({ 0x8CE05A, 0x74CF55, 0xA2E968 })[i])
			return make.Craft.toon(b, { unit = 90, strokes = 0, line = 0.5 })
		end)
	end
end

-- The size somebody had a moment ago: the same body, larger, hardly there. Call at the very end.
function W.ghost(
	line: string,
	form: number,
	size: number,
	at: CFrame,
	clear: number,
	colour: number,
	look,
	material
)
	local before = {}
	for _, d in W.s.workspace:GetDescendants() do
		before[d] = true
	end
	local pet = W.pet(line, form, size, at)
	if look then
		pet:LookAt(look)
	end
	W.run(1)
	for _, d in W.s.workspace:GetDescendants() do
		if not before[d] and d:IsA("BasePart") and d.Transparency < 1 then
			d.Transparency, d.CastShadow, d.Color, d.Material =
				clear, false, W.hex(colour), material or Enum.Material.Neon
			if d:IsA("MeshPart") then
				pcall(function()
					d.TextureID = ""
				end)
				pcall(function()
					d.TextureContent = Content.none
				end)
			end
		elseif
			not before[d]
			and (d:IsA("SurfaceAppearance") or d:IsA("ParticleEmitter") or d:IsA("Decal") or d:IsA("Texture"))
		then
			d:Destroy()
		end
	end
	return pet
end

-- Three heroes for a crowd.
function W.looks()
	local function other(base, colours, face, drop)
		local look = {
			colours = table.clone(base.colours),
			face = table.clone(base.face),
			pieces = {},
			body = base.body,
		}
		for key, value in colours do
			look.colours[key] = value
		end
		for key, value in face or {} do
			look.face[key] = value
		end
		for _, piece in base.pieces do
			if piece ~= drop then
				table.insert(look.pieces, piece)
			end
		end
		return look
	end
	W.storm, W.fall = W.Looks.storm, W.Looks.fall
	W.mint = other(
		W.Looks.storm,
		{
			skin = 0xB97A4E,
			hair = 0x2B2440,
			tip = 0x35D0B5,
			main = 0xFFF1C9,
			second = 0x1F8A7A,
			accent = 0xFFB52E,
			glow = 0x8CFFD2,
		},
		{ eye = 0x2FA88F, eye2 = 0xB9FF8A },
		"wings/starfeather"
	)
	W.sun = other(
		W.Looks.fall,
		{
			skin = 0xFFE0C8,
			hair = 0xFFC145,
			tip = 0xFF7A3D,
			main = 0xFFFFFF,
			second = 0xE0476B,
			accent = 0x4FC3FF,
		},
		{ eye = 0x3C6FD1, eye2 = 0x8FD6FF }
	)
end
