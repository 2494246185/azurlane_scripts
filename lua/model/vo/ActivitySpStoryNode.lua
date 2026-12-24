local ActivitySpStoryNode = class("ActivitySpStoryNode", import("model.vo.BaseVO"))

function ActivitySpStoryNode:bindConfigTable()
	return pg.activity_sp_story
end

ActivitySpStoryNode.NODE_TYPE = {
	OPTION_BRANCH = 3,
	UNRELEASED = 99,
	STORY = 1,
	BATTLE = 2
}

function ActivitySpStoryNode:GetType()
	return self:getConfig("story_type")
end

function ActivitySpStoryNode:GetStoryName()
	return self:getConfig("story")
end

function ActivitySpStoryNode:GetDisplayName()
	return self:getConfig("name")
end

function ActivitySpStoryNode:GetPreNodes()
	local var_5_0 = self:getConfig("pre_event")

	if type(var_5_0) ~= "table" then
		return {}
	end

	return var_5_0
end

function ActivitySpStoryNode:IsOptionNode()
	local var_6_0

	_.each(self:GetUnlockConditions(), function(arg_7_0)
		if arg_7_0[1] == ActivitySpStoryNode.CONDITION.PRE_OPTION then
			var_6_0 = true
		end
	end)

	return nil
end

function ActivitySpStoryNode:GetPreEvent()
	local var_8_0 = _.detect(self:GetUnlockConditions(), function(arg_9_0)
		return arg_9_0[1] == ActivitySpStoryNode.CONDITION.PRE_PASSED or arg_9_0[1] == ActivitySpStoryNode.CONDITION.PRE_OPTION
	end)

	if var_8_0 and var_8_0[2] and var_8_0[2] > 0 then
		return var_8_0[2]
	end

	return 0
end

ActivitySpStoryNode.CONDITION = {
	TASK_FINISHED = 6,
	PRE_PASSED = 4,
	PRE_OPTION = 5,
	PASSCHAPTER = 2,
	PT = 3,
	TIME = 1
}

function ActivitySpStoryNode:GetUnlockConditions()
	local var_10_0 = self:getConfig("lock")

	if type(var_10_0) ~= "table" then
		return {}
	end

	return var_10_0
end

function ActivitySpStoryNode:GetUnlockDesc()
	return self:getConfig("unlock_conditions")
end

function ActivitySpStoryNode:GetCleanBG()
	return self:getConfig("change_background")
end

function ActivitySpStoryNode:GetCleanBGM()
	return self:getConfig("change_bgm")
end

function ActivitySpStoryNode:GetCleanAnimator()
	local var_14_0 = self:getConfig("change_prefab")

	if var_14_0 == "" then
		var_14_0 = nil
	end

	return var_14_0
end

function ActivitySpStoryNode:IsRecrew()
	local var_15_0 = self:getConfig("label_key")

	if type(var_15_0) ~= "table" then
		return nil
	end

	local var_15_1 = StoryStep.GetGlobalFlagKey(var_15_0.flagID) .. var_15_0.flagIndex

	if not PlayerPrefs.HasKey(var_15_1) then
		return false
	end

	return PlayerPrefs.GetInt(var_15_1) > 0
end

ActivitySpStoryNode.STATUS = {
	READED = 3,
	INACTIVE = 1,
	ACTIVE = 2
}

function ActivitySpStoryNode:CalcNodesStatus(arg_16_1)
	local var_16_0 = ActivitySpStoryNode.STATUS
	local var_16_1 = 0
	local var_16_2 = 0
	local var_16_3 = false
	local var_16_4 = pg.NewStoryMgr.GetInstance()
	local var_16_5 = getProxy(TaskProxy)
	local var_16_6 = {}

	for iter_16_0, iter_16_1 in ipairs(self) do
		var_16_6[iter_16_1:GetConfigID()] = {}
	end

	for iter_16_2, iter_16_3 in ipairs(self) do
		local var_16_7 = iter_16_3:GetConfigID()
		local var_16_8 = true
		local var_16_9 = var_16_0.INACTIVE
		local var_16_10 = iter_16_3:GetStoryName()
		local var_16_11 = false

		if var_16_10 and var_16_10 ~= "" then
			var_16_11 = var_16_4:IsPlayed(var_16_10)
			var_16_1 = var_16_1 + (var_16_11 and 1 or 0)
			var_16_2 = var_16_2 + 1
		end

		if not var_16_11 then
			local var_16_12 = {}

			for iter_16_4, iter_16_5 in ipairs(iter_16_3:GetUnlockConditions()) do
				local var_16_13 = true

				if iter_16_5[1] == ActivitySpStoryNode.CONDITION.TIME then
					var_16_13 = pg.TimeMgr.GetInstance():parseTimeFromConfig(iter_16_5[2]) <= pg.TimeMgr.GetInstance():GetServerTime()
				elseif iter_16_5[1] == ActivitySpStoryNode.CONDITION.PASSCHAPTER then
					var_16_13 = iter_16_4.all(iter_16_5[2], function(arg_17_0)
						return getProxy(ChapterProxy):getChapterById(arg_17_0, true):isClear()
					end)
				elseif iter_16_5[1] == ActivitySpStoryNode.CONDITION.PT then
					local var_16_15 = iter_16_5[2][3]
					local var_16_16 = 0

					if iter_16_5[2][1] == DROP_TYPE_RESOURCE then
						var_16_16 = getProxy(PlayerProxy):getRawData():getResource(iter_16_5[2][2])
					elseif iter_16_5[2][1] == DROP_TYPE_ITEM then
						var_16_16 = getProxy(BagProxy):getItemCountById(iter_16_5[2][2])
					end

					var_16_13 = var_16_15 <= var_16_16
					var_16_6[var_16_7].reuqire = var_16_15
				elseif iter_16_5[1] == ActivitySpStoryNode.CONDITION.PRE_PASSED then
					local var_16_17 = var_16_6[iter_16_3:GetPreEvent()]

					var_16_13 = var_16_17 ~= nil and var_16_17.status == var_16_0.READED
				elseif iter_16_5[1] == ActivitySpStoryNode.CONDITION.TASK_FINISHED then
					local var_16_18 = var_16_5:getFinishTaskById(iter_16_5[2]) ~= nil

					var_16_13 = var_16_18
					var_16_6[var_16_7].hasTaskCondition = true
					var_16_6[var_16_7].taskConditionFinished = var_16_18

					if not var_16_18 and iter_16_5[3] and iter_16_5[3] ~= "" then
						var_16_6[var_16_7].taskConditionTextKey = iter_16_5[3]
					end
				end

				table.insert(var_16_12, var_16_13)

				var_16_8 = var_16_8 and var_16_13
			end

			var_16_6[var_16_7].conditionFinishedList = var_16_12
		end

		if var_16_11 then
			var_16_9 = var_16_0.READED
		elseif var_16_8 then
			var_16_9 = var_16_0.ACTIVE
		end

		var_16_6[var_16_7].status = var_16_9

		if var_16_9 == var_16_0.ACTIVE then
			var_16_3 = true

			if arg_16_1 then
				break
			end
		end
	end

	return var_16_6, var_16_1, var_16_2, var_16_3
end

function ActivitySpStoryNode:HasReadableStory()
	if not self then
		return false
	end

	local var_18_0 = self:getConfig("config_client").storys

	if not var_18_0 then
		return false
	end

	local var_18_1 = {}

	for iter_18_0, iter_18_1 in ipairs(var_18_0) do
		table.insert(var_18_1, ActivitySpStoryNode.New({
			configId = iter_18_1
		}))
	end

	local var_18_2, var_18_3, var_18_4, var_18_5 = ActivitySpStoryNode.CalcNodesStatus(var_18_1, true)

	return var_18_5
end

function ActivitySpStoryNode:GetOptionBranchByStoryName(arg_19_1)
	local var_19_0

	for iter_19_0, iter_19_1 in pairs(pg.activity_sp_story) do
		if iter_19_1.story == self then
			var_19_0 = iter_19_0
		end
	end

	local var_19_1

	for iter_19_2, iter_19_3 in pairs(pg.activity_sp_story) do
		if iter_19_3.lock then
			_.each(iter_19_3.lock, function(arg_20_0)
				if arg_20_0[1] == ActivitySpStoryNode.CONDITION.PRE_OPTION and arg_20_0[2] == var_19_0 and arg_20_0[3] == arg_19_1 then
					var_19_1 = iter_19_3
				end
			end)
		end
	end

	return nil
end

return ActivitySpStoryNode
