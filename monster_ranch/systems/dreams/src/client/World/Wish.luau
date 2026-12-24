--[[
	Wish: the small thing the third sleeper lost, on every floor in another size, and on the last one the place where it comes true.

	  Wish.new(ctx, floor) -> wish           the things themselves are items of the floor (Plan.wish): roles "wish" and "end"
	  wish:Step(dt, seconds, row, me)        me.at = Vector3, my feet; what is found comes along and circles above my head
	  wish:True(at)                          it has come true
]]

local Wish = {}
Wish.__index = Wish

local V3 = Vector3.new
local FLY = 0.7 -- seconds from where it lay to my head

function Wish.new(ctx: any, floor: any, found: number): any
	return setmetatable({ _ctx = ctx, _floor = floor, _found = found, _fly = 0 }, Wish)
end

function Wish:Step(dt: number, seconds: number, row: any, me: any)
	local thing = self._floor:Of("wish")[1]
	if thing and thing.up >= 1 then
		if row.found > self._found then
			if self._fly == 0 then
				self._ctx.Stage.Fx:Burst("sparkle", thing.home.Position, { size = 3 })
				self._ctx.Stage.Sound:Play("unlock", {})
			end
			self._fly = math.min(1, self._fly + dt / FLY)
			local share = self._fly * self._fly * (3 - 2 * self._fly)
			local round = seconds * 1.7
			local high = me.tall + 3 + me.tall * 0.1
			local over = me.at
				+ V3(math.cos(round) * 2.5, high + math.sin(seconds * 3) * 0.4, math.sin(round) * 2.5)
			local arc = V3(0, math.sin(share * math.pi) * 10, 0)
			thing.set(CFrame.new(thing.home.Position:Lerp(over, share) + arc) * CFrame.Angles(0, round, 0))
		else
			-- It turns and hops a little: here, here!
			local hop = math.max(0, math.sin(seconds * 2.4)) ^ 4
			thing.set(
				thing.home
					* CFrame.new(0, hop * thing.item.size * 0.25, 0)
					* CFrame.Angles(0, seconds * 0.9, 0)
			)
		end
	end
	for _, one in self._floor:Of("end") do
		if one.up >= 1 then
			local breath = math.sin(seconds * (if row.wished then 7 else 1.6))
			local high = if row.wished then math.abs(breath) * one.item.size * 0.12 else 0
			one.set(one.home * CFrame.new(0, high, 0) * CFrame.Angles(0, 0, breath * 0.05))
		end
	end
end

function Wish:True(at: Vector3)
	local Stage = self._ctx.Stage
	Stage.Fx:Burst("hearts", at, { size = 6 })
	Stage.Fx:Confetti({ count = 40 })
	Stage.Sound:Play("fanfare", {})
end

return Wish
