local Live2DPainting = class("Live2DPainting")

Live2DPainting.STATE_LOADING = 0
Live2DPainting.STATE_INITED = 1
Live2DPainting.STATE_DISPOSE = 2

local var_0_1 = {
	"button",
	"vocal",
	"interaction",
	"bgm",
	"bgmsingle",
	"bgmvolume"
}
local var_0_2 = {
	button = {
		sheet_name = "se-SkinButton"
	},
	vocal = {
		cv_voice = true,
		sheet_name = ""
	},
	interaction = {
		sheet_name = "se-SkinInteractive"
	},
	bgm = {
		loop = true,
		bgm = true,
		sheet_name = "se-skin"
	},
	bgmsingle = {
		loop = false,
		bgm = true,
		sheet_name = "se-skin"
	},
	bgmvolume = {
		change_volume = true,
		sheet_name = ""
	}
}

Live2DPainting.COMMON_XIAQI_RESULT = "xiaqi_result"

local var_0_3
local var_0_4 = 5
local var_0_5 = 3
local var_0_6 = 0.3

Live2DPainting.DRAG_TIME_ACTION = 1
Live2DPainting.DRAG_CLICK_ACTION = 2
Live2DPainting.DRAG_DOWN_ACTION = 3
Live2DPainting.DRAG_RELATION_XY = 4
Live2DPainting.DRAG_RELATION_IDLE = 5
Live2DPainting.DRAG_CLICK_MANY = 6
Live2DPainting.DRAG_LISTENER_EVENT = 7
Live2DPainting.DRAG_DOWN_TOUCH = 8
Live2DPainting.DRAG_CLICK_PARAMETER = 9
Live2DPainting.DRAG_ANIMATION_PLAY = 10
Live2DPainting.DRAG_CLICK_RANGE = 11
Live2DPainting.DRAG_EXTEND_ACTION_RULE = 12
Live2DPainting.DRAG_WITH_PARAMETER_MOVE = 13
Live2DPainting.DRAG_MOVE_DOWN_UP = 14
Live2DPainting.DRAG_GAME_XIAQI = 15
Live2DPainting.DRAG_GAME_XIAQI_RESULT = 16
Live2DPainting.ON_ACTION_PLAY = 1
Live2DPainting.ON_ACTION_DRAG_CLICK = 2
Live2DPainting.ON_ACTION_CHANGE_IDLE = 3
Live2DPainting.ON_ACTION_PARAMETER = 4
Live2DPainting.ON_ACTION_DOWN = 5
Live2DPainting.ON_ACTION_XY_TRIGGER = 6
Live2DPainting.ON_ACTION_DRAG_TRIGGER = 7
Live2DPainting.NOTICE_ACTION_LIST = {
	Live2DPainting.ON_ACTION_PLAY,
	Live2DPainting.ON_ACTION_DRAG_CLICK,
	Live2DPainting.ON_ACTION_CHANGE_IDLE,
	Live2DPainting.ON_ACTION_PARAMETER,
	Live2DPainting.ON_ACTION_DOWN,
	Live2DPainting.ON_ACTION_XY_TRIGGER,
	Live2DPainting.ON_ACTION_DRAG_TRIGGER
}
Live2DPainting.EVENT_ACTION_APPLY = "event action apply"
Live2DPainting.EVENT_ACTION_ABLE = "event action able"
Live2DPainting.EVENT_ADD_PARAMETER_COM = "event add parameter com "
Live2DPainting.EVENT_REMOVE_PARAMETER_COM = "event remove parameter com "
Live2DPainting.EVENT_CHANGE_IDLE_INDEX = "event change idle index"
Live2DPainting.EVENT_GET_PARAMETER = "event get parameter num"
Live2DPainting.EVENT_GET_WORLD_POSITION = "event get world position"
Live2DPainting.EVENT_GET_DRAG_PARAMETER = "event get drag parameter"
Live2DPainting.EVENT_GAME_XIAQI = "event game xiaqi"
Live2DPainting.relation_type_drag_x = 101
Live2DPainting.relation_type_drag_y = 102
Live2DPainting.relation_type_action_index = 103
Live2DPainting.relation_type_idle = 104

local var_0_8 = {
	CubismParameterBlendMode.Override,
	CubismParameterBlendMode.Additive,
	CubismParameterBlendMode.Multiply
}

function Live2DPainting:GenerateData()
	local var_1_0 = {
		SetData = function(self, arg_2_1)
			self.ship = arg_2_1.ship
			self.parent = arg_2_1.parent

			local var_2_0 = arg_2_1.offset
			local var_2_1 = self:GetShipSkinConfig().live2d_offset
			local var_2_2 = arg_2_1.offset and #var_2_0 >= 4 and Vector3(var_2_0[4], var_2_0[4], var_2_0[4]) or var_2_1 and #var_2_1 >= 4 and Vector3(var_2_1[4], var_2_1[4], var_2_1[4]) or Vector3(52, 52, 52)
			local var_2_3 = var_2_0 and #var_2_0 >= 3 and (var_2_0[1] and var_2_0[2] and var_2_0[3] and {
				var_2_0[1],
				var_2_0[2],
				var_2_0[3]
			} or self:GetShipSkinConfig().live2d_offset) or self:GetShipSkinConfig().live2d_offset
			local var_2_4 = arg_2_1.position and arg_2_1.position or Vector3(0, 0, 0)

			self.scale = var_2_2
			self.gyro = self:GetShipSkinConfig().gyro or 0
			self.shipL2dId = self:GetShipSkinConfig().ship_l2d_id
			self.skinId = self:GetShipSkinConfig().id
			self.shopPreView = arg_2_1.shopPreView or false
			self.spineUseLive2d = false

			if self.skinId then
				self.spineUseLive2d = pg.ship_skin_template[self.skinId].spine_use_live2d == 1
			end

			self.position = var_2_4 + BuildVector3(var_2_3)
			self.l2dDragRate = self:GetShipSkinConfig().l2d_drag_rate
			self.loadPrefs = arg_2_1.loadPrefs
		end,
		GetShipName = function(self)
			return self.ship:getPainting()
		end,
		GetShipSkinConfig = function(self)
			return self.ship:GetSkinConfig()
		end,
		isEmpty = function(self)
			return self.ship == nil
		end,
		Clear = function(arg_6_0)
			arg_6_0.ship = nil
			arg_6_0.parent = nil
			arg_6_0.scale = nil
			arg_6_0.position = nil
		end
	}

	var_1_0:SetData(self)

	return var_1_0
end

local function var_0_9(arg_7_0)
	local var_7_0 = arg_7_0.live2dData:GetShipSkinConfig()

	if var_7_0.lip_sync_gain and var_7_0.lip_sync_gain ~= 0 then
		arg_7_0._go:GetComponent("CubismCriSrcMouthInput").Gain = var_7_0.lip_sync_gain
	end

	if var_7_0.lip_smoothing and var_7_0.lip_smoothing ~= 0 then
		arg_7_0._go:GetComponent("CubismCriSrcMouthInput").Smoothing = var_7_0.lip_smoothing
	end
end

local function var_0_10(arg_8_0)
	if not arg_8_0._mouthCtrl or IsNil(arg_8_0._mouthCtrl) or not arg_8_0._mouthCtrl.enabled then
		return
	end

	if not arg_8_0._mouthDestinations then
		local var_8_0 = arg_8_0._mouthDestinationsProp:Get(arg_8_0._mouthCtrl, null)

		if not var_8_0 then
			return
		end

		arg_8_0._mouthDestinations = var_8_0:ToTable()
	end

	local var_8_1 = arg_8_0._mouthOpeningLateField:Get(arg_8_0._mouthCtrl)

	if not var_8_1 or var_8_1 <= 0 then
		var_8_1 = arg_8_0._mouthOpeningField:Get(arg_8_0._mouthCtrl) or 0
	end

	if var_8_1 > 0 then
		arg_8_0._mouthOverriding = true
	elseif arg_8_0._mouthOverriding then
		arg_8_0._mouthOverriding = false
	else
		return
	end

	for iter_8_0, iter_8_1 in ipairs(arg_8_0._mouthDestinations) do
		iter_8_1.Value = var_8_1
	end
end

local function var_0_11(arg_9_0)
	local var_9_0 = arg_9_0._go:GetComponent("CubismMouthController")

	if not var_9_0 then
		return
	end

	local var_9_1 = bit.bor(System.Reflection.BindingFlags.Instance, System.Reflection.BindingFlags.Public, System.Reflection.BindingFlags.NonPublic)
	local var_9_2 = var_9_0:GetType()
	local var_9_3 = tolua.getfield(var_9_2, "BlendMode", var_9_1)

	var_9_3:Destroy()

	if tostring((var_9_3:Get(var_9_0))) ~= tostring(CubismParameterBlendMode.Override) then
		return
	end

	arg_9_0._mouthCtrl = var_9_0
	arg_9_0._mouthOpeningField = tolua.getfield(var_9_2, "MouthOpening", var_9_1)
	arg_9_0._mouthOpeningLateField = tolua.getfield(var_9_2, "MouthOpeningLate", var_9_1)
	arg_9_0._mouthDestinationsProp = tolua.getproperty(var_9_2, "Destinations", var_9_1)
	arg_9_0._mouthDestinations = nil
	arg_9_0._mouthOverriding = false
	arg_9_0._mouthLateHandle = LateUpdateBeat:CreateListener(var_0_10, arg_9_0)

	LateUpdateBeat:AddListener(arg_9_0._mouthLateHandle)
end

local function var_0_12(arg_10_0)
	if arg_10_0._mouthLateHandle then
		LateUpdateBeat:RemoveListener(arg_10_0._mouthLateHandle)

		arg_10_0._mouthLateHandle = nil
	end

	if arg_10_0._mouthOpeningField then
		arg_10_0._mouthOpeningField:Destroy()

		arg_10_0._mouthOpeningField = nil
	end

	if arg_10_0._mouthOpeningLateField then
		arg_10_0._mouthOpeningLateField:Destroy()

		arg_10_0._mouthOpeningLateField = nil
	end

	if arg_10_0._mouthDestinationsProp then
		arg_10_0._mouthDestinationsProp:Destroy()

		arg_10_0._mouthDestinationsProp = nil
	end

	arg_10_0._mouthCtrl = nil
	arg_10_0._mouthDestinations = nil
end

local function var_0_13(arg_11_0)
	local var_11_0 = arg_11_0.live2dData:GetShipSkinConfig().l2d_para_range

	if var_11_0 ~= nil and type(var_11_0) == "table" then
		for iter_11_0, iter_11_1 in pairs(var_11_0) do
			arg_11_0.liveCom:SetParaRange(iter_11_0, iter_11_1)
		end
	end
end

local function var_0_14(arg_12_0)
	return not arg_12_0._readlyToStop
end

local function var_0_15(arg_13_0, arg_13_1)
	if not arg_13_1 or arg_13_1 == "" then
		return false
	end

	if arg_13_1 == "idle" then
		return true
	end

	if (arg_13_1 == "change_in" or arg_13_1 == "change_out") and arg_13_0.idleIndex ~= 0 then
		return false
	end

	if arg_13_0.drags then
		for iter_13_0, iter_13_1 in ipairs(arg_13_0.drags) do
			if iter_13_1:getExtendAction() then
				local var_13_0, var_13_1 = iter_13_1:checkActionInExtendFlag(arg_13_1)

				if var_13_0 then
					return false
				elseif var_13_1 then
					return true
				end
			end
		end
	end

	if arg_13_0.enablePlayActions and #arg_13_0.enablePlayActions > 0 and not table.contains(arg_13_0.enablePlayActions, arg_13_1) then
		print(tostring(arg_13_1) .. "不在白名单中,不播放该动作")

		return false
	end

	if arg_13_0.ignorePlayActions and #arg_13_0.ignorePlayActions > 0 and table.contains(arg_13_0.ignorePlayActions, arg_13_1) then
		print(tostring(arg_13_1) .. "在黑名单中，不播放该动作")

		return false
	end

	if not var_0_14(arg_13_0) then
		return false
	end

	return true
end

local function var_0_16(arg_14_0, arg_14_1, arg_14_2)
	if not var_0_15(arg_14_0, arg_14_1) then
		return false
	end

	if arg_14_0.updateAtom then
		arg_14_0:AtomSouceFresh()
	end

	if arg_14_0.animationClipNames then
		local var_14_0 = arg_14_0:checkActionExist(arg_14_1)

		if (not var_14_0 or var_14_0 == false) and string.find(arg_14_1, "main_") then
			arg_14_1 = "main_3"
		end
	end

	if not arg_14_0.isPlaying or arg_14_2 then
		local var_14_1 = var_0_3.action2Id[arg_14_1]

		if var_0_3.action2Id[arg_14_1] then
			arg_14_0.playActionName = arg_14_1

			if HXSet.isHx() and arg_14_0:checkActionExist(arg_14_1 .. "_hx") then
				var_14_1 = var_14_1 + 1000
			elseif HXSet.isHx() and arg_14_0._shopPreView and arg_14_0:checkActionExist(arg_14_1 .. "_shophx") then
				var_14_1 = var_14_1 + 2000
			end

			arg_14_0.liveCom:SetAction(var_14_1)

			if arg_14_1 == "idle" then
				arg_14_0:live2dActionChange(false)
			else
				if arg_14_0._animator.speed ~= 1 then
					arg_14_0:resumeSpeed()
				end

				arg_14_0:live2dActionChange(true)
			end

			return true
		else
			print(tostring(arg_14_1) .. " action is not exist")
		end
	end

	return false
end

local function var_0_17(arg_15_0, arg_15_1)
	arg_15_0.liveCom:SetCenterPart("Drawables/TouchHead", Vector3.zero)

	arg_15_0.liveCom.DampingTime = 0.3
end

local function var_0_18(arg_16_0, arg_16_1, arg_16_2)
	if table.contains(Live2DPainting.NOTICE_ACTION_LIST, arg_16_1) then
		arg_16_0:onListenerHandle(arg_16_1, arg_16_2)
	end
end

local function var_0_19(arg_17_0, arg_17_1, arg_17_2)
	if arg_17_1 == Live2DPainting.EVENT_ACTION_APPLY then
		local var_17_0 = arg_17_2.id
		local var_17_1 = arg_17_2.action
		local var_17_2 = arg_17_2.callback
		local var_17_4 = arg_17_2.activeData
		local var_17_6 = arg_17_2.react
		local var_17_7 = arg_17_2.activeData.idle_focus
		local var_17_8

		if var_0_14(arg_17_0) then
			if var_17_6 ~= nil then
				arg_17_0:setReactPos(tobool(var_17_6))
			end

			if var_17_7 and var_17_7 == 1 and (not var_17_1 or var_17_1 == "") then
				var_17_1 = "idle"

				arg_17_0:changeIdleIndex((var_17_4.idle or nil) and (var_17_4.idle or 0))
			end

			var_17_8 = var_0_16(arg_17_0, var_17_1, arg_17_2.focus or false)

			if var_17_8 then
				print("id = " .. var_17_0 .. " 触发成功")
				arg_17_0:onListenerHandle(Live2DPainting.ON_ACTION_PLAY, {
					action = var_17_1
				})
				arg_17_0:applyActiveData(arg_17_2)
			elseif not arg_17_2.action or var_17_1 == "" then
				print("id = " .. var_17_0 .. " 空触发成功")
				arg_17_0:applyActiveData(arg_17_2)
			end

			if var_17_7 and var_17_7 == 1 then
				arg_17_0:live2dActionChange(false)
			elseif var_17_1 == "idle" then
				arg_17_0:live2dActionChange(false)
			end
		end

		if var_17_2 then
			arg_17_2.callback(var_17_8)
		end
	elseif arg_17_1 == Live2DPainting.EVENT_ACTION_ABLE then
		if arg_17_0.ableFlag ~= arg_17_2.ableFlag then
			arg_17_0.ableFlag = arg_17_2.ableFlag

			if arg_17_2.ableFlag then
				arg_17_0.tempEnable = arg_17_0.enablePlayActions

				arg_17_0:setEnableActions({
					"none action apply"
				})
			else
				arg_17_0:setEnableActions(arg_17_0.tempEnable or {})
			end
		end

		if arg_17_2.callback then
			arg_17_2.callback()
		end
	elseif arg_17_1 == Live2DPainting.EVENT_ADD_PARAMETER_COM then
		arg_17_0.liveCom:AddParameterValue(arg_17_2.com, arg_17_2.start, var_0_8[arg_17_2.mode])
	elseif arg_17_1 == Live2DPainting.EVENT_REMOVE_PARAMETER_COM then
		arg_17_0.liveCom:removeParameterValue(arg_17_2.com)
	elseif arg_17_1 == Live2DPainting.EVENT_CHANGE_IDLE_INDEX then
		arg_17_0:applyActiveData(arg_17_2)
	elseif arg_17_1 == Live2DPainting.EVENT_GET_PARAMETER then
		local var_17_11 = arg_17_0.liveCom:GetCubismParameter(arg_17_2.name)

		if arg_17_2.callback then
			arg_17_2.callback((var_17_11 or nil) and var_17_11.Value)
		end
	elseif arg_17_1 == Live2DPainting.EVENT_GET_WORLD_POSITION then
		if arg_17_2.callback then
			arg_17_2.callback((arg_17_0._tf:TransformPoint(Vector3(arg_17_2.pos[1], arg_17_2.pos[2], arg_17_2.pos[3]))))
		end
	elseif arg_17_1 == Live2DPainting.EVENT_GET_DRAG_PARAMETER then
		local var_17_12 = 0

		for iter_17_0, iter_17_1 in ipairs(arg_17_0.drags) do
			if iter_17_1.parameterName == arg_17_2.name then
				var_17_12 = iter_17_1.parameterValue
			end
		end

		if arg_17_2.callback then
			arg_17_2.callback(var_17_12)
		end
	elseif arg_17_1 == Live2DPainting.EVENT_GAME_XIAQI then
		if arg_17_0.xiaqiLimitTime and Time.realtimeSinceStartup - arg_17_0.xiaqiLimitTime <= 1 then
			return
		end

		arg_17_0.xiaqiLimitTime = Time.realtimeSinceStartup

		if Live2DExtend.CheckXiaQiFirst(arg_17_0) and arg_17_2.parameter_value == 0 and arg_17_2.callback then
			arg_17_2.callback({
				target = 1
			})
		end

		local var_17_13, var_17_14 = Live2DExtend.CheckXiaQiFinish(arg_17_0)

		if var_17_13 then
			onDelayTick(function()
				arg_17_0:setDragCommonData(Live2DPainting.COMMON_XIAQI_RESULT, var_17_14)
			end, 0.5)

			return
		end

		if Live2DExtend.CheckXiaQiLast(arg_17_0) then
			local var_17_15 = Live2DExtend.GetXiaQiLastDrag(arg_17_0)

			if var_17_15 then
				var_17_15:setTargetValueDelay(-1, 0.2)
			end
		end

		local var_17_16, var_17_17 = Live2DExtend.CheckXiaQiFinish(arg_17_0)

		if var_17_16 then
			onDelayTick(function()
				arg_17_0:setDragCommonData(Live2DPainting.COMMON_XIAQI_RESULT, var_17_17)
			end, 0.5)

			return
		end
	end
end

function Live2DPainting:setDragCommonData(arg_20_1, arg_20_2)
	self.dragCommonData[arg_20_1] = arg_20_2
end

local function var_0_20(arg_21_0, arg_21_1)
	if not arg_21_0._l2dCharEnable then
		return
	end

	if arg_21_0._readlyToStop and not arg_21_1 then
		return
	end

	arg_21_0._listenerParametersValue = {}

	if arg_21_0._listenerStepIndex and arg_21_0._listenerStepIndex == 0 then
		arg_21_0._listenerStepIndex = 3

		for iter_21_0, iter_21_1 in ipairs(arg_21_0._listenerParameters) do
			arg_21_0._listenerParametersValue[iter_21_1.name] = iter_21_1.Value
		end
	else
		arg_21_0._listenerStepIndex = arg_21_0._listenerStepIndex - 1
	end

	local var_21_0 = false
	local var_21_1 = arg_21_0._animator:GetCurrentAnimatorStateInfo(0)
	local var_21_2 = {
		reactPos = arg_21_0.liveCom.reactPos,
		normalTime = var_21_1.normalizedTime,
		stateInfo = var_21_1
	}

	for iter_21_2 = 1, #arg_21_0.drags do
		arg_21_0.drags[iter_21_2]:stepParameter(var_21_2)

		if (arg_21_0.drags[iter_21_2]:getParameToTargetFlag() or arg_21_0.drags[iter_21_2]:getActive()) and arg_21_0.drags[iter_21_2]:getIgnoreReact() then
			var_21_0 = true
		elseif arg_21_0.drags[iter_21_2]:getReactCondition() then
			var_21_0 = true
		end

		local var_21_3 = arg_21_0.drags[iter_21_2]:getParameter()

		if var_21_3 and arg_21_0.drags[iter_21_2]:getParameterUpdateFlag() then
			local var_21_4 = arg_21_0.drags[iter_21_2]:getParameterCom()

			if var_21_4 then
				arg_21_0.liveCom:ChangeParameterData(var_21_4, var_21_3)
			end
		end

		for iter_21_3, iter_21_4 in ipairs((arg_21_0.drags[iter_21_2]:getRelationParameterList())) do
			if iter_21_4.enable then
				arg_21_0.liveCom:ChangeParameterData(iter_21_4.com, iter_21_4.value)
			end
		end

		if arg_21_0.drags[iter_21_2].parameterName == "ParamBGM_loop" then
			pg.CriMgr.GetInstance():ChangePaintingBgmVolume((arg_21_0.drags[iter_21_2]:getParameterTarget()))
		end
	end

	if var_21_0 == arg_21_0.ignoreReact or not var_21_0 and (arg_21_0.mouseInputDown or arg_21_0.isPlaying) then
		-- block empty
	else
		arg_21_0:setReactPos(var_21_0)
	end
end

local function var_0_21(arg_22_0)
	local var_22_0 = {}

	for iter_22_0, iter_22_1 in ipairs((arg_22_0.cubismModelCom.Parameters:ToTable())) do
		if var_22_0[iter_22_1.name] == nil then
			var_22_0[iter_22_1.name] = iter_22_1
		end
	end

	return var_22_0
end

local function var_0_22(arg_23_0, arg_23_1, arg_23_2, arg_23_3, arg_23_4)
	if arg_23_1[arg_23_2] then
		arg_23_0.liveCom:AddParameterValue(arg_23_1[arg_23_2], arg_23_3, arg_23_4)
	end
end

local function var_0_23(arg_24_0)
	arg_24_0.drags = {}
	arg_24_0.dragParts = {}
	arg_24_0.dragCommonData = {}

	for iter_24_0 = 1, #var_0_3.assistantTouchParts do
		table.insert(arg_24_0.dragParts, var_0_3.assistantTouchParts[iter_24_0])
	end

	arg_24_0._l2dCharEnable = true
	arg_24_0._shopPreView = arg_24_0.live2dData.shopPreView
	arg_24_0._listenerParameters = {}
	arg_24_0._listenerStepIndex = 0

	local var_24_0 = var_0_21(arg_24_0)

	for iter_24_1, iter_24_2 in ipairs(arg_24_0.live2dData.shipL2dId) do
		if pg.ship_l2d[iter_24_2] and arg_24_0:getDragEnable(pg.ship_l2d[iter_24_2]) then
			local var_24_1 = Live2dDrag.New(pg.ship_l2d[iter_24_2], arg_24_0.live2dData, arg_24_0.dragCommonData)

			var_24_1:setParameterCom(var_24_0[pg.ship_l2d[iter_24_2].parameter])
			var_24_1:setEventCallback(function(arg_25_0, arg_25_1)
				var_0_19(arg_24_0, arg_25_0, arg_25_1)
				var_0_18(arg_24_0, arg_25_0, arg_25_1)
			end)
			var_0_22(arg_24_0, var_24_0, var_24_1.parameterName, var_24_1.startValue, var_0_8[var_24_1.mode])

			if pg.ship_l2d[iter_24_2].relation_parameter and pg.ship_l2d[iter_24_2].relation_parameter.list then
				for iter_24_3, iter_24_4 in ipairs(pg.ship_l2d[iter_24_2].relation_parameter.list) do
					if var_24_0[iter_24_4.name] then
						var_24_1:addRelationComData(var_24_0[iter_24_4.name], iter_24_4)
						arg_24_0.liveCom:AddParameterValue(var_24_0[iter_24_4.name], iter_24_4.start or var_24_1.startValue or 0, var_0_8[iter_24_4.mode or pg.ship_l2d[iter_24_2].mode])
					end
				end
			end

			table.insert(arg_24_0.drags, var_24_1)

			if not table.contains(arg_24_0._listenerParameters, var_24_0[pg.ship_l2d[iter_24_2].parameter]) then
				table.insert(arg_24_0._listenerParameters, var_24_0[pg.ship_l2d[iter_24_2].parameter])
			end

			if var_24_1.drawAbleName and var_24_1.drawAbleName ~= "" and not table.contains(arg_24_0.dragParts, var_24_1.drawAbleName) then
				table.insert(arg_24_0.dragParts, var_24_1.drawAbleName)
			end
		end
	end

	arg_24_0.liveCom:SetDragParts(arg_24_0.dragParts)

	arg_24_0.eventTrigger = GetOrAddComponent(arg_24_0.liveCom.transform.parent, typeof(EventTriggerListener))

	arg_24_0.eventTrigger:AddPointDownFunc(function(arg_26_0, arg_26_1)
		if arg_24_0.useEventTriggerFlag then
			arg_24_0:onPointDown(arg_26_1)
		end
	end)
	arg_24_0.eventTrigger:AddPointUpFunc(function(arg_27_0, arg_27_1)
		if arg_24_0.useEventTriggerFlag then
			arg_24_0:onPointUp(arg_27_1)
		end
	end)
	arg_24_0.eventTrigger:AddDragFunc(function(arg_28_0, arg_28_1)
		if arg_24_0.useEventTriggerFlag then
			arg_24_0:onPointDrag(arg_28_1)
		end
	end)
	arg_24_0.liveCom:SetMouseInputActions(System.Action(function()
		if not arg_24_0.useEventTriggerFlag then
			arg_24_0:onPointDown()
		end
	end), System.Action(function()
		if not arg_24_0.useEventTriggerFlag then
			arg_24_0:onPointUp()
		end
	end))

	arg_24_0.paraRanges = arg_24_0.liveCom.paraRanges
	arg_24_0.destinations = arg_24_0.liveCom.Destinations:ToTable()
end

function Live2DPainting:checkActionExist(arg_31_1)
	return (table.indexof(self.animationClipNames, arg_31_1))
end

function Live2DPainting:checkActionProfile(arg_32_1)
	local var_32_0 = table.indexof(self.animationClipNames, arg_32_1)

	if (not var_32_0 or var_32_0 == false) and string.find(arg_32_1, "main_") then
		return true
	end

	return var_32_0
end

function Live2DPainting:onListenerHandle(arg_33_1, arg_33_2)
	if not self.drags or #self.drags == 0 then
		return
	end

	for iter_33_0 = 1, #self.drags do
		self.drags[iter_33_0]:onListenerEvent(arg_33_1, arg_33_2)
	end
end

function Live2DPainting:onPointDown(arg_34_1)
	if not self._l2dCharEnable then
		return
	end

	self.mouseInputDown = true

	if #self.drags > 0 and self.liveCom:GetDragPart() > 0 then
		local var_34_0 = self.liveCom:GetDragPart()

		if var_34_0 > 0 and self.dragParts[var_34_0] then
			for iter_34_0, iter_34_1 in ipairs(self.drags) do
				if iter_34_1.drawAbleName == self.dragParts[var_34_0] then
					iter_34_1:startDrag(arg_34_1)
				end
			end
		end
	end
end

function Live2DPainting:onPointUp(arg_35_1)
	if not self._l2dCharEnable then
		return
	end

	self.mouseInputDown = false

	if self.drags and #self.drags > 0 then
		if self.liveCom:GetDragPart() > 0 then
			-- block empty
		end

		for iter_35_0 = 1, #self.drags do
			self.drags[iter_35_0]:stopDrag(arg_35_1)
		end
	end
end

function Live2DPainting:onPointDrag(arg_36_1)
	if not self._l2dCharEnable then
		return
	end

	if self.drags and #self.drags > 0 then
		for iter_36_0 = 1, #self.drags do
			self.drags[iter_36_0]:onDrag(arg_36_1)
		end
	end
end

function Live2DPainting:changeTriggerFlag(arg_37_1)
	self.useEventTriggerFlag = arg_37_1
end

local function var_0_24(arg_38_0, arg_38_1)
	arg_38_0._go = arg_38_1
	arg_38_0._tf = tf(arg_38_1)

	HotfixHelper.SetLayerRecursively(arg_38_0._go, LayerMask.NameToLayer("UI"))
	arg_38_0._tf:SetParent(arg_38_0.live2dData.parent, true)

	arg_38_0._tf.localScale = arg_38_0.live2dData.scale
	arg_38_0._tf.localPosition = arg_38_0.live2dData.position
	arg_38_0.liveCom = arg_38_1:GetComponent(typeof(Live2dChar))
	arg_38_0._animator = arg_38_1:GetComponent(typeof(Animator))
	arg_38_0.cubismModelCom = arg_38_1:GetComponent(typeof(CubismModel))
	arg_38_0.loadSheets = {}
	arg_38_0.playingSheetInfo = {}
	arg_38_0.animationClipNames = {}

	if arg_38_0._animator and arg_38_0._animator.runtimeAnimatorController then
		for iter_38_0, iter_38_1 in ipairs((arg_38_0._animator.runtimeAnimatorController.animationClips:ToTable())) do
			table.insert(arg_38_0.animationClipNames, iter_38_1.name)
		end
	end

	arg_38_0.liveCom:SetReactMotions(var_0_3.idleActions)

	function arg_38_0.liveCom.FinishAction(arg_39_0)
		arg_38_0:live2dActionChange(false)

		if arg_38_0.finishActionCB then
			arg_38_0.finishActionCB()

			arg_38_0.finishActionCB = nil
		end

		arg_38_0:changeActionIdle()

		if arg_38_0.foldAble then
			pg.m02:sendNotification(NewMainMediator.HIDE_PANEL, {
				flag = false,
				content = {}
			})
		end
	end

	function arg_38_0.liveCom.EventAction(arg_40_0)
		if arg_38_0.animEventCB then
			arg_38_0.animEventCB(arg_40_0)

			arg_38_0.animEventCB = nil
		end
	end

	arg_38_0.dftCom = GetOrAddComponent(arg_38_0._tf, typeof(DftAniEvent))

	arg_38_0.dftCom:SetCommonEvent(function(arg_41_0)
		local var_41_0 = string.split(arg_41_0.stringParameter, "_")

		if table.contains(var_0_1, var_41_0[1]) then
			local var_41_1 = var_0_2[var_41_0[1]]
			local var_41_2 = arg_38_0.live2dData.ship:getSkinId()
			local var_41_3
			local var_41_4
			local var_41_6 = 100
			local var_41_7 = not tobool(var_0_2[var_41_0[1]].cv_voice)
			local var_41_8

			if var_0_2[var_41_0[1]].change_volume then
				var_41_8 = var_41_1.change_volume or false

				if var_41_1.cv_voice then
					var_41_3 = pg.CriMgr.GetCVBankName(ShipWordHelper.RawGetCVKey(var_41_2))
					var_41_4 = "vocal_" .. var_41_0[2] .. "_" .. pg.ship_skin_template[var_41_2].group_index
				elseif var_41_1.bgm then
					var_41_3 = var_41_1.sheet_name
					var_41_4 = "skin-" .. pg.ship_skin_template[var_41_2].ship_group .. "_" .. var_41_0[2]
					var_41_6 = var_41_0[3] and tonumber(var_41_0[3]) / 100 or 1
				end
			end

			var_41_3 = var_41_1.sheet_name
			var_41_4 = var_41_2 .. "_" .. var_41_0[2]

			if var_41_3 and var_41_3 ~= "" and var_41_4 and var_41_4 ~= "" then
				if var_41_1.bgm then
					local var_41_9 = arg_38_0.liveCom:GetCubismParameter("ParamBGM_loop")

					pg.CriMgr.GetInstance():PlayPaintingBgm(var_41_3, var_41_4, var_41_1.loop, var_41_6, (var_41_9 or nil) and (var_41_9.Value or 1))
				else
					arg_38_0:playL2dVoice(var_41_3, var_41_4, var_41_7)
				end
			end

			if var_41_8 then
				local var_41_10 = tonumber(var_41_0[2]) / 100

				if var_41_10 and var_41_10 >= 0 then
					pg.CriMgr.GetInstance():changeBGMVolume(var_41_10 * pg.CriMgr.GetInstance():getBGMVolume())

					arg_38_0.changeBgmVolume = true
				end
			end
		end
	end)
	arg_38_0.liveCom:SetTouchParts(var_0_3.assistantTouchParts)

	arg_38_0._physics = arg_38_0._physics or GetComponent(arg_38_0._tf, "CubismPhysicsController")

	if arg_38_0._physics then
		arg_38_0._physics.enabled = false
		arg_38_0._physics.enabled = true
	end

	if arg_38_0.live2dData.l2dDragRate and #arg_38_0.live2dData.l2dDragRate > 0 then
		arg_38_0.liveCom.DragRateX = arg_38_0.live2dData.l2dDragRate[1] * var_0_4
		arg_38_0.liveCom.DragRateY = arg_38_0.live2dData.l2dDragRate[2] * var_0_5
		arg_38_0.liveCom.DampingTime = arg_38_0.live2dData.l2dDragRate[3] * var_0_6
	end

	var_0_9(arg_38_0)
	var_0_11(arg_38_0)
	var_0_13(arg_38_0)
	var_0_17(arg_38_0)
	arg_38_0:setEnableActions({})
	arg_38_0:setIgnoreActions({})
	arg_38_0:changeIdleIndex(0)

	if arg_38_0.live2dData.shipL2dId and #arg_38_0.live2dData.shipL2dId > 0 then
		var_0_23(arg_38_0)
		arg_38_0:loadLive2dData()

		arg_38_0.timer = Timer.New(function()
			var_0_20(arg_38_0)
		end, 0.03333333333333333, -1)

		arg_38_0.timer:Start()
		var_0_20(arg_38_0)
	end

	arg_38_0.state = Live2DPainting.STATE_INITED

	if arg_38_0.live2dData and arg_38_0.live2dData.ship and arg_38_0.live2dData.ship.propose then
		arg_38_0:changeParamaterValue("Paramring", 1)
	else
		arg_38_0:changeParamaterValue("Paramring", 0)
	end

	if arg_38_0._shopPreView and HXSet.isHx() then
		arg_38_0:changeParamaterValue("shop_hx", 1)
	else
		arg_38_0:changeParamaterValue("shop_hx", 0)
	end

	if HXSet.isHx() then
		arg_38_0:changeParamaterValue("l2d_hx", 1)
	else
		arg_38_0:changeParamaterValue("l2d_hx", 0)
	end

	if arg_38_0.delayChangeParamater and #arg_38_0.delayChangeParamater > 0 then
		for iter_38_2 = 1, #arg_38_0.delayChangeParamater do
			arg_38_0:changeParamaterValue(arg_38_0.delayChangeParamater[iter_38_2][1], arg_38_0.delayChangeParamater[iter_38_2][2])
		end

		arg_38_0.delayChangeParamater = nil
	end

	arg_38_0:offsetL2dPositonDelay(0.5, 5)
	var_0_16(arg_38_0, "idle", true)
	Live2DPainting.SetL2dSortingLayer(arg_38_1, LayerWeightConst.L2D_DEFAULT_LAYER)
end

function Live2DPainting:UpdateL2dBgmVolume()
	local var_43_0 = self.liveCom:GetCubismParameter("ParamBGM_loop")

	pg.CriMgr.GetInstance():ChangePaintingBgmVolume((var_43_0 or nil) and (var_43_0.Value or 1))
end

function Live2DPainting:Ctor(arg_44_1, arg_44_2)
	self.state = Live2DPainting.STATE_LOADING
	self.live2dData = arg_44_1
	var_0_3 = pg.AssistantInfo

	assert(not self.live2dData:isEmpty())

	self.modelName = self.live2dData:GetShipName()
	Input.gyro.enabled = self.live2dData.gyro == 1 and PlayerPrefs.GetInt(GYRO_ENABLE, 1) == 1
	self.useEventTriggerFlag = true
	self.live2dRequestId = pg.Live2DMgr.GetInstance():GetLive2DModelAsync(self.modelName, function(arg_45_0)
		if arg_45_0 and self.state == Live2DPainting.STATE_LOADING then
			if self._isDispose then
				return
			end

			var_0_24(self, arg_45_0)

			if arg_44_2 then
				arg_44_2(self)

				arg_44_2 = nil
			end
		end
	end)
end

function Live2DPainting:SetVisible(arg_46_1)
	if not self:IsLoaded() then
		return
	end

	if arg_46_1 then
		self._readlyToStop = false

		if self._physics then
			self._physics.enabled = false
			self._physics.enabled = true
		end

		self:setReactPos(false)
		var_0_20(self, true)

		if Live2dConst.GetLive2dDirty(self.live2dData.ship:getSkinId(), self.live2dData.ship.id, true) then
			self:resetL2dData()
		end

		if self._tf and isActive(self._tf) then
			setActive(self._tf, false)
		end

		onNextTick(function()
			setActive(self._tf, true)
			self:loadLive2dData()
			self:offsetL2dPositonDelay(0.5, 5, function()
				return
			end)
			var_0_16(self, "idle", true)
		end)
	else
		self:setReactPos(true)
		self:saveLive2dData()
		self:changeIdleIndex(0)
		var_0_16(self, "idle", true)

		self._readlyToStop = true
	end
end

function Live2DPainting:loadLive2dData()
	if not self.live2dData.loadPrefs then
		return
	end

	if not SettingsConst.GetConfigSettingsActivate(SettingsConst.SaveL2dState) and not self.live2dData.spineUseLive2d then
		if self.drags then
			for iter_49_0 = 1, #self.drags do
				self.drags[iter_49_0]:clearData()
				self.drags[iter_49_0]:loadL2dFinal()
			end
		end

		self:changeIdleIndex(0)

		self.saveActionAbleId = nil
	else
		local var_49_0, var_49_1 = Live2dConst.GetL2dSaveData(self.live2dData:GetShipSkinConfig().id, self.live2dData.ship.id)
		local var_49_2 = Live2dConst.GetDragActionIndex(var_49_1, self.live2dData:GetShipSkinConfig().id, self.live2dData.ship.id) or 1

		if var_49_0 then
			self:changeIdleIndex(var_49_0)
		end

		self.saveActionAbleId = var_49_1

		if var_49_1 and var_49_1 > 0 then
			if pg.ship_l2d[var_49_1] then
				local var_49_3 = pg.ship_l2d[var_49_1].action_trigger_active

				if var_49_0 and var_49_3.idle_enable and #var_49_3.idle_enable > 0 then
					for iter_49_1, iter_49_2 in ipairs(var_49_3.idle_enable) do
						if iter_49_2[1] == var_49_0 then
							self:setEnableActions(iter_49_2[2])
						end
					end
				elseif var_49_2 and var_49_2 >= 1 and var_49_3.active_list then
					self:setEnableActions((var_49_3.active_list[var_49_2].enable or nil) and (var_49_3.active_list[var_49_2].enable or {}))
				else
					self:setEnableActions((var_49_3.enable or nil) and (var_49_3.enable or {}))
				end

				if var_49_0 and var_49_3.idle_ignore and #var_49_3.idle_ignore > 0 then
					for iter_49_3, iter_49_4 in ipairs(var_49_3.idle_ignore) do
						if iter_49_4[1] == var_49_0 then
							self:setIgnoreActions(iter_49_4[2])
						end
					end
				elseif var_49_2 and var_49_2 >= 1 and var_49_3.active_list then
					self:setIgnoreActions((var_49_3.active_list[var_49_2].ignore or nil) and (var_49_3.active_list[var_49_2].ignore or {}))
				else
					self:setIgnoreActions((var_49_3.ignore or nil) and (var_49_3.ignore or {}))
				end
			end
		else
			self:setEnableActions({})
			self:setIgnoreActions({})
		end

		if self.drags then
			for iter_49_5 = 1, #self.drags do
				self.drags[iter_49_5]:loadData()
				self.drags[iter_49_5]:loadL2dFinal()
			end
		end
	end
end

function Live2DPainting:saveLive2dData()
	if self.STATE_INITED ~= self.state then
		return
	end

	if not self.live2dData.loadPrefs then
		return
	end

	if not SettingsConst.GetConfigSettingsActivate(SettingsConst.SaveL2dState) and not self.live2dData.spineUseLive2d then
		return
	end

	local var_50_0 = self.live2dData.skinId

	if self.idleIndex then
		Live2dConst.SaveL2dIdle(var_50_0, self.live2dData.ship.id, self.idleIndex)
	end

	if self.saveActionAbleId then
		if self.idleIndex == 0 then
			Live2dConst.SaveL2dAction(var_50_0, self.live2dData.ship.id, 0)
		else
			Live2dConst.SaveL2dAction(var_50_0, self.live2dData.ship.id, self.saveActionAbleId)
		end
	end

	if self.drags then
		for iter_50_0 = 1, #self.drags do
			self.drags[iter_50_0]:saveData()
		end
	end

	if self.liveCom then
		local var_50_1 = self.liveCom:GetCubismParameter("ParamBGM_loop")

		if var_50_1 then
			Live2dConst.SaveL2dBgmVolume(var_50_0, var_50_1.Value)
		end
	end
end

function Live2DPainting:changeActionIdle()
	local var_51_0 = var_0_3.idleActions[math.ceil(math.random(#var_0_3.idleActions))]

	var_0_16(self, "idle", true)
end

function Live2DPainting:enablePlayAction(arg_52_1)
	return var_0_15(self, arg_52_1)
end

function Live2DPainting:IgonreReactPos(arg_53_1)
	self.lockReact = arg_53_1

	self:setReactPos(arg_53_1)
end

function Live2DPainting:setReactPos(arg_54_1)
	if self.liveCom then
		if self.lockReact then
			if self.ignoreReact == self.lockReact then
				return
			end

			arg_54_1 = self.lockReact
		end

		self.ignoreReact = arg_54_1

		self.liveCom:IgonreReactPos(arg_54_1)

		if arg_54_1 then
			self.liveCom.inDrag = false
		end

		self.liveCom.reactPos = Vector3(0, 0, 0)

		self:updateDragsSateData()
	end
end

function Live2DPainting:l2dCharEnable(arg_55_1)
	self._l2dCharEnable = arg_55_1
end

function Live2DPainting:getDragEnable(arg_56_1)
	if self._shopPreView and arg_56_1.shop_action == 0 then
		return false
	end

	return true
end

function Live2DPainting:updateShip(arg_57_1)
	if arg_57_1 and self.live2dData and self.live2dData.ship then
		self.live2dData.ship = arg_57_1

		if self.live2dData and self.live2dData.ship and self.live2dData.ship.propose then
			self:changeParamaterValue("Paramring", 1)
		else
			self:changeParamaterValue("Paramring", 0)
		end
	end
end

function Live2DPainting:SetLive2dPlayingCallback(arg_58_1)
	self.live2dPlayingCallback = arg_58_1
end

function Live2DPainting:getDragByTriggerType(arg_59_1)
	for iter_59_0 = 1, #self.drags do
		if self.drags[iter_59_0]:getActionTriggerType() == arg_59_1 then
			return self.drags[iter_59_0]
		end
	end

	return nil
end

function Live2DPainting:IsLoaded()
	return self.state == Live2DPainting.STATE_INITED
end

function Live2DPainting:IsDispose()
	return self.state == Live2DPainting.STATE_DISPOSE
end

function Live2DPainting:GetTouchPart()
	return self.liveCom:GetTouchPart()
end

function Live2DPainting:TriggerAction(arg_63_1, arg_63_2, arg_63_3, arg_63_4)
	self:CheckStopDrag()

	local var_63_0 = var_0_16(self, arg_63_1, arg_63_3)

	if var_63_0 then
		self.finishActionCB = arg_63_2
		self.animEventCB = arg_63_4
	end

	return var_63_0
end

function Live2DPainting:ResetL2dData()
	self:live2dActionChange(false)
	self:setEnableActions({})
	self:setIgnoreActions({})

	self.ableFlag = nil
end

function Live2DPainting:IsPlaying()
	return self.isPlaying
end

function Live2DPainting:SetLive2dPlayingCallback(arg_66_1)
	self.live2dPlayingCallback = arg_66_1
end

function Live2DPainting:setPurchaseOffset(arg_67_1)
	local var_67_0 = self.live2dData.ship:GetSkinConfig().purchase_offset

	if not var_67_0 or #var_67_0 < 3 then
		return
	end

	if arg_67_1 then
		if var_67_0 and #var_67_0 >= 3 then
			self._tf.localPosition = Vector3(var_67_0[1], var_67_0[2], var_67_0[3])
		end

		if var_67_0 and #var_67_0 >= 4 then
			self._tf.localScale = Vector3(var_67_0[4], var_67_0[4], var_67_0[4])
		end
	else
		self._tf.localScale = self.live2dData.scale
		self._tf.localPosition = self.live2dData.position
	end
end

local var_0_25 = 0.2
local var_0_26 = 2
local var_0_27 = 1.2

function Live2DPainting:offsetL2dPositonDelay(arg_68_1, arg_68_2, arg_68_3)
	self:stopL2dOffsetTimer()

	self._tf.localPosition = Vector3(60000, 0, 0)
	self._animator.speed = arg_68_2

	local var_68_0 = 0
	local var_68_1 = 0
	local var_68_2 = Time.realtimeSinceStartup
	local var_68_3 = Time.realtimeSinceStartup

	self.l2dOffsetTimer = FrameTimer.New(function()
		var_68_3 = Time.realtimeSinceStartup
		var_68_0 = var_68_0 + Time.deltaTime
		var_68_1 = Time.realtimeSinceStartup - var_68_3 < var_0_25 and var_68_1 + 1 or 0

		if not self._tf or var_68_0 >= arg_68_1 and var_68_1 >= var_0_26 or Time.realtimeSinceStartup - var_68_2 >= arg_68_1 + var_0_27 then
			self:stopL2dOffsetTimer()

			if self._tf then
				self:resetPosition()

				self._animator.speed = 1
			end

			if arg_68_3 then
				arg_68_3()
			end
		end
	end, 1, -1)

	self.l2dOffsetTimer:Start()
end

function Live2DPainting:stopL2dOffsetTimer()
	if self.l2dOffsetTimer then
		self.l2dOffsetTimer:Stop()

		self.l2dOffsetTimer = nil
	end
end

function Live2DPainting:resumeSpeed()
	if self._animator then
		self._animator.speed = 1
	end
end

function Live2DPainting:resetL2dData()
	if not self._tf then
		return
	end

	if self.l2dOffsetTimer then
		return
	end

	self:offsetL2dPositonDelay(0.5, 5)
	Live2dConst.ClearLive2dSave(self.live2dData.ship:getSkinId(), self.live2dData.ship.id)

	if self.changeBgmVolume then
		pg.CriMgr.GetInstance():changeBGMVolume(pg.CriMgr.GetInstance():getBGMVolume())

		self.changeBgmVolume = nil
	end

	self:ResetL2dData()
	self:changeIdleIndex(0)
	self:loadLive2dData()
	var_0_16(self, "idle", true)
end

function Live2DPainting:applyActiveData(arg_73_1)
	if not arg_73_1 then
		return
	end

	local var_73_0 = arg_73_1.activeData
	local var_73_1 = arg_73_1.activeData.enable
	local var_73_2 = arg_73_1.activeData.idle_enable
	local var_73_3 = arg_73_1.activeData.idle_ignore
	local var_73_4 = arg_73_1.activeData.ignore
	local var_73_5

	if arg_73_1.activeData.idle then
		var_73_5 = var_73_0.idle or arg_73_1.idle
	end

	local var_73_6 = var_73_0.repeatFlag
	local var_73_7

	if var_73_0.fold ~= nil then
		var_73_7 = var_73_0.fold == 1
	end

	if var_73_1 and #var_73_1 >= 0 then
		self:setEnableActions(var_73_1)
	elseif var_73_2 and #var_73_2 > 0 then
		for iter_73_0, iter_73_1 in ipairs(var_73_2) do
			if iter_73_1[1] == var_73_5 then
				self:setEnableActions(iter_73_1[2])
			end
		end
	end

	if var_73_4 and #var_73_4 >= 0 then
		self:setIgnoreActions(var_73_4)
	elseif var_73_3 and #var_73_3 > 0 then
		for iter_73_2, iter_73_3 in ipairs(var_73_3) do
			if iter_73_3[1] == var_73_5 then
				self:setIgnoreActions(iter_73_3[2])
			end
		end
	end

	if var_73_5 and var_73_5 ~= self.idleIndex then
		self.saveActionAbleId = arg_73_1.id
	end

	if var_73_5 then
		local var_73_8

		if type(var_73_5) == "number" and var_73_5 >= 0 then
			var_73_8 = var_73_5
		elseif type(var_73_5) == "table" then
			local var_73_9 = {}

			for iter_73_4, iter_73_5 in ipairs(var_73_5) do
				if iter_73_5 == self.idleIndex then
					if var_73_6 then
						table.insert(var_73_9, iter_73_5)
					end
				else
					table.insert(var_73_9, iter_73_5)
				end
			end

			var_73_8 = var_73_9[math.random(1, #var_73_9)]
		end

		if var_73_8 then
			self:changeIdleIndex(var_73_8)
		end

		self:saveLive2dData()
	end

	if var_73_7 ~= nil then
		self.foldAble = true

		pg.m02:sendNotification(NewMainMediator.HIDE_PANEL, {
			flag = var_73_7,
			content = {}
		})
	end
end

function Live2DPainting:setIgnoreActions(arg_74_1)
	self.ignorePlayActions = arg_74_1 and arg_74_1 or {}
end

function Live2DPainting:setEnableActions(arg_75_1)
	self.enablePlayActions = arg_75_1 and arg_75_1 or {}
end

function Live2DPainting:changeIdleIndex(arg_76_1, arg_76_2)
	local var_76_0 = false

	if self.idleIndex ~= arg_76_1 then
		local var_76_1 = self._animator:GetInteger("idle")

		if var_76_1 and var_76_1 >= 0 then
			self._animator:SetInteger("idle", arg_76_1)

			var_76_0 = true
		end
	end

	print("live2d 待机动作设置为 = " .. arg_76_1)

	self.idleIndex = arg_76_1

	self:onListenerHandle(Live2DPainting.ON_ACTION_CHANGE_IDLE, {
		idle = self.idleIndex,
		idle_change = var_76_0
	})
	self:updateDragsSateData()

	if arg_76_2 then
		var_0_16(self, "idle", true)
	end
end

function Live2DPainting:live2dActionChange(arg_77_1)
	self.isPlaying = arg_77_1

	self:updateDragsSateData()

	if self.live2dPlayingCallback then
		self.live2dPlayingCallback(arg_77_1)
	end
end

function Live2DPainting:setPosition(arg_78_1)
	self._tf.localPosition = arg_78_1
end

function Live2DPainting:resetPosition()
	self._tf.localPosition = self.live2dData.position
end

function Live2DPainting:updateDragsSateData()
	local var_80_0 = {
		idleIndex = self.idleIndex,
		isPlaying = self.isPlaying,
		ignoreReact = self.ignoreReact,
		actionName = self.playActionName
	}

	if self.drags then
		for iter_80_0 = 1, #self.drags do
			self.drags[iter_80_0]:updateStateData(var_80_0)
		end
	end
end

function Live2DPainting:GetLive2DStateData()
	return {
		idleIndex = self.idleIndex,
		isPlaying = self.isPlaying,
		ignoreReact = self.ignoreReact,
		actionName = self.playActionName
	}
end

function Live2DPainting:CheckStopDrag()
	local var_82_0 = self.live2dData:GetShipSkinConfig()

	if var_82_0.l2d_ignore_drag and var_82_0.l2d_ignore_drag == 1 then
		self.liveCom.ResponseClick = false
		self.liveCom.inDrag = false
	end
end

function Live2DPainting:changeParamaterValue(arg_83_1, arg_83_2)
	if self:IsLoaded() then
		if not arg_83_1 or string.len(arg_83_1) == 0 then
			return
		end

		local var_83_0 = self.liveCom:GetCubismParameter(arg_83_1)

		if not var_83_0 then
			return
		end

		self.liveCom:AddParameterValue(var_83_0, arg_83_2, var_0_8[1])
	else
		self.delayChangeParamater = self.delayChangeParamater or {}

		table.insert(self.delayChangeParamater, {
			arg_83_1,
			arg_83_2
		})
	end
end

function Live2DPainting:changeDragParameter(arg_84_1, arg_84_2)
	if self:IsLoaded() and self.drags then
		for iter_84_0 = 1, #self.drags do
			if self.drags[iter_84_0].parameterName and self.drags[iter_84_0].parameterName == arg_84_1 then
				self.drags[iter_84_0]:setTargetValue(arg_84_2)
			end
		end
	end
end

function Live2DPainting:GetDragBounds()
	if not self.dragRenders or #self.dragRenders == 0 then
		self.dragRenders = {}
		self.dragableNames = {}

		if self.drags then
			for iter_85_0 = 1, #self.drags do
				if self.drags[iter_85_0].drawAbleName and self.drags[iter_85_0].drawAbleName ~= "" and not table.contains(self.dragableNames, self.drags[iter_85_0].drawAbleName) then
					local var_85_0 = self.liveCom:GetDrawablePart(self.drags[iter_85_0].drawAbleName)

					if var_85_0 then
						self.drags[iter_85_0]:IsTouchAble()
						table.insert(self.dragRenders, (GetComponent(var_85_0, typeof(MeshRenderer))))
						table.insert(self.dragableNames, self.drags[iter_85_0].drawAbleName)
					end
				end
			end
		end
	end

	return self.dragRenders
end

function Live2DPainting:GetLive2dTransform()
	return self._tf
end

function Live2DPainting:setSortingLayer(arg_87_1)
	if self.state == Live2DPainting.STATE_DISPOSE then
		return
	end

	arg_87_1 = arg_87_1 or LayerWeightConst.L2D_DEFAULT_LAYER

	self:updateL2dSortMode()

	self._go:GetComponent(typeof(CubismRenderController)).SortingOrder = LayerWeightConst.L2D_DEFAULT_LAYER
end

function Live2DPainting:updateL2dSortMode()
	self._go:GetComponent(typeof(CubismRenderController)).SortingMode = CubismSortingMode.BackToFrontOrder
end

function Live2DPainting:setSortingModeFrontZ()
	self._go:GetComponent(typeof(CubismRenderController)).SortingMode = CubismSortingMode.BackToFrontZ
end

function Live2DPainting:Dispose()
	if self.state == Live2DPainting.STATE_DISPOSE then
		return
	end

	print("live2D Dispose name = " .. self.live2dData:GetShipName())

	self._isDispose = true

	if table.contains(ChangeSkinLink.L2D_SAVE_TEMPLATE_DISPOSE, self.live2dData.skinId) then
		if self.live2dData.ship and self.live2dData.ship.id and self.live2dData.ship.id > 0 then
			ChangeSkinLink.L2D_PARAMETER_DIC[self.live2dData.ship.id] = self:getParameterDic()
		end
	end

	if self.state == Live2DPainting.STATE_INITED then
		self.liveCom.FinishAction = nil
		self.liveCom.EventAction = nil

		self.liveCom:SetMouseInputActions(nil, nil)
	end

	if self.dftCom then
		self.dftCom:SetCommonEvent(nil)
	end

	pg.CriMgr.GetInstance():DisposePaintingBgm()
	self:unloadCueSheet()
	self:stopL2dOffsetTimer()
	var_0_12(self)

	if self.changeBgmVolume then
		pg.CriMgr.GetInstance():changeBGMVolume(pg.CriMgr.GetInstance():getBGMVolume())
	end

	self:saveLive2dData()

	self._readlyToStop = false

	if self._go and self.state == Live2DPainting.STATE_INITED then
		self:clearMaskTexture(self._go)

		self.modelName = nil
		self._go = nil
	end

	if self.live2dRequestId then
		pg.Live2DMgr.GetInstance():StopLoadingLive2d(self.live2dRequestId)

		self.live2dRequestId = nil
	end

	if self.drags then
		for iter_90_0 = 1, #self.drags do
			self.drags[iter_90_0]:dispose()
		end

		self.drags = {}
	end

	if self.live2dData and self.live2dData.gyro == 1 then
		Input.gyro.enabled = false
	end

	if self.live2dData then
		self.live2dData:Clear()

		self.live2dData = nil
	end

	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end

	self.live2dPlayingCallback = nil
	self.state = Live2DPainting.STATE_DISPOSE
end

function Live2DPainting:clearMaskTexture(arg_91_1)
	if not arg_91_1 then
		return
	end

	local var_91_0 = GetComponent(arg_91_1, "CubismMaskController")

	if var_91_0 then
		if var_91_0.MaskTexture then
			for iter_91_0 = 0, var_91_0.MaskTexture.RenderTextures.Length - 1 do
				var_91_0.MaskTexture.RenderTextures[iter_91_0]:Release()
			end
		end
	end
end

function Live2DPainting:settempOffsetPosTime(arg_92_1)
	self.tempOffsetPosTime = arg_92_1
end

function Live2DPainting:getParameterDic()
	local var_93_0 = {}

	if self.drags and #self.drags > 0 then
		for iter_93_0, iter_93_1 in ipairs(self.drags) do
			local var_93_1 = iter_93_1:getParameterName()
			local var_93_2 = iter_93_1:getParameter()

			if var_93_1 and #var_93_1 > 0 and var_93_2 then
				var_93_0[var_93_1] = var_93_2
			end
		end
	end

	return var_93_0
end

function Live2DPainting:unloadCueSheet()
	if not self.loadSheets then
		return
	end

	for iter_94_0, iter_94_1 in ipairs(self.loadSheets) do
		pg.CriMgr.GetInstance():UnloadCueSheet(iter_94_1)
	end

	self.loadSheets = {}
end

function Live2DPainting:playL2dVoice(arg_95_1, arg_95_2, arg_95_3)
	if not table.contains(self.loadSheets, arg_95_1) then
		table.insert(self.loadSheets, arg_95_1)
	end

	pg.CriMgr.GetInstance():playCueSheetVoice(arg_95_1, arg_95_2, arg_95_3, function(arg_96_0)
		if arg_96_0 then
			print("播放的语音长度为 = " .. arg_96_0:GetLength())
			table.insert(self.playingSheetInfo, arg_96_0)
		end
	end)
end

function Live2DPainting:UpdateAtomSource()
	self.updateAtom = true
end

function Live2DPainting:AtomSouceFresh()
	pg.CriMgr.GetInstance():getAtomSource(pg.CriMgr.C_VOICE):AttachToAnalyzer(self._go:GetComponent("CubismCriSrcMouthInput").Analyzer)

	if self.updateAtom then
		self.updateAtom = false
	end
end

function Live2DPainting:SetL2dSortingLayer(arg_99_1)
	Live2DPainting.UpdateL2dSortMode(self)

	self:GetComponent(typeof(CubismRenderController)).SortingOrder = arg_99_1
end

function Live2DPainting:UpdateL2dSortMode()
	self:GetComponent(typeof(CubismRenderController)).SortingMode = CubismSortingMode.BackToFrontOrder
end

function Live2DPainting:SetSortingModeFrontZ()
	self:GetComponent(typeof(CubismRenderController)).SortingMode = CubismSortingMode.BackToFrontZ
end

return Live2DPainting
