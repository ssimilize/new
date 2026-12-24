--[[
	Wild, server: a STUB. Monsters nobody owns, as numbers on the server and as bodies on the screen. Every function is there and answers with nothing; the lane that owns
	Wild fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Hears     Big.Sized, Land.Weather, Land.Hour

	API
	  Wild:Get(key) -> any
	      { key, id, line, stuff, coat, size, x, z, r, mood, land, way = false | id, only = false | user id }
	  Wild:Near(x, z, reach) -> { any }
	      rows
	  Wild:Spawn(row) -> string?
	      { line, stuff, coat?, size, x, z, way?, life?, only? } -> key
	  Wild:Remove(key, why)
	  Wild:Hold(key, why) -> boolean
	      it stands still for a fight or in somebody's hands; false = somebody else has it
	  Wild:Free(key)
	  Wild:Meet(player, key) -> boolean
	      true the first time today: only then it pays and trusts
	  Wild:RegisterWay(id, fn)
	      called every 5 seconds; the system that owns a way (content/Ways) spawns by it
]]

local Wild = {
	Name = "Wild",
	Dependencies = { "Big", "Land", "Mount" },
}

function Wild:Get(_key: string): any
	return nil
end

function Wild:Near(_x: number, _z: number, _reach: number): { any }
	return {}
end

function Wild:Spawn(_row: any): string?
	return nil
end

function Wild:Remove(_key: string, _why: string): () end

function Wild:Hold(_key: string, _why: string): boolean
	return false
end

function Wild:Free(_key: string): () end

function Wild:Meet(_player: any, _key: string): boolean
	return false
end

function Wild:RegisterWay(_id: string, _fn: (number) -> ()): () end

function Wild.Init(_ctx) end

return Wild
