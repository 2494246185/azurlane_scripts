local RefluxSummaryView = class("RefluxSummaryView", import("..base.BaseSubView"))

RefluxSummaryView.TYPE = {
	RE_MAP = 2,
	PERMANENT = 3,
	LIMIT_TIME = 1
}

function RefluxSummaryView:getUIName()
	return "RefluxSummaryUI"
end

function RefluxSummaryView:getResource()
	local var_2_0 = {}

	local function var_2_1(arg_3_0)
		if not noEmptyStr(arg_3_0) then
			return
		end

		local var_3_0 = ResPathSupport.CombinePath(ResPathSupport.ConstPath.UI.ActivityBanner, arg_3_0)

		table.insert(var_2_0, var_3_0)

		if HXSet.isHx() then
			table.insert(var_2_0, var_3_0 .. "_hx")
		end
	end

	local function var_2_2(arg_4_0)
		if not pg.activity_banner[arg_4_0] then
			return
		end

		local var_4_0 = pg.activity_banner[arg_4_0].pic

		if HXSet.isHx() and checkABExist(var_4_0 .. "_hx") then
			var_4_0 = var_4_0 .. "_hx"
		end

		table.insert(var_2_0, "MainUIBanner/" .. var_4_0)
	end

	local function var_2_3(arg_5_0, arg_5_1)
		local var_5_0 = Drop.New({
			type = arg_5_0,
			id = arg_5_1
		}):getIcon()

		if noEmptyStr(var_5_0) then
			table.insert(var_2_0, var_5_0)
		end
	end

	local function var_2_4(arg_6_0, arg_6_1)
		if arg_6_0 ~= DROP_TYPE_SHIP then
			return
		end

		table.insertto(var_2_0, ResPathSupport.GetPaintingSquareIconListByPaintingName((Ship.getPaintingName(arg_6_1))))
	end

	local function var_2_5(arg_7_0, arg_7_1)
		var_2_3(arg_7_0, arg_7_1)
		var_2_4(arg_7_0, arg_7_1)
	end

	for iter_2_0, iter_2_1 in ipairs(pg.re_map_template.all) do
		var_2_1(pg.re_map_template[iter_2_1].bg)

		for iter_2_2, iter_2_3 in ipairs(pg.re_map_template[iter_2_1].drop_display or {}) do
			if iter_2_3[1] then
				var_2_5(iter_2_3[1][1], iter_2_3[1][2])
			end
		end

		for iter_2_4, iter_2_5 in ipairs(pg.re_map_template[iter_2_1].drop_display_sp or {}) do
			if iter_2_5[1] then
				var_2_5(iter_2_5[1][1], iter_2_5[1][2])
			end
		end

		local var_2_6 = BossRushChapterRemasterHelper.ChapterAwardInfo(pg.re_map_template[iter_2_1].id)

		if var_2_6 then
			var_2_5(var_2_6[2][2], var_2_6[2][3])
		end
	end

	for iter_2_6, iter_2_7 in ipairs(pg.activity_guidepage.all) do
		if self:IsValidAct(pg.activity_guidepage[iter_2_7].active_teamplate_id) then
			var_2_2(pg.activity_guidepage[iter_2_7].banner)

			if type(pg.activity_guidepage[iter_2_7].extra_reward) == "table" then
				for iter_2_8, iter_2_9 in ipairs(pg.activity_guidepage[iter_2_7].extra_reward or {}) do
					var_2_5(iter_2_9[1], iter_2_9[2])
				end
			end

			if pg.activity_guidepage[iter_2_7].re_activity_id ~= 0 then
				if pg.activity_limit_item_guide_re.get_id_list_by_activity[pg.activity_guidepage[iter_2_7].re_activity_id] and type(pg.activity_limit_item_guide_re.get_id_list_by_activity[pg.activity_guidepage[iter_2_7].re_activity_id]) == "table" then
					for iter_2_10, iter_2_11 in ipairs(pg.activity_limit_item_guide_re.get_id_list_by_activity[pg.activity_guidepage[iter_2_7].re_activity_id]) do
						local var_2_8 = ActivityRemasterAward.GetDropStatic(pg.activity_limit_item_guide_re[iter_2_11].id)

						var_2_5(var_2_8.type, var_2_8.id)
					end
				end
			else
				local var_2_9 = pg.activity_limit_item_guide.get_id_list_by_activity[pg.activity_guidepage[iter_2_7].active_teamplate_id]

				if pg.activity_limit_item_guide.get_id_list_by_activity[pg.activity_guidepage[iter_2_7].active_teamplate_id] and type(var_2_9) == "table" then
					for iter_2_12, iter_2_13 in ipairs(var_2_9) do
						var_2_5(pg.activity_limit_item_guide[iter_2_13].type, pg.activity_limit_item_guide[iter_2_13].drop_id)
					end
				end
			end
		end
	end

	for iter_2_14, iter_2_15 in ipairs((getProxy(ActivityPermanentProxy):getActivityIdsByType(ActivityPermanentProxy.TYPE_NORMAL_ACTIVITY))) do
		var_2_1(pg.activity_task_permanent[iter_2_15].banner_route)

		for iter_2_16, iter_2_17 in ipairs(pg.activity_task_permanent[iter_2_15].drop_display or {}) do
			var_2_5(iter_2_17[1], iter_2_17[2])
		end
	end

	return ResPathSupport.UniqueLuaArr(table.insertto(var_2_0, RefluxSummaryView.super.getResource(self)))
end

function RefluxSummaryView:OnLoaded()
	self.leftScrollRect = self.uiLeftView:GetComponent("LScrollRect")

	function self.leftScrollRect.onInitItem(arg_9_0)
		self:InitLeftTpl(arg_9_0)
	end

	function self.leftScrollRect.onUpdateItem(arg_10_0, arg_10_1)
		self:UpdateLeftTpl(arg_10_0, arg_10_1)
	end

	self.leftCards = {}
	self.rightScrollRect = self.uiRightView:GetComponent("LScrollRect")

	function self.rightScrollRect.onInitItem(arg_11_0)
		self:InitRightTpl(arg_11_0)
	end

	function self.rightScrollRect.onUpdateItem(arg_12_0, arg_12_1)
		self:UpdateRightTpl(arg_12_0, arg_12_1)
	end

	self.rightCards = {}
end

function RefluxSummaryView:OnInit()
	self.leftDisplays = underscore.map(pg.re_map_template.all, function(arg_14_0)
		return self:GetInfos(RefluxSummaryView.TYPE.RE_MAP, arg_14_0)
	end)

	table.insertto(self.leftDisplays, (underscore.map(underscore.filter(pg.activity_guidepage.all, function(arg_15_0)
		return self:IsValidAct(pg.activity_guidepage[arg_15_0].active_teamplate_id)
	end), function(arg_16_0)
		return self:GetInfos(RefluxSummaryView.TYPE.LIMIT_TIME, arg_16_0)
	end)))
	self:SortDisplay(self.leftDisplays)
	self.leftScrollRect:SetTotalCount(#self.leftDisplays)

	self.rightDisplays = underscore.map(getProxy(ActivityPermanentProxy):getActivityIdsByType(ActivityPermanentProxy.TYPE_NORMAL_ACTIVITY), function(arg_17_0)
		return self:GetInfos(RefluxSummaryView.TYPE.PERMANENT, arg_17_0)
	end)

	self:SortDisplay(self.rightDisplays)
	self.rightScrollRect:SetTotalCount(#self.rightDisplays)
	self:FlushProgress()
end

function RefluxSummaryView:FlushProgress()
	setText(self.uiLeftProgressText, underscore.reduce(self.leftDisplays, 0, function(arg_19_0, arg_19_1)
		return arg_19_0 + (arg_19_1.isFinished and 1 or 0)
	end) .. "/" .. #self.leftDisplays)
	setText(self.uiRightProgressText, underscore.reduce(self.rightDisplays, 0, function(arg_20_0, arg_20_1)
		return arg_20_0 + (arg_20_1.isFinishedPlus and 1 or 0)
	end) .. "/" .. #self.rightDisplays)
end

function RefluxSummaryView:SortDisplay(arg_21_1)
	table.sort(arg_21_1, CompareFuncs({
		function(arg_22_0)
			return arg_22_0.type == RefluxSummaryView.TYPE.LIMIT_TIME and 0 or 1
		end,
		function(arg_23_0)
			if arg_23_0.type == RefluxSummaryView.TYPE.PERMANENT then
				return arg_23_0.isFinishedPlus and 1 or 0
			else
				return arg_23_0.isFinished and 1 or 0
			end
		end,
		function(arg_24_0)
			return arg_24_0.id
		end
	}))
end

function RefluxSummaryView:InitLeftTpl(arg_25_1)
	local var_25_0 = ManualsMapActCard.New(arg_25_1)

	var_25_0:SetAwardClickFunc(function(arg_26_0)
		self:emit(BaseUI.ON_DROP, arg_26_0)
	end)

	self.leftCards[arg_25_1] = var_25_0
end

function RefluxSummaryView:UpdateLeftTpl(arg_27_1, arg_27_2)
	local var_27_0 = self.leftCards[arg_27_2]

	if not self.leftCards[arg_27_2] then
		self:InitLeftTpl(arg_27_2)

		var_27_0 = self.leftCards[arg_27_2]
	end

	local var_27_1 = self.leftDisplays[arg_27_1 + 1]

	var_27_0:Update(self.leftDisplays[arg_27_1 + 1])
	onButton(self, var_27_0.goBtn, function()
		if var_27_1.type == RefluxSummaryView.TYPE.LIMIT_TIME then
			RefluxSummaryView.ActivityBannerSkip(var_27_1.config.banner)
		else
			pg.m02:sendNotification(GAME.GO_SCENE, SCENE.LEVEL, {
				open_remaster = true
			})
		end
	end, SFX_PANEL)
end

function RefluxSummaryView:InitRightTpl(arg_29_1)
	local var_29_0 = ManualsSkinActCard.New(arg_29_1)

	onButton(self, var_29_0._tf, function()
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.ACTIVITY, {
			event = ActivityMediator.ACTIVITY_PERMANENT
		})
	end, SFX_PANEL)

	self.rightCards[arg_29_1] = var_29_0
end

function RefluxSummaryView:UpdateRightTpl(arg_31_1, arg_31_2)
	if not self.rightCards[arg_31_2] then
		self:InitRightTpl(arg_31_2)
	end

	self.rightCards[arg_31_2]:Update(self.rightDisplays[arg_31_1 + 1])
end

function RefluxSummaryView:IsValidAct(arg_32_1)
	local var_32_0 = getProxy(ActivityProxy):getActivityById(arg_32_1)

	return var_32_0 and not var_32_0:isEnd()
end

function RefluxSummaryView:GetInfos(arg_33_1, arg_33_2)
	local var_33_0
	local var_33_1 = false
	local var_33_4 = {}

	switch(arg_33_1, {
		[RefluxSummaryView.TYPE.LIMIT_TIME] = function()
			var_33_0 = pg.activity_guidepage[arg_33_2]
			var_33_4 = type(var_33_0.extra_reward) == "table" and Clone(var_33_0.extra_reward) or {}

			if var_33_0.re_activity_id ~= 0 then
				if pg.activity_limit_item_guide_re.get_id_list_by_activity[var_33_0.re_activity_id] and type(pg.activity_limit_item_guide_re.get_id_list_by_activity[var_33_0.re_activity_id]) == "table" then
					for iter_34_0, iter_34_1 in ipairs(pg.activity_limit_item_guide_re.get_id_list_by_activity[var_33_0.re_activity_id]) do
						local var_34_0 = ActivityRemasterAward.GetDropStatic(iter_34_1)

						table.insert(var_33_4, {
							var_34_0.type,
							var_34_0.id
						})
					end
				end
			else
				local var_34_1 = pg.activity_limit_item_guide.get_id_list_by_activity[var_33_0.active_teamplate_id]

				if pg.activity_limit_item_guide.get_id_list_by_activity[var_33_0.active_teamplate_id] and type(var_34_1) == "table" then
					for iter_34_2, iter_34_3 in ipairs(var_34_1) do
						table.insert(var_33_4, {
							pg.activity_limit_item_guide[iter_34_3].type,
							pg.activity_limit_item_guide[iter_34_3].drop_id
						})
					end
				end
			end
		end,
		[RefluxSummaryView.TYPE.RE_MAP] = function()
			var_33_0 = pg.re_map_template[arg_33_2]

			local var_35_0 = BossRushChapterRemasterHelper.ChapterAwardInfo(var_33_0.id)

			var_33_4 = underscore.map(var_33_0.drop_display, function(arg_36_0)
				return arg_36_0[1]
			end)

			if var_35_0 then
				table.insert(var_33_4, 1, {
					var_35_0[2][2],
					var_35_0[2][3]
				})
			elseif #var_33_0.drop_display_sp > 0 then
				var_33_4 = table.mergeArray(underscore.map(var_33_0.drop_display_sp, function(arg_37_0)
					return arg_37_0[1]
				end), var_33_4)
			end
		end,
		[RefluxSummaryView.TYPE.PERMANENT] = function()
			var_33_0 = pg.activity_task_permanent[arg_33_2]
			var_33_4 = Clone(var_33_0.drop_display)
			var_33_1 = getProxy(ActivityPermanentProxy):isActivityFinish(arg_33_2)
		end
	})

	local var_33_5 = {}

	for iter_33_0, iter_33_1 in ipairs(var_33_4) do
		local var_33_6 = Drop.New({
			type = iter_33_1[1],
			id = iter_33_1[2]
		})

		if RefluxSummaryView.IsEquipmentSkinBox(var_33_6) then
			var_33_5 = table.mergeArray(RefluxSummaryView.GetEquipmentSkinDrops(var_33_6), var_33_5)
		else
			table.insert(var_33_5, var_33_6)
		end
	end

	return {
		id = arg_33_2,
		type = arg_33_1,
		config = nil,
		drops = var_33_5,
		isFinished = underscore.all(var_33_5, function(arg_39_0)
			return RefluxSummaryView.ExistDrop(arg_39_0)
		end),
		isFinishedPlus = false
	}
end

function RefluxSummaryView:OnDestroy()
	ClearLScrollrect(self.leftScrollRect)

	for iter_40_0, iter_40_1 in pairs(self.leftCards) do
		iter_40_1:Dispose()
	end

	self.leftCards = {}

	ClearLScrollrect(self.rightScrollRect)

	for iter_40_2, iter_40_3 in pairs(self.rightCards) do
		iter_40_3:Dispose()
	end

	self.rightCards = {}
end

function RefluxSummaryView:updateOutline()
	return
end

function RefluxSummaryView:ActivityBannerSkip()
	local var_42_0 = pg.activity_banner[self]

	if pg.activity_banner[self].type == GAMEUI_BANNER_1 then
		Application.OpenURL(pg.activity_banner[self].param)
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_2 then
		pg.m02:sendNotification(GAME.GO_SCENE, pg.activity_banner[self].param[1], pg.activity_banner[self].param[2])
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_3 then
		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.ACTIVITY, {
			id = tonumber(pg.activity_banner[self].param)
		})
	elseif pg.activity_banner[self].type == GAMEUI_BANNER_4 then
		local var_42_1 = {}

		var_42_1.warp = pg.activity_banner[self].param or NewShopsScene.TYPE_ACTIVITY

		pg.m02:sendNotification(GAME.GO_SCENE, SCENE.SHOP, var_42_1)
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
						coreName = var_42_0.param[1]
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
	return underscore.map(self:getConfig("display_icon"), function(arg_46_0)
		return Drop.Create(arg_46_0)
	end)
end

function RefluxSummaryView:ExistDrop()
	if self.type == DROP_TYPE_SHIP then
		return getProxy(BayProxy):getSameGroupShipCount(pg.ship_data_template[self.id].group_type) > 0
	else
		return self:getOwnedCount() > 0
	end
end

return RefluxSummaryView
