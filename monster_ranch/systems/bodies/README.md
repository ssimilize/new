# Bodies

A pet from the workshop is about 1.1 MB of packed shapes and pictures a line (`content/pets/<line>/*.txt`), 40 MB for 36 lines.
Whatever lies in ReplicatedStorage is sent to everybody who joins. So this system takes the shapes out of it when the server
starts, before anybody is there, and a client asks for the form it is about to see:

```
Bodies.Get { line = "staticat", copy = "1" | "1_far" | "egg", from = 1 } -> { data = buffer, of = 5 }
```

One piece is 32 KB: other messages pass in between. `Rigs.luau` (bones, 20 KB a line) stays where it is, everybody has it.

`core/client/Critters/Shapes` does the asking. If the shapes lie in ReplicatedStorage all the same (specs, scenes, a place
without this system) it takes them from there.
