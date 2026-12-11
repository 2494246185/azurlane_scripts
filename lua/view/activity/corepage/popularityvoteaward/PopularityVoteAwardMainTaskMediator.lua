local PopularityVoteAwardMainTaskMediator = class("PopularityVoteAwardMainTaskMediator", import("view.base.ContextMediator"))

PopularityVoteAwardMainTaskMediator.ON_TASK_SUBMIT_ONESTEP = "PopularityVoteAwardMainTaskMediator.ON_TASK_SUBMIT_ONESTEP"

function PopularityVoteAwardMainTaskMediator:register()
	self:bind(PopularityVoteAwardMainTaskMediator.ON_TASK_SUBMIT_ONESTEP, function(arg_2_0, arg_2_1, arg_2_2, arg_2_3)
		self:sendNotification(GAME.SUBMIT_ACTIVITY_TASK, {
			act_id = arg_2_1,
			task_ids = arg_2_2,
			awardCallback = function()
				if arg_2_3 then
					arg_2_3(true)
				end
			end
		})
	end)
end

function PopularityVoteAwardMainTaskMediator:listNotificationInterests()
	return {
		ActivityProxy.ACTIVITY_UPDATED,
		TaskProxy.TASK_ADDED,
		TaskProxy.TASK_UPDATED,
		TaskProxy.TASK_REMOVED,
		TaskProxy.TASK_DELETE
	}
end

function PopularityVoteAwardMainTaskMediator:handleNotification(arg_5_1)
	local var_5_0 = arg_5_1:getName()
	local var_5_1 = arg_5_1:getBody()

	if var_5_0 == ActivityProxy.ACTIVITY_UPDATED then
		if self.viewComponent.ptAct and self.viewComponent.ptAct.id == var_5_1.id then
			self.viewComponent.ptAct = var_5_1

			self.viewComponent.ptData:Update(var_5_1)
			self.viewComponent:UpdatePtList()
		end
	elseif var_5_0 == TaskProxy.TASK_ADDED or var_5_0 == TaskProxy.TASK_UPDATED or var_5_0 == TaskProxy.TASK_REMOVED or var_5_0 == TaskProxy.TASK_DELETE then
		if self.viewComponent.taskAct and table.contains(self.viewComponent.taskAct:getConfig("config_data"), var_5_1.id) then
			self.viewComponent:UpdateTaskList()
		end
	end
end

return PopularityVoteAwardMainTaskMediator
