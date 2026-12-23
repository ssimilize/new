--[[
	MockSpace: the parts of RobloxMock that are about where things are and how they move.

	  Attachment, Bone    WorldCFrame and friends follow the parent; Bone.Transform poses, TransformedWorldCFrame is the pose
	  Weld, Motor6D, WeldConstraint   moving one part moves what is joined to it (anchored parts stay)
	  Model:ScaleTo, GetBoundingBox   parts, joints, attachments, meshes and lights scale; boxes follow the rotation
	  Camera              real perspective for WorldToViewportPoint, ViewportPointToRay and their Screen twins
	  Tween               every frame has its value in between, with the real easing curves; endless tweens run on
	  GUI                 AbsoluteSize, AbsolutePosition, TextBounds, ... from GuiLayout, with their changed signals
	  ParticleEmitter     Emit and Clear are remembered with their time (rec.extra.bursts) when world.record is set

	There is no physics: nothing falls, and forces, constraints and Touched do nothing.
]]

local roblox = require("@lune/roblox")

local GuiLayout = require("./GuiLayout")

local Vector2, Vector3, CFrame = roblox.Vector2, roblox.Vector3, require("./FixedCFrame")

local MockSpace = {}

-- ─── Easing ─────────────────────────────────────────────────────────────────────────

local function bounce(t: number): number
	if t < 1 / 2.75 then
		return 7.5625 * t * t
	elseif t < 2 / 2.75 then
		t -= 1.5 / 2.75
		return 7.5625 * t * t + 0.75
	elseif t < 2.5 / 2.75 then
		t -= 2.25 / 2.75
		return 7.5625 * t * t + 0.9375
	end
	t -= 2.625 / 2.75
	return 7.5625 * t * t + 0.984375
end

-- Each curve as its In half; Out and InOut are made from it.
local CURVES: { [string]: (number) -> number } = {
	Linear = function(t)
		return t
	end,
	Sine = function(t)
		return 1 - math.cos(t * math.pi / 2)
	end,
	Quad = function(t)
		return t * t
	end,
	Cubic = function(t)
		return t ^ 3
	end,
	Quart = function(t)
		return t ^ 4
	end,
	Quint = function(t)
		return t ^ 5
	end,
	Exponential = function(t)
		return if t <= 0 then 0 else 2 ^ (10 * (t - 1))
	end,
	Circular = function(t)
		return 1 - math.sqrt(math.max(0, 1 - t * t))
	end,
	Back = function(t)
		return t * t * (2.70158 * t - 1.70158)
	end,
	Bounce = function(t)
		return 1 - bounce(1 - t)
	end,
	Elastic = function(t)
		if t <= 0 or t >= 1 then
			return t
		end
		return -(2 ^ (10 * (t - 1))) * math.sin((t - 1 - 0.075) * (2 * math.pi) / 0.3)
	end,
}

function MockSpace.ease(t: number, style: string, direction: string): number
	t = math.clamp(t, 0, 1)
	local curve = CURVES[style] or CURVES.Linear
	if direction == "In" then
		return curve(t)
	elseif direction == "Out" then
		return 1 - curve(1 - t)
	end
	return if t < 0.5 then curve(t * 2) / 2 else 1 - curve((1 - t) * 2) / 2
end

local function lerp(a, b, t: number)
	local kind = typeof(a)
	if kind == "number" then
		return a + (b - a) * t
	elseif kind == "UDim" then
		return roblox.UDim.new(a.Scale + (b.Scale - a.Scale) * t, a.Offset + (b.Offset - a.Offset) * t)
	elseif kind == "Rect" then
		return roblox.Rect.new(
			a.Min.X + (b.Min.X - a.Min.X) * t,
			a.Min.Y + (b.Min.Y - a.Min.Y) * t,
			a.Max.X + (b.Max.X - a.Max.X) * t,
			a.Max.Y + (b.Max.Y - a.Max.Y) * t
		)
	elseif
		kind == "UDim2"
		or kind == "Vector2"
		or kind == "Vector3"
		or kind == "CFrame"
		or kind == "Color3"
	then
		return a:Lerp(b, t)
	end
	return if t >= 1 then b else a
end

-- ─── Points of a Path2D ─────────────────────────────────────────────────────────────

local pointMeta = {}
pointMeta.__index = function(_, key)
	error(tostring(key) .. " is not a valid member of Path2DControlPoint", 2)
end

-- The library `Path2DControlPoint` that game code sees. The tangents count from the point.
MockSpace.Path2DControlPoint = {
	new = function(position, left, right)
		local none = roblox.UDim2.new()
		return setmetatable({
			Position = position or none,
			LeftTangent = left or none,
			RightTangent = right or none,
		}, pointMeta)
	end,
}

function MockSpace.isPathPoint(value): boolean
	return type(value) == "table" and getmetatable(value) == pointMeta
end

-- ─── The sun ────────────────────────────────────────────────────────────────────────

-- Towards the sun at Lighting.ClockTime and GeographicLatitude.
function MockSpace.sunDirection(rec): Vector3
	local hour = rec.props.ClockTime or rec.class.defaults.ClockTime or 14
	local latitude = rec.props.GeographicLatitude or rec.class.defaults.GeographicLatitude or 0
	local angle = hour / 24 * 2 * math.pi
	local flat = Vector3.new(math.sin(angle), -math.cos(angle), 0)
	local axis = Vector3.zAxis:Cross(flat)
	return CFrame.fromAxisAngle(axis, math.rad(23.5 - latitude)):VectorToWorldSpace(flat)
end

-- ─── Install ────────────────────────────────────────────────────────────────────────

local JOINTS =
	{ Weld = true, Motor6D = true, Motor = true, ManualWeld = true, Snap = true, WeldConstraint = true }

function MockSpace.install(mock)
	local define, recOf, records, changed = mock.define, mock.recOf, mock.records, mock.changed

	-- ── Parts and joints ────────────────────────────────────────────────────────────

	local function frameOf(rec)
		return rec.props.CFrame or CFrame.identity
	end
	local function inWorld(rec): boolean
		local cursor = rec
		while cursor do
			if cursor.class.isA.WorldRoot then
				return true
			end
			cursor = cursor.parent and records[cursor.parent]
		end
		return false
	end
	local function other(joint, rec)
		local a, b = joint.props.Part0, joint.props.Part1
		if a == nil or b == nil or joint.props.Enabled == false then
			return nil
		end
		return if a == rec.proxy then records[b] else records[a], a == rec.proxy
	end
	local function refit(joint)
		-- What a WeldConstraint holds: the offset between its parts at this moment.
		local a, b = joint.props.Part0, joint.props.Part1
		if joint.class.Name == "WeldConstraint" and a and b then
			joint.extra.offset = frameOf(records[a]):ToObjectSpace(frameOf(records[b]))
		end
	end
	local function follow(rec, seen)
		for joint in rec.extra.joints or {} do
			local to, forward = other(joint, rec)
			if joint.destroyed or to == nil or seen[to] or to.props.Anchored then
				continue
			end
			local offset
			if joint.class.Name == "WeldConstraint" then
				offset = joint.extra.offset or CFrame.identity
			else
				offset = (joint.props.C0 or CFrame.identity)
					* (joint.props.Transform or CFrame.identity)
					* (joint.props.C1 or CFrame.identity):Inverse()
			end
			seen[to] = true
			to.props.CFrame = frameOf(rec) * (if forward then offset else offset:Inverse())
			changed(to, "CFrame")
			follow(to, seen)
		end
	end
	local function moved(rec, seen)
		if not rec.extra.joints then
			return
		end
		if inWorld(rec) then
			follow(rec, seen or { [rec] = true })
		else
			for joint in rec.extra.joints do
				refit(joint)
			end
		end
	end
	local function setFrame(rec, value)
		if typeof(value) ~= "CFrame" then
			error("Unable to assign property CFrame. CFrame expected, got " .. typeof(value), 4)
		end
		rec.props.CFrame = value
		moved(rec)
	end
	-- A joint was made, changed or came into the world.
	local function settle(joint)
		local a, b = joint.props.Part0, joint.props.Part1
		if not a or not b or not joint.parent then
			return
		end
		if joint.class.Name == "WeldConstraint" then
			if joint.extra.offset == nil then
				refit(joint)
			end
			return
		end
		local from, to = records[a], records[b]
		if inWorld(from) and to.props.Anchored ~= true then
			follow(from, { [from] = true })
		elseif inWorld(to) and from.props.Anchored ~= true then
			follow(to, { [to] = true })
		end
	end
	local function setEnd(key: string)
		return function(rec, value)
			if value ~= nil and not (mock.isInstance(value) and records[value].class.isA.BasePart) then
				error("Unable to assign property " .. key .. ". BasePart expected", 4)
			end
			local old = rec.props[key]
			if old then
				(records[old].extra.joints or {})[rec] = nil
			end
			rec.props[key] = value
			if value then
				local extra = records[value].extra
				extra.joints = extra.joints or setmetatable({}, { __mode = "k" })
				extra.joints[rec] = true
			end
			rec.extra.offset = nil
			settle(rec)
		end
	end
	for name in JOINTS do
		local set = { Part0 = setEnd("Part0"), Part1 = setEnd("Part1") }
		if name ~= "WeldConstraint" then
			for _, key in { "C0", "C1", "Transform" } do
				if name == "Motor6D" or key ~= "Transform" then
					set[key] = function(rec, value)
						if typeof(value) ~= "CFrame" then
							error("Unable to assign property " .. key .. ". CFrame expected", 4)
						end
						rec.props[key] = value
						settle(rec)
					end
				end
			end
		end
		define(name, { set = set })
	end
	-- Called by RobloxMock when something gets a new parent.
	function MockSpace.entered(rec)
		if JOINTS[rec.class.Name] then
			settle(rec)
		end
		if #rec.children > 0 and rec.class.isA.PVInstance then
			for _, child in rec.children do
				MockSpace.entered(records[child])
			end
		end
	end

	define("BasePart", {
		set = {
			CFrame = setFrame,
			Position = function(rec, value)
				if typeof(value) ~= "Vector3" then
					error("Unable to assign property Position. Vector3 expected, got " .. typeof(value), 4)
				end
				local cf = frameOf(rec)
				setFrame(rec, cf - cf.Position + value)
				changed(rec, "CFrame")
			end,
			Orientation = function(rec, value)
				if typeof(value) ~= "Vector3" then
					error("Unable to assign property Orientation. Vector3 expected, got " .. typeof(value), 4)
				end
				setFrame(
					rec,
					CFrame.new(frameOf(rec).Position)
						* CFrame.fromOrientation(math.rad(value.X), math.rad(value.Y), math.rad(value.Z))
				)
				changed(rec, "CFrame")
			end,
		},
	})

	local function partsOf(rec, out)
		for _, child in rec.children do
			local c = records[child]
			if c.class.isA.BasePart then
				table.insert(out, c)
			end
			partsOf(c, out)
		end
		return out
	end

	define("PVInstance", {
		methods = {
			PivotTo = function(self, cf)
				local rec = recOf(self)
				if typeof(cf) ~= "CFrame" then
					error("PivotTo expects a CFrame, got " .. typeof(cf), 2)
				end
				local delta = cf * self:GetPivot():Inverse()
				local parts = partsOf(rec, {})
				if rec.class.isA.BasePart then
					-- A part takes what hangs under it along only when it is joined to it.
					rec.props.CFrame = delta * frameOf(rec)
					moved(rec)
					changed(rec, "CFrame")
					return
				end
				local seen = {}
				for _, part in parts do
					part.props.CFrame = delta * frameOf(part)
					seen[part] = true
				end
				for _, part in parts do
					if part.extra.joints and inWorld(part) then
						follow(part, seen)
					end
					changed(part, "CFrame")
				end
				rec.props.WorldPivot = cf
			end,
		},
	})

	local function scaleTree(rec, k: number, pivot)
		for _, child in rec.children do
			local c = records[child]
			local p = c.props
			if c.class.isA.BasePart then
				local cf = frameOf(c)
				p.Size = (p.Size or c.class.defaults.Size) * k
				p.CFrame = CFrame.new(pivot + (cf.Position - pivot) * k) * cf.Rotation
			elseif c.class.isA.Attachment then
				local cf = p.CFrame or CFrame.identity
				p.CFrame = CFrame.new(cf.Position * k) * cf.Rotation
			elseif c.class.isA.JointInstance then
				for _, key in { "C0", "C1" } do
					local cf = p[key] or CFrame.identity
					p[key] = CFrame.new(cf.Position * k) * cf.Rotation
				end
			elseif c.class.Name == "WeldConstraint" then
				local cf = c.extra.offset
				c.extra.offset = cf and CFrame.new(cf.Position * k) * cf.Rotation
			elseif c.class.Name == "SpecialMesh" then
				if (p.MeshType or c.class.defaults.MeshType).Name == "FileMesh" then
					p.Scale = (p.Scale or Vector3.one) * k
				end
				p.Offset = (p.Offset or Vector3.zero) * k
			elseif c.class.isA.Light then
				p.Range = (p.Range or c.class.defaults.Range or 8) * k
			end
			scaleTree(c, k, pivot)
		end
	end

	define("Model", {
		methods = {
			ScaleTo = function(self, scale: number)
				if type(scale) ~= "number" or scale <= 0 then
					error("ScaleTo expects a number above 0", 2)
				end
				local rec = recOf(self)
				local k = scale / (rec.extra.scale or 1)
				rec.extra.scale = scale
				if k ~= 1 then
					scaleTree(rec, k, self:GetPivot().Position)
				end
			end,
			-- The smallest box along the pivot's axes.
			GetBoundingBox = function(self)
				local rec = recOf(self)
				local pivot = self:GetPivot()
				local low, high
				for _, part in partsOf(rec, {}) do
					local cf = pivot:ToObjectSpace(frameOf(part))
					local half = (part.props.Size or part.class.defaults.Size) / 2
					local x, y, z = cf.XVector * half.X, cf.YVector * half.Y, cf.ZVector * half.Z
					local reach = x:Abs() + y:Abs() + z:Abs()
					low = if low then low:Min(cf.Position - reach) else cf.Position - reach
					high = if high then high:Max(cf.Position + reach) else cf.Position + reach
				end
				if not low then
					return pivot, Vector3.zero
				end
				return pivot * CFrame.new((low + high) / 2), high - low
			end,
		},
	})

	-- ── Attachments and bones ───────────────────────────────────────────────────────

	local world
	function world(rec, posed: boolean)
		local parent = rec.parent and records[rec.parent]
		local base = CFrame.identity
		if parent then
			if parent.class.isA.Attachment then
				base = world(parent, posed)
			elseif parent.class.isA.PVInstance then
				base = if parent.class.isA.BasePart then frameOf(parent) else parent.proxy:GetPivot()
			end
		end
		local cf = base * (rec.props.CFrame or CFrame.identity)
		if posed and rec.props.Transform then
			cf *= rec.props.Transform
		end
		return cf
	end
	MockSpace.worldOf = world

	local function degrees(cf)
		local x, y, z = cf:ToOrientation()
		return Vector3.new(math.deg(x), math.deg(y), math.deg(z))
	end
	local function place(rec, cf)
		rec.props.CFrame = cf
		changed(rec, "CFrame")
	end
	define("Attachment", {
		get = {
			Position = function(rec)
				return (rec.props.CFrame or CFrame.identity).Position
			end,
			Orientation = function(rec)
				return degrees(rec.props.CFrame or CFrame.identity)
			end,
			Axis = function(rec)
				return (rec.props.CFrame or CFrame.identity).XVector
			end,
			SecondaryAxis = function(rec)
				return (rec.props.CFrame or CFrame.identity).YVector
			end,
			WorldCFrame = function(rec)
				return world(rec, false)
			end,
			WorldPosition = function(rec)
				return world(rec, false).Position
			end,
			WorldOrientation = function(rec)
				return degrees(world(rec, false))
			end,
			WorldAxis = function(rec)
				return world(rec, false).XVector
			end,
			WorldSecondaryAxis = function(rec)
				return world(rec, false).YVector
			end,
		},
		set = {
			Position = function(rec, value)
				if typeof(value) ~= "Vector3" then
					error("Unable to assign property Position. Vector3 expected, got " .. typeof(value), 4)
				end
				place(rec, CFrame.new(value) * (rec.props.CFrame or CFrame.identity).Rotation)
			end,
			Orientation = function(rec, value)
				if typeof(value) ~= "Vector3" then
					error("Unable to assign property Orientation. Vector3 expected, got " .. typeof(value), 4)
				end
				place(
					rec,
					CFrame.new((rec.props.CFrame or CFrame.identity).Position)
						* CFrame.fromOrientation(math.rad(value.X), math.rad(value.Y), math.rad(value.Z))
				)
			end,
			WorldCFrame = function(rec, value)
				local base = world(rec, false) * (rec.props.CFrame or CFrame.identity):Inverse()
				place(rec, base:ToObjectSpace(value))
			end,
			WorldPosition = function(rec, value)
				local base = world(rec, false) * (rec.props.CFrame or CFrame.identity):Inverse()
				place(
					rec,
					CFrame.new(base:PointToObjectSpace(value))
						* (rec.props.CFrame or CFrame.identity).Rotation
				)
			end,
		},
	})
	define("Bone", {
		get = {
			TransformedCFrame = function(rec)
				return (rec.props.CFrame or CFrame.identity) * (rec.props.Transform or CFrame.identity)
			end,
			TransformedWorldCFrame = function(rec)
				return world(rec, true)
			end,
		},
	})

	-- ── Camera ──────────────────────────────────────────────────────────────────────

	local function lens(rec): (any, Vector2, number)
		local view = rec.world.viewport
		local fov = rec.props.FieldOfView or 70
		return rec.props.CFrame or CFrame.identity, view, view.Y / 2 / math.tan(math.rad(fov) / 2)
	end
	local function project(self, position, down: number)
		local cf, view, focal = lens(recOf(self))
		local rel = cf:PointToObjectSpace(position)
		local depth = -rel.Z
		local k = focal / (if math.abs(depth) < 1e-4 then 1e-4 else math.abs(depth))
		local x, y = view.X / 2 + rel.X * k, view.Y / 2 - rel.Y * k
		local seen = depth > 0 and x >= 0 and y >= 0 and x <= view.X and y <= view.Y
		return Vector3.new(x, y - down, depth), seen
	end
	local function ray(self, x: number, y: number, depth: number?)
		local cf, view, focal = lens(recOf(self))
		local direction =
			cf:VectorToWorldSpace(Vector3.new((x - view.X / 2) / focal, (view.Y / 2 - y) / focal, -1)).Unit
		return roblox.Ray.new(cf.Position + direction * (depth or 0), direction)
	end
	define("Camera", {
		methods = {
			WorldToViewportPoint = function(self, position)
				return project(self, position, 0)
			end,
			WorldToScreenPoint = function(self, position)
				return project(self, position, GuiLayout.TopInset)
			end,
			ViewportPointToRay = function(self, x: number, y: number, depth: number?)
				return ray(self, x, y, depth)
			end,
			ScreenPointToRay = function(self, x: number, y: number, depth: number?)
				return ray(self, x, y + GuiLayout.TopInset, depth)
			end,
		},
	})

	define("Lighting", {
		methods = {
			GetSunDirection = function(self)
				return MockSpace.sunDirection(recOf(self))
			end,
			GetMoonDirection = function(self)
				return -MockSpace.sunDirection(recOf(self))
			end,
		},
	})

	-- ── Path2D ──────────────────────────────────────────────────────────────────────

	local function pointsOf(self)
		local extra = recOf(self).extra
		extra.points = extra.points or {}
		return extra.points
	end
	local function checked(point)
		if not MockSpace.isPathPoint(point) then
			error("expected a Path2DControlPoint, got " .. typeof(point), 3)
		end
		return point
	end
	-- In pixels of the parent, 0 <= t <= 1 over all pieces.
	local function onCurve(self, t: number): Vector2
		local rec = recOf(self)
		local points = pointsOf(self)
		if #points < 2 then
			error("the path has fewer than two control points", 3)
		end
		local parent = rec.parent and records[rec.parent]
		local box = if parent and parent.class.isA.GuiBase2d
			then rec.world.layout:Box(parent)
			else { w = 0, h = 0, scale = 1 }
		local function px(u): Vector2
			return Vector2.new(
				u.X.Scale * box.w + u.X.Offset * box.scale,
				u.Y.Scale * box.h + u.Y.Offset * box.scale
			)
		end
		local pieces = if rec.props.Closed and #points > 2 then #points else #points - 1
		local at = math.clamp(t, 0, 1) * pieces
		local i = math.min(math.floor(at), pieces - 1)
		local u = at - i
		local from, to = points[i + 1], points[(i + 1) % #points + 1]
		local a, d = px(from.Position), px(to.Position)
		local b, c = a + px(from.RightTangent), d + px(to.LeftTangent)
		return a * (1 - u) ^ 3 + b * (3 * (1 - u) ^ 2 * u) + c * (3 * (1 - u) * u * u) + d * u ^ 3
	end
	define("Path2D", {
		methods = {
			SetControlPoints = function(self, points)
				if #points > 100 then
					error("a Path2D takes at most 100 control points", 2)
				end
				local list = {}
				for i, point in points do
					list[i] = checked(point)
				end
				recOf(self).extra.points = list
			end,
			GetControlPoints = function(self)
				return table.clone(pointsOf(self))
			end,
			GetControlPoint = function(self, index: number)
				return pointsOf(self)[index] or error("control point index out of range", 2)
			end,
			UpdateControlPoint = function(self, index: number, point)
				if not pointsOf(self)[index] then
					error("control point index out of range", 2)
				end
				pointsOf(self)[index] = checked(point)
			end,
			InsertControlPoint = function(self, index: number, point)
				table.insert(pointsOf(self), index, checked(point))
			end,
			RemoveControlPoint = function(self, index: number)
				table.remove(pointsOf(self), index)
			end,
			GetMaxControlPoints = function()
				return 100
			end,
			GetPositionOnCurve = function(self, t: number)
				local at = onCurve(self, t)
				return roblox.UDim2.fromOffset(at.X, at.Y)
			end,
			GetLength = function(self)
				local length, last = 0, onCurve(self, 0)
				for i = 1, 64 do
					local at = onCurve(self, i / 64)
					length += (at - last).Magnitude
					last = at
				end
				return length
			end,
		},
	})

	-- ── Particles ───────────────────────────────────────────────────────────────────

	for _, class in { "ParticleEmitter", "ParticleEmitter2D" } do
		define(class, {
			methods = {
				Emit = function(self, count: number?)
					local rec = recOf(self)
					rec.extra.emitted = (rec.extra.emitted or 0) + (count or 16)
					if rec.world.record then
						rec.extra.bursts = rec.extra.bursts or {}
						table.insert(rec.extra.bursts, count or 16)
					end
				end,
				Clear = function(self)
					recOf(self).extra.bursts = nil
					recOf(self).extra.cleared = true
				end,
			},
		})
	end

	-- ── Interface ───────────────────────────────────────────────────────────────────

	local function box(rec)
		return rec.world.layout:Box(rec)
	end
	local sizes = {
		AbsoluteSize = function(rec)
			local b = box(rec)
			return Vector2.new(b.w, b.h)
		end,
		AbsolutePosition = function(rec)
			local b = box(rec)
			return Vector2.new(b.x, b.y)
		end,
	}
	define("GuiBase2d", {
		get = {
			AbsoluteSize = sizes.AbsoluteSize,
			AbsolutePosition = sizes.AbsolutePosition,
			AbsoluteRotation = function(rec)
				local total, cursor = 0, rec
				while cursor and cursor.class.isA.GuiObject do
					total += cursor.props.Rotation or 0
					cursor = cursor.parent and records[cursor.parent]
				end
				return total
			end,
		},
	})
	local function content(rec)
		local c = rec.world.layout:Content(rec)
		return Vector2.new(c.w, c.h)
	end
	for _, class in { "UIListLayout", "UIGridLayout", "UIPageLayout", "UITableLayout" } do
		define(class, { get = { AbsoluteContentSize = content } })
	end
	define("UIGridLayout", {
		get = {
			AbsoluteCellSize = function(rec)
				local c = rec.world.layout:Content(rec)
				return Vector2.new(c.cellW or 0, c.cellH or 0)
			end,
		},
	})
	define("ScrollingFrame", {
		get = {
			AbsoluteCanvasSize = function(rec)
				local b = box(rec)
				return Vector2.new(b.canvasW or b.w, b.canvasH or b.h)
			end,
			AbsoluteWindowSize = function(rec)
				local b = box(rec)
				return Vector2.new(b.windowW or b.w, b.windowH or b.h)
			end,
		},
	})
	for _, class in { "TextLabel", "TextButton", "TextBox" } do
		define(class, {
			get = {
				TextBounds = function(rec)
					local text = rec.world.layout:Text(rec)
					return Vector2.new(math.ceil(text.w - 0.01), math.ceil(text.h - 0.01))
				end,
				TextFits = function(rec)
					return rec.world.layout:Text(rec).fits
				end,
			},
			set = {
				-- The old name of a face; the engine keeps both in step.
				Font = function(rec, value)
					local font = if typeof(value) == "EnumItem"
						then value
						else (roblox.Enum :: any).Font[value]
					rec.props.Font = font
					if font.Name ~= "Unknown" then
						rec.props.FontFace = roblox.Font.fromEnum(font)
						changed(rec, "FontFace")
					end
				end,
			},
		})
	end
	define("UICorner", {
		set = {
			CornerRadius = function(rec, value)
				if typeof(value) ~= "UDim" then
					error("Unable to assign property CornerRadius. UDim expected, got " .. typeof(value), 4)
				end
				rec.props.CornerRadius = value
				for _, key in { "TopLeftRadius", "TopRightRadius", "BottomLeftRadius", "BottomRightRadius" } do
					rec.props[key] = value
				end
			end,
		},
	})
	define("TextService", {
		methods = {
			GetTextSize = function(self, text: string, size: number, font, frame)
				local face = roblox.Font.fromEnum(font or roblox.Enum.Font.SourceSans)
				local w, h = recOf(self).world.layout:Measure(
					text,
					face.Family,
					face.Weight.Value,
					face.Style.Name == "Italic",
					size,
					if frame and frame.X > 0 then frame.X else nil
				)
				return Vector2.new(math.ceil(w), math.ceil(h))
			end,
			GetTextBoundsAsync = function(self, params)
				local rec = recOf(params)
				local p = rec.props
				local face = p.Font or roblox.Font.fromEnum(roblox.Enum.Font.SourceSans)
				local w, h = recOf(self).world.layout:Measure(
					p.Text or "",
					face.Family,
					face.Weight.Value,
					face.Style.Name == "Italic",
					p.Size or 20,
					if p.Width and p.Width > 0 then p.Width else nil,
					p.RichText
				)
				return Vector2.new(math.ceil(w), math.ceil(h))
			end,
		},
	})

	-- ── Tweens ──────────────────────────────────────────────────────────────────────

	local function complete(rec, state: string)
		local tween = rec.extra
		tween.playing = false
		rec.world.tweens[rec] = nil
		rec.props.PlaybackState = roblox.Enum.PlaybackState[state]
		mock.signalFor(rec, "Completed"):_fire(rec.props.PlaybackState)
	end
	-- Sets the target to where the tween is now; true when it is over.
	local function advance(rec): boolean
		local tween, info = rec.extra, rec.extra.info
		local t = rec.world:Clock() - tween.began - info.DelayTime
		if t < 0 then
			return false
		end
		if not tween.from then
			tween.from = {}
			for key in tween.goal do
				tween.from[key] = tween.target[key]
			end
		end
		local once = info.Time * (if info.Reverses then 2 else 1)
		local over = info.RepeatCount >= 0 and t >= once * (info.RepeatCount + 1) - 1e-9
		local at
		if over or once <= 0 then
			at = if info.Reverses then 0 else 1
		else
			local phase = t % once
			at = if phase > info.Time then (once - phase) / info.Time else phase / info.Time
		end
		local value = MockSpace.ease(at, info.EasingStyle.Name, info.EasingDirection.Name)
		for key, goal in tween.goal do
			tween.target[key] = if at >= 1
				then goal
				elseif at <= 0 then tween.from[key]
				else lerp(tween.from[key], goal, value)
		end
		return over
	end
	define("Tween", {
		methods = {
			Play = function(self)
				local rec = recOf(self)
				local tween = rec.extra
				if tween.playing then
					return
				end
				tween.playing = true
				rec.world.tweenCount += 1
				tween.order = rec.world.tweenCount
				tween.began = rec.world:Clock() - (tween.paused or 0)
				if not tween.paused then
					tween.from = nil
				end
				tween.paused = nil
				rec.props.PlaybackState = roblox.Enum.PlaybackState.Playing
				-- A property has one tween at a time: the newer one takes it over.
				for running in rec.world.tweens do
					if running ~= rec and running.extra.target == tween.target then
						for key in tween.goal do
							if running.extra.goal[key] ~= nil then
								complete(running, "Cancelled")
								break
							end
						end
					end
				end
				rec.world.tweens[rec] = true
			end,
			Cancel = function(self)
				local rec = recOf(self)
				rec.extra.paused = nil
				if rec.extra.playing then
					complete(rec, "Cancelled")
				end
				rec.props.PlaybackState = roblox.Enum.PlaybackState.Cancelled
			end,
			Pause = function(self)
				local rec = recOf(self)
				if rec.extra.playing then
					rec.extra.playing = false
					rec.extra.paused = rec.world:Clock() - rec.extra.began
					rec.world.tweens[rec] = nil
				end
				rec.props.PlaybackState = roblox.Enum.PlaybackState.Paused
			end,
		},
	})
	define("TweenService", {
		methods = {
			GetValue = function(_, alpha: number, style, direction)
				return MockSpace.ease(alpha, style.Name, direction.Name)
			end,
		},
	})
	local function runTweens(w)
		local list = {}
		for rec in w.tweens do
			table.insert(list, rec)
		end
		table.sort(list, function(a, b)
			return a.extra.order < b.extra.order
		end)
		for _, rec in list do
			if w.tweens[rec] then
				if records[rec.extra.target].destroyed then
					w.tweens[rec] = nil
				elseif advance(rec) then
					complete(rec, "Completed")
				end
			end
		end
	end

	-- ── One frame ───────────────────────────────────────────────────────────────────

	local WATCHED = {
		AbsoluteSize = true,
		AbsolutePosition = true,
		AbsoluteContentSize = true,
		AbsoluteCanvasSize = true,
		AbsoluteWindowSize = true,
		AbsoluteCellSize = true,
		TextBounds = true,
	}
	MockSpace.Watched = WATCHED

	-- Before scripts run: tweens. After: the layout's own changed signals.
	function MockSpace.before(w)
		runTweens(w)
	end
	function MockSpace.after(w)
		w.layout:Dirty() -- a camera or a part may have moved a BillboardGui
		for rec, last in w.watched do
			if rec.destroyed then
				w.watched[rec] = nil
			else
				for key, old in last do
					local now = rec.proxy[key]
					if now ~= old then
						last[key] = now
						changed(rec, key)
					end
				end
			end
		end
	end
	-- Someone listens to a layout value.
	function MockSpace.watch(rec, key: string)
		if WATCHED[key] then
			local last = rec.world.watched[rec] or {}
			rec.world.watched[rec] = last
			if last[key] == nil then
				last[key] = rec.proxy[key]
			end
		end
	end
end

return MockSpace
