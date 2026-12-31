local MainChangeSkinBtn = class("MainChangeSkinBtn", import(".MainBaseBtn"))

function MainChangeSkinBtn:OnClick()
	if self._clickTime and Time.realtimeSinceStartup - self._clickTime < 1 then
		return
	end

	self._clickTime = Time.realtimeSinceStartup

	self:emit(NewMainScene.ON_CHANGE_SKIN)
end

function MainChangeSkinBtn:Flush(arg_2_1)
	self:UpdateChangeSkinBtn()
end

function MainChangeSkinBtn:UpdateChangeSkinBtn()
	local var_3_0 = getProxy(SettingsProxy):IsOpenRandomFlagShip() and _.select(getProxy(SettingsProxy):GetRandomFlagShipList(), function(arg_4_0)
		return getProxy(BayProxy):GetShipPhantom(arg_4_0) ~= nil
	end) or getProxy(PlayerProxy):getRawData().characters
	local var_3_1 = getProxy(SettingsProxy):GetFlagShipDisplayMode()
	local var_3_2 = getProxy(SettingsProxy)
	local var_3_3 = var_3_2:GetFlagCgShipDisplayMode()
	local var_3_4 = (var_3_1 == FlAG_SHIP_DISPLAY_ONLY_EDUCATECHAR or var_3_3 == FlAG_SHIP_DISPLAY_ONLY_CG) and 0 or #var_3_0

	if getProxy(PlayerProxy).getRawData(var_3_2):ExistEducateChar() and var_3_1 ~= FlAG_SHIP_DISPLAY_NO_EDUCATECHAR then
		var_3_4 = var_3_4 + 1
	end

	if getProxy(PlayerProxy):getRawData():ExistCgChar() and var_3_3 ~= FlAG_SHIP_DISPLAY_NO_CG then
		var_3_4 = var_3_4 + 1
	end

	setActive(self._tf, var_3_4 > 1)
end

return MainChangeSkinBtn
