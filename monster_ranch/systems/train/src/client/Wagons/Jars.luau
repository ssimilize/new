--[[
	Jars: three jars full of Big one can slide large and small. Over each hangs a ring at the height its lid should have, and the door has three eyes:
	an eye opens when the jar before it is right.
]]
local Ease = require(game:GetService("ReplicatedStorage").Packages.Ease)
local Ghost = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Tasks.Ghost)

local V, CF, TURN = Vector3.new, CFrame.new, CFrame.Angles
local HIGH = { 3.6, 7.4, 12.6 } -- of a jar in that size
local TALL = 7 -- of the recipe
local RIGHT, WRONG = Color3.fromRGB(120, 255, 170), Color3.fromRGB(255, 120, 130)

local Jars = { Names = { "train/jar", "train/stand", "train/hoop", "train/in_eye", "train/in_lid" } }
Jars.__index = Jars

function Jars.new(inside: any, n: number, state: any): any
	local self = setmetatable({ inside = inside, n = n, time = 0, jars = {}, still = {} }, Jars) :: any
	local at, Kit = inside:At(n), inside.ctx.World.Kit
	for i, jar in state.jars do
		local foot = at * CF(jar.x, 0, jar.z) * TURN(0, math.pi, 0)
		table.insert(self.still, Kit:Put("train/stand", foot, { parent = inside.folder }))
		local hit = Instance.new("Part")
		hit.Name, hit.Anchored, hit.CanCollide, hit.CanTouch = "TrainBody", true, false, false
		hit.Transparency, hit.CastShadow = 1, false
		hit:SetAttribute("Body", jar.key)
		hit:SetAttribute("Natural", jar.natural)
		hit.Parent = inside.folder
		self.jars[i] = {
			key = jar.key,
			natural = jar.natural,
			want = jar.want,
			foot = foot,
			it = inside:Thing("train/jar"),
			hoops = {
				inside:Thing("train/hoop", { shadow = false, colour = WRONG }),
				inside:Thing("train/hoop", { shadow = false, colour = RIGHT }),
			},
			eye = inside:Thing("train/in_eye", { shadow = false }),
			lid = inside:Thing("train/in_lid", { shadow = false }),
			high = HIGH[jar.natural + 1],
			hit = hit,
			lidded = 1,
			slosh = 0,
		}
	end
	return self
end

function Jars:Step(dt: number, state: any, _now: number, here: boolean)
	self.time += dt
	local inside, time = self.inside, self.time
	local Big = inside.ctx:Get("Big")
	local at = inside:At(self.n)
	for i, jar in self.jars do
		local size = math.clamp(Big:Size(jar.key, jar.natural), 0, 2)
		if size ~= jar.size then
			if jar.size then
				jar.slosh = 1
				inside:Say(if size > jar.size then "grow" else "deflate", jar.foot.Position, 1.2 - size * 0.2)
				inside.ctx.Stage.Fx:Burst("poof", jar.foot.Position + V(0, 3, 0), { size = 2 })
			end
			jar.size = size
		end
		jar.high += (HIGH[size + 1] - jar.high) * math.min(1, dt * 9)
		jar.slosh = math.max(0, jar.slosh - dt * 1.3)
		local wob = jar.slosh * math.sin(time * 19)
		local studs = jar.high * (1 + 0.08 * wob)
		jar.it:At(
			jar.foot
				* CF(0, 0.6, 0)
				* TURN(0.03 * math.sin(time * 2.2 + i), 0, 0.03 * math.sin(time * 2.7 + i) + 0.06 * wob),
			studs / TALL,
			V(1 - 0.08 * wob, 1 + 0.06 * wob, 1 - 0.08 * wob)
		)
		jar.hit.Size = V(studs * 0.8, studs, studs * 0.8)
		jar.hit.CFrame = jar.foot * CF(0, 0.6 + studs / 2, 0)
		local right = size == jar.want
		if right ~= jar.right then
			if right and jar.right ~= nil then
				inside:Say("ding", jar.foot.Position, 1 + i * 0.12)
				inside.ctx.Stage.Fx:Burst(
					"chain",
					jar.foot.Position + V(0, HIGH[jar.want + 1], 0),
					{ size = 1.4 }
				)
			end
			jar.right = right
		end
		local wide = (HIGH[jar.want + 1] / TALL) * 0.86
		for k, hoop in jar.hoops do
			hoop:Show((k == 2) == right)
			hoop:At(
				jar.foot
					* CF(
						0,
						0.6 + HIGH[jar.want + 1] + 0.25 * math.sin(time * 2.4 + i) * (if right then 0 else 1),
						0
					)
					* TURN(0.05 * math.sin(time * 1.7 + i), time * 0.5, 0),
				math.max(0.62, wide)
			)
		end
		jar.lidded += ((if right or state.open then 0 else 1) - jar.lidded) * math.min(1, dt * 10)
		local eye = at * CF((i - 2) * 3.5, 13.4 + 0.08 * math.sin(time * 3 + i), 44.4) * TURN(0, math.pi, 0)
		jar.eye:At(eye * TURN(0.15 * math.sin(time * 1.3 + i), 0.2 * math.sin(time * 0.9 + i), 0), 1.1)
		jar.lid:Show(jar.lidded > 0.04)
		jar.lid:At(
			eye * CF(0, 1.2 * (1 - jar.lidded), 0),
			1.1,
			V(1, math.max(0.05, Ease.outQuad(jar.lidded)), 1)
		)
	end
	if here then
		self:_show(state)
	end
end

-- First the one that is too large: there is the light. Then the one that needs it.
function Jars:_show(state: any)
	local _, z = self.inside:Me(self.n)
	local best, sign = nil, -1
	if not state.open and z > 4 then
		for _, want in { -1, 1 } do
			for _, jar in self.jars do
				if not best and (jar.want - jar.size) * want > 0 then
					best, sign = jar, want
				end
			end
		end
	end
	if not best then
		self.inside:Hand(nil)
		return
	end
	local middle = Ghost.world(function()
		return best.foot.Position + V(0, 0.6 + best.high * 0.55, 0)
	end)
	self.inside:Hand("drag", function()
		local at, glass = middle()
		local t = (self.time * 0.8) % 1
		local view = workspace.CurrentCamera.ViewportSize
		return at and at - Vector2.new(0, sign * (Ease.outCubic(t) - 0.5) * view.Y * 0.3), glass
	end)
end

function Jars:Destroy()
	for _, it in self.still do
		self.inside.ctx.World.Kit:Drop(it)
	end
	for _, jar in self.jars do
		jar.it:Destroy()
		jar.eye:Destroy()
		jar.lid:Destroy()
		for _, hoop in jar.hoops do
			hoop:Destroy()
		end
		jar.hit:Destroy()
	end
	self.inside:Hand(nil)
end

return Jars
