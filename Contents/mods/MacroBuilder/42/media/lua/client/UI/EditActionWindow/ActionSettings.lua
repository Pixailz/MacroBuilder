local function numberSetting(labelKey)
	return function(window, key)
		window:addNumber(getText(labelKey), key)
	end
end

local function booleanSetting(labelKey)
	return function(window, key)
		window:addBoolean(getText(labelKey), key)
	end
end

MBEditActionWindow.AddSetting = {
	SourceContainer = MBEditActionWindow.AddSourceContainer,
	DestContainer = MBEditActionWindow.AddDestContainer,
	Item = MBEditActionWindow.AddItem,
	Gun = MBEditActionWindow.AddGun,
	GunMagazine = MBEditActionWindow.AddGunMagazine,
	Wearable = MBEditActionWindow.AddWearable,
	Location = MBEditActionWindow.AddLocation,
	Equipable = MBEditActionWindow.AddEquipable,
	MoveItem = MBEditActionWindow.AddMoveItem,
	MoveSpriteName = MBEditActionWindow.AddMoveSpriteName,
	MoveDirection = MBEditActionWindow.AddMoveDirection,
	MoveLocation = MBEditActionWindow.AddMoveLocation,

	MapCenterX = numberSetting("UI_MacroBuilder_MapCenterX"),
	MapCenterY = numberSetting("UI_MacroBuilder_MapCenterY"),
	MapZoom = numberSetting("UI_MacroBuilder_MapZoom"),

	Primary = booleanSetting("UI_MacroBuilder_PrimaryHand"),
	TwoHands = booleanSetting("UI_MacroBuilder_TwoHands"),
	VehicleDoorLocked = booleanSetting(
		"UI_MacroBuilder_VehicleDoorLocked"
	),
	VehicleWindowOpen = booleanSetting(
		"UI_MacroBuilder_VehicleWindowOpen"
	),
	Washable = MBEditActionWindow.AddWashable,

	ExerciseTime = numberSetting("UI_MacroBuilder_ExerciseTime"),
}
