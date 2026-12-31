local CowboyTownMediator = class("CowboyTownMediator", import("..TemplateMV.BackHillMediatorTemplate"))

CowboyTownMediator.MINI_GAME = "MINI_GAME"
CowboyTownMediator.TASK = "TASK"
CowboyTownMediator.EXPANSION = "EXPANSION"
CowboyTownMediator.STORY = "STORY"
CowboyTownMediator.SKIN = "SKIN"
CowboyTownMediator.MINI_GAME_ID = 28

function CowboyTownMediator:register()
	self:BindEvent()

	local var_1_0 = getProxy(ActivityProxy):getActivityByType(ActivityConst.ACTIVITY_TYPE_TOWN)

	assert(var_1_0, "Building Activity Not Found")

	self.activity = var_1_0

	self.viewComponent:UpdateActivity(var_1_0)
end

function CowboyTownMediator:BindEvent()
	CowboyTownMediator.super.BindEvent(self)
	self:bind(CowboyTownMediator.MINI_GAME, function()
		self:sendNotification(GAME.GO_MINI_GAME, CowboyTownMediator.MINI_GAME_ID)
	end)
	self:bind(CowboyTownMediator.STORY, function()
		self:addSubLayers(Context.New({
			mediator = TownSkinMediator,
			viewComponent = TownSkinPage
		}))
	end)
	self:bind(CowboyTownMediator.SKIN, function()
		self:sendNotification(GAME.GO_SCENE, SCENE.SKINSHOP)
	end)
	self:bind(CowboyTownMediator.EXPANSION, function()
		self:sendNotification(GAME.GO_SCENE, SCENE.TOWN)
	end)
	self:bind(CowboyTownMediator.TASK, function(arg_7_0, arg_7_1)
		self:addSubLayers(Context.New({
			mediator = SixYearUsTaskMediator,
			viewComponent = SixYearUsTaskScene
		}))
	end)
end

function CowboyTownMediator:listNotificationInterests()
	return {
		ActivityProxy.ACTIVITY_UPDATED,
		GAME.SUBMIT_ACTIVITY_TASK_DONE,
		ActivityPageSyncCommand.PAGE_ADD,
		ActivityPageSyncCommand.PAGE_REMOVE
	}
end

function CowboyTownMediator:handleNotification(arg_9_1)
	local var_9_0 = arg_9_1:getName()
	local var_9_1 = arg_9_1:getBody()

	if var_9_0 == ActivityProxy.ACTIVITY_UPDATED then
		if var_9_1:getConfig("type") == ActivityConst.ACTIVITY_TYPE_TownSkinStory then
			self.viewComponent:UpdateStoryView()
		end
	elseif var_9_0 == GAME.SUBMIT_ACTIVITY_TASK_DONE then
		self.viewComponent:UpdateTaskTips()
	elseif (var_9_0 == ActivityPageSyncCommand.PAGE_ADD or var_9_0 == ActivityPageSyncCommand.PAGE_REMOVE) and table.contains(var_9_1, CowboyTownBackHillScene.STORY_ACT_ID) then
		self.viewComponent:UpdateStoryView()
	end
end

return CowboyTownMediator
