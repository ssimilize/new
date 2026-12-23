--[[
	Sticker: the one body everything touchable or readable is made of: a thick side, a face with light from above,
	a rim, a soft shadow, and the craft's own details over it (Skins.dress). Built again when the skin changes;
	what lies on it is not.

		local root, sticker = Sticker{
			Kind = "main",        a tone of the skin (paper card main soft well dark good bad off), or Live
			Shape = "button",     panel card button round thumb tag well: decides roundness, thickness, details
			Class = "TextButton", of the outermost instance; default Frame
			Size, Position, AnchorPoint, LayoutOrder, ZIndex, Rotation, Name, Visible, Changed, On, Ref
			Children = {...},     on the face, moving with it
			Under = {...},        behind the sticker     Over = {...}   above it, not moving with it
		}
		sticker.pose(p)           0 at rest, 1 pressed in; may overshoot
		sticker.swell(s, turn?)   1 = natural size

	The size given includes the thickness, so nothing moves when the skin changes.
]]

local Env = require(script.Parent.Env)
local Make = require(script.Parent.Make)
local Motion = require(script.Parent.Motion)
local Paint = require(script.Parent.Paint)
local Skins = require(script.Parent.Skins)
local Tiles = require(script.Parent.Tiles)

local DEPTH = { panel = 8, card = 4, button = 6, round = 5, thumb = 9, tag = 4, well = 0 }
local PASS =
	{ "Position", "AnchorPoint", "LayoutOrder", "ZIndex", "Visible", "Changed", "On", "Ref", "Rotation" }

local WHITE = Color3.new(1, 1, 1)

local read = Env.read

local function radius(skin: any, shape: string): UDim
	if shape == "round" or shape == "thumb" or shape == "tag" or shape == "well" then
		return if skin.craft == "film"
				and shape ~= "thumb"
				and shape ~= "round"
			then UDim.new(0, 5)
			else UDim.new(0.5, 0)
	elseif shape == "panel" then
		return UDim.new(0, skin.corner)
	elseif shape == "card" then
		return UDim.new(0, math.min(skin.corner, 18))
	end
	return UDim.new(0, math.min(skin.corner, 22))
end

local function corners(skin: any, shape: string): () -> any
	local r = radius(skin, shape)
	return function()
		local uneven = skin.uneven
		if not uneven then
			return Make("UICorner", { CornerRadius = r })
		end
		if r.Scale > 0 then
			local soft = { 0.5, 0.46, 0.5, 0.44 }
			return Make("UICorner", {
				TopLeftRadius = UDim.new(soft[1], 0),
				TopRightRadius = UDim.new(soft[2], 0),
				BottomRightRadius = UDim.new(soft[3], 0),
				BottomLeftRadius = UDim.new(soft[4], 0),
			})
		end
		return Make("UICorner", {
			TopLeftRadius = UDim.new(0, r.Offset * uneven[1]),
			TopRightRadius = UDim.new(0, r.Offset * uneven[2]),
			BottomRightRadius = UDim.new(0, r.Offset * uneven[3]),
			BottomLeftRadius = UDim.new(0, r.Offset * uneven[4]),
		})
	end
end

local function light(tone: any): any
	return Make("UIGradient", { Rotation = 90, Color = ColorSequence.new(tone.top, tone.bottom) })
end

-- Toon paints two flat tones with a hard edge between them.
local function cel(tone: any): any
	return Make("UIGradient", {
		Rotation = 82,
		Color = Skins.colours(0, tone.top, 0.62, tone.top, 0.64, tone.bottom, 1, tone.bottom),
	})
end

-- The fringe of Fluff: two rows of tufts leaning against each other.
local function fringe(colour: Color3, thickness: number, dense: boolean): any
	local fine = if dense then 0.4 else 1 -- the pattern is as big as the sticker, tufts are not
	local function row(turn: number, scale: number, thick: number, gap: number)
		return Skins.stroke(colour, thick, {
			z = -1,
			offset = -1,
			children = Make("UIGradient", {
				Rotation = turn,
				TileMode = Enum.GradientTileMode.Repeat,
				Scale = scale * fine,
				Transparency = Skins.numbers(0, 0.05, 0.96 - gap, 0.05, 1 - gap, 0.75, 0.97, 0.75, 1, 0.05),
			}),
		})
	end
	return { row(38, 0.043, thickness, 0.34), row(-52, 0.061, thickness * 0.72, 0.28) }
end

local function brush(shape: string, colour: any, position: UDim2, size: UDim2, z: number, gradient: any): any
	local round = shape == "round" or shape == "thumb"
	local content = Paint.tile(if round then "daub" else "stroke")
	if not content then
		return false
	end
	return Make("ImageLabel", {
		Name = "Brush",
		-- the ends of the stroke stand out over the sticker
		Size = size + (if round then UDim2.fromOffset(4, 4) else UDim2.fromOffset(16, 4)),
		Position = position - (if round then UDim2.fromOffset(2, 2) else UDim2.fromOffset(6, 2)),
		ImageContent = content,
		ImageColor3 = colour,
		ScaleType = if round then Enum.ScaleType.Stretch else Enum.ScaleType.Slice,
		SliceCenter = if round then Rect.new(0, 0, 0, 0) else Tiles.stroke.slice,
		SliceScale = 0.72,
		ZIndex = z,
		Children = { gradient },
	})
end

-- A light that runs over the face of Foil now and then.
local function sweep(skin: any, corner: () -> any): any
	if not skin.sweep or not Env.moving() then
		return false
	end
	local gradient = Make("UIGradient", {
		Rotation = 24,
		Offset = Vector2.new(-1.2, 0),
		Transparency = Skins.numbers(0, 1, 0.38, 1, 0.5, 0.25, 0.56, 0.7, 0.62, 1, 1, 1),
	})
	local clock = 0
	Motion.run(function(dt)
		clock = (clock + dt) % 3.6
		if clock < 0.95 then
			gradient.Offset = Vector2.new(-1.2 + clock / 0.9 * 2.4, 0)
		end
		return true
	end)
	return Make("Frame", {
		Name = "Sweep",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
		Children = { corner(), gradient },
	})
end

-- The light of the projector is never quite steady.
local function flicker(skin: any, corner: () -> any): any
	if not skin.flicker or not Env.moving() then
		return false
	end
	local veil = Make("Frame", {
		Name = "Flicker",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		ZIndex = 2,
		Children = { corner() },
	})
	local clock, seed = 0, 1
	Motion.run(function(dt)
		clock += dt
		if clock > 0.11 then
			clock = 0
			seed = (seed * 16807) % 2147483647
			veil.BackgroundTransparency = 0.88 + (seed / 2147483647) * 0.12
		end
		return true
	end)
	return veil
end

local function Sticker(props: any): (any, any)
	local shape = props.Shape or "button"
	local depth = props.Depth or DEPTH[shape]

	local face = Make("Frame", {
		Name = "Face",
		Size = UDim2.new(1, 0, 1, -depth),
		BackgroundTransparency = 1,
		ZIndex = 2,
	})
	local plate = Make("Frame", {
		Name = "Plate",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})

	-- Everything the skin decides.
	local function dressed(): any
		local skin = Env.Skin()
		local name = read(props.Kind) or "soft"
		local tone = skin.tones[name]
		local corner = corners(skin, shape)
		local brushed = skin.brush == true
			and Paint.On
			and (
				shape == "button"
				or shape == "round"
				or shape == "thumb"
				or (shape == "tag" and name ~= "dark")
			)
		local big = shape == "panel" or shape == "thumb"
		local line = if skin.line == 0
			then 0
			elseif big then skin.line
			elseif shape == "well" then skin.line * 0.6
			else skin.line * 0.75
		local s = { skin = skin, name = name, shape = shape, tone = tone, corner = corner, brushed = brushed }

		local under = {}
		if depth > 0 then
			local shadow = Make("UIShadow", {
				Color = if skin.glow then skin.glow else Skins.mix(skin.ink, tone.side, 0.3),
				Transparency = if skin.glow then 0.45 elseif skin.fringe then 0.55 else 0.66,
				BlurRadius = UDim.new(0, if skin.glow then 14 elseif big then 14 else 8),
				Offset = UDim2.fromOffset(0, if skin.glow then 0 elseif big then 8 else 4),
			})
			if brushed then
				under = {
					brush(shape, tone.side, UDim2.fromOffset(0, depth), UDim2.new(1, 0, 1, -depth), 1, nil),
				}
			else
				under = {
					Make("Frame", {
						Name = "Side",
						Position = UDim2.fromOffset(0, depth),
						Size = UDim2.new(1, 0, 1, -depth),
						BackgroundColor3 = tone.side,
						ZIndex = 1,
						Children = { corner(), line > 0 and Skins.stroke(tone.rim, line), shadow },
					}),
				}
			end
		end

		local surface
		if brushed then
			surface = Make("Frame", {
				Name = "Surface",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 0,
				Children = {
					brush(shape, WHITE, UDim2.new(), UDim2.fromScale(1, 1), 0, light(tone)),
					skin.dress(s),
				},
			})
		else
			surface = Make("Frame", {
				Name = "Surface",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = if skin.glass and shape ~= "well" then skin.glass else 0,
				ZIndex = 0,
				Children = {
					corner(),
					if skin.craft == "toon"
							and (shape == "button" or shape == "round" or shape == "thumb")
						then cel(tone)
						else light(tone),
					line > 0 and Skins.stroke(tone.rim, line),
					skin.fringe
						and shape ~= "well"
						and fringe(tone.top, if big then 6 else 5, shape == "panel"),
					skin.dress(s),
					(name == "main" or shape == "panel") and shape ~= "tag" and sweep(skin, corner),
					big and flicker(skin, corner),
				},
			})
		end
		return under, surface
	end
	Make.adopt(plate, function()
		local under, surface = dressed()
		surface.Parent = face
		return under
	end)
	Make.adopt(face, props.Children)
	face.Parent = plate

	local pass: any = {
		Name = props.Name or "Sticker",
		Size = props.Size,
		BackgroundTransparency = 1,
		Children = { props.Under, plate, props.Over },
	}
	for _, key in PASS do
		pass[key] = props[key]
	end
	local root = Make(props.Class or "Frame", pass)

	local sticker = { Face = face, Plate = plate }
	local pressed, swollen = 0, 1
	local function place()
		plate.Size = UDim2.fromScale(swollen * (1 + 0.045 * pressed), swollen * (1 - 0.07 * pressed))
	end
	function sticker.pose(p: number)
		pressed = p
		face.Position = UDim2.fromOffset(0, math.min(p, 1.05) * depth * 0.85)
		place()
	end
	function sticker.swell(scale: number, turn: number?)
		swollen = scale
		plate.Rotation = turn or plate.Rotation
		place()
	end
	return root, sticker
end

return Sticker
