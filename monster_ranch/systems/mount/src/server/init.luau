--[[
	Mount, server: a STUB. You and your lead monster are one body in four sizes. Every function is there and answers with nothing; the lane that owns
	Mount fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Session   busy = false | why, dip = false | { stuff, till }
	Global    riders = { [u<id>] = { user, key, line, stuff, coat, hat, foot, behind = false | user } }
	Hears     Friends.Team, Friends.Joined

	API
	  Mount:Where(player) -> any
	      { x, y, z, r, land, on }; who sits behind a friend is where he is
	  Mount:Near(player, x, z, reach) -> boolean
	      reach plus half her body
	  Mount:Within(x, z, reach) -> { any }
	      the players near a place
	  Mount:Lead(player) -> string?
	      body key of what she rides
	  Mount:Stuff(player) -> string
	      stuff id: the bath before her own
	  Mount:Put(player, x, y, z, why)
	      there at once, on both sides
	  Mount:Take(player, why) -> boolean
	      false when somebody else has her; why: "ring" "hold" "leap" "dream" "film" "hill" "home"
	  Mount:Give(player, why)
	      whoever takes gives back, also when a player leaves
	  Mount:Busy(player) -> string?
	      why somebody has her
]]

local Mount = {
	Name = "Mount",
	Dependencies = { "Big", "Land", "Friends" },
}

function Mount:Where(_player: any): any
	return nil
end

function Mount:Near(_player: any, _x: number, _z: number, _reach: number): boolean
	return false
end

function Mount:Within(_x: number, _z: number, _reach: number): { any }
	return {}
end

function Mount:Lead(_player: any): string?
	return nil
end

function Mount:Stuff(_player: any): string
	return "ink"
end

function Mount:Put(_player: any, _x: number, _y: number, _z: number, _why: string): () end

function Mount:Take(_player: any, _why: string): boolean
	return false
end

function Mount:Give(_player: any, _why: string): () end

function Mount:Busy(_player: any): string?
	return nil
end

function Mount.Init(_ctx) end

return Mount
