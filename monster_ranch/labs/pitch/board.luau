--[[
	A board of painted squares, in the light of the ranch, at four hours: how does paint arrive on the screen?
	Run it on the Client of the film's Studio (execute_luau) while `python labs/pitch/board.py <name> <seconds>` takes pictures.

	Rows from above: the code (hour 2 bits, number of the try 3 bits, white = 1); the hero's surface with its normal half up,
	to the camera, up, left, right; paint on Neon (ink, effects); paint on SmoothPlastic to the camera, up, left, right.
	Columns: 17 greys, 17 colours.
]]
local TRIES: { number } = _G.BoardTries or { 1.8, 2.1, 2.4, 2.7, 3 }
local HOURS: { string } = _G.BoardHours or { "day", "evening", "night", "dawn" }
local HOLD = 1.6

local V, RS, AS = workspace, game:GetService("RunService"), game:GetService("AssetService") :: any
local Http = game:GetService("HttpService")
local COLOURS = {
	"fff8ee",
	"ffe6d6",
	"f7cfb2",
	"d9a27c",
	"a9743f",
	"6b4226",
	"ffca52",
	"ff8a2a",
	"e22626",
	"8c1c1c",
	"3c1e6e",
	"14183c",
	"1f6f78",
	"4fb6d8",
	"ff6f91",
	"6fbf5a",
	"d9c8ff",
}
local paint = {}
for i = 0, 16 do
	local v = math.min(255, i * 16)
	table.insert(paint, Color3.fromRGB(v, v, v))
end
for _, hex in COLOURS do
	table.insert(paint, Color3.fromHex(hex))
end

local old = V:FindFirstChild("Board")
if old then
	old:Destroy()
end
local folder = Instance.new("Folder")
folder.Name, folder.Parent = "Board", V

local FRONT, UP, LEFT, RIGHT =
	Vector3.new(0, 0, 1), Vector3.new(0, 1, 0), Vector3.new(-1, 0, 0), Vector3.new(1, 0, 0)

-- One mesh of rows; each row has its own normal, each square its own colour (vertex paint and a place in the picture)
local function rows(list: { { any } }, colours: { Color3 }): any
	local mesh = AS:CreateEditableMesh()
	for _, row in list do
		local y, normal = row[1], mesh:AddNormal(row[2])
		for i, c in colours do
			local x = i - 1 - #colours / 2
			local a, b = mesh:AddVertex(Vector3.new(x, y, 0)), mesh:AddVertex(Vector3.new(x + 0.98, y, 0))
			local d, e =
				mesh:AddVertex(Vector3.new(x + 0.98, y + 1.6, 0)), mesh:AddVertex(Vector3.new(x, y + 1.6, 0))
			local id, uv = mesh:AddColor(c, 1), mesh:AddUV(Vector2.new((i - 0.5) / #colours, 0.5))
			for _, f in { mesh:AddTriangle(a, b, d), mesh:AddTriangle(a, d, e) } do
				mesh:SetFaceColors(f, { id, id, id })
				mesh:SetFaceNormals(f, { normal, normal, normal })
				mesh:SetFaceUVs(f, { uv, uv, uv })
			end
		end
	end
	return mesh
end

local function part(mesh: any, material: Enum.Material, colour: Color3): any
	local p = AS:CreateMeshPartAsync(Content.fromObject(mesh))
	p.Anchored, p.CanCollide, p.CanQuery, p.CastShadow, p.DoubleSided = true, false, false, false, true
	p.Material, p.Color, p.Parent = material, colour, folder
	return p
end

local function picture(colours: { Color3 }): any
	local n = #colours
	local image = AS:CreateEditableImage({ Size = Vector2.new(n * 8, 8) })
	local pixels = buffer.create(n * 8 * 8 * 4)
	for y = 0, 7 do
		for x = 0, n * 8 - 1 do
			local c, at = colours[x // 8 + 1], (y * n * 8 + x) * 4
			buffer.writeu8(pixels, at, math.round(c.R * 255))
			buffer.writeu8(pixels, at + 1, math.round(c.G * 255))
			buffer.writeu8(pixels, at + 2, math.round(c.B * 255))
			buffer.writeu8(pixels, at + 3, 255)
		end
	end
	image:WritePixelsBuffer(Vector2.zero, Vector2.new(n * 8, 8), pixels)
	return Content.fromObject(image)
end

local GREY = Color3.fromHex("8e8e8e")
local hero = part(
	rows(
		{ { 5.6, Vector3.new(0, 0.7, 0.7).Unit }, { 3.8, FRONT }, { 2, UP }, { 0.2, LEFT }, { -1.6, RIGHT } },
		paint
	),
	Enum.Material.Neon,
	GREY
)
local neon = part(rows({ { -3.4, FRONT } }, paint), Enum.Material.Neon, GREY)
local plastic = part(
	rows({ { -5.2, FRONT }, { -7, UP }, { -8.8, LEFT }, { -10.6, RIGHT } }, paint),
	Enum.Material.SmoothPlastic,
	Color3.new(1, 1, 1)
)
local WHITE, BLACK = picture({ Color3.new(1, 1, 1) }), picture({ Color3.new() })
local surface = AS:CreateSurfaceAppearanceAsync({
	ColorMap = picture(paint),
	EmissiveMask = WHITE,
	RoughnessMap = if _G.BoardOld then nil else BLACK,
})
surface.Color = Color3.new(0.56, 0.56, 0.56)
surface.Parent = hero

local back = Instance.new("Part")
back.Anchored, back.CastShadow, back.CanCollide, back.Material, back.Color, back.Size =
	true, false, false, Enum.Material.Neon, Color3.new(), Vector3.new(300, 300, 1)
back.Parent = folder
local bits = {}
for i = 1, 6 do
	local bit = Instance.new("Part")
	bit.Anchored, bit.CastShadow, bit.CanCollide, bit.Material, bit.Size, bit.Parent =
		true, false, false, Enum.Material.Neon, Vector3.new(1.6, 1.6, 0.1), folder
	bits[i] = bit
end
local function code(n: number)
	for i, bit in bits do
		bit.Color = if i == 6 or bit32.btest(n, 2 ^ (i - 1)) then Color3.new(1, 1, 1) else Color3.new()
	end
end

local cam = V.CurrentCamera
RS:BindToRenderStep("Board", 5000, function()
	cam.FieldOfView = 44
	local at = cam.CFrame
	hero.CFrame = at * CFrame.new(0, 0, -30) -- a mesh part keeps the origin of its mesh
	neon.CFrame = at * CFrame.new(0, 0, -30)
	plastic.CFrame = at * CFrame.new(0, 0, -30)
	back.CFrame = at * CFrame.new(0, 0, -60)
	for i, bit in bits do
		bit.CFrame = at * CFrame.new(-17 + i * 3, 10, -30)
	end
end)

_G.BoardLog = {}
task.spawn(function()
	for h, hour in HOURS do
		repeat
			task.wait(0.1)
		until V:GetAttribute("PitchState") == "ready"
		code(0)
		V:SetAttribute("PitchState", "")
		V:SetAttribute(
			"Pitch",
			Http:JSONEncode({
				{
					name = "board",
					seconds = HOLD * #TRIES + 1.5,
					hour = hour,
					mama = false,
					me = { 47, 0, 40, 0 },
					gone = { "toon/lantern" },
					wait = 0.2,
					patience = 20,
					looks = "toon",
					cam = { { t = 0, eye = { 1, 90, 22 }, at = { 1, 90, 6 }, fov = 44 } },
					acts = { { t = 0, act = "mark" } },
				},
			})
		)
		repeat
			task.wait(0.05)
		until V:GetAttribute("PitchState") == "runs"
		task.wait(0.6)
		local L = game:GetService("Lighting")
		local cc = L:FindFirstChildOfClass("ColorCorrectionEffect")
		table.insert(
			_G.BoardLog,
			string.format(
				"%s sun %.2f shade %s mirror %.2f contrast %.2f colour %.2f expo %.2f tint %s",
				hour,
				L.Brightness,
				L.OutdoorAmbient:ToHex(),
				L.EnvironmentSpecularScale,
				cc and cc.Contrast or 0,
				cc and cc.Saturation or 0,
				L.ExposureCompensation,
				cc and cc.TintColor:ToHex() or ""
			)
		)
		for i, strength in TRIES do
			surface.EmissiveStrength = strength
			task.wait(0.15)
			code((h - 1) + i * 4)
			task.wait(HOLD - 0.15)
			code(0)
		end
	end
	RS:UnbindFromRenderStep("Board")
	folder:Destroy()
	table.insert(_G.BoardLog, "done")
end)
return "size of hero mesh "
	.. tostring(hero.Size)
	.. " neon "
	.. tostring(neon.Size)
	.. " plastic "
	.. tostring(plastic.Size)
