local MainCheckFlagShipChangedSequence = class("MainCheckFlagShipChangedSequence")

function MainCheckFlagShipChangedSequence:Execute(arg_1_1)
	seriesAsync({
		function(arg_2_0)
			self:CheckFlagShipChanged(arg_2_0)
		end,
		function(arg_3_0)
			self:RefresehFlagShip(arg_3_0)
		end
	}, arg_1_1)
end

function MainCheckFlagShipChangedSequence:RefresehFlagShip(arg_4_1)
	seriesAsync({
		function(arg_5_0)
			onNextTick(arg_5_0)
		end,
		function(arg_6_0)
			pg.m02:sendNotification(GAME.REFRESH_MAIN_SCENE_FLAGSHIP)
			arg_6_0()
		end,
		function(arg_7_0)
			onNextTick(arg_7_0)
		end
	}, arg_4_1)
end

function MainCheckFlagShipChangedSequence:CheckFlagShipChanged(arg_8_1)
	if getProxy(SettingsProxy):IsOpenRandomFlagShip() then
		arg_8_1()

		return
	end

	local var_8_0, var_8_1 = getProxy(SettingsProxy):GetNpcFlagShipRecord()

	if #var_8_0 <= 0 then
		arg_8_1()

		return
	end

	local var_8_2 = getProxy(PlayerProxy)
	local var_8_3 = var_8_2:getRawData()
	local var_8_4 = _.select(var_8_3.characters, function(arg_9_0)
		local var_9_0 = getProxy(BayProxy):RawGetShipById(arg_9_0)

		return var_9_0 and var_9_0:isActivityNpc()
	end)

	if #var_8_2 <= 0 then
		arg_8_1()

		return
	end

	getProxy(SettingsProxy):SetNpcFlagShipRecord(var_8_3.characters)

	if var_8_1 == 1 and #var_8_3.characters == 1 and var_8_0[1][1] ~= var_8_3.characters[1] then
		self:ShowTip(i18n("npc_time_over_and_replace", pg.ship_data_statistics[var_8_0[1][2]].name, var_8_3:GetFlagShip():getName()), arg_8_1)

		return
	end

	self:ShowTip(i18n("npc_time_over", (table.concat(_.map(_.select(var_8_0, function(arg_10_0)
		return not table.contains(var_8_4, arg_10_0[1])
	end), function(arg_11_0)
		return pg.ship_data_statistics[arg_11_0[2]].name
	end), "、"))), arg_8_1)
end

function MainCheckFlagShipChangedSequence:ShowTip(arg_12_1, arg_12_2)
	seriesAsync({
		function(arg_13_0)
			onNextTick(arg_13_0)
		end,
		function(arg_14_0)
			pg.MsgboxMgr.GetInstance():ShowMsgBox({
				content = arg_12_1,
				onYes = arg_14_0,
				onNo = arg_14_0
			})
		end,
		function(arg_15_0)
			onNextTick(arg_15_0)
		end
	}, arg_12_2)
end

return MainCheckFlagShipChangedSequence
