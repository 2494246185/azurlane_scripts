local RefluxSummaryView = class("RefluxSummaryView", import("..base.BaseSubView"))

RefluxSummaryView.TYPE = {
	RE_MAP = 2,
	PERMANENT = 3,
	LIMIT_TIME = 1
}

function RefluxSummaryView:BuildActivityTaskIndex()
	local var_1_0 = {}
	local var_1_1 = getProxy(ActivityTaskProxy)

	for iter_1_0, iter_1_1 in ipairs(getProxy(ActivityProxy):GetTaskActivities()) do
		for iter_1_2, iter_1_3 in ipairs(var_1_1:getTaskVOsByActId(iter_1_1.id)) do
			if not var_1_0[iter_1_3.id] or iter_1_3:isOver() then
				var_1_0[iter_1_3.id] = iter_1_3
			end
		end
	end

	return var_1_0
end

function RefluxSummaryView:GetGuideTaskDrops(arg_2_1, arg_2_2)
	local var_2_0 = {}

	if type(arg_2_1) == "number" then
		arg_2_1 = {
			arg_2_1
		}
	elseif type(arg_2_1) ~= "table" then
		return var_2_0
	end

	arg_2_2 = arg_2_2 or {}

	local var_2_1 = getProxy(TaskProxy)

	for iter_2_0, iter_2_1 in ipairs(arg_2_1) do
		local var_2_2 = var_2_1:getTaskVO(iter_2_1)
		local var_2_3

		if var_2_2 then
			var_2_3 = var_2_2:isReceive()
		else
			arg_2_2.activityTasks = arg_2_2.activityTasks or self:BuildActivityTaskIndex()
			var_2_2 = arg_2_2.activityTasks[iter_2_1]
			var_2_3 = arg_2_2.activityTasks[iter_2_1] and var_2_2:isOver()
		end

		if var_2_2 then
			for iter_2_2, iter_2_3 in ipairs(var_2_2:getConfig("award_display")) do
				local var_2_4 = Drop.Create(iter_2_3)

				for iter_2_4, iter_2_5 in ipairs(RefluxSummaryView.IsEquipmentSkinBox(var_2_4) and RefluxSummaryView.GetEquipmentSkinDrops(var_2_4) or {
					var_2_4
				}) do
					iter_2_5.got = var_2_3

					table.insert(var_2_0, iter_2_5)
				end
			end
		end
	end

	return var_2_0
end

function RefluxSummaryView:getUIName()
	return "RefluxSummaryUI"
end

function RefluxSummaryView:getResource()
	local var_4_0 = {}

	local function var_4_1(arg_5_0)
		if not noEmptyStr(arg_5_0) then
			return
		end

		local var_5_0 = ResPathSupport.CombinePath(ResPathSupport.ConstPath.UI.ActivityBanner, arg_5_0)

		table.insert(var_4_0, var_5_0)

		if HXSet.isHx() then
			table.insert(var_4_0, var_5_0 .. "_hx")
		end
	end

	local function var_4_2(arg_6_0)
		if not pg.activity_banner[arg_6_0] then
			return
		end

		local var_6_0 = pg.activity_banner[arg_6_0].pic

		if HXSet.isHx() and checkABExist(var_6_0 .. "_hx") then
			var_6_0 = var_6_0 .. "_hx"
		end

		table.insert(var_4_0, "MainUIBanner/" .. var_6_0)
	end

	local function var_4_3(arg_7_0, arg_7_1)
		local var_7_0 = Drop.New({
			type = arg_7_0,
			id = arg_7_1
		}):getIcon()

		if noEmptyStr(var_7_0) then
			table.insert(var_4_0, var_7_0)
		end
	end

	local function var_4_4(arg_8_0, arg_8_1)
		if arg_8_0 ~= DROP_TYPE_SHIP then
			return
		end

		table.insertto(var_4_0, ResPathSupport.GetPaintingSquareIconListByPaintingName((Ship.getPaintingName(arg_8_1))))
	end

	local function var_4_5(arg_9_0, arg_9_1)
		var_4_3(arg_9_0, arg_9_1)
		var_4_4(arg_9_0, arg_9_1)
	end

	for iter_4_0, iter_4_1 in ipairs(pg.re_map_template.all) do
		var_4_1(pg.re_map_template[iter_4_1].bg)

		for iter_4_2, iter_4_3 in ipairs(pg.re_map_template[iter_4_1].drop_display or {}) do
			if iter_4_3[1] then
				var_4_5(iter_4_3[1][1], iter_4_3[1][2])
			end
		end

		for iter_4_4, iter_4_5 in ipairs(pg.re_map_template[iter_4_1].drop_display_sp or {}) do
			if iter_4_5[1] then
				var_4_5(iter_4_5[1][1], iter_4_5[1][2])
			end
		end

		local var_4_6 = BossRushChapterRemasterHelper.ChapterAwardInfo(pg.re_map_template[iter_4_1].id)

		if var_4_6 then
			var_4_5(var_4_6[2][2], var_4_6[2][3])
		end
	end

	local var_4_7 = {}

	for iter_4_6, iter_4_7 in ipairs(pg.activity_guidepage.all) do
		local var_4_8 = pg.activity_guidepage[iter_4_7]

		if self:IsValidAct(pg.activity_guidepage[iter_4_7].active_teamplate_id) then
			var_4_2(var_4_8.banner)

			if type(var_4_8.extra_reward) == "table" then
				for iter_4_8, iter_4_9 in ipairs(var_4_8.extra_reward or {}) do
					var_4_5(iter_4_9[1], iter_4_9[2])
				end
			end

			if var_4_8.re_activity_id ~= 0 then
				if pg.activity_limit_item_guide_re.get_id_list_by_activity[var_4_8.re_activity_id] and type(pg.activity_limit_item_guide_re.get_id_list_by_activity[var_4_8.re_activity_id]) == "table" then
					for iter_4_10, iter_4_11 in ipairs(pg.activity_limit_item_guide_re.get_id_list_by_activity[var_4_8.re_activity_id]) do
						local var_4_10 = ActivityRemasterAward.GetDropStatic(pg.activity_limit_item_guide_re[iter_4_11].id)

						var_4_5(var_4_10.type, var_4_10.id)
					end
				end
			else
				local var_4_11 = pg.activity_limit_item_guide.get_id_list_by_activity[var_4_8.active_teamplate_id]

				if pg.activity_limit_item_guide.get_id_list_by_activity[var_4_8.active_teamplate_id] and type(var_4_11) == "table" then
					for iter_4_12, iter_4_13 in ipairs(var_4_11) do
						var_4_5(pg.activity_limit_item_guide[iter_4_13].type, pg.activity_limit_item_guide[iter_4_13].drop_id)
					end
				end
			end

			for iter_4_14, iter_4_15 in ipairs(self:GetGuideTaskDrops(var_4_8.task_reward, var_4_7)) do
				var_4_5(iter_4_15.type, iter_4_15.id)
			end
		end
	end

	for iter_4_16, iter_4_17 in ipairs((getProxy(ActivityPermanentProxy):getActivityIdsByType(ActivityPermanentProxy.TYPE_NORMAL_ACTIVITY))) do
		var_4_1(pg.activity_task_permanent[iter_4_17].banner_route)

		for iter_4_18, iter_4_19 in ipairs(pg.activity_task_permanent[iter_4_17].drop_display or {}) do
			var_4_5(iter_4_19[1], iter_4_19[2])
		end
	end

	return ResPathSupport.UniqueLuaArr(table.insertto(var_4_0, RefluxSummaryView.super.getResource(self)))
end

function RefluxSummaryView:OnLoaded()
	self.leftScrollRect = self.uiLeftView:GetComponent("LScrollRect")

	function self.leftScrollRect.onInitItem(arg_11_0)
		self:InitLeftTpl(arg_11_0)
	end

	function self.leftScrollRect.onUpdateItem(arg_12_0, arg_12_1)
		self:UpdateLeftTpl(arg_12_0, arg_12_1)
	end

	self.leftCards = {}
	self.rightScrollRect = self.uiRightView:GetComponent("LScrollRect")

	function self.rightScrollRect.onInitItem(arg_13_0)
		self:InitRightTpl(arg_13_0)
	end

	function self.rightScrollRect.onUpdateItem(arg_14_0, arg_14_1)
		self:UpdateRightTpl(arg_14_0, arg_14_1)
	end

	self.rightCards = {}
end

function RefluxSummaryView:OnInit()
	self.leftDisplays = underscore.map(pg.re_map_template.all, function(arg_16_0)
		return self:GetInfos(RefluxSummaryView.TYPE.RE_MAP, arg_16_0)
	end)

	local var_15_0 = {}

	table.insertto(self.leftDisplays, (underscore.map(underscore.filter(pg.activity_guidepage.all, function(arg_17_0)
		return self:IsValidAct(pg.activity_guidepage[arg_17_0].active_teamplate_id)
	end), function(arg_18_0)
		return self:GetInfos(RefluxSummaryView.TYPE.LIMIT_TIME, arg_18_0, var_15_0)
	end)))
	self:SortDisplay(self.leftDisplays)
	self.leftScrollRect:SetTotalCount(#self.leftDisplays)

	self.rightDisplays = underscore.map(getProxy(ActivityPermanentProxy):getActivityIdsByType(ActivityPermanentProxy.TYPE_NORMAL_ACTIVITY), function(arg_19_0)
		return self:GetInfos(RefluxSummaryView.TYPE.PERMANENT, arg_19_0)
	end)

	self:SortDisplay(self.rightDisplays)
	self.rightScrollRect:SetTotalCount(#self.rightDisplays)
	self:FlushProgress()
end

function RefluxSummaryView:FlushProgress()
	setText(self.uiLeftProgressText, underscore.reduce(self.leftDisplays, 0, function(arg_21_0, arg_21_1)
		return arg_21_0 + (arg_21_1.isFinished and 1 or 0)
	end) .. "/" .. #self.leftDisplays)
	setText(self.uiRightProgressText, underscore.reduce(self.rightDisplays, 0, function(arg_22_0, arg_22_1)
		return arg_22_0 + (arg_22_1.isFinishedPlus and 1 or 0)
	end) .. "/" .. #self.rightDisplays)
end

function RefluxSummaryView:SortDisplay(arg_23_1)
	table.sort(arg_23_1, CompareFuncs({
		function(arg_24_0)
			return arg_24_0.type == RefluxSummaryView.TYPE.LIMIT_TIME and 0 or 1
		end,
		function(arg_25_0)
			if arg_25_0.type == RefluxSummaryView.TYPE.PERMANENT then
				return arg_25_0.isFinishedPlus and 1 or 0
			else
				return arg_25_0.isFinished and 1 or 0
			end
		end,
		function(arg_26_0)
			return arg_26_0.id
		end
	}))
end

function RefluxSummaryView:InitLeftTpl(arg_27_1)
	local var_27_0 = ManualsMapActCard.New(arg_27_1)

	var_27_0:SetAwardClickFunc(function(arg_28_0)
		self:emit(BaseUI.ON_DROP, arg_28_0)
	end)

	self.leftCards[arg_27_1] = var_27_0
end

function RefluxSummaryView:UpdateLeftTpl(arg_29_1, arg_29_2)
	local var_29_0 = self.leftCards[arg_29_2]

	if not self.leftCards[arg_29_2] then
		self:InitLeftTpl(arg_29_2)

		var_29_0 = self.leftCards[arg_29_2]
	end

	local var_29_1 = self.leftDisplays[arg_29_1 + 1]

	var_29_0:Update(self.leftDisplays[arg_29_1 + 1])
	onButton(self, var_29_0.goBtn, function()
		if var_29_1.type == RefluxSummaryView.TYPE.LIMIT_TIME then
			RefluxSummaryView.ActivityBannerSkip(var_29_1.config.banner)
		else
			pg.m02:sendNotification(GAME.GO_SCENE, SCENE.LEVEL, {
				open_remaster = true
			})
		end
	end, SFX_PANEL)
end

function RefluxSummaryView:InitRightTpl(arg_31_1)
	local var_31_0 = ManualsSkinActCard.New(arg_31_1)

	onButton(self, var_31_0._tf, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.ACTIVITY, {
			event = ActivityMediator.ACTIVITY_PERMANENT
		})
	end, SFX_PANEL)

	self.rightCards[arg_31_1] = var_31_0
end

function RefluxSummaryView:UpdateRightTpl(arg_33_1, arg_33_2)
	if not self.rightCards[arg_33_2] then
		self:InitRightTpl(arg_33_2)
	end

	self.rightCards[arg_33_2]:Update(self.rightDisplays[arg_33_1 + 1])
end

function RefluxSummaryView:IsValidAct(arg_34_1)
	local var_34_0 = getProxy(ActivityProxy):getActivityById(arg_34_1)

	return var_34_0 and not var_34_0:isEnd()
end

function RefluxSummaryView:GetInfos(arg_35_1, arg_35_2, arg_35_3)
	local var_35_0
	local var_35_1 = false
	local var_35_4 = {}

	switch(arg_35_1, {
		[RefluxSummaryView.TYPE.LIMIT_TIME] = function()
			var_35_0 = pg.activity_guidepage[arg_35_2]
			var_35_4 = type(var_35_0.extra_reward) == "table" and Clone(var_35_0.extra_reward) or {}

			if var_35_0.re_activity_id ~= 0 then
				if pg.activity_limit_item_guide_re.get_id_list_by_activity[var_35_0.re_activity_id] and type(pg.activity_limit_item_guide_re.get_id_list_by_activity[var_35_0.re_activity_id]) == "table" then
					for iter_36_0, iter_36_1 in ipairs(pg.activity_limit_item_guide_re.get_id_list_by_activity[var_35_0.re_activity_id]) do
						local var_36_0 = ActivityRemasterAward.GetDropStatic(iter_36_1)

						table.insert(var_35_4, {
							var_36_0.type,
							var_36_0.id
						})
					end
				end
			else
				local var_36_1 = pg.activity_limit_item_guide.get_id_list_by_activity[var_35_0.active_teamplate_id]

				if pg.activity_limit_item_guide.get_id_list_by_activity[var_35_0.active_teamplate_id] and type(var_36_1) == "table" then
					for iter_36_2, iter_36_3 in ipairs(var_36_1) do
						table.insert(var_35_4, {
							pg.activity_limit_item_guide[iter_36_3].type,
							pg.activity_limit_item_guide[iter_36_3].drop_id
						})
					end
				end
			end
		end,
		[RefluxSummaryView.TYPE.RE_MAP] = function()
			var_35_0 = pg.re_map_template[arg_35_2]

			local var_37_0 = BossRushChapterRemasterHelper.ChapterAwardInfo(var_35_0.id)

			var_35_4 = underscore.map(var_35_0.drop_display, function(arg_38_0)
				return arg_38_0[1]
			end)

			if var_37_0 then
				table.insert(var_35_4, 1, {
					var_37_0[2][2],
					var_37_0[2][3]
				})
			elseif #var_35_0.drop_display_sp > 0 then
				var_35_4 = table.mergeArray(underscore.map(var_35_0.drop_display_sp, function(arg_39_0)
					return arg_39_0[1]
				end), var_35_4)
			end
		end,
		[RefluxSummaryView.TYPE.PERMANENT] = function()
			var_35_0 = pg.activity_task_permanent[arg_35_2]
			var_35_4 = Clone(var_35_0.drop_display)
			var_35_1 = getProxy(ActivityPermanentProxy):isActivityFinish(arg_35_2)
		end
	})

	local var_35_5 = {}

	for iter_35_0, iter_35_1 in ipairs(var_35_4) do
		local var_35_6 = Drop.New({
			type = iter_35_1[1],
			id = iter_35_1[2]
		})

		if RefluxSummaryView.IsEquipmentSkinBox(var_35_6) then
			var_35_5 = table.mergeArray(RefluxSummaryView.GetEquipmentSkinDrops(var_35_6), var_35_5)
		else
			table.insert(var_35_5, var_35_6)
		end
	end

	local var_35_7

	if arg_35_1 == RefluxSummaryView.TYPE.LIMIT_TIME then
		table.insertto(var_35_5, self:GetGuideTaskDrops((nil).task_reward, arg_35_3))

		var_35_7 = {
			id = arg_35_2,
			type = arg_35_1,
			config = nil,
			drops = var_35_5
		}
	end

	var_35_7.isFinished = underscore.all(var_35_5, function(arg_41_0)
		return RefluxSummaryView.IsDropGot(arg_41_0)
	end)
	var_35_7.isFinishedPlus = false

	return var_35_7
end

function RefluxSummaryView:OnDestroy()
	ClearLScrollrect(self.leftScrollRect)

	for iter_42_0, iter_42_1 in pairs(self.leftCards) do
		iter_42_1:Dispose()
	end

	self.leftCards = {}

	ClearLScrollrect(self.rightScrollRect)

	for iter_42_2, iter_42_3 in pairs(self.rightCards) do
		iter_42_3:Dispose()
	end

	self.rightCards = {}
end

function RefluxSummaryView:updateOutline()
	return
end

function RefluxSummaryView:ActivityBannerSkip()
	local var_44_0 = pg.activity_banner[self]

	if pg.activity_banner[self].type == GAMEUI_BANNER_1 then
		Application.OpenURL(pg.activity_banner[self].param)
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_2 then
		pg.m02:sendNotification(GAME.GO_SCENE, pg.activity_banner[self].param[1], pg.activity_banner[self].param[2])
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_3 then
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.ACTIVITY, {
			id = tonumber(pg.activity_banner[self].param)
		})
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_4 then
		local var_44_1 = {}

		var_44_1.warp = pg.activity_banner[self].param or NewShopsScene.TYPE_ACTIVITY

		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.SHOP, var_44_1)
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_5 then
		-- block empty
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_6 then
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.SELTECHNOLOGY)
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_7 then
		pg.m02:sendNotification(GAME.GO_MINI_GAME, pg.activity_banner[self].param[1])
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_8 then
		if getProxy(GuildProxy):getRawData() then
			pg.m02:sendNotification(GAME.GO_SCENE, SCENE.GUILD)
		else
			pg.m02:sendNotification(GAME.GO_SCENE, SCENE.NEWGUILD)
		end
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_14 then
		-- block empty
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_15 then
		-- block empty
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_16 then
		if type(pg.activity_banner[self].param) == "table" then
			if not pg.NewStoryMgr.GetInstance():IsPlayed(pg.activity_banner[self].param[2]) then
				pg.NewStoryMgr.GetInstance():Play(pg.activity_banner[self].param[2], function()
					pg.m02:sendNotification(GAME.GO_SCENE, SCENE.CORE_ACTIVITY, {
						coreName = var_44_0.param[1]
					})
				end)
			else
				pg.m02:sendNotification(GAME.GO_SCENE, SCENE.CORE_ACTIVITY, {
					coreName = pg.activity_banner[self].param[1]
				})
			end
		else
			pg.m02:sendNotification(GAME.GO_SCENE, SCENE.CORE_ACTIVITY, {
				coreName = pg.activity_banner[self].param
			})
		end
	end
end

function RefluxSummaryView:IsEquipmentSkinBox()
	return self.type == DROP_TYPE_ITEM and self:getConfig("type") == Item.EQUIPMENT_SKIN_BOX
end

function RefluxSummaryView:GetEquipmentSkinDrops()
	return underscore.map(self:getConfig("display_icon"), function(arg_48_0)
		return Drop.Create(arg_48_0)
	end)
end

function RefluxSummaryView:IsDropGot()
	if self.got ~= nil then
		return self.got
	end

	if self.type == DROP_TYPE_SHIP then
		return getProxy(BayProxy):getSameGroupShipCount(pg.ship_data_template[self.id].group_type) > 0
	else
		return self:getOwnedCount() > 0
	end
end

return RefluxSummaryView
