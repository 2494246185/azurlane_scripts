local Live2dConst = class("Live2dConst")

Live2dConst.l2d_bound_open = false
Live2dConst.l2d_arm_32 = false
Live2dConst.PAINTING_BGM_VOLUME = "painting_bgm_volume"

local var_0_1 = {}

local function var_0_2(arg_1_0)
	if arg_1_0 == 0 or arg_1_0 ~= arg_1_0 or arg_1_0 == math.huge or arg_1_0 == -math.huge then
		return arg_1_0
	end

	local var_1_0, var_1_1 = math.frexp(arg_1_0)

	return math.ldexp(math.floor(var_1_0 * 16777216 + 0.5) / 16777216, var_1_1)
end

local function var_0_3(arg_2_0)
	return arg_2_0 >= 0 and math.floor(arg_2_0) or math.ceil(arg_2_0)
end

local function var_0_4(arg_3_0)
	local var_3_0 = var_0_1[arg_3_0]

	if var_0_1[arg_3_0] == nil then
		var_3_0 = PlayerPrefs.GetFloat(arg_3_0)
		var_0_1[arg_3_0] = var_3_0
	end

	return var_3_0
end

local function var_0_5(arg_4_0)
	local var_4_0 = var_0_1[arg_4_0]

	if var_0_1[arg_4_0] == nil then
		var_4_0 = PlayerPrefs.GetInt(arg_4_0)
		var_0_1[arg_4_0] = var_4_0
	end

	return var_4_0
end

local function var_0_6(arg_5_0, arg_5_1)
	PlayerPrefs.SetFloat(arg_5_0, arg_5_1)

	var_0_1[arg_5_0] = var_0_2(arg_5_1)
end

local function var_0_7(arg_6_0, arg_6_1)
	PlayerPrefs.SetInt(arg_6_0, arg_6_1)

	var_0_1[arg_6_0] = var_0_3(arg_6_1)
end

function Live2dConst.ClearPrefsCache()
	var_0_1 = {}
end

function Live2dConst:SaveL2dIdle(arg_8_1, arg_8_2)
	var_0_7(Live2dConst.GetL2dIdleSaveName(self, arg_8_1), arg_8_2)
end

function Live2dConst:SaveL2dAction(arg_9_1, arg_9_2)
	var_0_7(Live2dConst.GetL2dActionSaveName(self, arg_9_1), arg_9_2)
end

function Live2dConst:GetL2dIdleSaveName(arg_10_1)
	return "l2d_" .. tostring(self) .. "_" .. tostring(arg_10_1) .. "_idle_index"
end

function Live2dConst:GetL2dActionSaveName(arg_11_1)
	return "l2d_" .. tostring(self) .. "_" .. tostring(arg_11_1) .. "_action_id"
end

function Live2dConst:GetL2dSaveData(arg_12_1)
	return var_0_5((Live2dConst.GetL2dIdleSaveName(self, arg_12_1))), var_0_5((Live2dConst.GetL2dActionSaveName(self, arg_12_1)))
end

function Live2dConst:SaveDragData(arg_13_1, arg_13_2, arg_13_3)
	var_0_6(Live2dConst.GetDragSaveName(self, arg_13_1, arg_13_2), arg_13_3)
end

function Live2dConst:GetDragData(arg_14_1, arg_14_2)
	return var_0_4((Live2dConst.GetDragSaveName(self, arg_14_1, arg_14_2)))
end

function Live2dConst:GetDragSaveName(arg_15_1, arg_15_2)
	return "l2d_drag_" .. tostring(self) .. "_" .. tostring(arg_15_1) .. "_" .. tostring(arg_15_2) .. "_target"
end

function Live2dConst:SetDragActionIndex(arg_16_1, arg_16_2, arg_16_3)
	var_0_7(Live2dConst.GetDragActionIndexName(self, arg_16_1, arg_16_2), arg_16_3)
end

function Live2dConst:GetDragActionIndex(arg_17_1, arg_17_2)
	local var_17_0 = var_0_5((Live2dConst.GetDragActionIndexName(self, arg_17_1, arg_17_2)))

	if not var_17_0 or var_17_0 <= 0 then
		var_17_0 = 1
	end

	return var_17_0
end

function Live2dConst:GetDragActionIndexName(arg_18_1, arg_18_2)
	return "l2d_drag_" .. tostring(self) .. "_" .. tostring(arg_18_1) .. "_" .. tostring(arg_18_2) .. "_action_index"
end

Live2dConst.RELATION_DRAG_X = "drag_x"
Live2dConst.RELATION_DRAG_Y = "drag_y"
Live2dConst.RELATION_DRAG_NAME_LIST = {
	Live2dConst.RELATION_DRAG_X,
	Live2dConst.RELATION_DRAG_Y
}

function Live2dConst:SetRelationData(arg_19_1, arg_19_2, arg_19_3)
	local var_19_0 = string.gsub(string.gsub(string.gsub(Live2dConst.GetRelationName(), "%$1", self), "%$2", arg_19_1), "%$3", arg_19_2)

	for iter_19_0 = 1, #Live2dConst.RELATION_DRAG_NAME_LIST do
		var_0_6(var_19_0 .. Live2dConst.RELATION_DRAG_NAME_LIST[iter_19_0], arg_19_3[Live2dConst.RELATION_DRAG_NAME_LIST[iter_19_0]])
	end
end

function Live2dConst:GetRelationData(arg_20_1, arg_20_2)
	local var_20_0 = string.gsub(string.gsub(string.gsub(Live2dConst.GetRelationName(), "%$1", self), "%$2", arg_20_1), "%$3", arg_20_2)
	local var_20_1 = {}

	for iter_20_0 = 1, #Live2dConst.RELATION_DRAG_NAME_LIST do
		var_20_1[Live2dConst.RELATION_DRAG_NAME_LIST[iter_20_0]] = var_0_4(var_20_0 .. Live2dConst.RELATION_DRAG_NAME_LIST[iter_20_0])
	end

	return var_20_1
end

function Live2dConst:GetRelationName(arg_21_1, arg_21_2)
	return "l2d_relation_$1_$2_$3_"
end

function Live2dConst:ClearLive2dSave(arg_22_1)
	if not self or not arg_22_1 then
		warning("skinId 或 shipId 不能为空")

		return
	end

	if not pg.ship_skin_template[self] then
		warning("找不到skinId" .. tostring(self) .. " 清理失败")

		return
	end

	if ChangeSkinLink.L2D_PARAMETER_DIC[arg_22_1] then
		ChangeSkinLink.L2D_PARAMETER_DIC[arg_22_1] = {}
	end

	local var_22_0 = pg.ship_skin_template[self].ship_l2d_id

	if pg.ship_skin_template[self].ship_l2d_id and #var_22_0 > 0 then
		Live2dConst.SaveL2dIdle(self, arg_22_1, 0)
		Live2dConst.SaveL2dAction(self, arg_22_1, 0)

		for iter_22_0, iter_22_1 in ipairs(var_22_0) do
			if pg.ship_l2d[iter_22_1] then
				Live2dConst.SaveDragData(iter_22_1, self, arg_22_1, pg.ship_l2d[iter_22_1].start_value or 0)
				Live2dConst.SetDragActionIndex(iter_22_1, self, arg_22_1, 1)

				if pg.ship_l2d[iter_22_1].relation_parameter and pg.ship_l2d[iter_22_1].relation_parameter.list then
					local var_22_2 = string.gsub(string.gsub(string.gsub(Live2dConst.GetRelationName(), "%$1", iter_22_1), "%$2", self), "%$3", arg_22_1)

					for iter_22_2 = 1, #Live2dConst.RELATION_DRAG_NAME_LIST do
						var_0_6(var_22_2 .. Live2dConst.RELATION_DRAG_NAME_LIST[iter_22_2], 0)
					end
				end
			else
				warning(tostring(iter_22_1) .. "不存在，不清理该dragid")
			end
		end
	end

	pg.TipsMgr.GetInstance():ShowTips(i18n("live2d_reset_desc"))
end

function Live2dConst.GetLive2DArm32MatchAble()
	if Live2dConst.l2d_arm_32 then
		return true
	end

	if PermissionHelper.IsAndroid() then
		if System.IO.Directory.Exists(Application.dataPath:gsub("/base%.apk/assets$", ""):gsub("/assets$", ""):gsub("/[^/]+$", "/lib/") .. "arm") then
			return true
		else
			return false
		end
	else
		return false
	end
end

function Live2dConst.ShowLive2DArm32Tips()
	pg.TipsMgr.GetInstance():ShowTips(i18n("l2d_32xbanned_warning"))
end

Live2dConst.l2d_dirty_data = {}

function Live2dConst:SetLive2dDirty(arg_25_1)
	Live2dConst.l2d_dirty_data[self .. "_" .. arg_25_1] = true
end

function Live2dConst:GetLive2dDirty(arg_26_1, arg_26_2)
	if Live2dConst.l2d_dirty_data[self .. "_" .. arg_26_1] then
		if arg_26_2 then
			Live2dConst.l2d_dirty_data[self .. "_" .. arg_26_1] = false
		end

		return true
	end

	return false
end

function Live2dConst:SaveL2dBgmVolume(arg_27_1)
	if self and arg_27_1 then
		arg_27_1 = arg_27_1 > 1 and 1 or arg_27_1 < 0 and 0 or arg_27_1

		local var_27_0 = ShipSkin.IsChangeSkin(self) and ShipSkin.GetChangeSkinNextId(self) or nil

		if var_27_0 then
			var_0_6(Live2dConst.PAINTING_BGM_VOLUME .. "_" .. var_27_0, arg_27_1)
		end

		var_0_6(Live2dConst.PAINTING_BGM_VOLUME .. "_" .. self, arg_27_1)
	end
end

function Live2dConst:GetPaintingBgmVolume()
	local var_28_0 = 1
	local var_28_1 = var_0_4(Live2dConst.PAINTING_BGM_VOLUME .. "_" .. self)

	if var_28_1 ~= nil then
		var_28_0 = var_28_1
	end

	var_28_0 = var_28_0 > 1 and 1 or var_28_0 < 0 and 0 or var_28_0

	return var_28_0
end

return Live2dConst
