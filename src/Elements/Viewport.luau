local binder = require("@packages/binder")
local Creator = require("../Utilities/Creator")
local utilities = require("../Utilities")
local Enums = require("../Utilities/Enums")
local services = require("../Utilities/Services")

return function(
	Config: {
		Object: BasePart | Model,
		Clone: boolean?,
		Camera: Instance,
		Interactive: boolean?,
		AutoFocus: boolean?,
		Height: number?,
		HeightMethod: Enums.HeightMethod?,

		ConfigFlag: any?,
		IgnoreConfig: boolean?,
	},
	Container,
	Library
)
	if
		not Config.Object
		or (typeof(Config.Object) == "Instance" and not (Config.Object:IsA("BasePart") or Config.Object:IsA("Model")))
	then
		return task.spawn(error, "Starlight Interface Suite | Specify a model or base part!")
	end

	local New = function(Class, Properties, Children)
		return Creator:New(Class, Properties, Children, Library)
	end

	local Viewport = setmetatable({
		Type = "Viewport",
		Config = Config,
		Camera = if not Config.Camera then Instance.new("Camera") else Config.Camera,
	}, {
		__index = function(self, key)
			if key == "Distance" then
				return (self.Camera.CFrame.Position - self:GetPivotPosition()).Magnitude or 0
			end
			if key == "CameraCFrame" then
				return self.Camera.CFrame
			end
			if key == "CameraFOV" then
				return self.Camera.FieldOfView
			end
			return
		end,
		__newindex = function(self, key, value)
			if key == "Distance" then
				assert(typeof(value) == "number" and value > 0, "Distance must be greater than 0.")
				local Position = self:GetPivotPosition()
				local Offset = self.Camera.CFrame.Position - Position
				local Direction = Offset.Magnitude > 0 and Offset.Unit or -self.Camera.CFrame.LookVector

				self.Camera.CFrame = CFrame.lookAt(Position + Direction * value, Position)
				return
			end
			if key == "CameraCFrame" then
				self.Camera.CFrame = typeof(value) == "CFrame" and value or self.Camera.CFrame
				return
			end
			if key == "CameraFOV" then
				self.Camera.FieldOfView = math.clamp(value, 1, 120)
				return
			end

			if key == "Type" then
				return
			end

			rawset(self, key, value)
		end,
	})

	-- backend code
	local function getObjectSize(obj: BasePart | Model)
		if obj:IsA("BasePart") then
			return obj.Size
		end
		return select(2, obj:GetBoundingBox())
	end
	function Viewport:Focus()
		local ModelSize = getObjectSize(Viewport.Config.Object)
		local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
		local ModelPosition = (Viewport.Config.Object :: PVInstance):GetPivot().Position

		Viewport.Camera.CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, MaxExtent * 2), ModelPosition)
	end
	function Viewport:GetPivotPosition()
		return (Viewport.Config.Object :: PVInstance):GetPivot().Position
	end
	local function OrbitCamera(Yaw: number, Pitch: number)
		local Position = Viewport:GetPivotPosition()
		local Camera = Viewport.Camera

		local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), Yaw)
		Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

		local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, Pitch)
		local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

		if PitchedCFrame.UpVector.Y > 0.1 then
			Camera.CFrame = PitchedCFrame
		end
	end

	local function ZoomCamera(Amount: number)
		Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * Amount
	end

	-- binder updates
	Viewport.Config = binder.Wrap(Viewport.Config, {
		Object = function(object: BasePart | Model)
			local objectToDisplay: Instance = object
			if Viewport.Config.Clone then
				local archiveChanged = false
				if not object.Archivable then
					object.Archivable = true
					archiveChanged = true
				end
				objectToDisplay = object:Clone()
				if archiveChanged then
					object.Archivable = false
				end
			end
			for _, oldObj in pairs(Viewport.Instance.Background.ViewportFrame:GetChildren()) do
				if oldObj ~= Viewport.Camera then
					oldObj:Destroy()
				end
			end
			objectToDisplay.Parent = Viewport.Instance.Background.ViewportFrame
			Viewport.Instance.Name = "Viewport_" .. objectToDisplay:GetFullName()
		end,
		Camera = function(camera: Camera?)
			if not camera then
				camera = Instance.new("Camera")
			end
			local previousCamera = Viewport.Camera
			Viewport.Camera = camera
			if previousCamera ~= camera and previousCamera.Parent == Viewport.Instance.Background.ViewportFrame then
				previousCamera.Parent = nil
			end
			camera.Parent = Viewport.Instance.Background.ViewportFrame
			Viewport.Instance.Background.ViewportFrame.CurrentCamera = camera
		end,
		AutoFocus = function(value)
			if value then
				Viewport:Focus()
			end
		end,
		Interactive = function(value)
			Viewport.Instance.Background.ViewportFrame.Active = value or false
		end,
		Height = function(value)
			if not value or value < 0 then
				Viewport.Config.Height = 1
			end

			if Viewport.Config.HeightMethod == Enums.HeightMethods.Absolute then
				Viewport.Instance.Size = UDim2.fromOffset(0, value)
			else
				Viewport.Instance.Size = UDim2.fromOffset(0, (Viewport.Instance.AbsoluteSize.X - 2) * value)
			end
		end,
	})

	Viewport.Instance = New("Frame", {
		Name = "Viewport_" .. Viewport.Config.Object:GetFullName(),
		Parent = Container.ElementContainer,

		BackgroundTransparency = 1,
		ZIndex = Container.ElementContainer.ZIndex + 1,
	}, {
		New("Frame", {
			Name = "Background",
			Position = UDim2.fromOffset(-2, 0),
			Size = UDim2.new(1, -2, 1, -2),
			ZIndex = Container.ElementContainer.ZIndex + 1,
			ThemeData = {
				BackgroundColor3 = "ElementBackground",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIStroke", {
				Transparency = 0.5,
				ThemeData = {
					Color = "Stroke",
				},
			}),

			New("ViewportFrame", {
				Position = UDim2.fromOffset(1, 1),
				Size = UDim2.new(1, -2, 1, -2),
				ZIndex = Container.ElementContainer.ZIndex + 2,
			}),
		}),
	})

	local viewportFrame = Viewport.Instance.Background.ViewportFrame
	Viewport.Camera.Parent = viewportFrame
	viewportFrame.CurrentCamera = Viewport.Camera

	binder.Apply(Config, Viewport.Config)
	if not Config.Camera and Config.AutoFocus == nil then
		Viewport:Focus()
	end

	Creator:AddSignal(Viewport.Instance.Background.ViewportFrame.MouseEnter, function()
		if not Viewport.Config.Interactive then
			return
		end

		pcall(function()
			(Viewport.Instance :: Frame):FindFirstAncestorOfClass("ScrollingFrame").ScrollingEnabled = false
		end)
	end)
	Creator:AddSignal(Viewport.Instance.Background.ViewportFrame.MouseLeave, function()
		if not Viewport.Config.Interactive then
			return
		end

		pcall(function()
			(Viewport.Instance :: Frame):FindFirstAncestorOfClass("ScrollingFrame").ScrollingEnabled = true
		end)
	end)
	local Dragging, Pinching = false, false
	local LastMousePos, LastPinchDist = nil, 0
	Creator:AddSignal(Viewport.Instance.Background.ViewportFrame.InputBegan, function(input)
		if not Viewport.Config.Interactive then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton2
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or (input.UserInputType == Enum.UserInputType.Touch and not Pinching)
		then
			Dragging = true
			LastMousePos = input.Position
		end
	end)
	Creator:AddSignal(services.UserInputService.InputEnded, function(input)
		if not Viewport.Config.Interactive then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseButton2
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			Dragging = false
		end
	end)
	Creator:AddSignal(services.UserInputService.InputChanged, function(input)
		if not Viewport.Config.Interactive then
			return
		end

		if not Dragging or Pinching then
			return
		end

		if
			input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		then
			local MouseDelta = input.Position - LastMousePos
			LastMousePos = input.Position

			OrbitCamera(-MouseDelta.X * 0.01, -MouseDelta.Y * 0.01)
		end
	end)
	Creator:AddSignal(Viewport.Instance.Background.ViewportFrame.InputChanged, function(input)
		if not Viewport.Config.Interactive then
			return
		end

		if input.UserInputType == Enum.UserInputType.MouseWheel then
			ZoomCamera(input.Position.Z * 2)
		end
	end)
	Creator:AddSignal(services.UserInputService.TouchPinch, function(touchPositions, _, _, state)
		if not Viewport.Config.Interactive then
			return
		end

		if not utilities:MouseIsOverFrame(Viewport.Instance.Background.ViewportFrame, touchPositions[1]) then
			return
		end

		if state == Enum.UserInputState.Begin then
			Pinching = true
			Dragging = false
			LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
		elseif state == Enum.UserInputState.Change then
			local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
			local delta = (currentDist - LastPinchDist) * 0.1
			LastPinchDist = currentDist
			ZoomCamera(delta)
		elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			Pinching = false
		end
	end)

	Creator:AddSignal(Viewport.Instance:GetPropertyChangedSignal("AbsoluteSize"), function()
		if not (Viewport.Config.HeightMethod == Enums.HeightMethods.AspectRatio) then
			return
		end

		if Viewport.Instance.Size.Y.Offset == (Viewport.Instance.AbsoluteSize.X - 2) * Viewport.Config.Height then
			return
		end
		Viewport.Instance.Size = UDim2.fromOffset(0, (Viewport.Instance.AbsoluteSize.X - 2) * Viewport.Config.Height)
	end)

	function Viewport:Rotate(yaw: number, pitch: number?)
		OrbitCamera(math.rad(yaw or 0), math.rad(pitch or 0))
	end

	function Viewport:Zoom(value: number)
		ZoomCamera(value)
	end

	function Viewport:LookAt(pos: Vector3?)
		Viewport.Camera.CFrame = CFrame.lookAt(Viewport.Camera.CFrame.Position, pos or Viewport:GetPivotPosition())
	end

	local zindexupd = Creator:AddSignal(Container.ElementContainer:GetPropertyChangedSignal("ZIndex"), function()
		Viewport.Instance.ZIndex = Container.ElementContainer.ZIndex + 1
		Viewport.Instance.Background.ZIndex = Container.ElementContainer.ZIndex + 1
		Viewport.Instance.Background.ViewportFrame.ZIndex = Container.ElementContainer.ZIndex + 2
	end)

	function Viewport:Destroy()
		Viewport.Instance:Destroy()
		zindexupd:Disconnect()
		Viewport = nil
	end

	return Viewport
end
