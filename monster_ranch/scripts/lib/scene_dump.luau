--[[
	scene_dump: writes down what a client world shows at this moment, for tools/snapshot/viewer.js to draw.

		local dump = Dump.new(world, records, live)      live: scene_live
		local shot = dump:Shot()                         plain tables: parts, lights, effects, interface
		dump:Finish() -> { meshes, images }, buffer      what several shots share; triangles and pixels in one buffer

	Dump.new(world, records, live, store)  puts triangles and pixels into store:put(buffer) -> number, the place where they
	begin, instead; the same store as MockAssets.Store. Before a large thing it calls store:rest(). A scene is written down a piece at a time (scripts/scene).
		dump.missing                                     [name] = true: files that no picture can show

	Nothing is judged here: every number is the property's own. How it looks is the viewer's business.
]]

local roblox = require("@lune/roblox")

local MeshAssets = require("../runtime/MeshAssets")
local MockAssets = require("../runtime/MockAssets")
local MockSpace = require("../runtime/MockSpace")

local Vector3, CFrame = roblox.Vector3, require("../runtime/FixedCFrame")

local Dump = {}
Dump.__index = Dump

MockAssets.Keep = true

function Dump.new(world, records, live, store)
	return setmetatable({
		_store = store,
		world = world,
		records = records,
		live = live,
		meshes = {},
		images = {},
		missing = {},
		_mesh = {},
		_image = {},
		_chunks = {},
		_length = 0,
	}, Dump)
end

-- ─── Values ─────────────────────────────────────────────────────────────────────────

local function get(rec, key: string)
	local value = rec.props[key]
	if value == nil then
		return rec.class.defaults[key]
	end
	return value
end

local function name(value): string?
	return if value == nil then nil else value.Name
end

local function finite(n: number): number
	return if n ~= n then 0 else math.clamp(n, -1e9, 1e9)
end

local function v3(v)
	return { finite(v.X), finite(v.Y), finite(v.Z) }
end

local function rgb(c)
	return { c.R, c.G, c.B }
end

local function frame(cf)
	return { cf:GetComponents() }
end

local function colors(sequence)
	local out = {}
	for i, key in sequence.Keypoints do
		out[i] = { key.Time, key.Value.R, key.Value.G, key.Value.B }
	end
	return out
end

local function numbers(sequence)
	local out = {}
	for i, key in sequence.Keypoints do
		out[i] = { key.Time, key.Value, key.Envelope }
	end
	return out
end

-- A live picture may be painted on after the shot.
local function copied(data: buffer): buffer
	local out = buffer.create(buffer.len(data))
	buffer.copy(out, 0, data)
	return out
end

function Dump:_put(data: buffer): number
	if self._store then
		return self._store:put(data)
	end
	local at = self._length
	table.insert(self._chunks, data)
	self._length += buffer.len(data)
	return at
end

-- ─── Files and things made at run time ──────────────────────────────────────────────

-- An image property -> { i = number of an image here } | { form = "staticat" } | { file = "rbxasset://..." } | nil
function Dump:_picture(rec, uriKey: string, contentKey: string?)
	local content = contentKey and rec.props[contentKey]
	if content ~= nil then
		local pixels = MockAssets.pixels(self.records, content)
		if pixels then
			local known = self._image[pixels]
			if not known or known.version ~= pixels.version then
				table.insert(self.images, {
					w = pixels.width,
					h = pixels.height,
					at = pixels.at
						or self:_put(if pixels.baked then pixels.pixels else copied(pixels.pixels)),
				})
				known = { version = pixels.version, index = #self.images - 1 }
				self._image[pixels] = known
			end
			return { i = known.index }
		end
	end
	local uri = get(rec, uriKey)
	if (uri == nil or uri == "") and typeof(content) == "Content" then
		uri = content.Uri
	end
	if uri == nil or uri == "" then
		return nil
	end
	uri = tostring(uri)
	local asset = MeshAssets[string.match(uri, "%d+$") or ""]
	if asset and not string.find(uri, "^rbxasset:") then
		return { form = asset[1] }
	elseif string.find(uri, "^rbxasset://") then
		return { file = string.sub(uri, 12) }
	end
	self.missing[uri] = true
	return { file = "?" }
end

function Dump:_shape(shape)
	if shape.asset then
		local a = shape.asset
		return { form = a[1], min = { a[2], a[3], a[4] }, max = { a[5], a[6], a[7] } }
	elseif shape.uri then
		self.missing[shape.uri] = true
		return nil
	end
	local data = shape.data or MockAssets.compile(shape.mesh)
	local index = self._mesh[data]
	if not index then
		local bones = nil
		if data.bones then
			bones = {}
			for i, bone in data.bones do
				bones[i] = { name = bone.name, cf = frame(bone.cframe) }
			end
		end
		if self._store and not data.at then
			self._store:rest()
			MockAssets.put(self._store, data)
		end
		local at = data.at
		table.insert(self.meshes, {
			n = data.corners,
			p = if at then at.p else self:_put(data.positions),
			nr = if at then at.nr else self:_put(data.normals),
			uv = if at then at.uv else self:_put(data.uvs),
			c = if at then at.c else self:_put(data.colors),
			sk = if at then at.sk else data.skin and self:_put(data.skin),
			bones = bones,
			min = v3(data.min),
			max = v3(data.max),
			alpha = data.seeThrough,
		})
		index = #self.meshes - 1
		self._mesh[data] = index
	end
	return { i = index }
end

-- ─── The world ──────────────────────────────────────────────────────────────────────

local BLOCKY = {
	Block = "block",
	Ball = "ball",
	Cylinder = "cylinder",
	Wedge = "wedge",
	CornerWedge = "corner",
}

function Dump:_bones(rec)
	local out = nil
	local base = (rec.props.CFrame or CFrame.identity):Inverse()
	local function walk(parent)
		for _, child in parent.children do
			local c = self.records[child]
			if c.class.Name == "Bone" then
				out = out or {}
				out[c.props.Name or "Bone"] = frame(base * MockSpace.worldOf(c, true))
				walk(c)
			end
		end
	end
	walk(rec)
	return out
end

function Dump:_part(out, rec)
	local transparency = math.max(get(rec, "Transparency") or 0, get(rec, "LocalTransparencyModifier") or 0)
	if transparency >= 1 and not rec.extra.always then
		-- Decals and textures of an invisible part are still seen; everything else is not.
		local seen = false
		for _, child in rec.children do
			local class = self.records[child].class.Name
			seen = seen or class == "Decal" or class == "Texture"
		end
		if not seen then
			return nil
		end
	end
	local class = rec.class.Name
	local colour: any = get(rec, "Color")
	local painted = false
	if name(get(rec, "Material")) == "Neon" then -- it shines brighter than its colour, see packages/Craft/Glow
		local function lit(x: number): number
			return math.min(1, x / 0.56)
		end
		-- Grey 0.56: the corners of its mesh carry the paint, and that looks as it was painted (Craft/Glow.PAINT).
		painted = class == "MeshPart"
			and math.abs(colour.R - 0.56) < 0.004
			and math.abs(colour.G - 0.56) < 0.004
			and math.abs(colour.B - 0.56) < 0.004
		colour = { R = lit(colour.R), G = lit(colour.G), B = lit(colour.B) }
	end
	local part: any = {
		cf = frame(rec.props.CFrame or CFrame.identity),
		s = v3(get(rec, "Size")),
		c = rgb(colour),
		m = name(get(rec, "Material")),
		t = transparency,
		r = get(rec, "Reflectance"),
		sh = get(rec, "CastShadow") ~= false,
		paint = painted or nil,
		k = "block",
	}
	if class == "Part" then
		part.k = BLOCKY[name(get(rec, "Shape")) or "Block"] or "block"
	elseif class == "WedgePart" then
		part.k = "wedge"
	elseif class == "CornerWedgePart" then
		part.k = "corner"
	elseif class == "TrussPart" then
		part.k = "truss"
	elseif class == "MeshPart" then
		local shape = rec.extra.shape
		if not shape then
			local uri = get(rec, "MeshId")
			if uri and uri ~= "" then
				shape = { uri = uri, asset = MeshAssets[string.match(uri, "%d+$") or ""] }
			end
		end
		local mesh = shape and self:_shape(shape)
		if mesh then
			part.k = "mesh"
			part.mesh = mesh
			part.ds = get(rec, "DoubleSided") == true or nil
			part.bones = self:_bones(rec)
		end
		part.tex = self:_picture(rec, "TextureID", "TextureContent")
	elseif rec.class.isA.PartOperation then
		self.missing["a " .. class .. " (drawn as its box)"] = true
	end
	for _, child in rec.children do
		local c = self.records[child]
		local kind = c.class.Name
		if kind == "SpecialMesh" or kind == "BlockMesh" or kind == "CylinderMesh" then
			local special: any = {
				k = if kind == "SpecialMesh"
					then name(get(c, "MeshType"))
					elseif kind == "BlockMesh" then "Brick"
					else "CylinderMesh",
				s = v3(get(c, "Scale") or Vector3.one),
				o = v3(get(c, "Offset") or Vector3.zero),
				vc = v3(get(c, "VertexColor") or Vector3.one),
			}
			if special.k == "FileMesh" then
				local uri = get(c, "MeshId") or ""
				special.mesh = if uri ~= ""
					then self:_shape({ uri = uri, asset = MeshAssets[string.match(uri, "%d+$") or ""] })
					else nil
				special.tex = self:_picture(c, "TextureId")
			end
			part.special = special
		elseif kind == "Decal" or kind == "Texture" then
			local picture = self:_picture(c, "Texture", "TextureContent")
				or self:_picture(c, "ColorMap", "ColorMapContent")
			if picture and (get(c, "Transparency") or 0) < 1 then
				part.decals = part.decals or {}
				table.insert(part.decals, {
					f = name(get(c, "Face")),
					img = picture,
					c = rgb(get(c, "Color3")),
					t = get(c, "Transparency"),
					z = get(c, "ZIndex"),
					tile = if kind == "Texture"
						then {
							get(c, "StudsPerTileU"),
							get(c, "StudsPerTileV"),
							get(c, "OffsetStudsU"),
							get(c, "OffsetStudsV"),
						}
						else nil,
				})
			end
		elseif kind == "SurfaceAppearance" and c.props.EmissiveMaskContent then
			-- It glows by itself (core/client/Hero/Live): at strength 3 a paint of 0.56 is as it was painted, and no light, no
			-- material and no paint of a corner counts. Weaker at night.
			local colour, much = get(c, "Color"), (get(c, "EmissiveStrength") / 3) ^ (1 / 2.2)
			part.c = rgb({ R = colour.R * much, G = colour.G * much, B = colour.B * much })
			part.m, part.r, part.bare = "Neon", 0, true
			part.tex = self:_picture(c, "ColorMap", "ColorMapContent")
		elseif kind == "SurfaceAppearance" then
			part.surface = {
				c = rgb(get(c, "Color")),
				img = self:_picture(c, "ColorMap", "ColorMapContent"),
				normal = self:_picture(c, "NormalMap", "NormalMapContent"),
				rough = self:_picture(c, "RoughnessMap", "RoughnessMapContent"),
				metal = self:_picture(c, "MetalnessMap", "MetalnessMapContent"),
				alpha = name(get(c, "AlphaMode")),
			}
		end
	end
	table.insert(out.parts, part)
	return #out.parts - 1
end

local LIGHTS = { PointLight = true, SpotLight = true, SurfaceLight = true }
local FACES = {
	Top = Vector3.yAxis,
	Bottom = -Vector3.yAxis,
	Left = -Vector3.xAxis,
	Right = Vector3.xAxis,
	Front = -Vector3.zAxis,
	Back = Vector3.zAxis,
}

-- CFrame and size of what a light, a beam end or an emitter hangs on.
function Dump:_holder(rec)
	local parent = rec.parent and self.records[rec.parent]
	if not parent then
		return nil, nil
	elseif parent.class.isA.Attachment then
		return MockSpace.worldOf(parent, true), Vector3.zero
	elseif parent.class.isA.BasePart then
		return parent.props.CFrame or CFrame.identity, get(parent, "Size")
	end
	return nil, nil
end

function Dump:_light(out, rec)
	local cf, size = self:_holder(rec)
	if not cf or get(rec, "Enabled") == false or (get(rec, "Brightness") or 1) <= 0 then
		return
	end
	local light: any = {
		k = rec.class.Name,
		p = v3(cf.Position),
		c = rgb(get(rec, "Color")),
		b = get(rec, "Brightness"),
		range = get(rec, "Range"),
		shadows = get(rec, "Shadows"),
	}
	if rec.class.Name ~= "PointLight" then
		local dir = FACES[name(get(rec, "Face")) or "Front"]
		light.d = v3(cf:VectorToWorldSpace(dir))
		light.angle = get(rec, "Angle")
		light.p = v3(cf * (dir * size / 2))
		light.area = if rec.class.Name == "SurfaceLight" then size.Magnitude / 2 else nil
	end
	table.insert(out.lights, light)
end

function Dump:_effect(out, rec)
	local kind = rec.class.Name
	if kind == "Beam" then
		local a, b = get(rec, "Attachment0"), get(rec, "Attachment1")
		if not a or not b or get(rec, "Enabled") == false then
			return
		end
		table.insert(out.beams, {
			a = frame(MockSpace.worldOf(self.records[a], true)),
			b = frame(MockSpace.worldOf(self.records[b], true)),
			w0 = get(rec, "Width0"),
			w1 = get(rec, "Width1"),
			c0 = get(rec, "CurveSize0"),
			c1 = get(rec, "CurveSize1"),
			seg = get(rec, "Segments"),
			c = colors(get(rec, "Color")),
			t = numbers(get(rec, "Transparency")),
			le = get(rec, "LightEmission"),
			li = get(rec, "LightInfluence"),
			br = get(rec, "Brightness"),
			face = get(rec, "FaceCamera"),
			img = self:_picture(rec, "Texture", "TextureContent"),
			len = get(rec, "TextureLength"),
			mode = name(get(rec, "TextureMode")),
			speed = get(rec, "TextureSpeed"),
			z = get(rec, "ZOffset"),
		})
	elseif kind == "Trail" then
		local points = {}
		for i, point in self.live:Points(rec) do
			points[i] = { v3(point.a), v3(point.b), point.age, point.cut or nil }
		end
		if #points > 1 then
			table.insert(out.trails, {
				pts = points,
				life = get(rec, "Lifetime"),
				ws = numbers(get(rec, "WidthScale")),
				c = colors(get(rec, "Color")),
				t = numbers(get(rec, "Transparency")),
				le = get(rec, "LightEmission"),
				li = get(rec, "LightInfluence"),
				br = get(rec, "Brightness"),
				face = get(rec, "FaceCamera"),
				img = self:_picture(rec, "Texture", "TextureContent"),
				len = get(rec, "TextureLength"),
				mode = name(get(rec, "TextureMode")),
			})
		end
	elseif kind == "ParticleEmitter" then
		local alive = {}
		local cf = self:_holder(rec)
		for i, p in self.live:Particles(rec) do
			local at, v = p.at, p.v
			if p.locked and cf then
				at, v = cf * at, cf:VectorToWorldSpace(v)
			end
			alive[i] = { at.X, at.Y, at.Z, v.X, v.Y, v.Z, p.age / p.life, p.rot, p.seed, p.age }
		end
		if #alive > 0 then
			table.insert(out.emitters, {
				ps = alive,
				c = colors(get(rec, "Color")),
				t = numbers(get(rec, "Transparency")),
				s = numbers(get(rec, "Size")),
				q = numbers(get(rec, "Squash")),
				le = get(rec, "LightEmission"),
				li = get(rec, "LightInfluence"),
				br = get(rec, "Brightness"),
				z = get(rec, "ZOffset"),
				face = name(get(rec, "Orientation")),
				img = self:_picture(rec, "Texture", "TextureContent"),
				book = name(get(rec, "FlipbookLayout")),
				bookMode = name(get(rec, "FlipbookMode")),
				bookRate = get(rec, "FlipbookFramerate") and get(rec, "FlipbookFramerate").Min,
			})
		end
	end
end

function Dump:_walk(out, root)
	local marks = {} -- [record of a part] = its number
	local highlights, guis = {}, {}
	local function walk(rec)
		for _, child in rec.children do
			local c = self.records[child]
			local class = c.class
			local kind = class.Name
			if class.isA.BasePart and kind ~= "Terrain" then
				marks[c] = self:_part(out, c)
			elseif LIGHTS[kind] then
				self:_light(out, c)
			elseif kind == "Beam" or kind == "Trail" or kind == "ParticleEmitter" then
				self:_effect(out, c)
			elseif kind == "Highlight" then
				table.insert(highlights, c)
			elseif kind == "BillboardGui" or kind == "SurfaceGui" then
				table.insert(guis, c)
			end
			if #c.children > 0 and not class.isA.GuiBase2d then
				walk(c)
			end
		end
	end
	walk(root)
	return marks, highlights, guis
end

function Dump:_highlight(out, rec, marks)
	local target = get(rec, "Adornee") or rec.parent
	if get(rec, "Enabled") == false or not target then
		return
	end
	local list = {}
	local function walk(r)
		if marks[r] then
			table.insert(list, marks[r])
		end
		for _, child in r.children do
			walk(self.records[child])
		end
	end
	walk(self.records[target])
	if #list > 0 then
		table.insert(out.highlights, {
			parts = list,
			fc = rgb(get(rec, "FillColor")),
			ft = get(rec, "FillTransparency"),
			oc = rgb(get(rec, "OutlineColor")),
			ot = get(rec, "OutlineTransparency"),
			top = name(get(rec, "DepthMode")) ~= "Occluded",
		})
	end
end

-- ─── The light ──────────────────────────────────────────────────────────────────────

local EFFECTS = {
	BloomEffect = { "Intensity", "Size", "Threshold" },
	BlurEffect = { "Size" },
	ColorCorrectionEffect = { "Brightness", "Contrast", "Saturation", "TintColor" },
	ColorGradingEffect = { "TonemapperPreset" },
	DepthOfFieldEffect = { "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
	SunRaysEffect = { "Intensity", "Spread" },
	Atmosphere = { "Color", "Decay", "Density", "Glare", "Haze", "Offset", "StartDistance" },
	Sky = { "SunAngularSize", "MoonAngularSize", "StarCount", "CelestialBodiesShown" },
}

local function plain(value)
	local kind = typeof(value)
	if kind == "Color3" then
		return rgb(value)
	elseif kind == "Vector3" then
		return v3(value)
	elseif kind == "EnumItem" then
		return value.Name
	end
	return value
end

function Dump:_lighting(out, camera)
	local rec = self.records[self.world:_service("Lighting")]
	local light = { sun = v3(MockSpace.sunDirection(rec)) }
	for _, key in
		{
			"Ambient",
			"OutdoorAmbient",
			"Brightness",
			"ClockTime",
			"ColorShift_Top",
			"ColorShift_Bottom",
			"EnvironmentDiffuseScale",
			"EnvironmentSpecularScale",
			"ExposureCompensation",
			"FogColor",
			"FogStart",
			"FogEnd",
			"GlobalShadows",
			"ShadowSoftness",
			"LightingStyle",
		}
	do
		light[key] = plain(get(rec, key))
	end
	out.lighting = light
	out.post = {}
	for _, holder in { rec, camera } do
		for _, child in holder.children do
			local c = self.records[child]
			local keys = EFFECTS[c.class.Name]
			if keys and get(c, "Enabled") ~= false then
				local values: any = {}
				for _, key in keys do
					values[key] = plain(get(c, key))
				end
				if c.class.Name == "Sky" then
					values.up = self:_picture(c, "SkyboxUp")
				end
				out.post[c.class.Name] = values
			end
		end
	end
end

-- ─── The interface ──────────────────────────────────────────────────────────────────

local function udim(value, length: number, scale: number): number
	return if value then value.Scale * length + value.Offset * scale else 0
end

function Dump:_gradient(rec, w: number, h: number)
	for _, child in rec.children do
		local c = self.records[child]
		if c.class.Name == "UIGradient" and get(c, "Enabled") ~= false then
			local offset = get(c, "Offset")
			return {
				k = name(get(c, "Type")) or "Linear",
				c = colors(get(c, "Color")),
				t = numbers(get(c, "Transparency")),
				r = get(c, "Rotation"),
				o = { offset.X * w, offset.Y * h },
				s = get(c, "Scale") or 1,
				tile = name(get(c, "TileMode")) or "Clamp",
			}
		end
	end
	return nil
end

function Dump:_decorate(node, rec, box)
	local least = math.min(box.w, box.h)
	node.grad = self:_gradient(rec, box.w, box.h)
	for _, child in rec.children do
		local c = self.records[child]
		local kind = c.class.Name
		if kind == "UICorner" then
			node.corner = {}
			for i, key in { "TopLeftRadius", "TopRightRadius", "BottomRightRadius", "BottomLeftRadius" } do
				node.corner[i] =
					math.clamp(udim(get(c, key) or get(c, "CornerRadius"), least, box.scale), 0, least / 2)
			end
		elseif kind == "UIStroke" and get(c, "Enabled") ~= false and (get(c, "Transparency") or 0) < 1 then
			local scaled = name(get(c, "StrokeSizingMode")) == "ScaledSize"
			node.strokes = node.strokes or {}
			table.insert(node.strokes, {
				w = (get(c, "Thickness") or 1) * (if scaled then least else box.scale),
				c = rgb(get(c, "Color")),
				t = get(c, "Transparency"),
				join = name(get(c, "LineJoinMode")),
				text = name(get(c, "ApplyStrokeMode")) == "Contextual",
				at = name(get(c, "BorderStrokePosition")) or "Outer",
				off = udim(get(c, "BorderOffset"), least, box.scale),
				z = get(c, "ZIndex") or 1,
				grad = self:_gradient(c, box.w, box.h),
			})
		elseif kind == "UIShadow" and get(c, "Enabled") ~= false and (get(c, "Transparency") or 0) < 1 then
			local offset, spread = get(c, "Offset"), get(c, "Spread")
			node.shadows = node.shadows or {}
			table.insert(node.shadows, {
				blur = math.max(0, udim(get(c, "BlurRadius"), least, box.scale)),
				c = rgb(get(c, "Color")),
				t = get(c, "Transparency"),
				o = if offset
					then { udim(offset.X, box.w, box.scale), udim(offset.Y, box.h, box.scale) }
					else { 0, 0 },
				sp = if spread
					then { udim(spread.X, box.w, box.scale), udim(spread.Y, box.h, box.scale) }
					else { 0, 0 },
				inset = get(c, "Inset") == true,
				text = name(get(c, "Mode")) == "Text",
				behind = get(c, "ShowBehindParent") ~= false,
				z = get(c, "ZIndex") or -1,
				grad = self:_gradient(c, box.w, box.h),
			})
		end
	end
end

local function rect(r)
	return { r.Min.X, r.Min.Y, r.Max.X, r.Max.Y }
end

function Dump:_imageOf(node, rec, box, prefix: string)
	local picture = self:_picture(rec, prefix, prefix .. "Content")
	local transparency = get(rec, "ImageTransparency") or 0
	if not picture or transparency >= 1 then
		return
	end
	local offset, size = get(rec, "ImageRectOffset"), get(rec, "ImageRectSize")
	local tile = get(rec, "TileSize")
	node.img = {
		img = picture,
		c = rgb(get(rec, "ImageColor3")),
		t = transparency,
		mode = name(get(rec, "ScaleType")),
		rect = if size and size.X > 0 and size.Y > 0 then { offset.X, offset.Y, size.X, size.Y } else nil,
		slice = if get(rec, "SliceCenter") then rect(get(rec, "SliceCenter")) else nil,
		sliceScale = (get(rec, "SliceScale") or 1) * box.scale,
		tile = if tile then { udim(tile.X, box.w, box.scale), udim(tile.Y, box.h, box.scale) } else nil,
		pixelated = name(get(rec, "ResampleMode")) == "Pixelated",
	}
end

function Dump:_textOf(node, rec)
	local transparency = get(rec, "TextTransparency") or 0
	local text = self.world.layout:Text(rec)
	local color = get(rec, "TextColor3")
	if rec.class.Name == "TextBox" and (get(rec, "Text") or "") == "" then
		color = get(rec, "PlaceholderColor3") or color
	end
	local lines = {}
	for i, line in text.lines do
		local runs = {}
		for j, run in line.runs do
			local style = run.run
			runs[j] = {
				x = run.x,
				w = run.w,
				em = run.em,
				size = run.size,
				text = run.text,
				file = run.file,
				c = style.color,
				t = style.transparency,
				u = style.under,
				s = style.strike,
				stroke = style.stroke,
				mark = style.mark,
			}
		end
		lines[i] = { y = line.y, h = line.h, base = line.base, runs = runs }
	end
	if #lines > 0 then
		node.text = {
			lines = lines,
			c = rgb(color),
			t = transparency,
			sc = rgb(get(rec, "TextStrokeColor3")),
			st = get(rec, "TextStrokeTransparency"),
		}
	end
end

function Dump:_node(rec)
	if get(rec, "Visible") == false then
		return nil
	end
	local box = self.world.layout:Box(rec)
	local class = rec.class
	local node: any = {
		b = { finite(box.x), finite(box.y), finite(box.w), finite(box.h) },
		rot = get(rec, "Rotation") or 0,
		z = get(rec, "ZIndex") or 1,
		bg = rgb(get(rec, "BackgroundColor3")),
		bt = get(rec, "BackgroundTransparency") or 0,
		clip = get(rec, "ClipsDescendants") == true or nil,
	}
	local border = get(rec, "BorderSizePixel") or 0
	if border > 0 then
		node.border = { border, rgb(get(rec, "BorderColor3")), name(get(rec, "BorderMode")) }
	end
	self:_decorate(node, rec, box)
	if class.Name == "ImageLabel" or class.Name == "ImageButton" then
		self:_imageOf(node, rec, box, "Image")
	elseif class.Name == "ViewportFrame" then
		node.view = self:_viewport(rec)
	elseif class.Name == "CanvasGroup" then
		node.group = { t = get(rec, "GroupTransparency") or 0, c = rgb(get(rec, "GroupColor3")) }
	elseif class.Name == "ScrollingFrame" then
		node.clip = get(rec, "ClipsDescendants") ~= false or nil
		local bar = get(rec, "ScrollBarThickness") or 0
		if
			bar > 0
			and (get(rec, "ScrollBarImageTransparency") or 0) < 1
			and get(rec, "ScrollingEnabled") ~= false
		then
			node.bar = {
				w = bar,
				c = rgb(get(rec, "ScrollBarImageColor3")),
				t = get(rec, "ScrollBarImageTransparency") or 0,
				cw = box.canvasW,
				ch = box.canvasH,
				ww = box.windowW,
				wh = box.windowH,
				x = box.sx,
				y = box.sy,
				left = name(get(rec, "VerticalScrollBarPosition")) == "Left" or nil,
			}
		end
	end
	if class.props.Text and class.props.TextSize then
		self:_textOf(node, rec)
	end
	node.kids = self:_kids(rec, box)
	return node
end

function Dump:_kids(rec, box)
	local kids = {}
	for _, child in rec.children do
		local c = self.records[child]
		if c.class.isA.GuiObject then
			table.insert(kids, self:_node(c))
		elseif c.class.Name == "Path2D" and get(c, "Visible") ~= false then
			local points = {}
			for i, point in c.extra.points or {} do
				local function at(u, length)
					return { udim(u.X, length[1], box.scale), udim(u.Y, length[2], box.scale) }
				end
				local size = { box.w, box.h }
				points[i] =
					{ at(point.Position, size), at(point.LeftTangent, size), at(point.RightTangent, size) }
			end
			table.insert(kids, {
				b = { finite(box.x), finite(box.y), finite(box.w), finite(box.h) },
				z = get(c, "ZIndex") or 1,
				path = {
					pts = points,
					closed = get(c, "Closed") == true,
					w = (get(c, "Thickness") or 1) * box.scale,
					c = rgb(get(c, "Color3")),
					t = get(c, "Transparency") or 0,
				},
				grad = self:_gradient(c, box.w, box.h),
			})
		elseif c.class.Name == "ParticleEmitter2D" then
			local alive = {}
			for i, p in self.live:Particles(c) do
				local x, y = p.x, p.y
				if p.locked then
					x, y = x + box.x + box.w / 2, y + box.y + box.h / 2
				end
				alive[i] = { x, y, p.age / p.life, p.rot, p.seed }
			end
			table.insert(kids, {
				b = { finite(box.x), finite(box.y), finite(box.w), finite(box.h) },
				z = get(c, "ZIndex") or 1,
				ps = {
					list = alive,
					c = colors(get(c, "Color")),
					t = numbers(get(c, "Transparency")),
					s = numbers(get(c, "Size")),
					q = numbers(get(c, "Squash")),
					blend = get(c, "Blend"),
					br = get(c, "Brightness"),
					img = self:_picture(c, "Texture", "TextureContent"),
				},
			})
		end
	end
	return kids
end

function Dump:_viewport(rec)
	local camera = get(rec, "CurrentCamera")
	if not camera or (get(rec, "ImageTransparency") or 0) >= 1 then
		return nil
	end
	local out = { parts = {}, lights = {}, beams = {}, trails = {}, emitters = {}, highlights = {} }
	self:_walk(out, rec)
	-- The engine draws parts and neon in there, but no lights, particles or beams.
	local c = self.records[camera]
	return {
		parts = out.parts,
		cam = { cf = frame(c.props.CFrame or CFrame.identity), fov = get(c, "FieldOfView") or 70 },
		ambient = rgb(get(rec, "Ambient")),
		light = rgb(get(rec, "LightColor")),
		dir = v3(get(rec, "LightDirection")),
		c = rgb(get(rec, "ImageColor3")),
		t = get(rec, "ImageTransparency") or 0,
	}
end

function Dump:_layer(rec)
	local box = self.world.layout:Box(rec)
	local layer = {
		b = { box.x, box.y, box.w, box.h },
		order = get(rec, "DisplayOrder") or 0,
		sibling = name(get(rec, "ZIndexBehavior")) ~= "Global",
		kids = self:_kids(rec, box),
	}
	return layer
end

function Dump:_worldGui(out, rec)
	if get(rec, "Enabled") == false or rec.class.isA.PluginGui then
		return
	end
	local layout = self.world.layout
	local layer: any = self:_layer(rec)
	layer.top = get(rec, "AlwaysOnTop") == true
	layer.influence = get(rec, "LightInfluence") or 0
	layer.bright = get(rec, "Brightness") or 1
	if rec.class.Name == "BillboardGui" then
		local cf = layout:BillboardPoint(rec)
		if not cf then
			return
		end
		local most = get(rec, "MaxDistance") or math.huge
		local eye = out._eye
		local distance = (cf.Position - eye.Position).Magnitude
		if most > 0 and distance > most then
			return
		end
		local perStud = layout:PixelsPerStud(rec)
		-- Offsets: studs in the axes of the camera, studs in the world or the adornee's axes, and in its size.
		local at = cf.Position
		local function add(key: string, relative: boolean, sized: boolean)
			local offset = get(rec, key)
			if offset and offset ~= Vector3.zero then
				local parent = get(rec, "Adornee") or rec.parent
				local p = parent and self.records[parent]
				if sized then
					local size = if p and p.class.isA.BasePart
						then get(p, "Size")
						elseif p and p.class.isA.Model then select(2, parent:GetBoundingBox())
						else Vector3.zero
					offset = offset * size / 2
				end
				at += if relative then cf:VectorToWorldSpace(offset) else offset
			end
		end
		add("StudsOffsetWorldSpace", false, false)
		add("ExtentsOffsetWorldSpace", true, true)
		local side = get(rec, "StudsOffset") or Vector3.zero
		local extents = get(rec, "ExtentsOffset") or Vector3.zero
		at += eye:VectorToWorldSpace(side + extents * 1)
		layer.at = v3(at)
		layer.perStud = perStud
		local sizeOffset = get(rec, "SizeOffset")
		layer.shift = if sizeOffset then { sizeOffset.X, sizeOffset.Y } else { 0, 0 }
	else
		local part = get(rec, "Adornee") or rec.parent
		local p = part and self.records[part]
		if not p or not p.class.isA.BasePart then
			return
		end
		layer.face = name(get(rec, "Face"))
		layer.cf = frame(p.props.CFrame or CFrame.identity)
		layer.s = v3(get(p, "Size"))
		layer.z = get(rec, "ZOffset") or 0
	end
	table.insert(out.worldGuis, layer)
end

function Dump:Shot()
	local world, records = self.world, self.records
	local workspace = records[world.workspace]
	local camera = records[get(workspace, "CurrentCamera")]
	world.layout:Dirty()
	local out: any = {
		parts = {},
		lights = {},
		beams = {},
		trails = {},
		emitters = {},
		highlights = {},
		worldGuis = {},
		gui = {},
		time = world:Clock(),
		cam = { cf = frame(camera.props.CFrame or CFrame.identity), fov = get(camera, "FieldOfView") or 70 },
		_eye = camera.props.CFrame or CFrame.identity,
	}
	local marks, highlights, guis = self:_walk(out, workspace)
	self:_lighting(out, camera)
	local player = world.localPlayer
	local playerGui = player and player:FindFirstChild("PlayerGui")
	if playerGui then
		local list = {}
		for i, child in records[playerGui].children do
			local c = records[child]
			local kind = c.class.Name
			if kind == "ScreenGui" and get(c, "Enabled") ~= false then
				table.insert(list, { rec = c, order = get(c, "DisplayOrder") or 0, i = i })
			elseif kind == "BillboardGui" or kind == "SurfaceGui" then
				table.insert(guis, c)
			end
		end
		table.sort(list, function(a, b)
			if a.order ~= b.order then
				return a.order < b.order
			end
			return a.i < b.i
		end)
		for _, item in list do
			table.insert(out.gui, self:_layer(item.rec))
		end
		-- Highlights may live in the interface too, pointing into the world.
		local function walk(rec)
			for _, child in rec.children do
				local c = records[child]
				if c.class.Name == "Highlight" and get(c, "Adornee") then
					table.insert(highlights, c)
				elseif
					(c.class.Name == "BillboardGui" or c.class.Name == "SurfaceGui")
					and rec ~= records[playerGui]
				then
					table.insert(guis, c)
				elseif #c.children > 0 and not c.class.isA.GuiObject then
					walk(c)
				end
			end
		end
		walk(records[playerGui])
	end
	for _, rec in highlights do
		self:_highlight(out, rec, marks)
	end
	for _, rec in guis do
		self:_worldGui(out, rec)
	end
	out._eye = nil
	return out
end

function Dump:Finish()
	local blob = buffer.create(math.max(self._length, 4))
	local at = 0
	for _, chunk in self._chunks do
		buffer.copy(blob, at, chunk)
		at += buffer.len(chunk)
	end
	return { meshes = self.meshes, images = self.images }, blob
end

return Dump
