require "PUtils"

function MBEditActionWindow.OnClickSettingsCancel()
	MB.EditActionWindow:close(false)
end

function MBEditActionWindow.OnClickSettingsRestore()
	local window = MB.EditActionWindow
	window:loadAction(window.Action, window.onFinish)
end

function MBEditActionWindow.OnClickSettingsSave()
	local window = MB.EditActionWindow
	for _, v in ipairs(window.SettingsItem) do
		local value
		if ISTextEntryBox:instanceof(v.control) then
			local text = v.control:getInternalText()
			if v.valueType == "string" then
				value = text
			else
				local message
				value, message = PGetInputWindow.check(text, "number")
				if value == nil then
					MB.Notify:warn(message)
					return
				end
			end
		elseif ISComboBox:instanceof(v.control) then
			value = v.control:getSelectedData()
		end
		if v.key == "MoveSpriteName" and value == "" then
			MB.Notify:warn(
				getText("UI_MacroBuilder_MovableSpriteNameRequired")
			)
			return
		end
		if value ~= nil then
			if v.subkey then
				window.Ref[v.key][v.subkey] = value
			else
				window.Ref[v.key] = value
			end
		end
		if v.key == "MoveSpriteName" and v.valueType == "string" then
			if value ~= window.OriginalRef.MoveSpriteName then
				window.Ref.MoveSpriteName = value
			end
		end
	end
	window.Action.ActionArgsSerialized =
		PUtils.deepCopy(window.Ref)
	window:close(true)
end
