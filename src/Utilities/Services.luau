local services = {}

local function cast(service: string): any
	-- no clue how vim gets detected BUT this apparently fixes it
	if service == "VirtualInputManager" then
		if not services.vim then
			services.vim = Instance.new("VirtualInputManager")
		end
		return services.vim
	end
	services[service] = services[service] and services[service]
		or ((cloneref and cloneref(game:GetService(service))) or game:GetService(service))
	return services[service]
end

return setmetatable(
	{
		PlayerGui = cast("Players").LocalPlayer:WaitForChild("PlayerGui"),
		Mouse = cast("Players").LocalPlayer:GetMouse(),
		LocalPlayer = cast("Players").LocalPlayer,
		Camera = cast("Workspace").CurrentCamera,
	} :: {
		Camera: Camera,
		PlayerGui: PlayerGui,
		Mouse: Mouse,
		LocalPlayer: Player,

		-- i might be missing some
		AnalyticsService: AnalyticsService,
		AssetService: AssetService,
		CollectionService: CollectionService,
		GuiService: GuiService,
		HttpService: HttpService,
		MarketplaceService: MarketplaceService,
		Stats: Stats,
		CoreGui: CoreGui,
		RunService: RunService,
		TweenService: TweenService,
		TextService: TextService,
		UserInputService: UserInputService,
		Players: Players,
		Teams: Teams,
	},
	{
		__index = function(table, key)
			return cast(key)
		end,
	}
)
