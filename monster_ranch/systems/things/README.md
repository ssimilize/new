# Things

All baked things of all worlds are 123 MB (23 Dec 2026). A small phone has 64 for them. So the server keeps them
(`core/server/Kit`) and a client asks for those it is about to see:

```
Things.Get { names = { "jelly/isle", ... }, back = { "clay/tower", ... } } -> { never = { names the server will not have }, done = all baked }
```

The copies come into the `PlayerGui` of that player (a ScreenGui `Kit` that draws nothing), so nobody else receives them.
What is not baked yet comes as soon as it is, and is baked before everything that nobody waits for.
What will never come (a dream of another day, a server that may not bake) the client bakes for itself.

`core/client/World/Kit` does the asking; its header says when. Nothing else should call this action.
