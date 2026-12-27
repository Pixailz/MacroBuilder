function MBEditActionWindow:_add(name, control, key, subkey, valueType)
	control:instantiate()
    local y =
		MBDefine.Padding + #self.SettingsItem
		* (MBDefine.ItemHeight + MBDefine.Padding)
    local label = ISLabel:new(
        MBDefine.Padding, y, MBDefine.ItemHeight, name,
        1, 1, 1, 1, UIFont.Small, true
    )
    control:setY(y)
    control:setHeight(MBDefine.ItemHeight)

    self.SettingsPanel:addChild(label)
    self.SettingsPanel:addChild(control)

    table.insert(self.SettingsItem, {
        label = label,
        control = control,
		key = key,
		subkey = subkey,
        valueType = valueType,
    })
end

function MBEditActionWindow:addNumber(name, key, subkey)
    local value = self.Ref[key]
	if subkey then value = value[subkey] end

	local control = ISTextEntryBox:new(
		tostring(value), 0, 0, 0, MBDefine.ItemHeight
	)
    self:_add(name, control, key, subkey, "number")
end

function MBEditActionWindow:addString(name, key)
	local control = ISTextEntryBox:new(
		tostring(self.Ref[key] or ""), 0, 0, 0, MBDefine.ItemHeight
	)
	self:_add(name, control, key, nil, "string")
end

function MBEditActionWindow:addBoolean(name, key)
	local control = ISComboBox:new(0, 0, 0, 0)
	control:addOptionWithData(getText("UI_MacroBuilder_Enabled"), true)
	control:addOptionWithData(getText("UI_MacroBuilder_Disabled"), false)
	control:setSelected(self.Ref[key] and 1 or 2)
	self:_add(name, control, key, nil, "boolean")
end

local function getOpenedInventory(player)
	local inventoryPage = getPlayerInventory(player:getPlayerNum())
	local isOpenInventory = inventoryPage:isVisible()
	local lootPage = getPlayerLoot(player:getPlayerNum())
	local isOpenLoot = lootPage:isVisible()
	local container = nil
	if isOpenInventory and not isOpenLoot then
		container = inventoryPage
	elseif isOpenLoot  and not isOpenInventory then
		container = lootPage
	else
		MB.Notify:warn(getText("UI_MacroBuilder_OnlyOneInventoryPage"))
	end
	return container
end

function MBEditActionWindow:addContainer(name, key)
	local control = ISButton:new(
		0, 0, 0, 0, name
	)
	control:setOnClick(function()
		local container = getOpenedInventory(self.player)
		if container then
			self.Ref[key] = PTimedActionF.serializeContainer(
				container.inventory
			)
		end
	end)
	self:_add(name, control, key)
end

function MBEditActionWindow:addItem(name, key, filterCategory)
	local control = ISButton:new(
		0, 0, 0, 0, name
	)
	control.onMouseUp = function(x, y)
		if ISMouseDrag.dragging then
			local draggedItems = ISInventoryPane.getActualItems(
				ISMouseDrag.dragging
			)

			if #draggedItems > 0
			and PUtils.isItem(draggedItems[1], filterCategory) then
				self.Ref[key] = PTimedActionF.serializeItem(
					draggedItems[1]
				)
				MB.Notify:good(getText("UI_MacroBuilder_GoodItem"))
			else
				MB.Notify:warn(getText("UI_MacroBuilder_BadItem"))
			end
		end
		return ISButton.onMouseUp(control, x, y)
	end
	self:_add(name, control, key)
end


function MBEditActionWindow:addDirection(name, key, subkey, choice, selected)
	local control = ISComboBox:new(0, 0, 0, 0)
	for i, v in ipairs(choice) do
		control:addOptionWithData(v.name, v.value)
		if v.value == selected then control:setSelected(i) end
	end
    self:_add(name, control, key, subkey)
end


function MBEditActionWindow:AddLocation(key)
	self:addNumber(getText("UI_MacroBuilder_LocationX"), key, "x")
	self:addNumber(getText("UI_MacroBuilder_LocationY"), key, "y")
	self:addNumber(getText("UI_MacroBuilder_LocationZ"), key, "z")
end

function MBEditActionWindow:AddSourceContainer()
	self:addContainer(
		getText("UI_MacroBuilder_SourceContainer"), "SourceContainer"
	)
end

function MBEditActionWindow:AddDestContainer()
	self:addContainer(
		getText("UI_MacroBuilder_DestinationContainer"), "DestContainer"
	)
end

function MBEditActionWindow:AddItem(key)
	self:addItem(getText("UI_MacroBuilder_Item"), key)
end

function MBEditActionWindow:AddGun(key)
	self:addItem(getText("UI_MacroBuilder_Gun"), key, key)
end

function MBEditActionWindow:AddGunMagazine(key)
	self:addItem(getText("UI_MacroBuilder_GunMagazine"), key, key)
end

function MBEditActionWindow:AddWearable(key)
	self:addItem(getText("UI_MacroBuilder_Wearable"), key, key)
end

function MBEditActionWindow:AddEquipable(key)
	self:addItem(getText("UI_MacroBuilder_Equipable"), key, key)
end

function MBEditActionWindow:AddWashable(key)
	self:addItem(getText("UI_MacroBuilder_Washable"), key, key)
end

function MBEditActionWindow:AddMoveItem(key)
	self:addItem(getText("UI_MacroBuilder_MovableItem"), key, "Movable")
end

function MBEditActionWindow:AddMoveSpriteName(key)
	self:addString(getText("UI_MacroBuilder_MovableSpriteName"), key)
end

function MBEditActionWindow:AddMoveDirection(key, action)
	self:addDirection(getText("UI_MacroBuilder_MoveDirection"), key, nil, {
		{ name = getText("UI_PLib_North"),	value = "N"},
		{ name = getText("UI_PLib_East"),	value = "E"},
		{ name = getText("UI_PLib_South"),	value = "S"},
		{ name = getText("UI_PLib_West"),	value = "W"},
	}, action.ActionArgsSerialized.MoveDirection)
end

function MBEditActionWindow:AddMoveLocation(key)
	self:addNumber(
		getText("UI_MacroBuilder_DestinationLocationX"), key, "x"
	)
	self:addNumber(
		getText("UI_MacroBuilder_DestinationLocationY"), key, "y"
	)
	self:addNumber(
		getText("UI_MacroBuilder_DestinationLocationZ"), key, "z"
	)
end

function MBEditActionWindow:clearSettings()
    self.SettingsPanel:clearChildren()
    self.SettingsItem = {}
	self.Ref = nil
	self.Action = nil
	self.OriginalRef = nil
end

function MBEditActionWindow:loadAction(action, callback)
	self.onFinish = callback
	self:clearSettings()
	self.Action = action
	-- Keep editor changes detached from the action's ModData-backed table.
	self.OriginalRef = PUtils.deepCopy(
		action.ActionArgsSerialized
	)
	self.Ref = PUtils.deepCopy(self.OriginalRef)
	for i, v in ipairs(action.ActionNewArg) do
		local AddSettingFunction = MBEditActionWindow.AddSetting[v]
		if AddSettingFunction
		and action.ActionArgsSerialized[v] ~= PTimedActionF.NoneRetv
		then
			AddSettingFunction(self, v, action)
		end
	end
	self:resizeWindow()
end
