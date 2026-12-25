--[[
	ServerKit: the server's kit (core/server/Kit) in the world of a client, so that a spec has what the game has: the client
	asks the system things, and what the server gives appears in its PlayerGui.

		local h = t.TestKernel.new({ systems = { "things" } })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		local server = ServerKit(c, h, ahead?)      ahead: math.huge = the old game, everything is baked unasked. server.Kit -> { Line, Memory, Folder }
		c:Boot()                            server.Given, server.Taken -> how many names so far
	Move time with c:Advance: c.world:Frame moves the client alone, and the server answers nobody.
]]
return function(c, h, ahead: number?)
	local server = { Kit = nil :: any, Given = 0, Taken = 0 }
	c:Substitute(c.core.QABridge, "core/server/Kit.luau")
	local Kit
	c.world:Run(function()
		Kit = c:require(c.core.QABridge)
		server.Kit = Kit.Start(ahead)
	end)
	h.kernel._systems.Things.module.Kit = {
		Give = function(_, names, near)
			server.Given += #names
			return Kit.Give(c.localPlayer, names, near)
		end,
		Take = function(_, names)
			server.Taken += #names
			Kit.Take(c.localPlayer, names)
		end,
	}
	return server
end
