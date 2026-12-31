local RoomTouchSystem = class("RoomTouchSystem", import("view.dorm3d.Core.BaseSystem"))
local RoomTouchTriggerRunner = import("view.dorm3d.System.RoomTouch.RoomTouchTriggerRunner")

RoomTouchSystem.ENTER_TOUCH_MODE = "RoomTouchSystem.ENTER_TOUCH_MODE"
RoomTouchSystem.EXIT_TOUCH_MODE = "RoomTouchSystem.EXIT_TOUCH_MODE"
RoomTouchSystem.EXIT_HEARTBEAT_MODE = "RoomTouchSystem.EXIT_HEARTBEAT_MODE"
RoomTouchSystem.ON_TOUCH_CHARACTER_DOWN = "RoomTouchSystem.ON_TOUCH_CHARACTER_DOWN"
RoomTouchSystem.ON_TOUCH_CHARACTER_UP = "RoomTouchSystem.ON_TOUCH_CHARACTER_UP"
RoomTouchSystem.ON_TOUCH_SCENE_ITEM_DOWN = "RoomTouchSystem.ON_TOUCH_SCENE_ITEM_DOWN"
RoomTouchSystem.ON_TOUCH_SCENE_ITEM_UP = "RoomTouchSystem.ON_TOUCH_SCENE_ITEM_UP"
RoomTouchSystem.CANCEL_TOUCH_PRESS = "RoomTouchSystem.CANCEL_TOUCH_PRESS"
RoomTouchSystem.SET_ACTIVE_IK_TOUCH_DATA = "RoomTouchSystem.SET_ACTIVE_IK_TOUCH_DATA"
RoomTouchSystem.UPDATE_TOUCH_PANEL = "RoomTouchSystem.UPDATE_TOUCH_PANEL"
RoomTouchSystem.UPDATE_TOUCH_COUNT = "RoomTouchSystem.UPDATE_TOUCH_COUNT"
RoomTouchSystem.UPDATE_TOUCH_LEVEL = "RoomTouchSystem.UPDATE_TOUCH_LEVEL"
RoomTouchSystem.UPDATE_TOUCH_DISPLAY = "RoomTouchSystem.UPDATE_TOUCH_DISPLAY"
RoomTouchSystem.SUSPEND_TOUCH_PANEL = "RoomTouchSystem.SUSPEND_TOUCH_PANEL"
RoomTouchSystem.RESUME_TOUCH_PANEL = "RoomTouchSystem.RESUME_TOUCH_PANEL"
RoomTouchSystem.SET_TOUCH_EXIT_CALL = "RoomTouchSystem.SET_TOUCH_EXIT_CALL"
RoomTouchSystem.TRIGGER_CLICK = RoomTouchTriggerRunner.TRIGGER_CLICK
RoomTouchSystem.TRIGGER_LONG_PRESS = RoomTouchTriggerRunner.TRIGGER_LONG_PRESS
RoomTouchSystem.MODE_STATE = {
	EXITING = "exiting",
	ENTERING = "entering",
	IDLE = "idle",
	ACTIVE = "active"
}

function RoomTouchSystem:OnInit()
	self.modeState = RoomTouchSystem.MODE_STATE.IDLE
	self.transitionSerial = 0
	self.touchTriggerRunner = RoomTouchTriggerRunner.New(self)
	self.activeIkTouchData = nil
	self.touchForceMove = nil
end

function RoomTouchSystem:RegisterEvents()
	self:Bind(RoomTouchSystem.ENTER_TOUCH_MODE, function(arg_3_0, arg_3_1)
		self:EnterTouchMode(arg_3_1)
	end)
	self:Bind(RoomTouchSystem.EXIT_TOUCH_MODE, function()
		self:ExitTouchMode()
	end)
	self:Bind(RoomTouchSystem.EXIT_HEARTBEAT_MODE, function()
		self:ExitHeartbeatMode()
	end)
	self:Bind(RoomTouchSystem.ON_TOUCH_CHARACTER_DOWN, function(arg_6_0, arg_6_1, arg_6_2)
		self.touchTriggerRunner:OnTouchPressDown("body", arg_6_1, arg_6_2)
	end)
	self:Bind(RoomTouchSystem.ON_TOUCH_CHARACTER_UP, function(arg_7_0, arg_7_1)
		self.touchTriggerRunner:OnTouchPressUp("body", arg_7_1)
	end)
	self:Bind(RoomTouchSystem.ON_TOUCH_SCENE_ITEM_DOWN, function(arg_8_0, arg_8_1, arg_8_2)
		self.touchTriggerRunner:OnTouchPressDown("scene_item", arg_8_1, arg_8_2)
	end)
	self:Bind(RoomTouchSystem.ON_TOUCH_SCENE_ITEM_UP, function(arg_9_0, arg_9_1)
		self.touchTriggerRunner:OnTouchPressUp("scene_item", arg_9_1)
	end)
	self:Bind(RoomTouchSystem.CANCEL_TOUCH_PRESS, function()
		self.touchTriggerRunner:CancelAllTouchPress()
	end)
	self:Bind(RoomTouchSystem.SET_ACTIVE_IK_TOUCH_DATA, function(arg_11_0, arg_11_1, arg_11_2)
		self:SetActiveIKTouchData(arg_11_1, arg_11_2)
	end)
	self:Bind(RoomIKSystem.ON_IK_STATUS_CHANGED, function(arg_12_0, arg_12_1, arg_12_2)
		if not self:IsTouchModeActive() then
			return
		end

		self:DoTouch(arg_12_1, arg_12_2)
	end)
	self:Bind(RoomIKSystem.ON_IK_LAYER_ACTION, function(arg_13_0, arg_13_1, arg_13_2, arg_13_3, arg_13_4)
		self:TouchModeAction(arg_13_1, arg_13_2, unpack(arg_13_3))(arg_13_4)
	end)
	self:Bind(RoomTouchSystem.SUSPEND_TOUCH_PANEL, function(arg_14_0, arg_14_1)
		if self.inTouchGame then
			self:Emit(RoomTouchSystem.UPDATE_TOUCH_PANEL, false)
			existCall(arg_14_1)
		end
	end)
	self:Bind(RoomTouchSystem.RESUME_TOUCH_PANEL, function()
		self:Emit(RoomTouchSystem.UPDATE_TOUCH_PANEL, self.inTouchGame)
	end)
	self:Bind(RoomTouchSystem.SET_TOUCH_EXIT_CALL, function(arg_16_0, arg_16_1)
		self.touchExitCall = arg_16_1
	end)
end

function RoomTouchSystem:OnDispose()
	self.transitionSerial = self.transitionSerial + 1

	self.touchTriggerRunner:CancelAllTouchPress()

	self.modeState = RoomTouchSystem.MODE_STATE.IDLE
	self.activeIkTouchData = nil
	self.touchForceMove = nil

	if self.downTimer then
		self.downTimer:Stop()

		self.downTimer = nil
	end

	if self.sliderLT and LeanTween.isTweening(self.sliderLT) then
		LeanTween.cancel(self.sliderLT)

		self.sliderLT = nil
	end
end

function RoomTouchSystem:SetActiveIKTouchData(arg_18_1, arg_18_2)
	if arg_18_1 then
		self.touchTriggerRunner:ValidateTouchConfigs(arg_18_1, arg_18_2)
	end

	self.activeIkTouchData = arg_18_1
	self.touchForceMove = arg_18_1 and {} or nil
end

function RoomTouchSystem:GetActiveIKTouchData()
	return self.activeIkTouchData
end

function RoomTouchSystem:IsTouchModeActive()
	return self.modeState == RoomTouchSystem.MODE_STATE.ACTIVE
end

function RoomTouchSystem:BeginTouchTransition(arg_21_1)
	self.transitionSerial = self.transitionSerial + 1
	self.modeState = arg_21_1

	return self.transitionSerial
end

function RoomTouchSystem:IsTouchTransitionActive(arg_22_1, arg_22_2)
	return self.transitionSerial == arg_22_1 and self.modeState == arg_22_2
end

function RoomTouchSystem:OnUpdate()
	self.touchTriggerRunner:Update()
end

function RoomTouchSystem:EnterTouchMode(arg_24_1)
	local var_24_0 = self:GetCurrentLadyEnv()

	if self.modeState ~= RoomTouchSystem.MODE_STATE.IDLE then
		return
	end

	local var_24_1 = self:GetApartment():GetConfigID()

	arg_24_1 = arg_24_1 or self:GetRoom():getApartmentZoneConfig(self:GetLadyBaseZone(var_24_1), "touch_id", var_24_1)
	self.touchConfig = pg.dorm3d_touch_data[arg_24_1]

	assert(self.touchConfig, "Missing dorm3d_touch_data config: " .. tostring(arg_24_1))

	local var_24_2 = self:BeginTouchTransition(RoomTouchSystem.MODE_STATE.ENTERING)

	self.inTouchGame = self.touchConfig.heartbeat_enable > 0

	self:Emit(RoomTouchSystem.UPDATE_TOUCH_PANEL, self.inTouchGame)

	if self.inTouchGame then
		self.touchCount = 0
		self.touchLevel = 1
		self.lastCount = 0
		self.topCount = 0

		self:Emit(RoomTouchSystem.UPDATE_TOUCH_DISPLAY, self.touchLevel, self.touchCount)

		self.downTimer = Timer.New(function()
			if not self:IsTouchModeActive() then
				return
			end

			self:UpdateTouchCount((self.touchLevel > 1 or nil) and pg.dorm3d_set.reduce_heartbeat.key_value_int)
		end, 1, -1)

		self.downTimer:Start()
	end

	local var_24_3 = {}

	table.insert(var_24_3, function(arg_26_0)
		if not self:IsTouchTransitionActive(var_24_2, RoomTouchSystem.MODE_STATE.ENTERING) then
			return
		end

		self:Emit(Dorm3dRoomTemplateScene.EXTRA_SET_BLACKBOARD_VALUE, var_24_0, "inTouching", true)
		self:Emit(Dorm3dRoomTemplateScene.SHOW_BLOCK)
		self:Emit(Dorm3dRoomScene.EXTRA_SET_UI, arg_26_0, "blank")
	end)
	table.insert(var_24_3, function(arg_27_0)
		if not self:IsTouchTransitionActive(var_24_2, RoomTouchSystem.MODE_STATE.ENTERING) then
			return
		end

		self:Emit(RoomIKSystem.ENTER_IK, self.touchConfig.ik_status[1], arg_27_0)
	end)
	table.insert(var_24_3, function(arg_28_0)
		if not self:IsTouchTransitionActive(var_24_2, RoomTouchSystem.MODE_STATE.ENTERING) then
			return
		end

		existCall(arg_28_0)
	end)
	seriesAsync(var_24_3, function()
		if not self:IsTouchTransitionActive(var_24_2, RoomTouchSystem.MODE_STATE.ENTERING) then
			return
		end

		self.modeState = RoomTouchSystem.MODE_STATE.ACTIVE

		Shader.SetGlobalFloat("_ScreenClipOff", 0)
		self:Emit(Dorm3dRoomTemplateScene.HIDE_BLOCK)
	end)
end

function RoomTouchSystem:ExitTouchMode()
	local var_30_0 = self:GetCurrentLadyEnv()

	if self.modeState ~= RoomTouchSystem.MODE_STATE.ACTIVE then
		return
	end

	local var_30_1 = self:BeginTouchTransition(RoomTouchSystem.MODE_STATE.EXITING)
	local var_30_2 = {}

	self.touchTriggerRunner:CancelAllTouchPress()
	table.insert(var_30_2, function(arg_31_0)
		if not self:IsTouchTransitionActive(var_30_1, RoomTouchSystem.MODE_STATE.EXITING) then
			return
		end

		self:Emit(AimIKSystem.ON_EXIT_TOUCH_MODE, arg_31_0)
	end)

	if self.inTouchGame then
		table.insert(var_30_2, function(arg_32_0)
			if not self:IsTouchTransitionActive(var_30_1, RoomTouchSystem.MODE_STATE.EXITING) then
				return
			end

			self:Emit(Dorm3dRoomTemplateScene.SHOW_BLOCK)
			self:Emit(RoomTouchSystem.UPDATE_TOUCH_PANEL, false, true, arg_32_0)
		end)
		table.insert(var_30_2, function(arg_33_0)
			if not self:IsTouchTransitionActive(var_30_1, RoomTouchSystem.MODE_STATE.EXITING) then
				return
			end

			local var_33_0 = 0

			for iter_33_0, iter_33_1 in ipairs(self.touchConfig.heartbeat_favor) do
				if iter_33_1[1] > self.topCount then
					break
				else
					var_33_0 = iter_33_1[2]
				end
			end

			if var_33_0 > 0 then
				self:Emit(Dorm3dRoomMediator.TRIGGER_FAVOR, self:GetApartment().configId, var_33_0)
			end

			self.touchCount = nil
			self.touchLevel = nil
			self.topCount = nil

			if self.downTimer then
				self.downTimer:Stop()

				self.downTimer = nil
			end

			self.inTouchGame = false

			Shader.SetGlobalFloat("_ScreenClipOff", 1)
			arg_33_0()
		end)
	else
		table.insert(var_30_2, function(arg_34_0)
			if not self:IsTouchTransitionActive(var_30_1, RoomTouchSystem.MODE_STATE.EXITING) then
				return
			end

			self:Emit(Dorm3dRoomTemplateScene.SHOW_BLOCK)

			if self.touchConfig.default_favor > 0 then
				self:Emit(Dorm3dRoomMediator.TRIGGER_FAVOR, self:GetApartment().configId, self.touchConfig.default_favor)
			end

			Shader.SetGlobalFloat("_ScreenClipOff", 1)
			arg_34_0()
		end)
	end

	table.insert(var_30_2, function(arg_35_0)
		if not self:IsTouchTransitionActive(var_30_1, RoomTouchSystem.MODE_STATE.EXITING) then
			return
		end

		local var_35_0 = {}

		var_35_0.character_position = self:GetLadyBaseZone(self:GetApartment():GetConfigID())
		var_35_0.character_action = self.touchConfig.finish_action

		self:Emit(Dorm3dStockingMgr.ON_EXIT_TOUCH_MODE)
		self:Emit(RoomIKSystem.EXIT_IK_WITH_RETURN, var_35_0, arg_35_0)
	end)
	table.insert(var_30_2, function(arg_36_0)
		if not self:IsTouchTransitionActive(var_30_1, RoomTouchSystem.MODE_STATE.EXITING) then
			return
		end

		self:Emit(RoomIKSystem.SET_IK_SPECIAL_CALL, nil)
		self:Emit(Dorm3dRoomScene.EXTRA_SET_UI, arg_36_0, "back")
	end)
	seriesAsync(var_30_2, function()
		if not self:IsTouchTransitionActive(var_30_1, RoomTouchSystem.MODE_STATE.EXITING) then
			return
		end

		self:Emit(Dorm3dRoomTemplateScene.EXTRA_SET_BLACKBOARD_VALUE, var_30_0, "inTouching", false)
		self:Emit(Dorm3dRoomTemplateScene.HIDE_BLOCK)

		self.touchConfig = nil
		self.touchExitCall = nil
		self.modeState = RoomTouchSystem.MODE_STATE.IDLE

		existCall(self.touchExitCall)
	end)
end

function RoomTouchSystem:TouchModeAction(arg_38_1, arg_38_2, arg_38_3, ...)
	return switch(arg_38_3, {
		function(arg_39_0, arg_39_1)
			return function(arg_40_0)
				seriesAsync({
					function(arg_41_0)
						if not arg_39_1 or arg_39_1 == "" then
							return arg_41_0()
						end

						self:Emit(Dorm3dRoomTemplateScene.EXTRA_PLAY_SINGLE_ACTION, arg_38_1, arg_39_1, arg_41_0)
					end,
					function(arg_42_0)
						self:Emit(RoomIKSystem.REPLACE_IK_STATUS, arg_39_0, arg_42_0)
					end,
					arg_40_0
				})
			end
		end,
		function()
			return function()
				local var_44_0 = {}

				self:Emit(RoomIKSystem.CONSUME_IK_SPECIAL_CALL, var_44_0)

				if var_44_0.consumed then
					return
				end

				self:ExitTouchMode()
			end
		end,
		function(arg_45_0, arg_45_1)
			return function(arg_46_0)
				self:Emit(Dorm3dRoomTemplateScene.EXTRA_PLAY_SINGLE_ACTION, arg_38_1, arg_45_1, arg_46_0)
			end
		end,
		function(arg_47_0, arg_47_1, arg_47_2)
			return function(arg_48_0)
				seriesAsync({
					function(arg_49_0)
						self:Emit(Dorm3dRoomScene.EXTRA_DO_TALK, arg_47_1, arg_49_0)
					end,
					function(arg_50_0)
						if not arg_47_2 or arg_47_2 == 0 then
							return arg_50_0()
						end

						self:Emit(RoomIKSystem.REPLACE_IK_STATUS, arg_47_2, arg_50_0)
					end,
					arg_48_0
				})
			end
		end,
		function(arg_51_0, arg_51_1, arg_51_2, arg_51_3)
			return function(arg_52_0)
				self:Emit(Dorm3dRoomTemplateScene.EXTRA_PLAY_SCENE_ITEM_ANIM, arg_51_2, arg_51_3)
				self:Emit(Dorm3dRoomTemplateScene.EXTRA_PLAY_SINGLE_ACTION, arg_38_1, arg_51_1, arg_52_0)
			end
		end,
		function(arg_53_0)
			return function(arg_54_0)
				if #pg.dorm3d_ik_touch[arg_38_2].scene_item == 0 then
					return
				end

				local var_54_0 = self:GetSceneItem(pg.dorm3d_ik_touch[arg_38_2].scene_item)

				if not var_54_0 then
					warning(string.format("dorm3d_ik_touch:%d without scene_item:%s", arg_38_2, pg.dorm3d_ik_touch[arg_38_2].scene_item))

					return
				end

				local var_54_1 = var_54_0:Find(arg_53_0)

				if not IsNil(var_54_1) then
					setActive(var_54_1, false)
					setActive(var_54_1, true)
				end

				arg_54_0()
			end
		end,
		function(arg_55_0)
			assert(pg.dorm3d_ik_touch_move[arg_55_0], "Missing dorm3d_ik_touch_move config: " .. tostring(arg_55_0))

			local var_55_0 = pg.dorm3d_ik_touch_move[arg_55_0].target_ik
			local var_55_1 = pg.dorm3d_ik_touch_move[arg_55_0].move_time
			local var_55_2 = pg.dorm3d_ik_touch_move[arg_55_0].ik_point
			local var_55_3 = pg.dorm3d_ik_touch_move[arg_55_0].touch_step
			local var_55_4 = self.touchForceMove

			assert(self.touchForceMove, "Missing touch force move runtime")

			self.touchForceMove[pg.dorm3d_ik_touch_move[arg_55_0].target_ik] = self.touchForceMove[pg.dorm3d_ik_touch_move[arg_55_0].target_ik] or {}
			self.touchForceMove[pg.dorm3d_ik_touch_move[arg_55_0].target_ik].count = self.touchForceMove[pg.dorm3d_ik_touch_move[arg_55_0].target_ik].count or 0

			return function(arg_56_0)
				seriesAsync({
					function(arg_57_0)
						if var_55_4[var_55_0].count >= #var_55_3 then
							return arg_57_0()
						end

						var_55_4[var_55_0].count = var_55_4[var_55_0].count + 1

						self:Emit(RoomIKSystem.PLAY_TOUCH_IK_MOVE, var_55_0, var_55_2, var_55_3[var_55_4[var_55_0].count + 1], var_55_1, function()
							var_55_4[var_55_0].count = 0

							arg_57_0()
						end)
					end,
					arg_56_0
				})
			end
		end,
		function(arg_59_0)
			return function(arg_60_0)
				self:Emit(Dorm3dStockingMgr.SET_STOCKING_STATUS, arg_59_0)
			end
		end,
		function(arg_61_0, arg_61_1)
			return function()
				self:Emit(RoomIKSystem.SET_IK_SWITCH_SKIN_ID, self:GetApartment():GetCurSkinId())
				arg_38_1:SwitchCharacterSkin(self:GetApartment():GetConfigID(), arg_61_0)
				self:Emit(RoomIKSystem.REPLACE_IK_STATUS, arg_61_1)
			end
		end,
		function(arg_63_0)
			return function()
				self:Emit(AimIKSystem.ENTER_TOUCH_AIMIK_STATUS, arg_63_0)
			end
		end
	}, function()
		return function()
			return
		end
	end, ...)
end

function RoomTouchSystem:TriggerTouchInfo(arg_67_1)
	local var_67_0 = self:GetCurrentLadyEnv()
	local var_67_1, var_67_2, var_67_3 = unpack(arg_67_1)
	local var_67_4 = self.touchTriggerRunner:AssertTouchConfig(var_67_1)

	if #var_67_4.action_emote > 0 then
		self:Emit(Dorm3dRoomTemplateScene.EXTRA_PLAY_FACE_ANIM, var_67_0, var_67_4.action_emote)
	end

	if type(var_67_4.vibrate) == "table" and VibrateMgr.Instance:IsSupport() then
		local var_67_5 = {}
		local var_67_6 = {}
		local var_67_7 = {}

		underscore.each(var_67_4.vibrate, function(arg_68_0)
			local var_68_0 = arg_68_0[1]

			if PLATFORM == PLATFORM_IPHONEPLAYER then
				var_68_0 = var_68_0 / 1000
			end

			table.insert(var_67_5, var_68_0)
			table.insert(var_67_6, arg_68_0[2])
			table.insert(var_67_7, 1)
		end)

		if PLATFORM == PLATFORM_ANDROID then
			VibrateMgr.Instance:VibrateWaveform(var_67_5, var_67_6)
		elseif PLATFORM == PLATFORM_IPHONEPLAYER then
			VibrateMgr.Instance:VibrateWaveform(var_67_5, var_67_6, var_67_7)
		end
	end

	self:Emit(RoomIKSystem.SET_IK_BLOCK, true)
	self:TouchModeAction(var_67_0, var_67_1, unpack(var_67_3))(function()
		self:Emit(RoomIKSystem.RESET_IK_TIP_TIMER)
		self:Emit(RoomIKSystem.SET_IK_BLOCK, nil)
	end)
end

function RoomTouchSystem:UpdateTouchCount(arg_70_1)
	if not self:IsTouchModeActive() then
		return
	end

	local var_70_0

	if self.touchLevel > 1 then
		arg_70_1 = math.min(0, arg_70_1)
		var_70_0 = self.touchLevel > 1 and 200 or 100
	end

	self.touchCount = math.clamp(self.touchCount + arg_70_1, self.touchLevel > 1 and 100 or 0, var_70_0)

	local var_70_1

	if self.touchLevel == 1 and self.touchCount >= 100 then
		var_70_1 = 2
	elseif self.touchLevel > 1 and self.touchCount <= 100 then
		var_70_1 = 1
	end

	if var_70_1 and var_70_1 ~= self.touchLevel then
		local var_70_2 = {}

		self:Emit(RoomIKSystem.GET_IK_BLOCK, var_70_2)

		if var_70_2.blockIK then
			self:Emit(RoomTouchSystem.UPDATE_TOUCH_COUNT, self.touchCount)

			self.topCount = math.max(self.topCount, self.touchCount)

			return
		end

		self.touchLevel = var_70_1

		local var_70_3 = self.touchConfig.ik_status[var_70_1]

		if self.touchConfig.ik_status[var_70_1] then
			if var_70_1 > 1 then
				self.touchCount = 200
			elseif var_70_1 == 1 then
				self.touchCount = 0
			end

			local var_70_4 = self:GetCurrentLadyEnv()

			seriesAsync({
				function(arg_71_0)
					self:Emit(Dorm3dRoomTemplateScene.EXTRA_SHOW_BLACK_SCREEN, true, arg_71_0)
				end,
				function(arg_72_0)
					self:Emit(RoomIKSystem.REPLACE_IK_STATUS, var_70_3, arg_72_0)

					if var_70_1 > 1 and self.touchConfig.heartbeat_enter_anim ~= "" then
						self:Emit(Dorm3dRoomTemplateScene.EXTRA_SWITCH_ANIM, var_70_4, self.touchConfig.heartbeat_enter_anim)
					end
				end,
				function(arg_73_0)
					self:Emit(Dorm3dRoomTemplateScene.EXTRA_SHOW_BLACK_SCREEN, false, arg_73_0)
				end
			})
		end

		self:Emit(RoomTouchSystem.UPDATE_TOUCH_DISPLAY, self.touchLevel, self.touchCount)
	else
		self:Emit(RoomTouchSystem.UPDATE_TOUCH_COUNT, self.touchCount)
	end

	self.topCount = math.max(self.topCount, self.touchCount)
end

function RoomTouchSystem:ExitHeartbeatMode()
	if not self.touchLevel or self.touchLevel == 1 then
		return
	end

	self.touchCount = 0

	self:UpdateTouchCount(0)
end

function RoomTouchSystem:DoTouch(arg_75_1, arg_75_2)
	if self.inTouchGame then
		switch(arg_75_2, {
			function()
				self:UpdateTouchCount(pg.dorm3d_set.rapport_heartbeat.key_value_int)
			end,
			function()
				self:UpdateTouchCount(pg.dorm3d_set.rapport_heartbeat.key_value_int)
			end,
			function()
				self:UpdateTouchCount(pg.dorm3d_set.rapport_heartbeat.key_value_int)
			end,
			function()
				self:UpdateTouchCount(pg.dorm3d_set.rapport_heartbeat_trriger.key_value_int)
			end
		})
	end
end

return RoomTouchSystem
