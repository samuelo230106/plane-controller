-- Services

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local InputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")

-- Variables

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()
local Character = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Head = Character:WaitForChild("Head")
local Torso = Character:WaitForChild("Torso")

local Camera = workspace.CurrentCamera

local PlayerGui = Player:WaitForChild("PlayerGui")
local PlaneUI = PlayerGui:WaitForChild("PlaneUI")
local Holder = PlaneUI:WaitForChild("Holder")

local AlertsFrame = Holder:WaitForChild("Alerts")
local AlertTemplate = AlertsFrame:WaitForChild("Template")
local ControlsButton = Holder:WaitForChild("Controls")
local SpecificationsButton = Holder:WaitForChild("Specifications")
local AltitudeLabel = Holder:WaitForChild("Altitude")
local FlapLabel = Holder:WaitForChild("Flap")
local FuelLabel = Holder:WaitForChild("Fuel")
local GForceLabel = Holder:WaitForChild("GForce")
local GearLabel = Holder:WaitForChild("Gear")
local HeadingLabel = Holder:WaitForChild("Heading")
local RPMLabel = Holder:WaitForChild("RPM")
local SpeedLabel = Holder:WaitForChild("Speed")
local ThrottleLabel = Holder:WaitForChild("Throttle")

local SpecsFrame = PlaneUI:WaitForChild("SpecificationsFrame")
local SpecHolder = SpecsFrame:WaitForChild("Specifications")
local MaxSpd = SpecHolder:WaitForChild("MaxSpeed")
local Armament = SpecHolder:WaitForChild("Armament")

local MobileControlsFrame = PlaneUI:WaitForChild("MobileControls")
local Surfaces = MobileControlsFrame:WaitForChild("Surfaces")
local Toggles = MobileControlsFrame:WaitForChild("Toggles")

local APButton = Toggles:WaitForChild("Auto Pilot")
local FireButton = Toggles:WaitForChild("Fire")
local BrakesButton = Toggles:WaitForChild("Brakes")
local EngineButton = Toggles:WaitForChild("Engine")
local FlapsButton = Toggles:WaitForChild("Flaps")
local GearButton = Toggles:WaitForChild("Gears")
local ThrottleUp = Toggles:WaitForChild("ThrottleUp")
local ThrottleDown = Toggles:WaitForChild("ThrottleDown")

local UpElevator = Surfaces:WaitForChild("UpElev")
local DownElevator = Surfaces:WaitForChild("DownElev")
local LeftAileron = Surfaces:WaitForChild("LeftAileron")
local RightAileron = Surfaces:WaitForChild("RightAileron")
local LeftRudder = Surfaces:WaitForChild("LeftRudder")
local RightRudder = Surfaces:WaitForChild("RightRudder")

local Locator = script:WaitForChild("Locator")
local PlaneModel = Locator.Value

local IsEngineSpoolingUp = false
local IsEngineSpoolingDown = false
local IsChangingRPM = false
local TargetRPM = 100

local ForwardFacingDirection = Vector3.one

local Functional = PlaneModel:WaitForChild("Functional")
local Scripts = PlaneModel:WaitForChild("Scripts")
local Remotes = PlaneModel:WaitForChild("Remotes")
local Weapons = PlaneModel:WaitForChild("Weapons")
local Plane = PlaneModel:WaitForChild("Plane")

local HitboxFolder = Plane:WaitForChild("Hitbox")

local Undercarriage = Plane:WaitForChild("Undercarriage")
local RightWheel = Undercarriage:WaitForChild("Right Wheel")
local LeftWheel = Undercarriage:WaitForChild("Left Wheel")

local Engine = Plane:WaitForChild("Engine")
local Motor = Engine:WaitForChild("Engine 1"):WaitForChild("Motor")
local HoldPlane = Motor:WaitForChild("HoldPlane")
local PropellerHinges = {}
for _, Item in Engine:GetDescendants() do
	if Item:IsA("HingeConstraint") then
		table.insert(PropellerHinges, Item)
	end
end

local CenterPropAttachment = Motor:WaitForChild("CenterPropAttachment")
local ForwardFacingAttachment = Motor:WaitForChild("ForwardFacingAttachment")

local EngineStartSound = Motor:WaitForChild("EngineStart")
local EngineIdleSound = Motor:WaitForChild("EngineSound")

local UpdateState = Remotes:WaitForChild("UpdateState")
local SoundControl = Remotes:WaitForChild("SoundControl")
local ReadState = Remotes:WaitForChild("ReadState")
local ReturnFully = Remotes:WaitForChild("ReturnFully")
local Gear = Remotes:WaitForChild("Gear")
local CloneSounds = Remotes:WaitForChild("CloneSounds")
local GunReplication = Remotes:WaitForChild("GunReplication")
local FireRocket = Remotes:WaitForChild("FireRocket")
local ReleaseBombs = Remotes:WaitForChild("ReleaseBombs")
local EngineOffFromServer = Remotes:WaitForChild("EngineOffFromServer")
local EngineDamage = Remotes:WaitForChild("EngineDamage")
local BombBayControl = Remotes:WaitForChild("BombBayControl")
local PropWeldControl = Remotes:WaitForChild("PropellerWeldControl")

local GlobalRemotes = ReplicatedStorage:WaitForChild("Remotes")

local Base = Functional:WaitForChild("Hurricane")
local Cam = Base:WaitForChild("Cam")
local Parts = {}

local FakeWingFolder = Base:WaitForChild("Wing")

local FakeLeftWing = FakeWingFolder:WaitForChild("Left")
local FakeRightWing = FakeWingFolder:WaitForChild("Right")

local FakeControlSurfaces = Base:WaitForChild("ControlSurfaces")
local FakeStaticAttachmentSurfaces = Base:WaitForChild("StaticAttachmentSurfaces")

local VerticalStabiliser = FakeStaticAttachmentSurfaces:WaitForChild("VerticalStabilizer")
local LeftHorizontalStabiliser = FakeStaticAttachmentSurfaces:WaitForChild("LeftHorizontalStabilizer")
local RightHorizontalStabiliser = FakeStaticAttachmentSurfaces:WaitForChild("RightHorizontalStabilizer")
local FakeRudder = FakeControlSurfaces:WaitForChild("Rudder")
local FakeLeftElevator = FakeControlSurfaces:WaitForChild("LeftElevator")
local FakeRightElevator = FakeControlSurfaces:WaitForChild("RightElevator")

local ConfigScript = Scripts:WaitForChild("Configuration")
local Config = require(ConfigScript)

local ProjectilesFolder = ReplicatedStorage:WaitForChild("ProjectilesFolder")
local ProjectilesModuleObject = ProjectilesFolder:WaitForChild("Projectiles")
local Projectiles = require(ProjectilesModuleObject)

local Crosshair = Weapons:WaitForChild("Crosshair")
local Billboard = Crosshair:WaitForChild("BillboardUI")

local RunConnection = nil
local CamConnection = nil
local BombSightCamConnection = nil

-- Plane Hinges

local HingeFolder = Base:FindFirstChild("Hinges")
local ElevatorR = HingeFolder:FindFirstChild("RightElevator")
local ElevatorL = HingeFolder:FindFirstChild("LeftElevator")
local AileronHingeR1 = HingeFolder:FindFirstChild("RightAileron1")
local AileronHingeR2 = HingeFolder:FindFirstChild("RightAileron2")
local AileronHingeR3 = HingeFolder:FindFirstChild("RightAileron3")
local AileronHingeR4 = HingeFolder:FindFirstChild("RightAileron4")
local AileronHingeL1 = HingeFolder:FindFirstChild("LeftAileron1")
local AileronHingeL2 = HingeFolder:FindFirstChild("LeftAileron2")
local AileronHingeL3 = HingeFolder:FindFirstChild("LeftAileron3")
local AileronHingeL4 = HingeFolder:FindFirstChild("LeftAileron4")
local RudderHinge = HingeFolder:FindFirstChild("Rudder")
local RightFlap = HingeFolder:FindFirstChild("RightFlap")
local LeftFlap = HingeFolder:FindFirstChild("LeftFlap")

-- Local Plane Variables

local Throttle = 0
local AileronInput = 0
local ElevatorInput = 0
local RudderInput = 0

local LastSpeed = 0

local LiftConstant = 0.2413125
LiftConstant = .05
local DragConstant = 0.000585
--DragConstant = 0.1
local SideConstant = 0.0195
--SideConstant = 5

local TotalMass = 0

local PreviousVelocity = Vector3.zero

local GloballyPresentedDictionary = nil
local IsAMobilePlayer = false

-- Functions

local AllParts = {}
for _, Part in PlaneModel:GetDescendants() do
	if Part:IsA("BasePart") then
		table.insert(AllParts, Part)
	end
end
local RayParams = RaycastParams.new(AllParts, Enum.RaycastFilterType.Exclude)

function HasProperty(Obj, Property)
	local Success, _ = pcall(function() 
		Obj[Property] = Obj[Property]
	end)
	return Success
end

function CreateAlert(Msg, Lifetime)
	local MessageLabel = AlertTemplate:Clone()
	MessageLabel.Parent = AlertsFrame
	MessageLabel.Text = Msg
	MessageLabel.Name = Msg

	MessageLabel.Visible = true

	task.wait(Lifetime)

	MessageLabel:Destroy()
end

function IsInAir()
	-- To check if the plane is in the air, we check if the right wheel is on the ground
	local WheelPart = RightWheel:WaitForChild("Wheel")

	local RayOrigin = WheelPart.Position
	local RayDirection = Vector3.new(0, -5, 0)
	local Params = RaycastParams.new({PlaneModel}, Enum.RaycastFilterType.Exclude)

	local RayResult = workspace:Raycast(RayOrigin, RayDirection, Params)

	if RayResult then
		return false
	else
		return true
	end

	--[[local TouchingParts = WheelPart:GetTouchingParts()
	local NumParts = 0
	
	for _, Part in TouchingParts do
		if not Part:IsDescendantOf(PlaneModel) then
			--print(Part.Name)
			NumParts += 1
		end
	end
	
	print(NumParts)
	if NumParts == 0 then
		return true
	else
		return false
	end]]
end

function ObtainHeading()
	local PlayerLookDirection = Torso.CFrame.LookVector 
	local ForwardVector = Vector3.new(1,0,0)

	local DotResult = ForwardVector:Dot(PlayerLookDirection)
	local MagnitudeProduct = PlayerLookDirection.Magnitude * ForwardVector.Magnitude
	local Angle = math.deg(math.acos(DotResult / MagnitudeProduct))

	if PlayerLookDirection.Z <= 0 then
		Angle = Angle
	else
		Angle = 360 - Angle
	end

	return Angle
end

function Round(Num)
	return math.floor(tonumber(Num) + 0.5)
end

function RoundToDecimalPlaces(Num, DP)
	return tonumber(string.format("%." .. (DP or 0) .. "f", Num))
end

function UpdateUI(List)
	local Info = List["Information"]
	local Powerplant = List["Powerplant"]
	local State = List["State"]
	local Ammo = GloballyPresentedDictionary["Ammo"]
	local Hardpoints = List["Hardpoints"]

	local Specs = List["Specifications"]

	AltitudeLabel.Text = "ALT: " .. Round(Head.Position.Y) .. " ft"
	SpeedLabel.Text = "SPD: " .. Round(Head.Velocity.Magnitude) .. " mph"
	LastSpeed = Round(Head.Velocity.Magnitude)
	HeadingLabel.Text = "HDG: " .. Round(ObtainHeading()) .. "°"

	for _, Label in Holder:GetChildren() do
		local Tag = Label:FindFirstChildOfClass("Configuration")
		if Tag then
			local AmmoType = Tag.Name

			if AmmoType == "Machine Gun" then
				Label.Text = "GUN: " .. Ammo[AmmoType].Rounds
			elseif AmmoType == "Cannon" then
				Label.Text = "CNN: " .. Ammo[AmmoType].Rounds
			elseif AmmoType == "Bomb" then
				local NumLeft = 0
				for _, Item in Hardpoints do
					if FindAmmoDetailsFromType(Item, Ammo) then
						if FindAmmoDetailsFromType(Item, Ammo)["Projectile"] == "Bomb" then
							NumLeft += 1
						end
					end
				end
				Label.Text = "BMB: " .. NumLeft
			elseif AmmoType == "Rocket" then
				local NumLeft = 0
				for _, Item in Hardpoints do
					if FindAmmoDetailsFromType(Item, Ammo) then
						if FindAmmoDetailsFromType(Item, Ammo)["Projectile"] == "Rocket" then
							NumLeft += 1
						end
					end
				end
				Label.Text = "RKT: " .. NumLeft
			end
		end
	end

	FlapLabel.Text = "FLP: " .. State["Flaps"] .. "°"
	FuelLabel.Text = "FUEL: " .. Round(State["Fuel"]) .. "%"
	RPMLabel.Text = "RPM: " .. Round(Powerplant["RPM"]) .. "%"
	ThrottleLabel.Text = "THR: " .. Round(Throttle) .. "%"

	MaxSpd.Text = "<b>MAX SPEED: </b> " .. Specs["Max Speed"]
	Armament.Text = "<b>ARMAMENT: </b> " .. Specs["Armament"]
end

function UpdatePropellerSpeed(RPM)
	for _, Hinge in PropellerHinges do
		Hinge.AngularVelocity = RPM / 7.5
	end
end

function StartPlane()
	local SumOfZAreas = 0

	local RaycastParamsInfo = RaycastParams.new()
	RaycastParamsInfo.FilterType = Enum.RaycastFilterType.Include
	RaycastParamsInfo.FilterDescendantsInstances = {PlaneModel}

	for _, Descendant in Base:GetDescendants() do
		if Descendant:IsA("BasePart") then
			local A0 = Instance.new("Attachment", Descendant)
			A0.Name = "A0"
			local A1 = Instance.new("Attachment", Descendant)
			A1.Name = "A1"
			local A2 = Instance.new("Attachment", Descendant)
			A2.Name = "A2"

			if not IsValidPartForPhysicsSimulation(Descendant) then
				Descendant.Massless = true
			else
				Descendant.Massless = false
			end

			local VisualBeam = Instance.new("Beam")
			VisualBeam.FaceCamera = true
			VisualBeam.Segments = 1
			VisualBeam.Width0 = 0.2
			VisualBeam.Width1 = 0.2
			VisualBeam.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
			VisualBeam.Attachment0 = A0
			VisualBeam.Attachment1 = A1
			VisualBeam.Name = "Beam"
			VisualBeam.Parent = Descendant

			local Force = Instance.new("VectorForce")
			Force.Attachment0 = A0
			Force.Parent = Descendant
			Force.ApplyAtCenterOfMass = true
			Force.Force = Vector3.zero

			local RayOffsetX = math.max(Descendant.Size.X / 2 - 0.1, 0)
			local RayOffsetY = math.max(Descendant.Size.Y / 2 - 0.1, 0)
			local RayOffsetZ = math.max(Descendant.Size.Z / 2 - 0.1, 0)

			SumOfZAreas += Descendant.Size.Y * Descendant.Size.X

			table.insert(Parts, {
				Part = Descendant,
				Attachment0 = A0,
				Attachment1 = A1,
				Beam = VisualBeam,
				VectorForce = Force,
				AreaX = Descendant.Size.Y * Descendant.Size.Z,
				AreaY = Descendant.Size.X * Descendant.Size.Z,
				AreaZ = Descendant.Size.Y * Descendant.Size.X,
				MinimumX = if workspace:Raycast(Descendant.Position + Descendant.CFrame.RightVector * RayOffsetX, Descendant.CFrame.RightVector * 1, RaycastParamsInfo) == nil then -1 else 0,
				MaximumX = if workspace:Raycast(Descendant.Position - Descendant.CFrame.RightVector * RayOffsetX, Descendant.CFrame.RightVector * -1, RaycastParamsInfo) == nil then 1 else 0,
				MinimumY = if workspace:Raycast(Descendant.Position + Descendant.CFrame.UpVector * RayOffsetY, Descendant.CFrame.UpVector * 1, RaycastParamsInfo) == nil then -1 else 0,
				MaximumY = if workspace:Raycast(Descendant.Position - Descendant.CFrame.UpVector * RayOffsetY, Descendant.CFrame.UpVector * -1, RaycastParamsInfo) == nil then 1 else 0,
				MinimumZ = if workspace:Raycast(Descendant.Position + Descendant.CFrame.LookVector * RayOffsetZ, Descendant.CFrame.LookVector * 1, RaycastParamsInfo) == nil then -1 else 0,
				MaximumZ = if workspace:Raycast(Descendant.Position - Descendant.CFrame.LookVector * RayOffsetZ, Descendant.CFrame.LookVector * -1, RaycastParamsInfo) == nil then 1 else 0,
			})
		end
	end

	for _, Element in PlaneModel:GetDescendants() do
		if HasProperty(Element, "Massless") then
			if Element.Massless == false then
				TotalMass += Element.Mass
			end
		end
	end

	print("Plane total mass: " .. TotalMass)
	print("Plane total weight: " .. TotalMass * workspace.Gravity)

	VisualiseCenterOfMass()
end

function IsValidPartForPhysicsSimulation(Part)
	if Part.Name ~= "Ignore" and Part.Parent.Name ~= "Undercarriage" and not Part.Massless and Part:IsA("Part") and (not string.find(Part.Name, "Prop")) and not (Part.Parent.Name == "CockpitParts") and not (Part.Parent.Name == "GlassRailEdges") and not (Part.Parent.Name == "GunPlacements") then
		return true
	else
		return false
	end
end

function VisualiseCenterOfMass()
	local TotalMass = 0
	local MassPositionProductX = 0
	local MassPositionProductY = 0
	local MassPositionProductZ = 0

	for _, Part in PlaneModel:GetDescendants() do
		if HasProperty(Part, "Massless") then
			TotalMass += Part:GetMass()
			MassPositionProductX = MassPositionProductX + (Part:GetMass() * Part.Position.X)
			MassPositionProductY = MassPositionProductY + (Part:GetMass() * Part.Position.Y)
			MassPositionProductZ = MassPositionProductZ + (Part:GetMass() * Part.Position.Z)
		end
	end

	local X = MassPositionProductX / TotalMass
	local Y = MassPositionProductY / TotalMass
	local Z = MassPositionProductZ / TotalMass

	local COM = Vector3.new(X, Y, Z)

	local Visualiser = Instance.new("Part")
	Visualiser.Size = Vector3.one
	Visualiser.Parent = PlaneModel
	Visualiser.Color = Color3.fromRGB(255, 85, 0)
	Visualiser.Name = "COM"
	Visualiser.Anchored = false
	Visualiser.Massless = true
	Visualiser.Position = COM
	Visualiser.CanCollide = false
	Visualiser.Transparency = .5

	local Weld = Instance.new("WeldConstraint", Visualiser)
	Weld.Part0 = Visualiser
	Weld.Part1 = Motor
end

function AngleCalculations()
	local IsBelowVertical = false
	local IsBelowHorizon = false

	local MotorCFrame = Motor.CFrame

	local VisualVectorForwards = MotorCFrame.RightVector * -30 * Vector3.new(1,1,0)
	local VisualVectorSideways = MotorCFrame.LookVector * 30 * Vector3.new(0,1,1)

	if VisualVectorForwards.X > 0 then
		VisualVectorForwards = VisualVectorForwards * Vector3.new(-1,1,0)
	end

	if VisualVectorSideways.Z > 0 then
		VisualVectorSideways = VisualVectorSideways * Vector3.new(0,1,-1)
	end

	Motor["Sideways"].Position = VisualVectorSideways
	Motor["Forwards"].Position = VisualVectorForwards

	if MotorCFrame.LookVector.Y > 0 then
		IsBelowHorizon = false
	else
		IsBelowHorizon = true
	end

	if MotorCFrame.RightVector.Y > 0 then
		IsBelowVertical = false
	else
		IsBelowVertical = true
	end

	-- Get All Attachments

	local CenterProp = Motor:FindFirstChild("CenterPropAttachment")
	local RightFacing = Motor:FindFirstChild("RightFacingAttachment")
	local ForwardFacing = Motor:FindFirstChild("ForwardFacingAttachment")
	local Sideways = Motor:FindFirstChild("Sideways")
	local Forwards = Motor:FindFirstChild("Forwards")

	local ForwardVector = ForwardFacing.WorldPosition - CenterProp.WorldPosition
	local PitchVector = Forwards.WorldPosition - CenterProp.WorldPosition
	local RightVector = RightFacing.WorldPosition - CenterProp.WorldPosition
	local RollVector = Sideways.WorldPosition - CenterProp.WorldPosition

	local PitchAngle = math.deg(math.acos(ForwardVector:Dot(PitchVector) / (ForwardVector.Magnitude * PitchVector.Magnitude)))
	local RollAngle = math.deg(math.acos(RightVector:Dot(RollVector) / (RightVector.Magnitude * RollVector.Magnitude)))

	return PitchAngle, RollAngle, IsBelowHorizon, IsBelowVertical
end

function VisualiseDamage(Bool, Health, MaxHealth)
	for HealthTag, Value in Health do
		for _, HitboxPart in HitboxFolder:GetChildren() do
			if HitboxPart.Name == HealthTag then
				local MaxHealthValue = MaxHealth[HealthTag]
				if MaxHealthValue then
					if Bool then
						HitboxPart.Transparency = Value / MaxHealthValue
						HitboxPart.Color = Color3.fromRGB(255, 0, 0)
					else
						HitboxPart.Transparency = 1
					end
				end
			end
		end
	end
end

local StartingWeight = {

}

local StartingHingeSettings = {

}

local HasSetMasses = false

function HandleDamage(Health, MaxHealth)
	local Constant = 100

	if HasSetMasses == false then
		HasSetMasses = true

		for _, WingPart in FakeRightWing:GetChildren() do
			if WingPart.CustomPhysicalProperties then
				StartingWeight[WingPart] = WingPart.CustomPhysicalProperties.Density
			end
		end

		for _, WingPart in FakeLeftWing:GetChildren() do
			if WingPart.CustomPhysicalProperties then
				StartingWeight[WingPart] = WingPart.CustomPhysicalProperties.Density
			end
		end

		for _, Hinge in HingeFolder:GetChildren() do
			if Hinge:IsA("HingeConstraint") then
				if Hinge.ActuatorType == Enum.ActuatorType.Servo then
					StartingHingeSettings[Hinge] = {Hinge.AngularResponsiveness, Hinge.AngularSpeed}
				end
			end
		end
	end

	local RightWing = Health["Right Wing"] / MaxHealth["Right Wing"]
	local LeftWing = Health["Left Wing"] / MaxHealth["Left Wing"]
	local RightElevator = Health["Right Elevator"] / MaxHealth["Right Elevator"]
	local LeftElevator = Health["Left Elevator"] / MaxHealth["Left Elevator"]
	local Rudder = Health["Rudder"] / MaxHealth["Rudder"]
	local Body = Health["Body"] / MaxHealth["Body"]

	if #Parts == 0 then return end

	for _, Hinge in HingeFolder:GetChildren() do
		if Hinge:IsA("HingeConstraint") then
			if string.find(Hinge.Name, "Aileron") then
				local Average = (RightWing + LeftWing) / 2

				local Data = StartingHingeSettings[Hinge]
				local MaxResponsiveness, MaxSpeed = Data[1], Data[2]

				Hinge.AngularResponsiveness = MaxResponsiveness * Average
				Hinge.AngularSpeed = MaxSpeed * Average
			end

			if string.find(Hinge.Name, "Elevator") then
				local Average = (RightElevator + LeftElevator) / 2

				local Data = StartingHingeSettings[Hinge]
				local MaxResponsiveness, MaxSpeed = Data[1], Data[2]

				Hinge.AngularResponsiveness = MaxResponsiveness * Average
				Hinge.AngularSpeed = MaxSpeed * Average
			end

			if string.find(Hinge.Name, "Rudder") then
				local Data = StartingHingeSettings[Hinge]
				local MaxResponsiveness, MaxSpeed = Data[1], Data[2]

				Hinge.AngularResponsiveness = MaxResponsiveness * Rudder
				Hinge.AngularSpeed = MaxSpeed * Rudder
			end
		end
	end

	for _, WingPart in FakeRightWing:GetChildren() do
		--RightWing = RightWing * 0.5
		local ForceObj = WingPart:FindFirstChildOfClass("VectorForce")
		ForceObj.Force = ForceObj.Force * RightWing

		if HasProperty(WingPart, "Massless") then
			if WingPart.CustomPhysicalProperties then  
				local D = WingPart.CustomPhysicalProperties.Density
				local E = WingPart.CustomPhysicalProperties.Elasticity
				local EW = WingPart.CustomPhysicalProperties.ElasticityWeight
				local F = WingPart.CustomPhysicalProperties.Friction
				local FW = WingPart.CustomPhysicalProperties.FrictionWeight

				local StartingDensity = StartingWeight[WingPart]

				local Prop = PhysicalProperties.new(StartingDensity * (RightWing), E, EW, F, FW)

				WingPart.CustomPhysicalProperties = Prop
			end
		end
	end

	for _, WingPart in FakeLeftWing:GetChildren() do
		local ForceObj = WingPart:FindFirstChildOfClass("VectorForce")
		ForceObj.Force = ForceObj.Force * LeftWing

		if HasProperty(WingPart, "Massless") then
			if WingPart.CustomPhysicalProperties then  
				local D = WingPart.CustomPhysicalProperties.Density
				local E = WingPart.CustomPhysicalProperties.Elasticity
				local EW = WingPart.CustomPhysicalProperties.ElasticityWeight
				local F = WingPart.CustomPhysicalProperties.Friction
				local FW = WingPart.CustomPhysicalProperties.FrictionWeight

				local StartingDensity = StartingWeight[WingPart]

				local Prop = PhysicalProperties.new(StartingDensity * (LeftWing), E, EW, F, FW)

				WingPart.CustomPhysicalProperties = Prop
			end
		end
	end

	local LeftElevatorVectorForce = FakeLeftElevator:FindFirstChildOfClass("VectorForce")
	local RightElevatorVectorForce = FakeRightElevator:FindFirstChildOfClass("VectorForce")
	local RudderForce = FakeRudder:FindFirstChildOfClass("VectorForce")

	LeftElevatorVectorForce.Force = LeftElevatorVectorForce.Force * LeftElevator
	RightElevatorVectorForce.Force = RightElevatorVectorForce.Force * RightElevator
	RudderForce.Force = RudderForce.Force * Rudder
end

local IsRegularBreakSettingFound = false
local NormalFriction = 0.1
local NormalFrictionWeight = 100

function ADSCam()
	Camera.CFrame = ForwardFacingAttachment.WorldCFrame
	Camera.CameraType = Enum.CameraType.Scriptable
	Camera.FieldOfView = SetFOV
end

function BombSightCam(BombBayBottom)
	local Start = BombBayBottom.Position
	local Destination = BombBayBottom.Position + (ForwardFacingDirection * 10)
	local Force = 0.05 * Head.Velocity.Magnitude
	local Conversion = 196.2 / 9.81
	local AppliedForce = (Destination - Start).Unit * Force * Conversion

	local CoeffA = 0.5 * 5 * Conversion
	local CoeffB = AppliedForce.Y
	local CoeffC = -Start.Y

	local Solutions = SolveQuadratics(CoeffA, CoeffB, CoeffC)

	local TimeToImpact = Solutions[1]
	if Solutions[2] > Solutions[1] then
		TimeToImpact = Solutions[2]
	end

	local PointOfContact = (Start * Vector3.new(1,0,1)) + (AppliedForce * Vector3.new(1,0,1) * TimeToImpact)
	PointOfContact = (PointOfContact * Vector3.new(1, 0, 1)) + Vector3.new(0, Start.Y - 100, 0)

	Motor.BombSight.WorldPosition = PointOfContact
	Camera.CameraSubject = Motor.BombSight
	Camera.CFrame = Motor.BombSight.WorldCFrame
	Camera.CameraType = Enum.CameraType.Scriptable
	Camera.FieldOfView = SetFOV

	if PlaneUI:FindFirstChild("Sight") then
		local SightLabel = PlaneUI:FindFirstChild("Sight")
		SightLabel.Visible = true
	end
end

function SolveQuadratics(A, B, C)
	if A == 0 then
		return nil, "Not a quadratic equation (a = 0)"
	end

	local Discriminant = B^2 - (4 * A * C)

	if Discriminant < 0 then
		return nil, "No real roots"
	elseif Discriminant == 0 then
		local Root = -B / (2 * A)
		return {Root}
	else
		local SqrtDiscriminant = math.sqrt(Discriminant)
		local Root1 = (-B + SqrtDiscriminant) / (2 * A)
		local Root2 = (-B - SqrtDiscriminant) / (2 * A)
		return {Root1, Root2}
	end
end

local ShakeIntensity = 2.9 
local ShakeSpeed = 0.1

function ShakeCam()
	local ShakeOffset = Vector3.new(
		math.random(-ShakeIntensity, ShakeIntensity),
		math.random(-ShakeIntensity, ShakeIntensity),
		math.random(-ShakeIntensity, ShakeIntensity)
	)

	local OriginalOffset = Humanoid.CameraOffset
	local CurrentTime = 0
	local Duration = ShakeSpeed

	while CurrentTime < Duration do
		local DeltaTime = CurrentTime / Duration
		Humanoid.CameraOffset = OriginalOffset + ShakeOffset * (1 - DeltaTime)
		CurrentTime = CurrentTime + wait()
	end

	Humanoid.CameraOffset = OriginalOffset
end

function CoreLoop(DeltaTime)
	local Dictionary = ReturnFully:InvokeServer()
	GloballyPresentedDictionary = Dictionary

	local Info = Dictionary["Information"]
	local Powerplant = Dictionary["Powerplant"]
	local Control = Dictionary["Control"]
	local PlaneState = Dictionary["State"]
	local Hardpoints = Dictionary["Hardpoints"]
	local Ammo = Dictionary["Ammo"]
	local Health = Dictionary["Health"]
	local MaxHealth = Dictionary["MaxHealth"]
	local Physics = Dictionary["Physics"]

	local EngineOn = Powerplant["Alive"]
	local FuelConsumption = Powerplant["Consumption"]
	local FuelQuantity = PlaneState["Fuel"]

	local AutopilotState = PlaneState["Autopilot"]
	local GearState = PlaneState["Gears"]

	local RightWingHealth = Health["Right Wing"] / MaxHealth["Right Wing"]
	local LeftWingHealth = Health["Left Wing"] / MaxHealth["Left Wing"]

	DragConstant = Physics["DragConstant"]
	LiftConstant = Physics["LiftConstant"]

	LiftConstant = LiftConstant * RightWingHealth * LeftWingHealth

	-- Configure RPM 

	local CurrentRPM = Powerplant["RPM"]
	local NewRPM = CurrentRPM
	if CurrentRPM < 100 and EngineOn and IsEngineSpoolingUp then
		NewRPM += 1
		UpdateState:FireServer({"Powerplant", "RPM"}, NewRPM)
	elseif CurrentRPM == 100 then
		IsEngineSpoolingUp = false
	end

	if IsChangingRPM then
		if TargetRPM > NewRPM then
			NewRPM += 1
		elseif TargetRPM < NewRPM then
			NewRPM -= 1
		elseif TargetRPM == NewRPM then
			IsChangingRPM = false
		end

		UpdateState:FireServer({"Powerplant", "RPM"}, NewRPM)
	end

	-- Turn off autopilot if too slow

	if PreviousVelocity.Magnitude < 60 and AutopilotState == true then
		UpdateState:FireServer({"State", "Autopilot"}, false)
		task.spawn(function() CreateAlert("Speed too low autopilot switched off", 4) end)
	end

	UpdatePropellerSpeed(NewRPM)

	-- Misc Variables

	local LeadVelocity = Vector3.zero

	-- Direction stuff for auto pilot and guns

	ForwardFacingDirection = ForwardFacingAttachment.WorldPosition - CenterPropAttachment.WorldPosition

	-- Change camera

	if InputService:IsKeyDown(Enum.KeyCode.C) then
		--[[Camera.CameraSubject = ForwardFacingAttachment
		Camera.CFrame = ForwardFacingAttachment.WorldCFrame
		Camera.CameraType = Enum.CameraType.Scriptable
		Camera.FieldOfView = SetFOV]]
		if not CamConnection then
			CamConnection = RunService.Heartbeat:Connect(ADSCam)
		end
		Billboard.Enabled = true
	elseif InputService:IsKeyDown(Enum.KeyCode.J) then
		local BombBayBottom = Plane.Body.Body:FindFirstChild("BombBayFloor")
		if BombBayBottom then
			if not BombSightCamConnection then
				BombSightCamConnection = RunService.Heartbeat:Connect(function() BombSightCam(BombBayBottom) end)
			end
		end
	else
		if CamConnection then
			CamConnection:Disconnect()
			CamConnection = nil
		end
		if BombSightCamConnection then
			BombSightCamConnection:Disconnect()
			BombSightCamConnection = nil
		end
		Camera.FieldOfView = 70
		Billboard.Enabled = false
		if PlaneUI:FindFirstChild("Sight") then
			local SightLabel = PlaneUI:FindFirstChild("Sight")
			SightLabel.Visible = false
		end

		if CamMode == "Free" then
			Camera.CameraSubject = Humanoid
			Camera.CameraType = Enum.CameraType.Custom
			Player.CameraMode = Enum.CameraMode.Classic
		else
			Camera.CameraSubject = Cam
			Camera.CameraType = Enum.CameraType.Watch
			Player.CameraMode = Enum.CameraMode.Classic
		end
		if InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton3) then
			Camera.FieldOfView = 20
		end
	end

	if InputService:IsKeyDown(Enum.KeyCode.K) then
		VisualiseDamage(true, Health, MaxHealth)
	else 
		VisualiseDamage(false, Health, MaxHealth)
	end

	if EngineOn == false then
		VisualiseDamage(false, Health, MaxHealth)
	end

	-- Allow changing of throttle, and adjust enging pitch and volume

	-- Engage lift constant between ground state

	if EngineOn then
		local PitchAngle, RollAngle, IsBelowHorizon, IsBelowVertical = AngleCalculations()

		if InputService:IsKeyDown(Enum.KeyCode.X) or IsThrottlingUp then
			if Throttle < 100 then
				Throttle += .25
			end	
		elseif InputService:IsKeyDown(Enum.KeyCode.Z) or IsThrottlingDown then
			if Throttle >= 0 then
				Throttle -= .25
			end	
		end

		SoundControl:FireServer(EngineIdleSound, "ChangePitch", Throttle)

		-- Apply brakes

		if not IsRegularBreakSettingFound then
			IsRegularBreakSettingFound = true
			for _, WheelModel in Undercarriage:GetChildren() do
				if WheelModel:FindFirstChild("Wheel") then
					local Wheel = WheelModel:FindFirstChild("Wheel")

					local F = Wheel.CustomPhysicalProperties.Friction
					local FW = Wheel.CustomPhysicalProperties.FrictionWeight

					NormalFriction = F
					NormalFrictionWeight = FW
					print(NormalFriction)
					break
				end
			end
		end

		-- Edit control surfaces

		local MaxAileron = Control["MaxAileronDeflection"]
		local AileronRate = Control["AileronChangeRate"]
		local MaxElevator = Control["MaxElevatorDeflection"]
		local ElevatorRate = Control["ElevatorChangeRate"]
		local MaxRudder = Control["MaxRudderDeflection"]
		local RudderRate = Control["RudderChangeRate"]

		if AutopilotState == false then
			HoldPlane.Enabled = false

			if InputService:IsKeyDown(Enum.KeyCode.A) or IsAileronToggle == "Left" then
				if AileronInput <= MaxAileron then
					AileronInput += AileronRate
				end
			end
			if InputService:IsKeyDown(Enum.KeyCode.D) or IsAileronToggle == "Right" then
				if AileronInput >= -MaxAileron then
					AileronInput -= AileronRate
				end
			end
			if InputService:IsKeyDown(Enum.KeyCode.W) or IsElevatorToggle == "Up" then
				if ElevatorInput <= MaxElevator then
					ElevatorInput += ElevatorRate
				end
			end
			if InputService:IsKeyDown(Enum.KeyCode.S) or IsElevatorToggle == "Down" then
				if ElevatorInput >= -MaxElevator then
					ElevatorInput -= ElevatorRate
				end
			end
			if InputService:IsKeyDown(Enum.KeyCode.Q) or IsRudderToggle == "Left" then
				if RudderInput <= MaxRudder then
					RudderInput += RudderRate
				end

				local Wheel = LeftWheel:FindFirstChild("Wheel")
				local D = Wheel.CustomPhysicalProperties.Density
				local E = Wheel.CustomPhysicalProperties.Elasticity
				local EW = Wheel.CustomPhysicalProperties.ElasticityWeight
				local F = Wheel.CustomPhysicalProperties.Friction
				local FW = Wheel.CustomPhysicalProperties.FrictionWeight
				local Prop = PhysicalProperties.new(D, .8, E, NormalFrictionWeight, EW)
				Wheel.CustomPhysicalProperties = Prop
			end
			if InputService:IsKeyDown(Enum.KeyCode.E) or IsRudderToggle == "Right" then
				if RudderInput >= -MaxRudder then
					RudderInput -= RudderRate
				end

				local Wheel = RightWheel:FindFirstChild("Wheel")
				local D = Wheel.CustomPhysicalProperties.Density
				local E = Wheel.CustomPhysicalProperties.Elasticity
				local EW = Wheel.CustomPhysicalProperties.ElasticityWeight
				local F = Wheel.CustomPhysicalProperties.Friction
				local FW = Wheel.CustomPhysicalProperties.FrictionWeight
				local Prop = PhysicalProperties.new(D, .8, E, NormalFrictionWeight, EW)
				Wheel.CustomPhysicalProperties = Prop
			end

			if IsAMobilePlayer then
				if (IsAileronToggle == "" and IsAMobilePlayer) then
					AileronInput = 0
				end
				if (IsElevatorToggle == "" and IsAMobilePlayer) then
					ElevatorInput = 0
				end
				if (IsRudderToggle == "" and IsAMobilePlayer) then
					RudderInput = 0

					if (IsBraking and IsAMobilePlayer) then
						for _, WheelModel in Undercarriage:GetChildren() do
							if WheelModel:FindFirstChild("Wheel") then
								local Wheel = WheelModel:FindFirstChild("Wheel")

								local D = Wheel.CustomPhysicalProperties.Density
								local E = Wheel.CustomPhysicalProperties.Elasticity
								local EW = Wheel.CustomPhysicalProperties.ElasticityWeight
								local F = Wheel.CustomPhysicalProperties.Friction
								local FW = Wheel.CustomPhysicalProperties.FrictionWeight
								local Prop = PhysicalProperties.new(D, 1.3, E, FW, EW)
								Wheel.CustomPhysicalProperties = Prop
							end
						end
					else
						for _, WheelModel in Undercarriage:GetChildren() do
							if WheelModel:FindFirstChild("Wheel") then
								local Wheel = WheelModel:FindFirstChild("Wheel")

								local D = Wheel.CustomPhysicalProperties.Density
								local E = Wheel.CustomPhysicalProperties.Elasticity
								local EW = Wheel.CustomPhysicalProperties.ElasticityWeight
								local F = Wheel.CustomPhysicalProperties.Friction
								local FW = Wheel.CustomPhysicalProperties.FrictionWeight
								local Prop = PhysicalProperties.new(D, NormalFriction, E, NormalFrictionWeight, EW)
								Wheel.CustomPhysicalProperties = Prop
							end
						end
					end
				end
			else
				if (InputService:IsKeyDown(Enum.KeyCode.A) == false and InputService:IsKeyDown(Enum.KeyCode.D) == false) then
					AileronInput = 0
				end
				if (InputService:IsKeyDown(Enum.KeyCode.W) == false and InputService:IsKeyDown(Enum.KeyCode.S) == false) then
					ElevatorInput = 0
				end
				if (InputService:IsKeyDown(Enum.KeyCode.Q) == false and InputService:IsKeyDown(Enum.KeyCode.E) == false) then
					RudderInput = 0

					if InputService:IsKeyDown(Enum.KeyCode.B) then
						for _, WheelModel in Undercarriage:GetChildren() do
							if WheelModel:FindFirstChild("Wheel") then
								local Wheel = WheelModel:FindFirstChild("Wheel")

								local D = Wheel.CustomPhysicalProperties.Density
								local E = Wheel.CustomPhysicalProperties.Elasticity
								local EW = Wheel.CustomPhysicalProperties.ElasticityWeight
								local F = Wheel.CustomPhysicalProperties.Friction
								local FW = Wheel.CustomPhysicalProperties.FrictionWeight
								local Prop = PhysicalProperties.new(D, 1.3, E, FW, EW)
								Wheel.CustomPhysicalProperties = Prop
							end
						end
					else
						for _, WheelModel in Undercarriage:GetChildren() do
							if WheelModel:FindFirstChild("Wheel") then
								local Wheel = WheelModel:FindFirstChild("Wheel")

								local D = Wheel.CustomPhysicalProperties.Density
								local E = Wheel.CustomPhysicalProperties.Elasticity
								local EW = Wheel.CustomPhysicalProperties.ElasticityWeight
								local F = Wheel.CustomPhysicalProperties.Friction
								local FW = Wheel.CustomPhysicalProperties.FrictionWeight
								local Prop = PhysicalProperties.new(D, NormalFriction, E, NormalFrictionWeight, EW)
								Wheel.CustomPhysicalProperties = Prop
							end
						end
					end
				end
			end

		elseif AutopilotState == true then
			if PitchAngle ~= 0 then
				if IsBelowVertical then
					ElevatorInput = .75
				else
					ElevatorInput = -1.5
				end
			end

			if RollAngle ~= 180 then
				if IsBelowHorizon then
					AileronInput = 1
				else
					AileronInput = -1
				end
			end
		end

		-- Change hinges to represent control surface deflection

		AileronHingeR1.TargetAngle = AileronInput
		AileronHingeR2.TargetAngle = AileronInput
		AileronHingeR3.TargetAngle = AileronInput
		AileronHingeR4.TargetAngle = AileronInput
		AileronHingeL1.TargetAngle = AileronInput
		AileronHingeL2.TargetAngle = AileronInput
		AileronHingeL3.TargetAngle = AileronInput
		AileronHingeL4.TargetAngle = AileronInput
		ElevatorR.TargetAngle = ElevatorInput
		ElevatorL.TargetAngle = ElevatorInput
		RudderHinge.TargetAngle = RudderInput

		-- Fuel Depletion

		local FuelLoss = (math.clamp(Throttle, 25, 100) / 100) * (DeltaTime / 60) * FuelConsumption
		local NewFuelQuantity = FuelQuantity - FuelLoss
		UpdateState:FireServer({"State", "Fuel"}, NewFuelQuantity)

		-- Aircraft Physics

		-- Calculate loss in thrust due to weapons

		local TotalLoss = 0

		for PylonName, WeaponName in Hardpoints do
			if FindAmmoDetailsFromType(WeaponName, Ammo) then
				local Details = FindAmmoDetailsFromType(WeaponName, Ammo)
				TotalLoss -= Details["LossOfThrust"] * 100
			end
		end

		local TotalDragConstant = 0
		local Altitude = Head.Position.Y

		local EnginePower = 0
		Altitude = Altitude / 10
		for Index, Coefficient in Powerplant["AltitudeCurve"] do
			EnginePower += Coefficient * (Altitude ^ tonumber(Index))
		end

		local NumEngines = 1
		for Engine, HealthValue in Health do
			if string.find(Engine, "Engine") then
				NumEngines += 1
			end
		end 

		local TotalEffectOfASingleEngine = 100 / NumEngines
		local LossDueToHealth = 0

		local Proportion = 0

		for Engine, HealthValue in Health do
			if string.find(Engine, "Engine") then
				local MaxHealth = MaxHealth[Engine]
				Proportion = ((MaxHealth - HealthValue) / MaxHealth) * 100
			end	
		end

		local Thrust = EnginePower * (math.clamp(Throttle + TotalLoss - Proportion, 0, math.huge)) * (NewRPM / 100)
		--print(EnginePower, Thrust)

		if FuelQuantity <= 0 then
			Thrust = 0
		end

		--print(IsInAir(), GearState)

		if IsInAir() and GearState == "Down" then
			Thrust = Thrust * 0.7
			--print("Is in air with gear down")
		end
		
		local WingLift = 2.08
		if Physics["AddedWingLift"] then
			WingLift = Physics["AddedWingLift"]
		end

		for _, PartData in Parts do
			local Part = PartData.Part
			local PartForce = PartData.VectorForce
			local AreaX = PartData.AreaX
			local AreaY = PartData.AreaY
			local AreaZ = PartData.AreaZ
			local A1 = PartData.Attachment1

			local MinX = PartData.MinimumX
			local MinY = PartData.MinimumY
			local MinZ = PartData.MinimumZ
			local MaxX = PartData.MaximumX
			local MaxY = PartData.MaximumY
			local MaxZ = PartData.MaximumZ

			local Velocity = -Part:GetVelocityAtPosition(Part.Position)
			local Speed = Velocity.Magnitude

			if Part.Name == "Motor" then
				PartForce.Force = Vector3.new(0, 0, -Thrust)
				LeadVelocity = Velocity
			else
				PartForce.Force = Vector3.zero
			end

			if Speed > 0 and IsValidPartForPhysicsSimulation(Part) then
				local PartCFrame = Part.CFrame

				local DotUp = PartCFrame.UpVector:Dot(Velocity.Unit)
				local DotRight = PartCFrame.RightVector:Dot(Velocity.Unit)
				local DotLook = PartCFrame.LookVector:Dot(Velocity.Unit)

				local UpForce = Vector3.yAxis * DotUp * LiftConstant * AreaY * (Velocity.Magnitude ^ 2)
				local SideForce = Vector3.xAxis * DotRight * SideConstant * AreaX * (Velocity.Magnitude ^ 2)
				local LookForce = Vector3.zAxis * DotLook * DragConstant * AreaZ * (Velocity.Magnitude ^ 2)

				TotalDragConstant += DotLook * DragConstant * AreaZ

				if (Part.Parent.Name == "Left" or Part.Parent.Name == "Right") then
					if IsInAir() == true then
						--print("adding in air lift: " .. WingLift)
						UpForce = UpForce * WingLift
					else
						UpForce = UpForce * 1.3
					end
				else
					UpForce = UpForce * 1.3
				end

				PartForce.Force += UpForce
				PartForce.Force += SideForce
				PartForce.Force -= LookForce
			end
			--A1.Position = PartForce.Force / 50
		end

		--print(RoundToDecimalPlaces(TotalDragConstant, 3))
		HandleDamage(Health, MaxHealth)
	end

	local Acceleration = (LeadVelocity - PreviousVelocity) / DeltaTime
	local GForce = Acceleration.Magnitude / (workspace.Gravity)
	--print(RoundToDecimalPlaces(GForce, 2))

	PreviousVelocity = LeadVelocity

	-- Update the plane UI

	UpdateUI(Dictionary)	
end

function SimulateOdds(Chance)
	local Percent = Chance * 100
	if math.random(1, 100) <= Percent then
		return true
	else
		return false
	end
end

function VerifyIfPlaneHasABombBay()
	local BodyFolder = Plane.Body.Body
	if BodyFolder:FindFirstChild("BombBayFloor") then
		return true
	else
		return false
	end
end

StartPlane()
RunConnection = RunService.PostSimulation:Connect(CoreLoop)

if InputService.TouchEnabled == true then
	MobileControlsFrame.Visible = true
	IsAMobilePlayer = true
end

-- Loops and variables for other functions

local ConsecutiveTimeAtAdditionalPower = 0
local EngineBurntOut = false

function EngineHealthLoop()
	while wait(5) do
		local Dictionary = ReturnFully:InvokeServer()
		local Powerplant = Dictionary["Powerplant"]
		local Health = Dictionary["Health"]
		local MaxHealth = Dictionary["MaxHealth"]

		local CoolingRating = Powerplant["CoolingRating"]
		local CruiseThrottle = Powerplant["CruiseThrottle"]
		local Alive = Powerplant["Alive"]
		local RPM = Powerplant["RPM"]

		if Alive then
			if Throttle > CruiseThrottle then
				ConsecutiveTimeAtAdditionalPower += 5
			else
				ConsecutiveTimeAtAdditionalPower = math.clamp(ConsecutiveTimeAtAdditionalPower - 5, 0, math.huge)
			end

			local BurnoutThreshold = (10 * CoolingRating) + 20
			local ProportionOfTimeToBurnOut = (ConsecutiveTimeAtAdditionalPower) / ((10 * CoolingRating) + 20)

			local ProportionOfNonRedColours = math.clamp(255 - (ProportionOfTimeToBurnOut * 255), 0, 255)
			ThrottleLabel.TextColor3 = Color3.fromRGB(255, ProportionOfNonRedColours, ProportionOfNonRedColours)

			if ConsecutiveTimeAtAdditionalPower >= 10 * CoolingRating and not EngineBurntOut then
				task.spawn(function() CreateAlert("Engine temperature high", 3) end)
				if ConsecutiveTimeAtAdditionalPower >= (10 * CoolingRating) + 20 then
					task.spawn(function() CreateAlert("Engine blow out", 3) end)

					EngineBurntOut = true
					UpdateState:FireServer({"Powerplant", "RPM"}, RPM / 2)

					task.delay(math.random(20, 60), function()
						EngineBurntOut = false
						UpdateState:FireServer({"Powerplant", "RPM"}, math.clamp(RPM * 2, 0, 100))
					end)
				end
			end
		end
	end
end

-- Local Weaponry

local ReplicableSounds = ReplicatedStorage:WaitForChild("ReplicableSounds")
local GunProjectiles = Projectiles.new(.2, workspace:GetChildren(), Vector3.new(0,0,0), 15, true)

function ShootGun(Firerate, AmmoInfo, GunLocations, Type)
	local GunJammed = false
	local ConsecutiveShots = 0
	while task.wait(Firerate) do

		if (InputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and not IsAMobilePlayer) or (IsAMobilePlayer and IsHoldingFireButton) then
			local CurrentAmmo = GloballyPresentedDictionary["Ammo"][Type]["Rounds"]
			local MuzzleVelocity = AmmoInfo["Muzzle Velocity"]	
			local Caliber = AmmoInfo["Caliber"]
			local Reliability = AmmoInfo["ReliabilityRating"]
			local GunCount = AmmoInfo["GunCount"]

			--if CamConnection then
			--task.spawn(function()  end)
			--end
			--ShakeCam()
			if CurrentAmmo > 0 and GunJammed == false then
				for _, Gun in GunLocations do
					local MuzzlePart = Gun.MuzzleFlash
					local Direction = MuzzlePart.CFrame.RightVector.Unit
					if Type == "Machine Gun" then
						Direction = -Direction
					else
						Direction = MuzzlePart.CFrame.UpVector.Unit
					end

					local HarmonizationDistance = 5000
					local HarmonizationPosition = Motor.Position + (ForwardFacingDirection.Unit * HarmonizationDistance)
					local MaxSpread = 5
					local Rx = math.random(-MaxSpread, MaxSpread)
					local Ry = math.random(-MaxSpread, MaxSpread)
					local Rz = math.random(-MaxSpread, MaxSpread)

					HarmonizationPosition = HarmonizationPosition + Vector3.new(Rx, Ry, Rz)
					Direction = (HarmonizationPosition - MuzzlePart.Position)
					task.spawn(function()
						GunProjectiles:Cast(MuzzlePart.Position, MuzzlePart.Position + (Direction * 10), MuzzleVelocity / 8, Type, true, PlaneModel, Caliber, {PlaneModel.Name})
					end)

					for _, Effect in MuzzlePart:GetChildren() do
						if Effect:IsA("ParticleEmitter") then
							Effect.Enabled = true
							task.delay(Firerate / 2, function()
								Effect.Enabled = false
							end)
						end
					end

					local SoundItem = MuzzlePart:FindFirstChildOfClass("Sound")
					SoundControl:FireServer(SoundItem, "Play")

					GunReplication:FireServer(MuzzlePart.Position, MuzzlePart.Position + (ForwardFacingDirection * 10), MuzzleVelocity / 8, Type, PlaneModel, "Gun")
					task.wait(0.025)
				end

				ConsecutiveShots += GunCount
				if not SimulateOdds(Reliability / 10) and ConsecutiveShots > Reliability * GunCount * 2.5 and SimulateOdds(0.5) then
					GunJammed = true
					task.spawn(function() CreateAlert(Type .. " jammed", 2) end)
					task.delay(math.random(2, 6), function() GunJammed = false end)
				end

				CurrentAmmo = CurrentAmmo - (#GunLocations)
				UpdateState:FireServer({"Ammo", Type, "Rounds"}, CurrentAmmo)
			end
		else
			ConsecutiveShots = math.clamp(ConsecutiveShots - #GunLocations, 0, math.huge)
		end

		--print(ConsecutiveShots)
	end
end

function FindAmmoDetailsFromType(TypeName, Ammo)
	for NameOfAmmo, Details in Ammo do
		if NameOfAmmo == "Bomb" or NameOfAmmo == "Rocket" or NameOfAmmo == "Torpedo" then
			for NumType, AmmoDetails in Details do
				if AmmoDetails["Type"] == TypeName then
					return AmmoDetails
				end
			end
		end
	end

	return nil
end

local DictionaryForGuns = ReturnFully:InvokeServer()
local Ammo = DictionaryForGuns["Ammo"]

local GunThread1 = nil
local GunThread2 = nil

local NumGun = 1

for AmmoType, AmmoInfo in Ammo do
	if AmmoType == "Machine Gun" or AmmoType == "Cannon" then
		local Firerate = AmmoInfo["Firerate"] / 60
		Firerate = 1 / Firerate

		local GunLocations = {}	

		for _, GunItem in Weapons:GetChildren() do
			if GunItem.Name == AmmoType .. "Port" then
				table.insert(GunLocations, GunItem)

				local CorrespondingSound = ReplicableSounds:FindFirstChild(AmmoType)
				if CorrespondingSound then
					CloneSounds:FireServer(CorrespondingSound, GunItem)
				end
			end
		end

		if NumGun == 1 then
			NumGun += 1
			GunThread1 = coroutine.create(function() ShootGun(Firerate, AmmoInfo, GunLocations, AmmoType) end)
			coroutine.resume(GunThread1)
		else
			GunThread2 = coroutine.create(function() ShootGun(Firerate, AmmoInfo, GunLocations, AmmoType) end)
			coroutine.resume(GunThread2)
		end
	end
end

local CanFireRockets = true
local CanDropBombs = true
local Pylons = Weapons:WaitForChild("Pylons")

local BombProjectileVariable = Projectiles.new(5, workspace:GetChildren(), Vector3.new(0,0,0), 30, true)
local RocketProjectileVariable = Projectiles.new(1, workspace:GetChildren(), Vector3.new(0,0,0), 15, true)

InputService.InputBegan:Connect(function(InputObject, GameProcessedEvent)
	if not GameProcessedEvent then
		if InputObject.KeyCode == Enum.KeyCode.F then
			local RocketInfo = GloballyPresentedDictionary["Ammo"]["Rocket"]
			local Hardpoints = GloballyPresentedDictionary["Hardpoints"]
			local Misc = GloballyPresentedDictionary["Misc"]
			if RocketInfo then
				if not CanFireRockets then return else CanFireRockets = false task.delay(.15, function()  CanFireRockets = true end) end
				if Misc["RocketFiringMode"] == "Opposite" then
					for Count = 1, 99 do
						local ObjR = Hardpoints["Pylon " .. Count .. "R"]
						local ObjL = Hardpoints["Pylon " .. Count .. "L"]

						local AmmoDictionary = GloballyPresentedDictionary["Ammo"]

						if ObjL and ObjR then
							if FindAmmoDetailsFromType(ObjL, AmmoDictionary) and FindAmmoDetailsFromType(ObjR, AmmoDictionary) then
								if FindAmmoDetailsFromType(ObjL, AmmoDictionary)["Projectile"] == "Rocket" and FindAmmoDetailsFromType(ObjR, AmmoDictionary)["Projectile"] == "Rocket" then
									local ModelL = Weapons:FindFirstChild("Rocket Pylon " .. Count .. "L")
									local ModelR = Weapons:FindFirstChild("Rocket Pylon " .. Count .. "R")

									local DetailsR = FindAmmoDetailsFromType(ObjR, AmmoDictionary)
									local DetailsL = FindAmmoDetailsFromType(ObjL, AmmoDictionary)

									local MuzzleR = DetailsR["Muzzle Velocity"]
									local MuzzleL = DetailsL["Muzzle Velocity"]
									local CaliberR = DetailsR["Caliber"]
									local CaliberL = DetailsL["Caliber"]

									if ModelL and ModelR then
										local PrimaryPartPositionL = ModelL.PrimaryPart.Position
										local PrimaryPartPositionR = ModelR.PrimaryPart.Position

										for _, Part in ModelR:GetChildren() do
											if HasProperty(Part, "Transparency") then
												Part.Transparency = 1
											end
										end

										for _, Part in ModelL:GetChildren() do
											if HasProperty(Part, "Transparency") then
												Part.Transparency = 1
											end
										end

										FireRocket:FireServer(ModelR, PrimaryPartPositionR, PrimaryPartPositionR + (ForwardFacingDirection * 10), MuzzleR / 8, "Rocket", PlaneModel, CaliberR, {PlaneModel.Name})
										FireRocket:FireServer(ModelL, PrimaryPartPositionL, PrimaryPartPositionL + (ForwardFacingDirection * 10), MuzzleL / 8, "Rocket", PlaneModel, CaliberL, {PlaneModel.Name})

										task.spawn(function()
											RocketProjectileVariable:Cast(PrimaryPartPositionR, PrimaryPartPositionR + (ForwardFacingDirection * 10), MuzzleR / 8, "Rocket", true, PlaneModel, CaliberR)
										end)
										task.spawn(function()
											RocketProjectileVariable:Cast(PrimaryPartPositionL, PrimaryPartPositionL + (ForwardFacingDirection * 10), MuzzleL / 8, "Rocket", true, PlaneModel, CaliberL)
										end)

										GunReplication:FireServer(PrimaryPartPositionL, PrimaryPartPositionL + (ForwardFacingDirection * 10), MuzzleL / 8, "Rocket", PlaneModel, "Rocket")
										GunReplication:FireServer(PrimaryPartPositionR, PrimaryPartPositionR + (ForwardFacingDirection * 10), MuzzleR / 8, "Rocket", PlaneModel, "Rocket")

										UpdateState:FireServer({"Hardpoints", "Pylon " .. Count .. "R"}, "")
										UpdateState:FireServer({"Hardpoints", "Pylon " .. Count .. "L"}, "")

										break
									end
								else 
									continue
								end
							end
						else 
							continue
						end
					end
				elseif Misc["RocketFiringMode"] == "Single" then
					local AmmoDictionary = GloballyPresentedDictionary["Ammo"]

					for HardpointName, HarpointObject in Hardpoints do
						if HarpointObject ~= "" then
							if FindAmmoDetailsFromType(HarpointObject, AmmoDictionary) then
								if FindAmmoDetailsFromType(HarpointObject, AmmoDictionary)["Projectile"] == "Rocket" then
									local Details = FindAmmoDetailsFromType(HarpointObject, AmmoDictionary)
									local Model = Weapons:FindFirstChild("Rocket " .. HardpointName)

									local Muzzle = Details["Muzzle Velocity"]
									local Caliber = Details["Caliber"]

									local PrimaryPartPosition = Model.PrimaryPart.Position

									for _, Part in Model:GetChildren() do
										if HasProperty(Part, "Transparency") then
											Part.Transparency = 1
										end
									end

									FireRocket:FireServer(Model, PrimaryPartPosition, PrimaryPartPosition + (ForwardFacingDirection * 10), Muzzle / 8, "Rocket", PlaneModel, Caliber)

									task.spawn(function()
										RocketProjectileVariable:Cast(PrimaryPartPosition, PrimaryPartPosition + (ForwardFacingDirection * 10), Muzzle / 8, "Rocket", true, PlaneModel, Caliber)
									end)

									GunReplication:FireServer(PrimaryPartPosition, PrimaryPartPosition + (ForwardFacingDirection * 10), Muzzle / 8, "Rocket", PlaneModel, "Rocket")

									UpdateState:FireServer({"Hardpoints", HardpointName}, "")

									break
								end
							end    
						end
					end
				end
			end
		elseif InputObject.KeyCode == Enum.KeyCode.B then
			if Head.Position.Y < 100 then task.spawn(function() CreateAlert("Too low to drop bombs", 4) end) return end
			if VerifyIfPlaneHasABombBay() then if GloballyPresentedDictionary["State"]["IsBombBayOpen"] == false then task.spawn(function() CreateAlert("Press V to open the bomb bay", 4) end) return end end
			local BombInfo = GloballyPresentedDictionary["Ammo"]["Bomb"]
			local Hardpoints = GloballyPresentedDictionary["Hardpoints"]
			local Misc = GloballyPresentedDictionary["Misc"]
			if BombInfo then
				if not CanDropBombs then return else CanDropBombs = false task.delay(.15, function()  CanDropBombs = true end) end
				if Misc["BombReleaseMode"] == "Single" then
					local AmmoDictionary = GloballyPresentedDictionary["Ammo"]
					for PylonName, ObjectInPylon in Hardpoints do
						if FindAmmoDetailsFromType(ObjectInPylon, AmmoDictionary) then
							local Details = FindAmmoDetailsFromType(ObjectInPylon, AmmoDictionary)
							if Details["Projectile"] == "Bomb" then
								local BombObject = Weapons:FindFirstChild("Bomb " .. PylonName)
								local BombWeight = Details["Weight"]
								ReleaseBombs:FireServer(BombObject, BombObject.Position, BombObject.Position + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], PlaneModel, BombWeight)
								task.spawn(function()
									BombProjectileVariable:Cast(BombObject.Position, BombObject.Position + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], true, PlaneModel, BombWeight)
								end)
								GunReplication:FireServer(BombObject.Position, BombObject.Position + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], PlaneModel, "Bomb")
								UpdateState:FireServer({"Hardpoints", PylonName}, "")
								break
							end
						end
					end
				elseif Misc["BombReleaseMode"] == "Volley" then
					local AmmoDictionary = GloballyPresentedDictionary["Ammo"]
					for PylonName, ObjectInPylon in Hardpoints do
						if FindAmmoDetailsFromType(ObjectInPylon, AmmoDictionary) then
							local Details = FindAmmoDetailsFromType(ObjectInPylon, AmmoDictionary)
							if Details["Projectile"] == "Bomb" then
								local BombObject = Weapons:FindFirstChild("Bomb " .. PylonName)
								local BombWeight = Details["Weight"]

								ReleaseBombs:FireServer(BombObject, BombObject.Position, BombObject.Position + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], PlaneModel, BombWeight)
								task.spawn(function()
									BombProjectileVariable:Cast(BombObject.Position, BombObject.Position + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], true, PlaneModel, BombWeight)
								end)
								GunReplication:FireServer(BombObject.Position, BombObject.Position + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], PlaneModel, "Bomb")
								UpdateState:FireServer({"Hardpoints", PylonName}, "")
							end
						end
					end
				end
			end
		elseif InputObject.KeyCode == Enum.KeyCode.T then
			local BombInfo = GloballyPresentedDictionary["Ammo"]["Torpedo"]
			local Hardpoints = GloballyPresentedDictionary["Hardpoints"]
			local Misc = GloballyPresentedDictionary["Misc"]
			if BombInfo then
				if not CanDropBombs then return else CanDropBombs = false task.delay(.15, function()  CanDropBombs = true end) end
				local AmmoDictionary = GloballyPresentedDictionary["Ammo"]
				for PylonName, ObjectInPylon in Hardpoints do
					if FindAmmoDetailsFromType(ObjectInPylon, AmmoDictionary) then
						local Details = FindAmmoDetailsFromType(ObjectInPylon, AmmoDictionary)
						if Details["Projectile"] == "Torpedo" then
							local BombObject = Weapons:FindFirstChild("Torpedo " .. PylonName)
							local BombWeight = Details["Weight"]
							
							local PrimaryPartPosition = BombObject.PrimaryPart.Position
							ReleaseBombs:FireServer(BombObject, PrimaryPartPosition, PrimaryPartPosition + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], PlaneModel, BombWeight)
							task.spawn(function()
								BombProjectileVariable:Cast(PrimaryPartPosition, PrimaryPartPosition + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], true, PlaneModel, BombWeight)
							end)
							GunReplication:FireServer(PrimaryPartPosition, PrimaryPartPosition + (ForwardFacingDirection * 10), 0.05 * Head.Velocity.Magnitude, Details["Type"], PlaneModel, "Bomb")
							UpdateState:FireServer({"Hardpoints", PylonName}, "")
							break
						end
					end
				end
			end
		end
	end
end)

-- Coroutine Instantiation

local EngineHealthThread = coroutine.create(EngineHealthLoop)
coroutine.resume(EngineHealthThread)

-- Main

for _, Part in Character:GetChildren() do
	if Part:IsA("BasePart") then
		Part.Massless = true
	end
end

WingLift = 6.5

TextChatService.SendingMessage:Connect(function(ChatMessage)
	local Message = ChatMessage.Text

	if string.sub(Message, 0, 7) == ":change" then
		local Dictionary = ReturnFully:InvokeServer()

		local Health = Dictionary["Health"]
		local MaxHealth = Dictionary["MaxHealth"]

		for HealthName, HealthValue in Health do
			if string.find(Message, HealthName) then
				local Len = string.len(HealthName)
				local ToSet = string.sub(Message, Len + 10, string.len(Message))
				local Num = tonumber(ToSet)

				local Value = MaxHealth[HealthName] * Num
				print(Num, Value)
				UpdateState:FireServer({"Health", HealthName}, Value)
				break
			end
		end
	end
end)

function EngineOffSequence(JumpedOut)
	PropWeldControl:FireServer(true)

	SoundControl:FireServer(EngineStartSound, "EngineOff", EngineIdleSound)
	UpdateState:FireServer({"Powerplant", "Alive"}, false)
	IsEngineSpoolingUp = false
	Throttle = 0
	task.spawn(function() CreateAlert("Engine turned off", 4) end)

	--[[IsChangingRPM = true
	EngineBurntOut = true
	TargetRPM = 0]]
	UpdateState:FireServer({"Powerplant", "RPM"}, 0)
	table.clear(Parts)

	for _, Part in Character:GetChildren() do
		if Part:IsA("BasePart") then
			Part.Massless = false
		end
	end

	for _, Descendant in Base:GetDescendants() do
		if Descendant:IsA("BasePart") then
			for _, Part in Descendant:GetChildren() do
				if Part.Name == "A0" or Part.Name == "A1" or Part.Name == "A2" then
					Part:Destroy()
				end
				if Part.Name == "Beam" then
					Part:Destroy()
				end
				if Part:IsA("VectorForce") then
					Part:Destroy()
				end
			end
		end
	end

	if JumpedOut then
		task.wait(6)
		--print("x")
		Camera.CameraSubject = Humanoid
		Camera.CameraType = Enum.CameraType.Custom
		Player.CameraMode = Enum.CameraMode.Classic
		Camera.FieldOfView = 70
		RunConnection = nil
		script:Destroy()
	end
end

EngineOffFromServer.OnClientEvent:Connect(function(Player) EngineOffSequence(true) end)

CamMode = "Free"
SetFOV = 70

local IsADSing = false

InputService.InputChanged:Connect(function(Input)
	if Input.UserInputType == Enum.UserInputType.MouseWheel then
		if Input.Position.Z > 0 then
			SetFOV = math.clamp(SetFOV - 2, 8, 70)
		else
			SetFOV = math.clamp(SetFOV + 2, 8, 70)
		end
	end
end)

InputService.InputBegan:Connect(function(InputObject, GameProcessedEvent)
	if not GameProcessedEvent then
		if InputObject.KeyCode == Enum.KeyCode.Y then
			local State = ReadState:InvokeServer({"Powerplant", "Alive"})
			if State == false then
				UpdateState:FireServer({"Powerplant", "Alive"}, true)
				SoundControl:FireServer(EngineStartSound, "EngineStart", EngineIdleSound)
				IsEngineSpoolingUp = true

				PropWeldControl:FireServer(false)

				task.spawn(function() CreateAlert("Engine switched on", 4) end)
			end
		end

		local CanRetract = ReadState:InvokeServer({"Misc", "CanRetractGears"})
		if InputObject.KeyCode == Enum.KeyCode.G then
			if CanRetract then
				Gear:FireServer()

				local GearStatus = ReadState:InvokeServer({"State", "Gears"})
				if GearStatus == "Down" then
					CreateAlert("Gears up", 4)
				else
					CreateAlert("Gears down", 4)
				end
			else
				task.spawn(function() CreateAlert("Cannot retract gears on this aircraft", 4) end)
			end
		end

		if InputObject.KeyCode == Enum.KeyCode.V then
			if VerifyIfPlaneHasABombBay() then
				local IsBayOpen = ReadState:InvokeServer({"State", "IsBombBayOpen"})

				BombBayControl:FireServer()
				if IsBayOpen then
					CreateAlert("Bomb bay closing", 3)
				else
					CreateAlert("Bomb bay opening", 3)
				end
			end
		end

		if InputObject.KeyCode == Enum.KeyCode.F then
			local FlapLevel = ReadState:InvokeServer({"State", "Flaps"})

			if FlapLevel == 0 then
				UpdateState:FireServer({"State", "Flaps"}, 15)
				task.spawn(function() CreateAlert("Flaps lowered", 1) end)

				RightFlap.TargetAngle = -1.5
				LeftFlap.TargetAngle = -1.5
			elseif FlapLevel == 15 then
				UpdateState:FireServer({"State", "Flaps"}, 0)
				task.spawn(function() CreateAlert("Flaps raised", 1) end)

				RightFlap.TargetAngle = 0
				LeftFlap.TargetAngle = 0
			end
		end

		if InputObject.KeyCode == Enum.KeyCode.L then
			if PreviousVelocity.Magnitude > 60 then
				local State = ReadState:InvokeServer({"State", "Autopilot"})
				if State then
					UpdateState:FireServer({"State", "Autopilot"}, false)
					task.spawn(function() CreateAlert("Autopilot switched off", 4) end)
				else
					UpdateState:FireServer({"State", "Autopilot"}, true)
					task.spawn(function() CreateAlert("Autopilot switched on", 4) end)
				end
			else
				UpdateState:FireServer({"State", "Autopilot"}, false)
				task.spawn(function() CreateAlert("Speed too low to activate auto pilot", 4) end)
			end
		end

		if InputObject.KeyCode == Enum.KeyCode.R then
			if CamMode == "Free" then

				CamMode = "Locked"
				Camera.CameraSubject = Cam
				Camera.CameraType = Enum.CameraType.Watch
				Player.CameraMode = Enum.CameraMode.Classic
			else
				CamMode = "Free"
				Camera.CameraSubject = Humanoid
				Camera.CameraType = Enum.CameraType.Custom
				Player.CameraMode = Enum.CameraMode.Classic
			end
		end
	end
end)

-- Mobile Toggles

APButton.MouseButton1Click:Connect(function()
	if PreviousVelocity.Magnitude > 60 then
		local State = ReadState:InvokeServer({"State", "Autopilot"})
		if State then
			UpdateState:FireServer({"State", "Autopilot"}, false)
			task.spawn(function() CreateAlert("Autopilot switched off", 4) end)
		else
			UpdateState:FireServer({"State", "Autopilot"}, true)
			task.spawn(function() CreateAlert("Autopilot switched on", 4) end)
		end
	else
		UpdateState:FireServer({"State", "Autopilot"}, false)
		task.spawn(function() CreateAlert("Speed too low to activate auto pilot", 4) end)
	end
end)

EngineButton.MouseButton1Click:Connect(function()
	local State = ReadState:InvokeServer({"Powerplant", "Alive"})
	if State == false then
		UpdateState:FireServer({"Powerplant", "Alive"}, true)
		SoundControl:FireServer(EngineStartSound, "EngineStart", EngineIdleSound)
		IsEngineSpoolingUp = true

		PropWeldControl:FireServer(false)

		task.spawn(function() CreateAlert("Engine switched on", 4) end)
	end
end)

FlapsButton.MouseButton1Click:Connect(function()
	local FlapLevel = ReadState:InvokeServer({"State", "Flaps"})

	if FlapLevel == 0 then
		UpdateState:FireServer({"State", "Flaps"}, 15)
		task.spawn(function() CreateAlert("Flaps lowered", 1) end)

		RightFlap.TargetAngle = -1.5
		LeftFlap.TargetAngle = -1.5
	elseif FlapLevel == 15 then
		UpdateState:FireServer({"State", "Flaps"}, 0)
		task.spawn(function() CreateAlert("Flaps raised", 1) end)

		RightFlap.TargetAngle = 0
		LeftFlap.TargetAngle = 0
	end
end)

GearButton.MouseButton1Click:Connect(function()
	local CanRetract = ReadState:InvokeServer({"Misc", "CanRetractGears"})
	if CanRetract then
		Gear:FireServer()

		local GearStatus = ReadState:InvokeServer({"State", "Gears"})
		if GearStatus == "Down" then
			CreateAlert("Gears up", 4)
		else
			CreateAlert("Gears down", 4)
		end
	else
		task.spawn(function() CreateAlert("Cannot retract gears on this aircraft", 4) end)
	end
end)

IsHoldingFireButton = false

FireButton.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsHoldingFireButton = true
	end
end)

InputService.InputEnded:Connect(function(InputObj, GameProcessedEvent)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		if IsHoldingFireButton then
			IsHoldingFireButton = false
		end
	end
end)

IsThrottlingUp = false

ThrottleUp.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsThrottlingUp = true
	end
end)

InputService.InputEnded:Connect(function(InputObj, GameProcessedEvent)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		if IsThrottlingUp then
			IsThrottlingUp = false
		end
	end
end)

IsThrottlingDown = false

ThrottleDown.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsThrottlingDown = true
	end
end)

InputService.InputEnded:Connect(function(InputObj, GameProcessedEvent)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		if IsThrottlingDown then
			IsThrottlingDown = false
		end
	end
end)

IsBraking = false

BrakesButton.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsBraking = true
	end
end)

InputService.InputEnded:Connect(function(InputObj, GameProcessedEvent)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		if IsBraking then
			IsBraking = false
		end
	end
end)

IsElevatorToggle = ""

UpElevator.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsElevatorToggle = "Up"
	end
end)

DownElevator.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsElevatorToggle = "Down"
	end
end)

InputService.InputEnded:Connect(function(InputObj, GameProcessedEvent)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		if IsElevatorToggle then
			IsElevatorToggle = ""
		end
	end
end)

IsAileronToggle = ""

RightAileron.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsAileronToggle = "Right"
	end
end)

LeftAileron.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsAileronToggle = "Left"
	end
end)

InputService.InputEnded:Connect(function(InputObj, GameProcessedEvent)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		if IsAileronToggle then
			IsAileronToggle = ""
		end
	end
end)

IsRudderToggle = ""

RightRudder.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsRudderToggle = "Right"
	end
end)

LeftRudder.InputBegan:Connect(function(InputObj)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		IsRudderToggle = "Left"
	end
end)

InputService.InputEnded:Connect(function(InputObj, GameProcessedEvent)
	if InputObj.UserInputType == Enum.UserInputType.Touch or InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
		if IsRudderToggle then
			IsRudderToggle = ""
		end
	end
end)

-- Crash Handling

local HitHandler = GlobalRemotes:WaitForChild("HandleHits")

local CenterProp = Motor:FindFirstChild("CenterPropAttachment")
local Forwards = Motor:FindFirstChild("Forwards")

function FindCorrespondingHitbox(Part)
	if Part:FindFirstAncestor("Body") then
		return HitboxFolder["Body"]
	elseif Part:FindFirstAncestor("Left Elevator") then
		return HitboxFolder["Left Elevator"]
	elseif Part:FindFirstAncestor("Right Elevator") then
		return HitboxFolder["Right Elevator"]
	elseif Part:FindFirstAncestor("Left Wing") then
		return HitboxFolder["Left Wing"]
	elseif Part:FindFirstAncestor("Right Wing") then
		return HitboxFolder["Right Wing"]
	elseif Part:FindFirstAncestor("Rudder") then
		return HitboxFolder["Rudder"]
	else
		for _, Hitbox in HitboxFolder:GetChildren() do
			if Part:FindFirstAncestor(Hitbox.Name) then
				return Hitbox
			end
		end
		return nil
	end
end

local HitDebounce = false

function OnHitboxHit(Hit, Hitbox)
	if not HitDebounce and GloballyPresentedDictionary then
		local Velocity = Head.Velocity
		local Speed = LastSpeed

		local Health = GloballyPresentedDictionary["Health"]
		local MaxHealth = GloballyPresentedDictionary["MaxHealth"]

		if Hitbox.Name == "Body" then
			Hitbox = HitboxFolder["Engine 1"]
		end 

		if Hit.CanCollide == true and not Hit:IsDescendantOf(PlaneModel) then

			print(Hitbox.Name .. " was hit at a speed of " .. Round(Speed) .. " mph, by a part name " .. Hit.Name)

			if LastSpeed > 120 then
				-- Hit fast enough to cause a significant response

				HitDebounce = true

				local ModelRepresentingHitbox = nil
				if Plane.Body:FindFirstChild(Hitbox.Name) or Plane.Engine:FindFirstChild(Hitbox.Name) then
					local BodyModel = Plane.Body:FindFirstChild(Hitbox.Name)
					local EngineModel = Plane.Engine:FindFirstChild(Hitbox.Name)
					if BodyModel then
						ModelRepresentingHitbox = BodyModel
					elseif EngineModel then
						ModelRepresentingHitbox = EngineModel
					end
				end

				if ModelRepresentingHitbox then
					local ModelChildrenTable = ModelRepresentingHitbox:GetDescendants()
					local RandomPart = nil
					for _, Part in ModelChildrenTable do
						if Part:IsA("BasePart") then
							--if SimulateOdds(0.25) then
							RandomPart = Part
							--end
						end
					end

					local CorrespondingHealth = Health[Hitbox.Name]
					--UpdateState:FireServer({"Health", Hitbox.Name}, math.clamp(CorrespondingHealth - 90, 0, math.huge))
					HitHandler:FireServer(Hitbox, RandomPart.Position, "Collision", 70, PlaneModel)
				end

				task.wait(2)
				HitDebounce = false
			end
		end
	end
end

for _, Hitbox in HitboxFolder:GetChildren() do
	if not string.find(Hitbox.Name, "Aileron") then
		Hitbox.Touched:Connect(function(Hit) OnHitboxHit(Hit, Hitbox) end)
	end 
end
