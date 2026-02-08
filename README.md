# Event-Wrapper
Event-Wrapper helps you manage Roblox event connections.

# How to use

Require the module:
```lua  
local EventWrapper = require(path.to.EventWrapper)
```

Create a wrapper:
```lua
local Wrapper = EventWrapper.new()
```

Connect events:
```lua
-- Examples:

Wrapper:Bind(part.Touched, function(hit)
	print(hit.Name)
end)

Wrapper:Bind(game:GetService("RunService").Heartbeat, function(delta)
  print(delta)
end)

Wrapper:Bind(game:GetService("Players").PlayerAdded, function(player)
	print(player.Name)
end)
```

Clear Events:
```lua
Wrapper:Clear()
```

Destroy Events:
```lua
Wrapper:Destroy()
```

