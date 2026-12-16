local MainNpcFlagShipExpirationReminder = class("MainNpcFlagShipExpirationReminder")

function MainNpcFlagShipExpirationReminder:Execute(arg_1_1)
	local var_1_0, var_1_1, var_1_2 = self:ShouldTip()

	if var_1_0 then
		MainNpcFlagShipExpirationReminder.Tip = true

		self:ShowMsgBox(var_1_1, var_1_2, arg_1_1)
	else
		arg_1_1()
	end
end

function MainNpcFlagShipExpirationReminder:ShouldTip()
	if MainNpcFlagShipExpirationReminder.Tip then
		return false
	end

	local var_2_0 = pg.gameset.npc_tip_time.key_value

	for iter_2_0, iter_2_1 in ipairs((getProxy(PlayerProxy):getRawData():GetCharacters())) do
		local var_2_1 = getProxy(BayProxy):RawGetShipById(iter_2_1)
		local var_2_2 = self:GetActivityLeftDay(var_2_1)

		if var_2_1 and var_2_1:isActivityNpc() and var_2_2 <= var_2_0 then
			return true, var_2_1.activityNpc, var_2_2
		end
	end

	return false
end

function MainNpcFlagShipExpirationReminder:GetActivityLeftDay(arg_3_1)
	if not arg_3_1 then
		return 0
	end

	local var_3_0 = getProxy(ActivityProxy):RawGetActivityById(arg_3_1.activityNpc)

	if not var_3_0 or var_3_0:isEnd() then
		return 0
	end

	return var_3_0:GetLeftDay()
end

function MainNpcFlagShipExpirationReminder:ShowMsgBox(arg_4_1, arg_4_2, arg_4_3)
	local var_4_0 = getProxy(ActivityProxy):getActivityByType(ActivityConst.ACTIVITY_TYPE_UR_EXCHANGE)

	if not var_4_0 or var_4_0:isEnd() then
		pg.TipsMgr.GetInstance():ShowTips(i18n("common_activity_end"))
		arg_4_3()

		return
	end

	pg.MsgboxMgr.GetInstance():ShowMsgBox({
		content = i18n("npc_time_tip", arg_4_2),
		onYes = function()
			pg.m02:sendNotification(GAME.GO_SCENE, SCENE.CORE_ACTIVITY, {
				coreName = var_4_0:getConfig("page_core"),
				id = var_4_0.id
			})
		end,
		onNo = arg_4_3,
		yesText = i18n("npc_time_skip_btn_txt")
	})
end

return MainNpcFlagShipExpirationReminder
