local MainURExchangeTipSequence = class("MainURExchangeTipSequence")

MainURExchangeTipSequence.ACTIVITY_ID = {
	51217
}
MainURExchangeTipSequence.REMAIN_TIME = 259200
MainURExchangeTipSequence.FORMAL_SHIP_STAGE = 7
MainURExchangeTipSequence.isTip = false

function MainURExchangeTipSequence:Execute(arg_1_1)
	if MainURExchangeTipSequence.isTip or not self:ShouldTip() then
		arg_1_1()

		return
	end

	MainURExchangeTipSequence.isTip = true

	self:ShowMsgBox(arg_1_1)
end

function MainURExchangeTipSequence:ShouldTip()
	if self:HasFormalShip() then
		return false
	end

	for iter_2_0, iter_2_1 in ipairs(MainURExchangeTipSequence.ACTIVITY_ID) do
		local var_2_0 = getProxy(ActivityProxy):getActivityById(iter_2_1)

		if self:IsInRemainTime(var_2_0) and not self:IsReachStage(var_2_0) then
			return true
		end
	end

	return false
end

function MainURExchangeTipSequence:IsInRemainTime(arg_3_1)
	if not arg_3_1 or arg_3_1:isEnd() then
		return false
	end

	if not arg_3_1.stopTime or arg_3_1.stopTime <= 0 then
		return false
	end

	local var_3_0 = arg_3_1.stopTime - pg.TimeMgr.GetInstance():GetServerTime()

	return var_3_0 > 0 and var_3_0 <= MainURExchangeTipSequence.REMAIN_TIME
end

function MainURExchangeTipSequence:IsReachStage(arg_4_1)
	return ActivityPtData.New(arg_4_1):GetLevel() >= MainURExchangeTipSequence.FORMAL_SHIP_STAGE
end

function MainURExchangeTipSequence:HasFormalShip()
	for iter_5_0, iter_5_1 in ipairs(getProxy(BayProxy):findShipsByGroup(pg.gameset.special_npc_flag.key_value)) do
		if not iter_5_1:isActivityNpc() then
			return true
		end
	end

	return false
end

function MainURExchangeTipSequence:ShowMsgBox(arg_6_1)
	self.page = BlackSunURExchangeMsgBox.New(pg.UIMgr.GetInstance().OverlayMain)

	self.page:ExecuteAction("Show", function()
		self:Clear()
		arg_6_1()
	end)
end

function MainURExchangeTipSequence:Clear()
	if self.page then
		self.page:Destroy()

		self.page = nil
	end
end

function MainURExchangeTipSequence:Dispose()
	self:Clear()
end

return MainURExchangeTipSequence
