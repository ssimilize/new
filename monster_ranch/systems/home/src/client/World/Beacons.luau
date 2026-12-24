--[[
	Beacons: a small lantern over the head of every friend who is here (NUMBERS.md 21.20), as large to the eye from far away as from near, so that two who
	came together find each other. Who is a friend knows the server: session.Home.friends = { [u<user id>] = true }; the map of the hud reads it too.
	Where she is knows the hud (Hud:Pal), also when her body is too far away to be here (streaming): the lantern hangs where the server sees her.

		local beacons = Beacons.new(ctx, parent)      beacons:Step(real)      beacons:Destroy()
]]

local Players = game:GetService("Players")

local Beacons = {}
Beacons.__index = Beacons

local OVER = 3.4 -- studs over the head of the hero
local NEAR, MOST = 45, 12 -- so far it has its own size; it never grows beyond so many times that
local V = Vector3.new

function Beacons.new(ctx: any, parent: () -> Instance?): any
	return setmetatable({ ctx = ctx, parent = parent, clock = 0, look = 0, all = {} }, Beacons)
end

function Beacons:_drop(name: string)
	self.ctx.World.Kit:Drop(self.all[name].thing)
	self.all[name] = nil
end

function Beacons:_sync()
	local ctx = self.ctx
	local friends, Hud = ctx.Store:Get("session.Home.friends") or {}, ctx:Get("Hud")
	for name in friends do
		local player = Players:GetPlayerByUserId(tonumber(string.sub(name, 2)) or 0)
		local want = player ~= nil and not (Hud and Hud.Hidden and Hud:Hidden(ctx.Player, player))
		if want and not self.all[name] then
			self.all[name] = {
				player = player,
				scale = 1,
				thing = ctx.World.Kit:Put("toon/home_beacon", CFrame.new(0, -500, 0), {
					parent = self.parent(),
					shadow = false,
				}),
			}
		elseif not want and self.all[name] then
			self:_drop(name)
		end
	end
	for name in table.clone(self.all) do
		if not friends[name] then
			self:_drop(name)
		end
	end
end

function Beacons:Step(real: number)
	self.clock += real
	self.look -= real
	if self.look <= 0 then
		self.look = 0.5
		self:_sync()
	end
	local camera, Mount, Hud = workspace.CurrentCamera, self.ctx:Get("Mount"), self.ctx:Get("Hud")
	for name, one in self.all do
		local character = one.player.Character
		local root = character and character.PrimaryPart
		local at: Vector3? = root and root.Position
		if Hud and Hud.Pal then
			at = Hud:Pal(one.player.UserId) or at
		end
		if not at or Mount and Mount.Hidden and Mount:Hidden(one.player.UserId) then -- in a fight, a dream, or not here yet
			one.thing:PivotTo(CFrame.new(0, -500, 0))
			continue
		end
		local scale = math.clamp((camera.CFrame.Position - at).Magnitude / NEAR, 1, MOST)
		-- Not every frame, a new size costs; and only once its meshes are there: they come in the size of the beginning.
		if math.abs(scale / one.scale - 1) > 0.06 and #one.thing:GetChildren() > 0 then
			one.scale = scale
			one.thing:ScaleTo(scale)
		end
		local sway = math.sin(self.clock * 1.9 + #name) * 0.16
		one.thing:PivotTo(
			CFrame.new(at + V(0, OVER + 1.2 * one.scale, 0)) * CFrame.Angles(0, self.clock * 0.4, sway)
		)
	end
end

function Beacons:Destroy()
	for name in table.clone(self.all) do
		self:_drop(name)
	end
end

return Beacons
