export type EventWrapper = typeof(setmetatable({} :: { any }, {})) &
	{
		ClassName: "EventWrapper";
		
		Bind: (self: EventWrapper, signal: RBXScriptSignal, fn: (... any) -> ()) -> RBXScriptConnection;
		Add: (self: EventWrapper, connection: RBXScriptSignal) -> RBXScriptConnection;
		
		Clear: (self: EventWrapper) -> ();
		Destroy: (self: EventWrapper) -> ();
	};

export type _EventWrapper = EventWrapper &
	{
		_Connections: { RBXScriptConnection };
	};

local EventWrapper = {};
local mt = { __index = EventWrapper };

local ActiveWrappers = setmetatable({}, {
	__mode = "v";
});

function EventWrapper:__cleanup(tracker: any): () -> ()
	return function()
		local target = tracker.ref;
		
		if target and target._Connections then target:Clear(); table.move({}, 1, 0, 1, tracker.ref); end
	end
end

function EventWrapper:__createGuard(_onGC: () -> ()): any
	local proxy = newproxy(true);
	
	getmetatable(proxy).__gc = _onGC;
	
	return proxy;
end

function EventWrapper.new(): _EventWrapper
	local self = setmetatable({
		
		_Connections = {};
		
	}, mt) :: _EventWrapper;
	
	local tracker = setmetatable({
		ref = self;
	}, {
		__mode = "v";
	});
	
	self._cleanup = self:__createGuard(self:__cleanup(tracker));
	table.insert(ActiveWrappers, self);
	
	return self :: _EventWrapper;
end

function EventWrapper:Bind(signal: RBXScriptSignal, fn: (... any) -> ()): RBXScriptConnection
	local connection = signal:Connect(fn);
	return self:Add(connection);
end

function EventWrapper:Add(connection: RBXScriptConnection): RBXScriptConnection
	table.insert(self._Connections, connection);
	return connection;
end

function EventWrapper:Clear(): ()
	for _, connection in ipairs(self._Connections) do
		if connection.Connected then connection:Disconnect(); end
	end;
	
	table.clear((self :: _EventWrapper)._Connections);
end

function EventWrapper:Destroy(): ()
	self:Clear();
	
	table.remove(ActiveWrappers, table.find(ActiveWrappers, self));
	setmetatable(self, nil);
end

return EventWrapper;
