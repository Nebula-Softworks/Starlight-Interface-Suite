-- so we only have to run require("..whateverpath../Elements") to access all of them rather then require("Elements/Button"), require("Elements/Toggle") for all etc

return setmetatable({}, {
	__index = function(table, key)
		return require(`@self/{key}`)
	end,
})

-- for every element while you can use the Callback property, its recommended to just use :Connect and :Disconnect on your own on the element's event properties
-- this offers alot more customisability and direct-ness compared to a function property.
-- But of course you can use callback, and changing the callback property dynamically will update the function.
