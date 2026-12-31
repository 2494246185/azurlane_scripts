local MainBuySkinGiveGiftTipSequence = class("MainBuySkinGiveGiftTipSequence", import(".MainOverDueAttireSequence"))

function MainBuySkinGiveGiftTipSequence:Execute(arg_1_1)
	if MainBuySkinGiveGiftTipSequence.TipFlag then
		arg_1_1()

		return
	end

	local var_1_0 = {}

	for iter_1_0, iter_1_1 in ipairs(getProxy(ActivityProxy):getActivitiesByType(ActivityConst.ACTIVITY_TYPE_BUY_SKIN_GIVE_GIFT)) do
		if not iter_1_1:isEnd() and not iter_1_1:IsAwardGot() and not MainBuySkinGiveGiftTipPage.IsStopRemind(iter_1_1.id) then
			table.insert(var_1_0, function(arg_2_0)
				self:Display(MainBuySkinGiveGiftTipPage, iter_1_1, arg_2_0)
			end)
		end
	end

	if #var_1_0 > 0 then
		MainBuySkinGiveGiftTipSequence.TipFlag = true
	end

	seriesAsync(var_1_0, arg_1_1)
end

return MainBuySkinGiveGiftTipSequence
