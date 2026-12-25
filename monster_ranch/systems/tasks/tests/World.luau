--[[
	World: a server with the shelf, the real ledger and the real ground, and stand-ins for whom one rides and for what is paid.
		local w = require("./World")(t).new()
		w.h   w.Big   w.Tasks   w.paid = { star = n, sewn = { land .. piece }, memories = { [kind] = n } }
		local p = w:Join(lights)            a player with a monster that can be anything, and so many lights of her own
		w:Go(p, x, z)   w:Size(p, size)     there at once, that big at once
		w:Play(p, task, most?) -> seconds   does what Tasks:Hint says until it is solved
		World.make() -> w   without a server yet: give w.stubs and World.SYSTEMS to whoever starts one, then w:Use(h)
]]
return function(t)
	local World = {}
	World.__index = World
	World.SYSTEMS = { "big", "land", "tasks" }

	function World.make()
		local self = setmetatable({ where = {}, taken = {}, out = {}, lent = {} }, World)
		self.paid = { star = 0, sewn = {}, memories = {} }
		local where, taken, paid = self.where, self.taken, self.paid
		local Friends, Mount, Story, Bag = {}, {}, {}, {}
		function Friends:Remember(_, kind)
			paid.memories[kind] = (paid.memories[kind] or 0) + 1
			return 1
		end
		function Friends:Out(player)
			return self.out[player] or {}
		end
		Friends.Out = function(_, player)
			return self.out[player] or {}
		end
		function Mount:Where(player)
			return where[player]
		end
		function Mount:Near(player, x, z, reach)
			local at = where[player]
			return at ~= nil and (at.x - x) ^ 2 + (at.z - z) ^ 2 <= reach * reach
		end
		function Mount:Within(x, z, reach)
			local list = {}
			for player in where do
				if Mount:Near(player, x, z, reach) then
					table.insert(list, player)
				end
			end
			return list
		end
		function Mount:Lead(player)
			return "m_" .. player.UserId .. "_1"
		end
		function Mount:Put(player, x, y, z, why)
			where[player] = { x = x, y = y, z = z, r = 0, why = why }
		end
		function Mount:Take(player, why)
			if taken[player] then
				return false
			end
			taken[player] = why
			return true
		end
		local lent = self.lent
		function Mount:Lend(player, move)
			lent[player] = move.studs
		end
		function Mount:Give(player, why)
			if taken[player] == why then
				taken[player] = nil
			end
		end
		function Mount:Busy(player)
			return taken[player]
		end
		function Story:Sew(_, land, piece)
			table.insert(paid.sewn, land .. " " .. piece)
			return 0
		end
		function Story:Sewn(_, land, piece)
			return table.find(paid.sewn, land .. " " .. piece) ~= nil
		end
		function Bag:Add(_, kind, _, n)
			paid[kind] = (paid[kind] or 0) + n
			return n
		end
		self.Mount = Mount
		self.stubs = { Friends = Friends, Mount = Mount, Story = Story, Bag = Bag }
		return self
	end

	function World.new()
		local self = World.make()
		return self:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = self.stubs }))
	end

	function World:Use(h: any): any
		self.h = h
		self.Big, self.Tasks = self.h:System("Big"), self.h:System("Tasks")
		self.Big:RegisterKind("m", {
			Look = function(key)
				local user = tonumber(string.match(key, "^m_(%d+)_"))
				return { natural = 0, cap = 3, owner = user, purse = "hand", may = true }
			end,
		})
		return self
	end

	function World:Join(lights: number?, joined: any?)
		local player = joined or self.h:Join()
		self.where[player] = { x = 0, y = 0, z = 0, r = 0 }
		for _, why in { "friend", "toon", "jelly", "clay", "plush", "foil" } do
			if self.Big:Free(player) < (lights or 1) then
				self.Big:Grant(player, why)
			end
		end
		return player
	end

	function World:Go(player: any, x: number, z: number)
		local was = self.where[player]
		self.where[player] = { x = x, y = if was and was.y < -100 then was.y else 0, z = z, r = 0 }
	end

	function World:Size(player: any, size: number)
		local fine, why = self.Big:SetSize(player, "m_" .. player.UserId .. "_1", size)
		assert(fine, why)
	end

	-- h:Advance jumps a second at a time; whoever has to stand still for less than that is only seen in the steps of the game.
	function World:Wait(seconds: number)
		for _ = 1, math.ceil(seconds / 0.2 - 0.001) do
			self.h:Advance(0.2)
		end
	end

	-- What one would want to know when it did not go as it should.
	function World:Tell(player: any, task: string): string
		local state, at, big = self:State(task), self.where[player], self.h:Session(player, "Big")
		local list = {}
		for key, value in state.now do
			table.insert(list, `{key}={if type(value) == "table" then "{}" else value}`)
		end
		table.sort(list)
		for _, loan in big and big.loans or {} do
			table.insert(list, `light {loan.key} {loan.n}`)
		end
		local size = self.Big:Size("m_" .. player.UserId .. "_1")
		return `she {at.x // 1} {at.z // 1} size {size} free {self.Big:Free(player)}, it {state.x // 1} {state.z // 1}, `
			.. table.concat(list, " ")
	end

	function World:State(task: string): any
		return self.h.kernel.State:GlobalRoot("Tasks").open[task]
	end

	function World:Play(player: any, task: string, most: number?): number
		local began = self.h:Session(player, "Tasks").now ~= false
		for seconds = 0, most or 60, 0.2 do
			if self:State(task).till or began and not self.h:Session(player, "Tasks").now then
				return seconds
			end
			local hint = self.Tasks:Hint(player, task)
			if hint and hint.key and self.Big:Size(hint.key) ~= hint.to then
				self.h:Call(player, "Big.Size", { key = hint.key, size = hint.to })
			end
			if hint and hint.x then
				self:Go(player, hint.x, hint.z)
			end
			if hint and hint.size then
				self:Size(player, hint.size)
			end
			if hint and hint.what then
				self.h:Call(player, "Tasks.Act", { task = task, what = hint.what, n = hint.n })
			end
			self.h:Advance(0.2)
		end
		error(`{task} is not solved in time: {self:Tell(player, task)}`)
	end

	return World
end
