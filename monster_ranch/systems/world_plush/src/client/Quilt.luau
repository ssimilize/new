--[[
		Quilt: the ground of Plush Hills is a cushion like a flower, twelve petals around a tufted heart. Somebody has made it her
	bed: it goes up and down with her breath, her feet look out below, and whoever comes home from above falls towards her
	face. She wakes up for that. The petals are curious: they lean towards whoever comes, and flap when the zip gives.

	Where the way goes through there is a zip. A mouse pulls it along as the flyer comes nearer, and half a second before he is there it flies open.
	At the bang: stuffing, and the stars that were in it.
]]

type Any = any

local TAU = 2 * math.pi
local OUTER, INNER = { radius = 242, count = 12 }, { radius = 114, count = 8 }
local REACH = 700 -- studs up and down in which it breathes
local BREATH = 8 -- beats for in and out
local BED = -0.21 -- where she lies, in turns from the zip
local OPEN = 40 -- studs each half goes aside
local LEAN = math.rad(15) -- how far a petal leans towards the flyer
local ROOT = 158 -- studs from the tower to where a petal bends
local SOON = 0.6 -- seconds before the flyer is there: at the floor the picture stands for a second, and must not be cloth

-- Who is on it: name, angle in turns from the zip, radius, scale, yaw in degrees.
local ABOVE = {
	{ "plush/tree", 0.11, 288, 3.4, 0 },
	{ "plush/bunny", 0.17, 228, 3.2, 140 },
	{ "plush/spool", 0.32, 282, 2.6, 40 },
	{ "plush/tree", 0.46, 288, 3.8, 0 },
	{ "plush/elephant", 0.6, 240, 3.4, -90 },
	{ "plush/tree", 0.9, 284, 3, 0 },
}
-- Who hangs below it. drop = studs below the quilt. Few: from below the cloth itself is the picture.
local BELOW = {

	{ "plush/mobile", 0.5, 236, 1.3, 0, 12 },
}

local Quilt = {}

local function add(place: Any, name: string, row: Any): Any
	local quilt = place.Data.quilt
	row.thing = place:Put(name, CFrame.new(0, -4000, 0), { scale = row.scale or 1, shadow = false })
	table.insert(quilt.riders, row)
	return row
end

-- How high the blanket is at an angle from the zip and a radius: her belly is nearer to the middle.
local function heave(quilt: Any, angle: number, radius: number): number
	local far = math.abs((angle - BED + 0.5) % 1 - 0.5)
	local belly = math.max(0, 1 - far * 4) * (if radius < 180 then 1 else 0.35)
	return (3.5 + 13 * belly) * quilt.lung + 12 * belly
end

-- How far the petal at this angle leans, radians, up is above 0. The one with the zip stays, and so does the one she lies on.
local function lean(quilt: Any, angle: number): number
	local zip = math.abs((angle + 0.5) % 1 - 0.5)
	local bed = math.abs((angle - BED + 0.5) % 1 - 0.5)
	local free = math.clamp((zip - 0.04) * 24, 0, 1) * math.clamp((bed - 0.02) * 12, 0, 1)
	local wave = 0.05 * math.sin(quilt.clock * 1.7 - zip * 14)
	return free * (LEAN * quilt.near + wave + quilt.flap * math.cos(zip * 9))
end

local function put(place: Any, row: Any)
	local quilt = place.Data.quilt
	local a = (row.angle + quilt.base) * TAU
	local up = if row.still then 0 else heave(quilt, row.angle, row.radius)
	local turn = row.turn or CFrame.identity
	if not row.still and row.radius > 180 then
		local tilt = lean(quilt, row.angle)
		if row.petal then
			-- It bends where it is sewn to the heart.
			turn = CFrame.new(0, 0, ROOT - row.radius)
				* CFrame.Angles(-tilt, 0, 0)
				* CFrame.new(0, 0, row.radius - ROOT)
		else
			up += math.sin(tilt) * (row.radius - ROOT)
			turn = CFrame.Angles(-tilt, 0, 0) * turn
		end
	end
	row.thing:PivotTo(
		CFrame.new(math.cos(a) * row.radius, place.Floor + (row.dy or 0) + up, math.sin(a) * row.radius)
			* CFrame.Angles(0, math.pi / 2 - a, 0)
			* turn
	)
end

function Quilt.Build(place: Any)
	local quilt = {
		base = 0,
		lung = 0,
		near = 0,
		flap = 0,
		riders = {},
		even = 0,
		zip = { open = 0, x = -58 },
		clock = 0,
	} :: Any
	place.Data.quilt = quilt
	quilt.zip.in_ = add(place, "plush/zip_in", { angle = 0, radius = OUTER.radius, still = true })
	quilt.zip.out = add(place, "plush/zip_out", { angle = 0, radius = OUTER.radius, still = true })
	quilt.zip.slider = add(place, "plush/slider", { angle = 0, radius = OUTER.radius, still = true })
	for index = 2, OUTER.count do
		add(
			place,
			if index % 2 == 0 then "plush/quilt" else "plush/quilt_heart",
			{ angle = (index - 1) / OUTER.count, radius = OUTER.radius, petal = true }
		)
	end
	for index = 1, INNER.count do
		add(place, "plush/quilt_in", { angle = (index - 0.5) / INNER.count, radius = INNER.radius })
	end
	-- Her head lies on the blanket's edge and looks up, a little towards the middle.
	local lie = CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(-66), 0, 0)
	add(place, "plush/sleeper", { angle = BED, radius = 256, dy = 54, scale = 1.3, turn = lie, still = true })
	quilt.face = add(
		place,
		"plush/sleeper_nap",
		{ angle = BED, radius = 256, dy = 54, scale = 1.3, turn = lie, still = true }
	)
	-- Her feet do not know that they can be seen.
	quilt.feet = {}
	for index = 1, 2 do
		quilt.feet[index] = add(place, "plush/foot", {
			angle = -0.13 - index * 0.036,
			radius = 190 + index * 16,
			dy = -66,
			scale = 1.35,
			still = true,
		})
	end
	for _, row in { table.unpack(ABOVE, 1, place:Few(#ABOVE)) } do
		add(place, row[1], {
			angle = row[2],
			radius = row[3],
			scale = row[4],
			dy = 9,
			turn = CFrame.Angles(0, math.rad(row[5]), 0),
		})
	end
	for _, row in { table.unpack(BELOW, 1, place:Few(#BELOW)) } do
		add(place, row[1], {
			angle = row[2],
			radius = row[3],
			scale = row[4],
			dy = -row[6],
			turn = CFrame.Angles(0, math.rad(row[5]), 0),
			swing = true,
		})
	end
	for _, row in quilt.riders do
		put(place, row)
	end
	quilt.built = true
end

-- The zip sits where the way goes through.
function Quilt.Gate(place: Any, at: Vector3)
	local quilt = place.Data.quilt
	quilt.base = math.atan2(at.Z, at.X) / TAU
	for _, row in quilt.riders do
		put(place, row)
	end
end

local function zip(place: Any, quilt: Any, eye: Vector3, dt: number)
	local z = quilt.zip
	if z.since then
		z.since += dt
		z.open = OPEN * (1 - math.exp(-6 * z.since) * math.cos(9 * z.since))
		z.x = math.min(74, z.x + 420 * dt)
	else
		-- As the flyer comes nearer the mouse pulls harder. It does not help, and then, just in time, it does.
		local far = (eye - z.in_.thing:GetPivot().Position).Magnitude
		local near = math.clamp(1 - (far - 60) / 420, 0, 1)
		z.x = -58 + 96 * near + 2 * math.sin(quilt.clock * 9) * near
		z.open = 2.5 * near
		local speed = if z.far and dt > 0 then (z.far - far) / dt else 0
		z.far = far
		if speed > 60 and far < 400 and far / speed < SOON then
			z.since = 0
			if place.Stage.Sound then
				place.Stage.Sound:Play("rip")
			end
		end
	end
	z.in_.turn = CFrame.new(0, 0, -z.open)
	z.out.turn = CFrame.new(0, 0, z.open)
	local swing = if z.since
		then 1.1 * math.exp(-0.7 * z.since) * math.sin(z.since * 5)
		else 0.12 * math.sin(quilt.clock * 9)
	z.slider.turn = CFrame.new(z.x, 0, if z.since then -z.open - 4 else 0) * CFrame.Angles(0, 0, swing)
	put(place, z.in_)
	put(place, z.out)
	put(place, z.slider)
end

function Quilt.Step(place: Any, beat: number, dt: number)
	local quilt = place.Data.quilt
	if not (quilt and quilt.built) then
		return
	end
	local eye = place:Eye()
	local away = eye.Y - place.Floor
	if math.abs(away) > REACH then
		return
	end
	quilt.clock += dt
	quilt.lung = math.sin(beat / BREATH * TAU)
	zip(place, quilt, eye, dt)
	-- Towards the flyer, above or below; when the zip gives, a flap that runs around and dies.
	local since = quilt.zip.since
	quilt.near = math.clamp(1 - (math.abs(away) - 60) / 460, 0, 1)
		* math.sign(away)
		* (if since then math.exp(-3 * since) else 1)
	quilt.flap = if since then -0.3 * math.sign(away) * math.exp(-1.6 * since) * math.sin(since * 9) else 0
	for index, foot in quilt.feet do
		-- Soles down, toes towards whoever comes; now and then a toe itches.
		local itch = math.max(0, math.sin(beat / 4 * TAU + index * 0.8)) ^ 6
		foot.turn = CFrame.Angles(0, math.rad(-90 + (index - 1.5) * 24), 0)
			* CFrame.Angles(math.rad(62) + 0.25 * itch, 0, 0.1 * math.sin(beat / 2 + index))
		put(place, foot)
	end
	-- Half of the others in every frame.
	quilt.even = 1 - quilt.even
	for index, row in quilt.riders do
		if index % 2 == quilt.even and not row.still then
			if row.swing then
				row.turn = CFrame.Angles(0, beat * 0.08 + index, 0)
					* CFrame.Angles(0.05 * math.sin(beat * 0.8 + index), 0, 0)
			end
			put(place, row)
		end
	end
	-- She wakes up when somebody is above her.
	local face = quilt.face
	local spot = face.thing:GetPivot().Position
	local awake = away > 20 and (eye - spot).Magnitude < 640
	if awake ~= (face.thing.Name == "plush/sleeper_wake") then
		face.thing = place:Swap(face.thing, if awake then "plush/sleeper_wake" else "plush/sleeper_nap")
		put(place, face)
	end
	local breath = math.floor(beat / BREATH)
	if not awake and away > -40 and breath ~= quilt.breath then
		quilt.breath = breath
		place.Stage.Fx:Burst("zzz", spot + Vector3.yAxis * 60, { size = 9 })
	end
end

function Quilt.Burst(place: Any, cframe: CFrame, up: boolean)
	local quilt = place.Data.quilt
	if quilt and quilt.zip and not quilt.zip.since then
		quilt.zip.since = 0
		if place.Stage.Sound then
			place.Stage.Sound:Play("rip")
		end
	end
	local fx = place.Stage.Fx
	fx:Burst("feathers", cframe.Position, { colour = place.Colours.base, size = if up then 5 else 3 })
	fx:Burst("stars", cframe.Position, { size = if up then 6 else 3 })
	if up then
		fx:Burst("snow", cframe.Position, { size = 5 })
	end
	fx:Wave(cframe.Position, { size = 5, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

return Quilt
