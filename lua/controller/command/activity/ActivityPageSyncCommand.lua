local ActivityPageSyncCommand = class("ActivityPageSyncCommand", pm.SimpleCommand)

ActivityPageSyncCommand.PAGE_ADD = "ActivityPageSyncCommand.PAGE_ADD"
ActivityPageSyncCommand.PAGE_REMOVE = "ActivityPageSyncCommand.PAGE_REMOVE"

local var_0_1 = {
	"ActivityMediator",
	"CoreActivityMainMediator"
}

function ActivityPageSyncCommand:execute(arg_1_1)
	local var_1_0 = arg_1_1:getBody() or {}
	local var_1_1 = ActivityConst.PageSyncPolicy[var_1_0.reason]

	assert(ActivityConst.PageSyncPolicy[var_1_0.reason], "ActivityPageSyncCommand without policy:" .. tostring(var_1_0.reason))

	local var_1_2 = var_1_0.addIds or {}
	local var_1_3 = var_1_0.removeIds or {}

	if #var_1_2 == 0 and #var_1_3 == 0 then
		return
	end

	self:sendNotification(ActivityProxy.UPDATED_TIP)

	if #var_1_2 > 0 then
		self:sendNotification(ActivityPageSyncCommand.PAGE_ADD, var_1_2)
	end

	if #var_1_3 > 0 then
		self:RemovePages(var_1_3, var_1_1)
	end
end

function ActivityPageSyncCommand:RemovePages(arg_2_1, arg_2_2)
	if arg_2_2.closeOpened then
		local var_2_0 = ActivityPageSyncCommand.GetLinkMediatorNames(arg_2_1)
		local var_2_1 = getProxy(ContextProxy):getCurrentContext()

		if var_2_1 and ActivityPageSyncCommand.HasMediator(var_2_1, ActivityPageSyncCommand.ToSet((ActivityPageSyncCommand.Concat(var_0_1, var_2_0)))) then
			local var_2_2 = {}

			var_2_2.tip = arg_2_2.tip and i18n(arg_2_2.tip)

			self:sendNotification(GAME.FORCE_RETURN_HOME, var_2_2)

			return
		end

		ActivityPageSyncCommand.RemoveFromStack(ActivityPageSyncCommand.ToSet(var_2_0))
	end

	self:sendNotification(ActivityPageSyncCommand.PAGE_REMOVE, arg_2_1)
end

function ActivityPageSyncCommand:GetLinkMediatorNames()
	local var_3_0 = {}
	local var_3_1 = getProxy(ActivityProxy)

	for iter_3_0, iter_3_1 in ipairs(self) do
		table.insertto(var_3_0, var_3_1:getActivityById(iter_3_1):getConfig("config_client").linkMediators or {})
	end

	return var_3_0
end

function ActivityPageSyncCommand:RemoveFromStack()
	if not next(self) then
		return
	end

	local var_4_0 = getProxy(ContextProxy)
	local var_4_1 = {}

	for iter_4_0 = 1, var_4_0:getContextCount() - 1 do
		local var_4_2 = var_4_0:GetPrevContext(iter_4_0)

		if ActivityPageSyncCommand.IsMediatorIn(var_4_2, self) then
			table.insert(var_4_1, var_4_2)
		else
			ActivityPageSyncCommand.RemoveChildren(var_4_2, self)
		end
	end

	for iter_4_1, iter_4_2 in ipairs(var_4_1) do
		var_4_0:RemoveContext(iter_4_2)
	end
end

function ActivityPageSyncCommand:RemoveChildren(arg_5_1)
	for iter_5_0 = #self.children, 1, -1 do
		if ActivityPageSyncCommand.IsMediatorIn(self.children[iter_5_0], arg_5_1) then
			self:removeChild(self.children[iter_5_0])
		else
			ActivityPageSyncCommand.RemoveChildren(self.children[iter_5_0], arg_5_1)
		end
	end
end

function ActivityPageSyncCommand:HasMediator(arg_6_1)
	if ActivityPageSyncCommand.IsMediatorIn(self, arg_6_1) then
		return true
	end

	for iter_6_0, iter_6_1 in ipairs(self.children) do
		if ActivityPageSyncCommand.HasMediator(iter_6_1, arg_6_1) then
			return true
		end
	end

	return false
end

function ActivityPageSyncCommand:IsMediatorIn(arg_7_1)
	return self.mediator ~= nil and arg_7_1[self.mediator.__cname] == true
end

function ActivityPageSyncCommand:ToSet()
	local var_8_0 = {}

	for iter_8_0, iter_8_1 in ipairs(self) do
		var_8_0[iter_8_1] = true
	end

	return var_8_0
end

function ActivityPageSyncCommand:Concat(arg_9_1)
	local var_9_0 = {}

	for iter_9_0, iter_9_1 in ipairs(self) do
		table.insert(var_9_0, iter_9_1)
	end

	for iter_9_2, iter_9_3 in ipairs(arg_9_1) do
		table.insert(var_9_0, iter_9_3)
	end

	return var_9_0
end

return ActivityPageSyncCommand
