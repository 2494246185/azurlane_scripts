local IslandScene = class("IslandScene", import(".base.IslandBaseScene"))

IslandScene.ON_INVENTORY_FILTER = "IslandScene:ON_INVENTORY_FILTER"
IslandScene.ON_CHECK_ORDER_EXP_AWARD = "IslandScene:ON_CHECK_ORDER_EXP_AWARD"

function IslandScene:getUIName()
	return "IslandUI"
end

function IslandScene:loaderInfo()
	return "island", AutoLoader
end

function IslandScene:preload(arg_3_1)
	seriesAsync({
		function(arg_4_0)
			IslandScene.super.preload(self, arg_4_0)
		end,
		function(arg_5_0)
			IslandTaskActhelper.TriggerActTasks(arg_5_0)
		end,
		function(arg_6_0)
			IslandTaskHelper.FixTaskLinksStory(arg_6_0)
		end
	}, function()
		arg_3_1()
	end)
end

function IslandScene:loadingQueue()
	return function(arg_9_0)
		pg.SceneAnimMgr.GetInstance():CommonSceneChange("Dorm3DLoading", function(arg_10_0)
			return arg_9_0(arg_10_0)
		end)
	end
end

function IslandScene:GetIsland()
	return getProxy(IslandProxy):GetIsland()
end

function IslandScene:init()
	self.visitorBtn = self._tf:Find("top/visitor")
	self.levelPanel = IslandLevelPanel.New(self._tf, self.event)
	self.taskTrackPanel = Island3dTaskTrackPanel.New(self._tf:Find("track_container"), self.event)
	self.awardDisplayPanel = IslandAwardDisplayInMainPanel.New(self._tf, self.event, setmetatable({
		needAdapt = true
	}, {
		__index = self.contextData
	}))
	self.btnContainer = IslandMainBtnContainer.New(self._tf:Find("top/btn_container"), self.event)
end

function IslandScene:didEnter()
	onButton(self, self.visitorBtn, function()
		self:OpenPage(IslandVisitorPage)
	end, SFX_PANEL)
	self:SetUp()

	self.contextData.resumeCallback = nil

	existCall(self.contextData.resumeCallback)
end

function IslandScene:SetUp()
	seriesAsync({
		function(arg_16_0)
			self:SetDressUpIsEmpty(arg_16_0)
		end
	}, function()
		self:StartCore()
	end)
end

function IslandScene:SetNameIfIsEmpty(arg_18_1)
	if not self:GetIsland():IsNew() then
		arg_18_1()

		return
	end

	local var_18_0 = IslandSetNamePage.New(self)

	var_18_0:ExecuteAction("Show", function()
		var_18_0:Destroy()
		arg_18_1()
	end)
end

function IslandScene:SetDressUpIsEmpty(arg_20_1)
	if not self:GetIsland():GetDressUpAgency():IsNew() then
		arg_20_1()

		return
	end

	self:OpenPage(IslandShipFirstDressupPage, arg_20_1)
end

function IslandScene:AddListeners()
	self:AddListener(GAME.ISLAND_UPGRADE_DONE, self.OnUpgrade)
	self:AddListener(Island.EXP_ADD, self.OnExpChange)
	self:AddListener(GAME.ISLAND_SET_NAME_DONE, self.OnModifyName)
	self:AddListener(GAME.ISLAND_PROSPERITY_AWARD_DONE, self.OnGetProsperityAward)
	self:AddListener(IslandTaskAgency.TASK_ADDED, self.OnAddedTask)
	self:AddListener(IslandTaskAgency.TASK_UPDATED, self.OnUpdateTask)
	self:AddListener(IslandTaskAgency.TASK_REMOVED, self.OnRemoveTask)
	self:AddListener(IslandAchievementAgency.NEW_CAN_GET, self.OnNewAchievementCanGet)
	self:AddListener(GAME.ISLAND_FINISH_DELEGATION_DONE, self.OnFinishDelegation)
	self:AddListener(GAME.ISLAND_UNLOCK_TECH_DONE, self.OnUnlockTechnology)
	self:AddListener(IslandCharacterAgency.ADD_SHIP, self.OnAddShip)
	self:AddListener(IslandCharacterAgency.SHIP_LEVEL_UP, self.OnShipLevelUp)
	self:AddListener(IslandCharacterAgency.SHIP_GET_STATE, self.OnShipGetState)
	self:AddListener(IslandAblityAgency.UNLOCK_SYSTEM, self.OnUnlockSystem)
	self:AddListener(IslandVisitorAgency.PLAYER_ADD, self.OnVisitorNumChange)
	self:AddListener(IslandVisitorAgency.PLAYER_EXIT, self.OnVisitorNumChange)
	self:AddListener(ISLAND_EX_EVT.ENTER_EDIT_AGORA, self.OnAgoraEnterEditMode)
	self:AddListener(ISLAND_EX_EVT.EXIT_EDIT_AGORA, self.OnAgoraExitEditMode)
	self:AddListener(ISLAND_EX_EVT.TRIGGER_TASK, self.OnTriggerTask)
	self:AddListener(ISLAND_EX_EVT.SUBMIT_TASK, self.OnSubmitTask)
	self:AddListener(ISLAND_EX_EVT.ADD_TASK_PROGRESS, self.OnAddTaskProgress)
	self:AddListener(ISLAND_EX_EVT.PLAY_STORY, self.OnPlayStory)
	self:AddListener(ISLAND_EX_EVT.SWITCH_MAP, self.OnSwitchMap)
	self:AddListener(ISLAND_EX_EVT.SEEK_GAME_START, self.OnSeekGameStart)
	self:AddListener(ISLAND_EX_EVT.SEEK_GAME_END, self.OnSeekGameEnd)
	self:AddListener(ISLAND_EX_EVT.ENTER_FISH_POINT, self.OnEnterFishPoint)
	self:AddListener(ISLAND_EX_EVT.EXIT_FISH_POINT, self.OnExitFishPoint)
	self:AddListener(ISLAND_EX_EVT.APPROACH_OBJECT, self.OnApproachObject)
	self:AddListener(ISLAND_EX_EVT.PLAY_PERFORMANCE, self.OnPlayPerformance)
	self:AddListener(ISLAND_EX_EVT.SHOW_INTERACTION, self.OnShowInteraction)
	self:AddListener(ISLAND_EX_EVT.SWITCH_MAP_BY_POINT, self.OnSwitchMapByPoint)
	self:AddListener(ISLAND_EX_EVT.NAV_PATH, self.OnStartNavPath)
	self:AddListener(ISLAND_EX_EVT.NAV_PATH_DONE, self.OnNavPathDone)
end

function IslandScene:RemoveListeners()
	self:RemoveListener(GAME.ISLAND_UPGRADE_DONE, self.OnUpgrade)
	self:RemoveListener(Island.EXP_ADD, self.OnExpChange)
	self:RemoveListener(GAME.ISLAND_SET_NAME_DONE, self.OnModifyName)
	self:RemoveListener(GAME.ISLAND_PROSPERITY_AWARD_DONE, self.OnGetProsperityAward)
	self:RemoveListener(IslandTaskAgency.TASK_ADDED, self.OnAddedTask)
	self:RemoveListener(IslandTaskAgency.TASK_UPDATED, self.OnUpdateTask)
	self:RemoveListener(IslandTaskAgency.TASK_REMOVED, self.OnRemoveTask)
	self:RemoveListener(IslandAchievementAgency.NEW_CAN_GET, self.OnNewAchievementCanGet)
	self:RemoveListener(GAME.ISLAND_FINISH_DELEGATION_DONE, self.OnFinishDelegation)
	self:RemoveListener(GAME.ISLAND_UNLOCK_TECH_DONE, self.OnUnlockTechnology)
	self:RemoveListener(IslandCharacterAgency.ADD_SHIP, self.OnAddShip)
	self:RemoveListener(IslandCharacterAgency.SHIP_LEVEL_UP, self.OnShipLevelUp)
	self:RemoveListener(IslandCharacterAgency.SHIP_GET_STATE, self.OnShipGetState)
	self:RemoveListener(IslandAblityAgency.UNLOCK_SYSTEM, self.OnUnlockSystem)
	self:RemoveListener(IslandVisitorAgency.PLAYER_ADD, self.OnVisitorNumChange)
	self:RemoveListener(IslandVisitorAgency.PLAYER_EXIT, self.OnVisitorNumChange)
	self:RemoveListener(ISLAND_EX_EVT.ENTER_EDIT_AGORA, self.OnAgoraEnterEditMode)
	self:RemoveListener(ISLAND_EX_EVT.EXIT_EDIT_AGORA, self.OnAgoraExitEditMode)
	self:RemoveListener(ISLAND_EX_EVT.TRIGGER_TASK, self.OnTriggerTask)
	self:RemoveListener(ISLAND_EX_EVT.SUBMIT_TASK, self.OnSubmitTask)
	self:RemoveListener(ISLAND_EX_EVT.ADD_TASK_PROGRESS, self.OnAddTaskProgress)
	self:RemoveListener(ISLAND_EX_EVT.PLAY_STORY, self.OnPlayStory)
	self:RemoveListener(ISLAND_EX_EVT.SWITCH_MAP, self.OnSwitchMap)
	self:RemoveListener(ISLAND_EX_EVT.SEEK_GAME_START, self.OnSeekGameStart)
	self:RemoveListener(ISLAND_EX_EVT.SEEK_GAME_END, self.OnSeekGameEnd)
	self:RemoveListener(ISLAND_EX_EVT.ENTER_FISH_POINT, self.OnEnterFishPoint)
	self:RemoveListener(ISLAND_EX_EVT.EXIT_FISH_POINT, self.OnExitFishPoint)
	self:RemoveListener(ISLAND_EX_EVT.APPROACH_OBJECT, self.OnApproachObject)
	self:RemoveListener(ISLAND_EX_EVT.PLAY_PERFORMANCE, self.OnPlayPerformance)
	self:RemoveListener(ISLAND_EX_EVT.SHOW_INTERACTION, self.OnShowInteraction)
	self:RemoveListener(ISLAND_EX_EVT.SWITCH_MAP_BY_POINT, self.OnSwitchMapByPoint)
	self:RemoveListener(ISLAND_EX_EVT.NAV_PATH, self.OnStartNavPath)
	self:RemoveListener(ISLAND_EX_EVT.NAV_PATH_DONE, self.OnNavPathDone)
end

function IslandScene:OnEnterFishPoint()
	self:TryDisVisible()
end

function IslandScene:OnExitFishPoint()
	self:TryVisible()
end

function IslandScene:OnOpenAnimatonOpPage()
	self.btnContainer:ActiveOrDisactive(false)
end

function IslandScene:OnCloseAnimatonOpPage()
	self.btnContainer:ActiveOrDisactive(true)
end

function IslandScene:OnStartNavPath(arg_27_1)
	if arg_27_1 then
		pg.m02:sendNotification(GAME.STORY_UPDATE, {
			storyId = arg_27_1
		})
	end
end

function IslandScene:OnNavPathDone(arg_28_1)
	self:GetIsland():DispatchEvent(IslandProxy.END_PATHFINDER)
end

function IslandScene:OnExpChange()
	self.levelPanel:ExecuteAction("UpdateIslandInfo")
end

function IslandScene:ShowExpAdd(arg_30_1, arg_30_2)
	self.levelPanel:ExecuteAction("ShowExpAdd", arg_30_1, arg_30_2)
end

function IslandScene:OnSwitchMapByPoint(arg_31_1)
	self:GetIsland():SetLastExitPosition(arg_31_1.mapId, arg_31_1.position, arg_31_1.rotation)
	self:emit(IslandBaseMediator.SWITCH_MAP, arg_31_1.mapId)
end

function IslandScene:OnShowInteraction(arg_32_1)
	IslandGuideChecker.CheckOnShowInteraction(arg_32_1)
end

function IslandScene:OnPlayPerformance(arg_33_1)
	self:PlayPerformance(arg_33_1)
end

function IslandScene:OnSeekGameStart()
	self:TryDisVisible()
end

function IslandScene:OnSeekGameEnd()
	self:TryVisible()
end

function IslandScene:OnSwitchMap(arg_36_1)
	self:emit(IslandBaseMediator.SWITCH_MAP, pg.island_world_objects[arg_36_1].mapId, arg_36_1)
end

function IslandScene:OnPlayStory(arg_37_1)
	self:PlayStory(arg_37_1)
end

function IslandScene:OnTriggerTask(arg_38_1)
	local var_38_0 = self:GetIsland():GetTaskAgency():GetFutureTask(arg_38_1)

	if var_38_0 and var_38_0:IsUnlock() then
		self:emit(IslandMediator.ON_ACCEPT_TASK, {
			arg_38_1
		})
	end
end

function IslandScene:OnSubmitTask(arg_39_1)
	local var_39_0 = self:GetIsland():GetTaskAgency():GetTask(arg_39_1)

	if var_39_0 and var_39_0:IsFinish() then
		self:emit(IslandMediator.ON_SUBMIT_TASK, arg_39_1)
	end
end

function IslandScene:OnAddTaskProgress(arg_40_1, arg_40_2)
	IslandTaskHelper.UpdateClientTaskProgress(arg_40_1, arg_40_2)
end

function IslandScene:OnApproachObject(arg_41_1)
	IslandTaskHelper.OnApproach(arg_41_1)
end

function IslandScene:OnUpdateTrackTask(arg_42_1, arg_42_2)
	if arg_42_2 == IslandTaskTrackCard.TYPES.MAIN then
		self.mainTraceTaskId = arg_42_1
	elseif arg_42_2 == IslandTaskTrackCard.TYPES.OTHER then
		self.otherTraceTaskId = arg_42_1
	end

	if self.mainTraceTaskId and self.mainTraceTaskId ~= 0 or self.otherTraceTaskId and self.otherTraceTaskId ~= 0 then
		self.taskTrackPanel:ExecuteAction("Show")
	end

	self.btnContainer:OnTrackTaskChange()
end

function IslandScene:OnAddedTask(arg_43_1)
	self.btnContainer:OnTaskUpdate()
end

function IslandScene:OnUpdateTask(arg_44_1)
	if self.mainTraceTaskId and self.mainTraceTaskId == arg_44_1.id then
		self.taskTrackPanel:ExecuteAction("UpdateProgress", IslandTaskTrackCard.TYPES.MAIN)
		self.btnContainer:OnTrackTaskChange()
	elseif self.otherTraceTaskId and self.otherTraceTaskId == arg_44_1.id then
		self.taskTrackPanel:ExecuteAction("UpdateProgress", IslandTaskTrackCard.TYPES.OTHER)
		self.btnContainer:OnTrackTaskChange()
	end

	self.btnContainer:OnTaskUpdate()
end

function IslandScene:OnRemoveTask(arg_45_1)
	if self.mainTraceTaskId and self.mainTraceTaskId == arg_45_1.id then
		self.taskTrackPanel:ExecuteAction("RemoveTask", IslandTaskTrackCard.TYPES.MAIN)
		self.btnContainer:OnTrackTaskChange()
	elseif self.otherTraceTaskId and self.otherTraceTaskId == arg_45_1.id then
		self.taskTrackPanel:ExecuteAction("RemoveTask", IslandTaskTrackCard.TYPES.OTHER)
		self.btnContainer:OnTrackTaskChange()
	end

	self.btnContainer:OnTaskUpdate()
end

function IslandScene:UpdateTaskInfo()
	local var_46_0 = self:GetIsland():GetTaskAgency():GetMainTraceTask()
	local var_46_1 = self:GetIsland():GetTaskAgency():GetTraceTask()

	if var_46_0 then
		self.mainTraceTaskId = var_46_0.id
	end

	if var_46_1 then
		self.otherTraceTaskId = var_46_1.id
	end

	if self.otherTraceTaskId and self.otherTraceTaskId ~= 0 or self.mainTraceTaskId and self.mainTraceTaskId ~= 0 then
		self.taskTrackPanel:ExecuteAction("Show")
	else
		self.taskTrackPanel:ExecuteAction("Hide")
	end

	self.btnContainer:OnTrackTaskChange()
	self.btnContainer:OnTaskUpdate()
end

function IslandScene:OnSetUpCore(arg_47_1, arg_47_2)
	self.approachSpawnPointId = arg_47_2

	self.btnContainer:ActiveOrDisactive(true)
end

function IslandScene:OnAgoraEnterEditMode()
	setActive(self._tf, false)
end

function IslandScene:OnAgoraExitEditMode()
	setActive(self._tf, true)
end

function IslandScene:OnShipGetState(arg_50_1)
	self:ShowToast({
		type = IslandToast.TYPE_STATE,
		content = i18n("island_toast_status", arg_50_1.status:GetName(), (arg_50_1.ship:GetName()))
	})
end

function IslandScene:OnShipLevelUp(arg_51_1)
	self:ShowToast({
		content = i18n("island_toast_level", arg_51_1:GetLevel(), (arg_51_1:GetName()))
	})
end

function IslandScene:OnAddShip(arg_52_1)
	self:ShowToast({
		content = i18n("island_toast_ship", self:GetIsland():GetName(), (arg_52_1:GetName()))
	})
end

function IslandScene:OnNewAchievementCanGet(arg_53_1)
	if not IslandMainBtnTipHelper.IsUnlock("achievement") then
		return
	end

	self:ShowToast({
		content = i18n("island_achv_finish_tip", arg_53_1:getConfig("name"))
	})
end

function IslandScene:OnFinishDelegation()
	self.btnContainer:OnFinishDelegation()
end

function IslandScene:OnUnlockTechnology()
	self.btnContainer:OnUnlockTechnology()
end

function IslandScene:OnUpgrade(arg_56_1)
	self.levelPanel:ExecuteAction("UpdateTip")
	self.levelPanel:ExecuteAction("UpdateIslandInfo")
	seriesAsync({
		function(arg_57_0)
			self:OpenPage(IslandUpgradeDisplayPage, arg_56_1.dropData.abilitys, arg_57_0)
		end,
		function(arg_58_0)
			self:DisplaySystemUnlock(arg_56_1.dropData.abilitys, arg_58_0)
		end
	}, arg_56_1.callback)
end

function IslandScene:OnModifyName()
	self.levelPanel:ExecuteAction("UpdateIslandInfo")
end

function IslandScene:OnGetProsperityAward()
	self.levelPanel:ExecuteAction("UpdateTip")
end

function IslandScene:OnUnlockSystem(arg_61_1)
	self.btnContainer:OnUnlockSystem(arg_61_1)
	switch(arg_61_1, {
		[pg.island_set.main_page_function_unlock.key_value_varchar[1]] = function()
			self.levelPanel:ExecuteAction("Show")
		end,
		[pg.island_set.main_page_function_unlock.key_value_varchar[2]] = function()
			self.unlockTask = true

			self.taskTrackPanel:ExecuteAction("SetUnlock")
			self:UpdateTaskInfo()
		end,
		[pg.island_set.main_page_function_unlock.key_value_varchar[3]] = function()
			setActive(self.visitorBtn, true)
			self:UpdateVisitorBtn()
		end
	}, function()
		return
	end)
end

function IslandScene:OnVisitorNumChange()
	self:UpdateVisitorBtn()
end

function IslandScene:OnSceneLoaded()
	self:HandleAwardDisplay({})
	IslandScene.super.OnSceneLoaded(self)

	local var_67_0 = self:GetIsland():GetAblityAgency()

	if var_67_0:HasAbility(pg.island_set.main_page_function_unlock.key_value_varchar[1]) then
		self.levelPanel:ExecuteAction("Show")
	end

	self.unlockTask = var_67_0:HasAbility(pg.island_set.main_page_function_unlock.key_value_varchar[2])

	if self.unlockTask then
		self:UpdateTaskInfo()
	end

	local var_67_1 = var_67_0:HasAbility(pg.island_set.main_page_function_unlock.key_value_varchar[3])

	setActive(self.visitorBtn, var_67_1)

	if var_67_1 then
		self:UpdateVisitorBtn()
	end

	if self.approachSpawnPointId then
		self:OnApproachObject(self.approachSpawnPointId)

		self.approachSpawnPointId = nil
	end

	self:SequenceCheck()
end

function IslandScene:SequenceCheck()
	seriesAsync({
		function(arg_69_0)
			if pg.NewStoryMgr.GetInstance():IsPlayed("ISLAND1001001_1") then
				arg_69_0()
			else
				self:PlayPerformance({
					name = "ISLANDPERFORMANCE1",
					callback = arg_69_0
				})
			end
		end,
		function(arg_70_0)
			self:SeasonResetCheck(arg_70_0)
		end,
		function(arg_71_0)
			local var_71_0, var_71_1, var_71_2 = self:GetIsland():GetSeasonAgency():IsShowResetTip()

			if var_71_0 then
				local var_71_3 = var_71_1 > 0 and i18n("island_season_window_end2", var_71_1) or i18n("island_season_window_end")

				self:ShowMsgbox({
					hideNo = true,
					type = IslandMsgBox.TYPE_SEASON_TIP,
					tipTitle = var_71_3,
					content = i18n("island_season_window_rule"),
					onHide = function()
						self:GetIsland():GetSeasonAgency():SetResetTipFlag(var_71_1)
						arg_71_0()
					end
				})
			else
				arg_71_0()
			end
		end,
		function(arg_73_0)
			local var_73_0 = self:GetIsland():GetTicketAgency():GetExpiredTickets()

			if #var_73_0 > 0 then
				self:emit(IslandMediator.REMOVE_EXPIRED_TICKETS, var_73_0, arg_73_0)
			else
				arg_73_0()
			end
		end,
		function(arg_74_0)
			local var_74_0 = self:GetIsland():GetTicketAgency():GetExpireRemindTickets()

			if #var_74_0 > 0 then
				self:ShowMsgbox({
					hideNo = true,
					type = IslandMsgBox.TYPE_TICKET_EXPIRED,
					body = {
						type = IslandTicketExpiredMsgBoxWindow.TYPES.REMIND,
						tickets = var_74_0
					},
					onHide = function()
						self:GetIsland():GetTicketAgency():SetRemindFlag()
						arg_74_0()
					end
				})
			else
				arg_74_0()
			end
		end,
		function(arg_76_0)
			self:GetIsland():GetTaskAgency():TrySubmitAutoTasks(arg_76_0)
		end,
		function(arg_77_0)
			self:GetIsland():GetTaskAgency():TryAcceptAutoTasks(arg_77_0)
		end
	}, function()
		IslandGuideChecker.CheckOnLoaded(self:GetIsland():GetMapId())
	end)
end

function IslandScene:SeasonResetCheck(arg_79_1)
	local var_79_0, var_79_1 = IslandSeasonAgency.CheckReset()

	if var_79_0 then
		seriesAsync({
			function(arg_80_0)
				self:ShowMsgbox({
					hideNo = true,
					type = IslandMsgBox.TYPE_COMMON,
					content = i18n("island_season_reset"),
					onHide = arg_80_0
				})
			end
		}, function()
			self:ShowMsgbox({
				type = IslandMsgBox.TYPE_SEASON_RESET,
				body = var_79_1,
				onHide = arg_79_1
			})
		end)
	else
		arg_79_1()
	end
end

function IslandScene:UpdateVisitorBtn()
	setText(self.visitorBtn:Find("num"), self:GetIsland():GetVisitorAgency():GetVisitorCnt())
	setText(self.visitorBtn:Find("Text"), i18n("island_visitor_button"))
end

function IslandScene:UpdateMainAwardReward(arg_83_1)
	self.awardDisplayPanel:ExecuteAction("ShowAwards", arg_83_1)
end

function IslandScene:OnUnloadScene()
	return
end

function IslandScene:OnVisible()
	self:UpdateTaskInfo()
	self.btnContainer:Flush()

	if not self:GetSubView(IslandStoryMgr):IsRunning() and not self.poppingQueue:AnyPlayerIsRunning() then
		IslandGuideChecker.CheckOnLoaded(self:GetIsland():GetMapId())
	end
end

function IslandScene:willExit()
	if self.btnContainer then
		self.btnContainer:Dispose()

		self.btnContainer = nil
	end

	if self.levelPanel then
		self.levelPanel:Destroy()

		self.levelPanel = nil
	end

	if self.taskTrackPanel then
		self.taskTrackPanel:Destroy()

		self.taskTrackPanel = nil
	end

	if self.awardDisplayPanel then
		self.awardDisplayPanel:Destroy()

		self.awardDisplayPanel = nil
	end
end

function IslandScene:onBackPressed()
	if self.sceneMgr:GetPage(IslandCheaterTavernMainPage) then
		pg.m02:sendNotification(IslandProxy.PRESS_BACK)

		return
	end

	IslandScene.super.onBackPressed(self)
end

return IslandScene
