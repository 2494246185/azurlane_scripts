local HelenaLoginRePage = class("HelenaLoginRePage", import("view.activity.CorePage.CoreLoginTemplatePage"))

function HelenaLoginRePage:Ctor(arg_1_1, arg_1_2, arg_1_3)
	HelenaLoginRePage.super.Ctor(self, arg_1_1, arg_1_2, arg_1_3)
	ActivityRemasterUtil.AdapterCoreScene(self, arg_1_1, arg_1_2, arg_1_3)
end

function HelenaLoginRePage:OnDataSetting()
	self.nday = 0
	self.taskProxy = getProxy(TaskProxy)
	self.taskGroup = self.activity:getConfig("config_data")
	self.preStory = self.activity:getConfig("config_client").firstStory

	if self.preStory ~= nil then
		pg.NewStoryMgr.GetInstance():Play(self.preStory)
	end

	return updateActivityTaskStatus(self.activity)
end

function HelenaLoginRePage:OnUpdateFlush()
	self.nday = self.activity.data3

	self:UpdateTime()
	self:PlayStory()

	if self.dayTF then
		setText(self.dayTF, self.nday .. "/" .. #self.taskGroup)
	end

	self.uilist:align(#self.taskGroup[self.nday])
end

function HelenaLoginRePage:PlayStory()
	local var_4_0 = self.activity:getConfig("config_client").story
	local var_4_1 = self.nday - 1

	if self.nday < 8 then
		if (self.taskProxy:getTaskById(self.taskGroup[self.nday][1]) or self.taskProxy:getFinishTaskById(self.taskGroup[self.nday][1])):getTaskStatus() == 2 and (self.taskProxy:getTaskById(self.taskGroup[self.nday][2]) or self.taskProxy:getFinishTaskById(self.taskGroup[self.nday][2])):getTaskStatus() == 2 then
			var_4_1 = var_4_1 + 1
		end
	end

	if checkExist(var_4_0, {
		var_4_1
	}, {
		1
	}) then
		pg.NewStoryMgr.GetInstance():Play(var_4_0[var_4_1][1])
	end
end

function HelenaLoginRePage:GetProgressColor()
	return "#466cd4", "#737373"
end

function HelenaLoginRePage:UpdateTime()
	ActivityRemasterUtil.UpdateTime(self)
end

return HelenaLoginRePage
