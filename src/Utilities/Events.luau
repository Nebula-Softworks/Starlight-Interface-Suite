local utilities = require("./.")
local binder = require("@packages/binder")
return function()
	local waitedForClick = true
	local activeOnceConnections = {} :: {
		[number]: {
			Connected: boolean,
			Disconnect: () -> nil,
			Callback: (any) -> any,
		},
	}
	local activeConnections = {} :: {
		[number]: {
			Connected: boolean,
			Disconnect: () -> nil,
			Callback: (any) -> any,
		},
	}

	local event = {
		Wait = function(self)
			waitedForClick = false
			repeat
				task.wait()
			until waitedForClick
		end,
		Once = function(self, callback: () -> any)
			local connection = {
				Connected = true,
			}
			connection.Disconnect = function(self)
				if not connection.Connected then
					return
				end
				connection.Connected = false
				table.remove(activeOnceConnections, table.find(activeOnceConnections, connection))
			end
			connection.Callback = function(...)
				local result = callback(...)
				connection:Disconnect()
				return result
			end
			table.insert(activeOnceConnections, connection)
			return connection
		end,
		Connect = function(self, callback: () -> any)
			local connection = {
				Connected = true,
				Callback = callback,
			}
			connection.Disconnect = function(self)
				if not connection.Connected then
					return
				end
				connection.Connected = false
				table.remove(activeOnceConnections, table.find(activeOnceConnections, connection))
			end
			table.insert(activeConnections, connection)
			return connection
		end,
	}
	function event:Fire(...)
		waitedForClick = true
		local hasError = false

		for _, connection in pairs(activeConnections) do
			if connection.Connected then
				if not utilities:SafeCallback(connection.Callback, ...) then
					hasError = true
				end
			end
		end
		for _, connection in ipairs(table.clone(activeOnceConnections)) do
			if connection.Connected then
				if not utilities:SafeCallback(connection.Callback, ...) then
					hasError = true
				end
			end
		end
		return hasError
	end

	event = binder.Wrap(event, {}, nil, { "Wait", "Connect", "Once", "Fire" })

	return event
end
