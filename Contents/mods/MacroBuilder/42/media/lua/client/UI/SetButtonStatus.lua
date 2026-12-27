local texture = {}

function MB.setButtonStatus(btn, status)
	if btn.status == status then return end
	if texture[status] == nil then
		texture[status] = getTexture("media/ui/Button_256_" .. status .. ".png")
	end
	btn:setImage(texture[status])
	btn.status = status
end