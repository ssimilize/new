--[[
	Skins: the nine crafts of the interface, one row per world (content/Worlds): colours, fonts, how it moves and
	what its stickers are made of. Shape and place of a control never depend on the skin, only this does.

	  tones    for every kind of surface { top, bottom, side, rim, text }: paper = panels, card = things on a panel,
	           main = the button to press, soft = the other buttons, well = sunken tracks, dark = tags over the world,
	           good, bad
	  head     font of headlines and numbers { family, weight, size factor }        body = everything else
	  line     thickness of the outline (0 = this craft draws none)      corner = roundness of panels
	  pitch    of the sound of a press
	  spring   { swings a second, damping } of a press; fps = poses a second (Clay)
	  dress    lays the craft's own details over a face: see Sticker
]]

local Content = game:GetService("ReplicatedStorage").Content
local Dreams = require(Content.Dreams)
local Worlds = require(Content.Worlds)

local Make = require(script.Parent.Make)
local Paint = require(script.Parent.Paint)

local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function mix(a: Color3, b: Color3, u: number): Color3
	return a:Lerp(b, u)
end

local function grey(colour: Color3): Color3
	local value = colour.R * 0.3 + colour.G * 0.59 + colour.B * 0.11
	return Color3.new(value, value, value)
end

local function numbers(...: number): NumberSequence
	local keys, list = {}, { ... }
	for index = 1, #list, 2 do
		table.insert(keys, NumberSequenceKeypoint.new(list[index], list[index + 1]))
	end
	return NumberSequence.new(keys)
end

local function colours(...: any): ColorSequence
	local keys, list = {}, { ... }
	for index = 1, #list, 2 do
		table.insert(keys, ColorSequenceKeypoint.new(list[index], list[index + 1]))
	end
	return ColorSequence.new(keys)
end

-- The icons' own colours; every skin bends them its way.
local ICONS = {
	gold = rgb(0xFFC933),
	cream = rgb(0xFFF1D6),
	coral = rgb(0xFF7F6B),
	sky = rgb(0x54B9FF),
	leaf = rgb(0x6BD14F),
	grape = rgb(0xA06BFF),
	red = rgb(0xFF5A5F),
	clay = rgb(0xE08A4B),
	steel = rgb(0x9FB0C8),
	white = WHITE,
	aqua = rgb(0x4FE0D2),
	orange = rgb(0xFF9A2E),
}

local function tone(top: number, bottom: number, side: number, rim: number, text: number)
	return { top = rgb(top), bottom = rgb(bottom), side = rgb(side), rim = rgb(rim), text = rgb(text) }
end

local Skins = { List = {}, ById = {} } :: any

-- ─── Pieces the crafts share ────────────────────────────────────────────────────────

local function corner(radius: any)
	return Make("UICorner", { CornerRadius = radius })
end

local function stroke(colour: Color3, thickness: number, options: any?)
	local o = options or {}
	return Make("UIStroke", {
		Color = colour,
		Thickness = thickness,
		Transparency = o.alpha or 0,
		ZIndex = o.z or 1,
		BorderStrokePosition = if o.inner
			then Enum.BorderStrokePosition.Inner
			else Enum.BorderStrokePosition.Outer,
		BorderOffset = UDim.new(0, o.offset or 0),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Children = { o.children },
	})
end

-- A shadow inside the face; x and y move it, so light can come from above.
local function inset(colour: Color3, alpha: number, blur: number, x: number, y: number, z: number?)
	return Make("UIShadow", {
		Inset = true,
		Color = colour,
		Transparency = alpha,
		BlurRadius = UDim.new(0, blur),
		Offset = UDim2.fromOffset(x, y),
		ZIndex = z or -1,
	})
end

-- A material over the whole face.
local function material(s: any, name: string, tile: number, alpha: number, options: any?)
	local o = options or {}
	local content, size = Paint.tile(name)
	if not content then
		return false
	end
	return Make("ImageLabel", {
		Name = "Material",
		Size = UDim2.fromScale(1, 1),
		ImageContent = content,
		ImageColor3 = o.colour or WHITE,
		ImageTransparency = alpha,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(tile, tile * (size :: Vector2).Y / (size :: Vector2).X),
		ZIndex = o.z or 0,
		Children = { s.corner(), o.fade },
	})
end

local function patch(props: any)
	props.Name = props.Name or "Detail"
	local inner = props.Children
	props.Children = { corner(props.Radius or UDim.new(0.5, 0)), inner }
	props.Radius = nil
	return Make("Frame", props)
end

local function skin(id: string, row: any)
	local world = Worlds.ById[id]
	row.id = id
	row.craft = row.craft or id -- a dream wears the stickers of another world
	row.world = world
	row.ink = row.ink or world.colours.ink
	row.accent = row.accent or world.colours.accent
	row.text = row.tones.paper.text
	-- What cannot be pressed now: the same sticker without its colour.
	local paper, well = row.tones.paper, row.tones.well
	row.tones.plain = row.tones.card -- the quiet button
	row.tones.off = {
		top = mix(paper.bottom, well.bottom, 0.6),
		bottom = mix(paper.bottom, well.top, 0.8),
		side = mix(well.top, well.side, 0.45),
		rim = mix(paper.bottom, well.rim, 0.5),
		text = mix(paper.text, paper.bottom, 0.45),
	}
	row.muted = mix(row.text, row.tones.paper.bottom, 0.3)
	row.dim = row.dim or row.ink
	row.icons = {}
	for name, colour in ICONS do
		row.icons[name] = if row.bend then row.bend(colour, name) else colour
	end
	row.iconLight = row.iconLight or rgb(0xFFFDF5)
	row.iconLine = row.iconLine or row.ink
	table.insert(Skins.List, row)
	Skins.ById[id] = row
end

local CENTRE = Vector2.new(0.5, 0.5)

-- ─── The nine ───────────────────────────────────────────────────────────────────────

do -- Toon: thick ink, two flat tones, half-tone dots, a comic shine
	skin("toon", {
		pitch = 1,
		head = { "LuckiestGuy", 400, 1 },
		body = { "FredokaOne", 400, 1 },
		line = 4,
		corner = 20,
		spring = { 5.5, 0.38 },
		tones = {
			paper = tone(0xFFFDF5, 0xFFF3D6, 0x1B1B2F, 0x1B1B2F, 0x1B1B2F),
			card = tone(0xFFFFFF, 0xFFF6E0, 0xE9D9B4, 0x1B1B2F, 0x1B1B2F),
			main = tone(0xFFDB3D, 0xFFB81C, 0xC97A00, 0x1B1B2F, 0x1B1B2F),
			soft = tone(0x5CC6FF, 0x2EA2F5, 0x1770BD, 0x1B1B2F, 0xFFFFFF),
			well = tone(0xE3D5B3, 0xEFE3C6, 0x1B1B2F, 0x1B1B2F, 0x1B1B2F),
			dark = tone(0xFFFDF5, 0xFFF0CB, 0x1B1B2F, 0x1B1B2F, 0x1B1B2F),
			good = tone(0x7FE052, 0x57C22E, 0x2F8A12, 0x1B1B2F, 0xFFFFFF),
			bad = tone(0xFF7A70, 0xF5474D, 0xB01F2F, 0x1B1B2F, 0xFFFFFF),
		},
		dress = function(s: any): { any }
			local list: { any } = {}
			if s.shape == "panel" then
				table.insert(
					list,
					material(s, "dots", 14, 0.45, {
						colour = rgb(0xFFD98A),
						fade = Make(
							"UIGradient",
							{ Rotation = 38, Transparency = numbers(0, 1, 0.6, 1, 1, 0) }
						),
					})
				)
			elseif s.shape == "button" or s.shape == "round" or s.shape == "thumb" then
				table.insert(
					list,
					material(s, "dots", 9, 0.6, {
						fade = Make(
							"UIGradient",
							{ Rotation = -125, Transparency = numbers(0, 1, 0.45, 1, 1, 0) }
						),
					})
				)
				local thumb = s.shape == "thumb"
				table.insert(
					list,
					patch({
						Name = "Shine",
						Size = UDim2.fromOffset(if thumb then 20 else 12, if thumb then 8 else 5),
						Position = if s.shape == "button"
							then UDim2.fromOffset(16, 8)
							else UDim2.fromScale(0.24, 0.22),
						AnchorPoint = CENTRE,
						Rotation = if s.shape == "button" then 0 else -42,
						BackgroundTransparency = 0.05,
						ZIndex = 1,
					})
				)
			end
			return list
		end,
	})
end

do -- Jelly: clear, glossy, light collects at the bottom, wobbles after every touch
	skin("jelly", {
		pitch = 1.35,
		head = { "FredokaOne", 400, 1 },
		body = { "FredokaOne", 400, 1 },
		line = 0,
		corner = 30,
		spring = { 3.6, 0.16 },
		glass = 0.08,
		bend = function(colour)
			local h, s, v = colour:ToHSV()
			return Color3.fromHSV(h, math.min(1, s * 1.08), math.min(1, v * 1.05))
		end,
		tones = {
			paper = tone(0xFFF1FA, 0xFFC9EA, 0xE05BB0, 0xFF8FCB, 0x5B1E66),
			card = tone(0xFFFFFF, 0xFFE3F5, 0xF49BD2, 0xFFB0DD, 0x5B1E66),
			main = tone(0xFF7DBB, 0xFF2E8E, 0xB60F68, 0xFFB6DC, 0xFFFFFF),
			soft = tone(0x5BF2E3, 0x12C7BE, 0x07847F, 0xB9FFF6, 0x0B4A55),
			well = tone(0xF0A5D6, 0xFBC9E8, 0xD978BB, 0xE48CC6, 0x5B1E66),
			dark = tone(0xFFF6FC, 0xFFC2E8, 0xC8479A, 0xFF9AD2, 0x5B1E66),
			good = tone(0xBEFF7C, 0x6FE03A, 0x3D9A17, 0xE6FFC9, 0x24520C),
			bad = tone(0xFFB36B, 0xFF6A3D, 0xB43A17, 0xFFDDB9, 0xFFFFFF),
		},
		dress = function(s: any): { any }
			if s.shape == "well" then
				return { inset(s.tone.side, 0.3, 6, 0, 3) }
			end
			local list: { any } = {
				stroke(s.tone.rim, 2, { inner = true, alpha = 0.1 }),
				inset(WHITE, 0.25, 12, 0, -7, -1),
				inset(s.tone.side, 0.55, 8, 0, 5, -2),
			}
			if s.shape == "panel" or s.shape == "button" or s.shape == "thumb" then
				table.insert(list, material(s, "bubbles", 130, 0.15))
			end
			if s.shape ~= "card" then
				local round = s.shape == "round" or s.shape == "thumb"
				table.insert(
					list,
					patch({
						Name = "Gloss",
						Size = if round
							then UDim2.fromScale(0.66, 0.34)
							else UDim2.new(1, -18, 0, if s.shape == "panel" then 22 else 13),
						Position = UDim2.new(0.5, 0, 0, 5),
						AnchorPoint = Vector2.new(0.5, 0),
						ZIndex = 1,
						Children = Make(
							"UIGradient",
							{ Rotation = 90, Transparency = numbers(0, 0.08, 1, 0.92) }
						),
					})
				)
			end
			return list
		end,
	})
end

do -- Clay: matte, no line, every corner another one, a finger pressed here
	skin("clay", {
		pitch = 0.75,
		head = { "DenkOne", 400, 1.06 },
		body = { "FredokaOne", 400, 1 },
		line = 0,
		corner = 24,
		fps = 12,
		spring = { 4, 0.45 },
		uneven = { 1.25, 0.8, 1.1, 0.7 },
		bend = function(colour)
			local h, s, v = colour:ToHSV()
			return mix(Color3.fromHSV(h, s * 0.82, v * 0.95), rgb(0xE8A878), 0.14)
		end,
		tones = {
			paper = tone(0xF9EBD6, 0xEFD7B6, 0xBE8F66, 0xD9B58C, 0x5A2A1E),
			card = tone(0xFFF7E8, 0xF6E5CB, 0xD8B48B, 0xE2C7A1, 0x5A2A1E),
			main = tone(0xEE8C5C, 0xD9683A, 0x93391A, 0xB9512A, 0xFFF6E6),
			soft = tone(0x49AAA4, 0x2B8682, 0x155350, 0x1F6A66, 0xFFF6E6),
			well = tone(0xD9B58E, 0xE5C7A4, 0xB98C61, 0xCFA97F, 0x5A2A1E),
			dark = tone(0xF9EBD6, 0xEBCFA9, 0xAC774C, 0xD9B58C, 0x5A2A1E),
			good = tone(0x9CBF5B, 0x769B38, 0x46631B, 0x5C7D28, 0xFFF6E6),
			bad = tone(0xD9594B, 0xB83A32, 0x741D1A, 0x942A25, 0xFFF6E6),
		},
		dress = function(s: any): { any }
			if s.shape == "well" then
				return { inset(rgb(0x7A4A2A), 0.55, 6, 1, 3) }
			end
			local list: { any } = {
				inset(WHITE, 0.45, 6, 2, 3, -1),
				inset(s.tone.side, 0.45, 9, -3, -5, -2),
				material(s, "clay", if s.shape == "panel" then 190 else 120, 0),
			}
			if s.shape == "button" or s.shape == "thumb" or s.shape == "panel" then
				local big = s.shape ~= "button"
				table.insert(
					list,
					patch({ -- the dent of a thumb
						Name = "Dent",
						Size = UDim2.fromOffset(if big then 26 else 18, if big then 20 else 13),
						Position = if s.shape == "thumb"
							then UDim2.fromScale(0.8, 0.27)
							else UDim2.new(1, if big then -34 else -20, 0, if big then 20 else 12),
						AnchorPoint = CENTRE,
						Rotation = -28,
						BackgroundColor3 = s.tone.bottom,
						BackgroundTransparency = 0.35,
						ZIndex = 0,
						Children = inset(s.tone.side, 0.3, 5, 1, 3),
					})
				)
			end
			return list
		end,
	})
end

-- Stitches: a stroke whose gradient repeats, so it is there and not there.
local function seam(colour: Color3, inwards: number, thickness: number)
	return stroke(colour, thickness, {
		z = 3,
		inner = true,
		offset = -inwards,
		children = Make("UIGradient", {
			Rotation = 45,
			TileMode = Enum.GradientTileMode.Repeat,
			Scale = 0.045,
			Transparency = numbers(0, 0, 0.58, 0, 0.62, 1, 0.96, 1, 1, 0),
		}),
	})
end

local function sewnButton(position: UDim2, size: number, colour: Color3, thread: Color3)
	local function hole(x: number)
		return patch({
			Size = UDim2.fromScale(0.2, 0.2),
			Position = UDim2.fromScale(x, 0.5),
			AnchorPoint = CENTRE,
			BackgroundColor3 = thread,
		})
	end
	return patch({
		Name = "SewnButton",
		Size = UDim2.fromOffset(size, size),
		Position = position,
		AnchorPoint = CENTRE,
		Rotation = 24,
		BackgroundColor3 = colour,
		ZIndex = 2,
		Children = {
			stroke(mix(colour, BLACK, 0.18), 2, { inner = true }),
			patch({
				Size = UDim2.fromScale(0.3, 0.09),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = CENTRE,
				ZIndex = 2,
			}),
			hole(0.33),
			hole(0.67),
		},
	})
end

do -- Plush: felt with a dashed seam, held by a button with two holes
	local plum, honey = rgb(0x6B4A7A), rgb(0xFBD46D)
	skin("plush", {
		pitch = 0.85,
		head = { "FredokaOne", 400, 1.02 },
		body = { "FredokaOne", 400, 1 },
		line = 0,
		corner = 26,
		spring = { 3.8, 0.4 },
		bend = function(colour)
			return mix(colour, rgb(0xFFEFF6), 0.24)
		end,
		tones = {
			paper = tone(0xFFF6EE, 0xFFEBDD, 0xDDB9A6, 0xE9A9BE, 0x6B4A7A),
			card = tone(0xFFFFFF, 0xFFF3EC, 0xEBCFC2, 0xF1BFD0, 0x6B4A7A),
			main = tone(0xFAAAC7, 0xF08BB0, 0xB9557D, 0xFFF1F6, 0x5A2347),
			soft = tone(0xB4E0AE, 0x97CF92, 0x5E9560, 0xF4FFF1, 0x2D5A38),
			well = tone(0xEBD0DB, 0xF5E0E8, 0xD9B0C1, 0xE2BCCB, 0x6B4A7A),
			dark = tone(0xFFF6EE, 0xFFE6E0, 0xCBA0A6, 0xE9A9BE, 0x6B4A7A),
			good = tone(0xA9DFA0, 0x86C97F, 0x4E8C4C, 0xF4FFF1, 0x23502C),
			bad = tone(0xF69A8C, 0xE8776C, 0xA8443F, 0xFFEDE6, 0x5B1713),
		},
		dress = function(s: any): { any }
			if s.shape == "well" then
				return { inset(plum, 0.72, 5, 0, 2) }
			end
			local inwards = if s.shape == "panel"
				then 8
				elseif s.shape == "tag" or s.shape == "card" then 4
				else 5
			local list: { any } = {
				material(s, "felt", 110, 0.05),
				inset(s.tone.side, 0.6, 5, 0, -3),
				seam(s.tone.rim, inwards, if s.shape == "panel" then 3 else 2),
			}
			if s.shape == "panel" then
				table.insert(list, sewnButton(UDim2.new(0, 27, 1, -27), 24, rgb(0xB39DE6), plum))
				table.insert(list, sewnButton(UDim2.new(1, -27, 1, -27), 24, honey, plum))
			elseif s.shape == "thumb" then
				table.insert(list, sewnButton(UDim2.fromScale(0.82, 0.2), 20, honey, plum))
			end
			return list
		end,
	})
end

do -- Foil: crumpled mirror in the lamps of a fair, light sweeps over it, confetti sticks to it
	local pink, cyan, gold = rgb(0xFF3FA4), rgb(0x35E0FF), rgb(0xFFD35A)
	skin("foil", {
		pitch = 1.5,
		head = { "Bangers", 400, 1.12 },
		body = { "FredokaOne", 400, 1 },
		line = 0,
		corner = 18,
		spring = { 6, 0.45 },
		sweep = true,
		tones = {
			paper = tone(0x3D2A92, 0x24175F, 0x0F0830, 0xFFD35A, 0xFFFFFF),
			card = tone(0x5038B0, 0x3A2789, 0x1C1250, 0xC9A8FF, 0xFFFFFF),
			main = tone(0xFFE27C, 0xFFB62E, 0xB36A00, 0xFFF3BF, 0x3B1A00),
			soft = tone(0xFF6CBB, 0xE92A92, 0x8C0C55, 0xFFC4E4, 0xFFFFFF),
			well = tone(0x140B3A, 0x21155A, 0x140B3A, 0x6A52C9, 0xFFFFFF),
			dark = tone(0x4A34AB, 0x2A1C6B, 0x0F0830, 0xFFD35A, 0xFFFFFF),
			good = tone(0x7CF5C0, 0x24CE8D, 0x0B7A50, 0xD6FFEE, 0x03341F),
			bad = tone(0xFF8A7A, 0xF23F4F, 0x8F1426, 0xFFD2CB, 0xFFFFFF),
		},
		dress = function(s: any): { any }
			if s.shape == "well" then
				return { inset(BLACK, 0.4, 5, 0, 3), stroke(s.tone.rim, 1.5, { inner = true, alpha = 0.4 }) }
			end
			local dark = s.name == "paper" or s.name == "card" or s.name == "dark"
			local shade = mix(s.tone.rim, rgb(0x9A5A00), if dark then 0.45 else 0.3)
			local list: { any } = {
				material(s, "foil", if s.shape == "panel" then 170 else 84, if dark then 0.5 else 0.12),
				stroke(WHITE, if s.shape == "panel" then 4 else 3, {
					inner = true,
					z = 2,
					children = Make("UIGradient", {
						Rotation = 20,
						Color = colours(
							0,
							s.tone.rim,
							0.22,
							WHITE,
							0.4,
							shade,
							0.62,
							s.tone.rim,
							0.78,
							WHITE,
							1,
							shade
						),
					}),
				}),
			}
			local bits: { any } = {}
			if s.shape == "panel" then
				bits = {
					{ UDim2.new(1, -24, 0, 34), pink, 30 },
					{ UDim2.new(1, -46, 0, 20), cyan, -20 },
					{ UDim2.new(1, -16, 0, 58), gold, 70 },
					{ UDim2.new(0, 20, 1, -40), cyan, 40 },
					{ UDim2.new(0, 34, 1, -20), gold, -30 },
					{ UDim2.new(0, 14, 1, -64), pink, 12 },
				}
			elseif s.shape == "thumb" then
				bits =
					{ { UDim2.fromScale(0.86, 0.3), pink, 30 }, { UDim2.fromScale(0.17, 0.72), cyan, -35 } }
			end
			for _, bit in bits do
				table.insert(
					list,
					patch({
						Name = "Confetti",
						Size = UDim2.fromOffset(10, 5),
						Position = bit[1],
						AnchorPoint = CENTRE,
						Rotation = bit[3],
						BackgroundColor3 = bit[2],
						Radius = UDim.new(0, 1),
						ZIndex = 1,
					})
				)
			end
			return list
		end,
	})
end

do -- Painted: a broad wet brush: rough ends, streaks, a drip
	local pine = rgb(0x243B35)
	skin("painted", {
		pitch = 0.9,
		head = { "PermanentMarker", 400, 1 },
		body = { "PatrickHand", 400, 1.24 },
		line = 0,
		corner = 14,
		spring = { 4.5, 0.4 },
		brush = true,
		bend = function(colour)
			local h, s, v = colour:ToHSV()
			return mix(Color3.fromHSV(h, s * 0.92, v * 0.92), rgb(0xE7C98B), 0.12)
		end,
		tones = {
			paper = tone(0xFBF6E9, 0xF1E7CC, 0xC9B98F, 0xE2D5B0, 0x243B35),
			card = tone(0xFFFDF6, 0xF6EFDC, 0xD8CBA6, 0xE2D5B0, 0x243B35),
			main = tone(0xF0693E, 0xDA4320, 0x92260D, 0xFF9C6E, 0xFFF8E8),
			soft = tone(0x3E8F6B, 0x256B4C, 0x103C29, 0x79C29D, 0xFFF8E8),
			well = tone(0xDCCFA9, 0xE8DDBE, 0xBBAA7C, 0xCDBE93, 0x243B35),
			dark = tone(0xFBF6E9, 0xEDE0BE, 0xB5A373, 0xE2D5B0, 0x243B35),
			good = tone(0x86BF5C, 0x5F9C39, 0x34611A, 0xBFE59B, 0xFFF8E8),
			bad = tone(0xB23A57, 0x8E2342, 0x540E22, 0xE07D95, 0xFFF8E8),
		},
		dress = function(s: any): { any }
			if s.shape == "well" then
				return { inset(pine, 0.7, 5, 0, 2) }
			end
			local list: { any } = {}
			local function drip(x: number, length: number, width: number)
				table.insert(
					list,
					patch({
						Name = "Drip",
						Size = UDim2.fromOffset(width, length + 10),
						Position = UDim2.new(x, 0, 1, -11),
						BackgroundColor3 = s.tone.bottom,
						ZIndex = -1,
						Children = patch({
							Size = UDim2.fromOffset(2, 5),
							Position = UDim2.new(0, 2, 1, -9),
							BackgroundTransparency = 0.3,
						}),
					})
				)
			end
			if s.shape == "thumb" then
				drip(0.24, 9, 9)
				drip(0.64, 14, 10)
			elseif s.shape == "button" then
				drip(0.8, 11, 9)
			end
			if not s.brushed then
				table.insert(list, material(s, "bristle", 220, 0.25))
				table.insert(list, inset(WHITE, 0.55, 4, 2, 3))
			end
			return list
		end,
	})
end

do -- Film: black, white and one gold thing; a strip with holes, a title card, a flicker
	local black, cream = rgb(0x0B0B0C), rgb(0xF5F1E6)
	skin("film", {
		pitch = 0.65,
		head = { "SpecialElite", 400, 0.98 },
		body = { "SpecialElite", 400, 0.98 },
		line = 3,
		corner = 6,
		spring = { 6, 0.6 },
		flicker = true,
		inner = 26, -- the strips take this much of a panel's sides
		bend = function(colour, name)
			return if name == "gold" or name == "orange"
				then rgb(0xE0B84C)
				else mix(grey(colour), WHITE, 0.12)
		end,
		tones = {
			paper = tone(0xF5F1E6, 0xDDD8CB, 0x0B0B0C, 0x0B0B0C, 0x0B0B0C),
			card = tone(0xFBF8F0, 0xE9E5D9, 0x8C8982, 0x0B0B0C, 0x0B0B0C),
			main = tone(0xF0CC68, 0xCF9F30, 0x7B5A10, 0x0B0B0C, 0x0B0B0C),
			soft = tone(0x4B4B50, 0x2B2B2F, 0x0B0B0C, 0x0B0B0C, 0xF5F1E6),
			well = tone(0xB9B5AA, 0xCBC7BB, 0x0B0B0C, 0x0B0B0C, 0x0B0B0C),
			dark = tone(0x2B2B2F, 0x141416, 0x0B0B0C, 0xEFEBE0, 0xF5F1E6),
			good = tone(0xFBF8F0, 0xCFCBC0, 0x5A5852, 0x0B0B0C, 0x0B0B0C),
			bad = tone(0x6A6864, 0x3E3D3B, 0x0B0B0C, 0x0B0B0C, 0xF5F1E6),
		},
		dress = function(s: any): { any }
			if s.shape == "well" then
				return { inset(black, 0.5, 4, 0, 2) }
			end
			local list: { any } = { material(s, "grain", 128, 0) }
			if s.shape == "panel" then
				for edge = 0, 1 do
					table.insert(
						list,
						Make("Frame", {
							Name = "Strip",
							Size = UDim2.new(0, 20, 1, 0),
							Position = UDim2.fromScale(edge, 0),
							AnchorPoint = Vector2.new(edge, 0),
							BackgroundColor3 = black,
							ZIndex = 1,
							Children = {
								Make("Frame", {
									Size = UDim2.new(0, 9, 1, 0),
									Position = UDim2.fromScale(0.5, 0),
									AnchorPoint = Vector2.new(0.5, 0),
									BackgroundColor3 = cream,
									Children = {
										Make("UIGradient", {
											Rotation = 90,
											TileMode = Enum.GradientTileMode.Repeat,
											Scale = 0.0625,
											Transparency = numbers(
												0,
												1,
												0.24,
												1,
												0.27,
												0,
												0.73,
												0,
												0.76,
												1,
												1,
												1
											),
										}),
									},
								}),
							},
						})
					)
				end
			else
				local round = s.shape == "round" or s.shape == "thumb"
				local inwards = if round then -5 else -4
				table.insert(
					list,
					stroke(s.tone.text, 1.5, { inner = true, offset = inwards, alpha = 0.35, z = 2 })
				)
			end
			return list
		end,
	})
end

do -- Fluff: combed fur, no line at all, a soft fringe
	local lilac = rgb(0x4F4B7D)
	skin("fluff", {
		pitch = 1.15,
		head = { "FredokaOne", 400, 1 },
		body = { "FredokaOne", 400, 1 },
		line = 0,
		corner = 34,
		spring = { 2.8, 0.36 },
		fringe = true,
		iconLine = rgb(0x5F5A96),
		bend = function(colour)
			return mix(colour, WHITE, 0.28)
		end,
		tones = {
			paper = tone(0xFFFFFF, 0xEEEBFF, 0xBDB6E6, 0xFFFFFF, 0x4F4B7D),
			card = tone(0xFFFFFF, 0xF6F3FF, 0xD5CFF2, 0xE2DDFA, 0x4F4B7D),
			main = tone(0xBFB4FF, 0x9A8CEB, 0x6557B5, 0xCFC6FF, 0xFFFFFF),
			soft = tone(0xB4F3DF, 0x83DDC1, 0x4B9F87, 0xCFFAEC, 0x1F5A4A),
			well = tone(0xD9D4F2, 0xE7E3F8, 0xBFB8E2, 0xCFC9EC, 0x4F4B7D),
			dark = tone(0xFFFFFF, 0xEAE6FF, 0xA9A1DB, 0xFFFFFF, 0x4F4B7D),
			good = tone(0xBDEFA6, 0x92D67A, 0x5B9A48, 0xD7F8C8, 0x2A5A1C),
			bad = tone(0xFFB9A8, 0xF7907E, 0xB85646, 0xFFD6CB, 0x6A2015),
		},
		dress = function(s: any): { any }
			if s.shape == "well" then
				return { inset(lilac, 0.78, 6, 0, 2) }
			end
			return {
				material(
					s,
					"fur",
					if s.shape == "panel" then 150 else 96,
					if s.shape == "card" then 0.55 else 0.15
				),
				inset(s.tone.side, 0.55, 10, 0, -6),
			}
		end,
	})
end

do -- Moon: dark glass, one thin line of light, dust; the button to press is the moon itself
	local light = rgb(0x8FC4FF)
	skin("moon", {
		pitch = 1.8,
		head = { "Sarpanch", 700, 0.92 },
		body = { "TitilliumWeb", 700, 1.04 },
		line = 0,
		corner = 16,
		spring = { 3, 0.55 },
		glass = 0.1,
		glow = light,
		bend = function(colour, name)
			return if name == "gold" then rgb(0xFFEFA0) else mix(colour, rgb(0xC9DBFF), 0.42)
		end,
		tones = {
			paper = tone(0x252C5C, 0x12152F, 0x05060F, 0x8FC4FF, 0xFFFFFF),
			card = tone(0x343D78, 0x232A58, 0x0D1026, 0x5E7FC4, 0xFFFFFF),
			main = tone(0xFFF9D6, 0xF3DE8C, 0x9C8233, 0xFFFBE6, 0x1B1A33),
			soft = tone(0x4A5AA8, 0x303D7C, 0x121838, 0x8FC4FF, 0xFFFFFF),
			well = tone(0x090B1C, 0x12152F, 0x05060F, 0x3C4F86, 0xFFFFFF),
			dark = tone(0x232A58, 0x12152F, 0x05060F, 0x8FC4FF, 0xFFFFFF),
			good = tone(0x9CF2D0, 0x55CFA2, 0x1D7556, 0xDDFFF1, 0x05281B),
			bad = tone(0xFF9AA5, 0xE85F75, 0x86243A, 0xFFDADF, 0x2E0610),
		},
		dress = function(s: any): { any }
			if s.shape == "well" then
				return { stroke(s.tone.rim, 1, { inner = true, alpha = 0.4 }) }
			end
			local list: { any } =
				{ stroke(s.tone.rim, if s.shape == "card" then 1 else 1.5, { inner = true, z = 2 }) }
			if s.name ~= "main" and s.name ~= "good" and s.name ~= "bad" then
				table.insert(list, inset(light, 0.62, 12, 0, 3))
				table.insert(list, material(s, "dust", 140, 0.25))
			elseif s.name == "main" and s.shape ~= "tag" then
				local round = s.shape == "thumb" or s.shape == "round"
				local craters = if round
					then { { 0.8, 0.3, 17, 14 }, { 0.2, 0.66, 13, 11 }, { 0.7, 0.8, 9, 8 } }
					else { { 0.93, 0.3, 15, 12 }, { 0.05, 0.7, 11, 9 }, { 0.86, 0.78, 8, 7 } }
				for _, crater in craters do
					table.insert(
						list,
						patch({
							Name = "Crater",
							Size = UDim2.fromOffset(crater[3], crater[4]),
							Position = UDim2.fromScale(crater[1], crater[2]),
							AnchorPoint = CENTRE,
							BackgroundColor3 = s.tone.bottom,
							BackgroundTransparency = 0.25,
							ZIndex = 0,
							Children = inset(s.tone.side, 0.35, 3, 1, 2),
						})
					)
				end
			end
			return list
		end,
	})
end

-- ─── The dreams ─────────────────────────────────────────────────────────────────────

-- A dream (content/Dreams) wears the stickers of its craft in its own colours; good and bad keep theirs. Not in Skins.List:
-- those are the nine.
for _, dream in Dreams.All do
	local own = Skins.ById[dream.craft]
	local tones = table.clone(own.tones)
	for name, five in dream.skin.tones do
		tones[name] = tone(five[1], five[2], five[3], five[4], five[5])
	end
	local row = table.clone(own)
	row.tones, row.ink, row.accent, row.dim, row.iconLine = tones, nil, nil, nil, nil
	skin(dream.id, row)
	table.remove(Skins.List)
end

Skins.mix, Skins.numbers, Skins.colours, Skins.stroke, Skins.inset = mix, numbers, colours, stroke, inset
Skins.patch, Skins.rgb = patch, rgb

return Skins
