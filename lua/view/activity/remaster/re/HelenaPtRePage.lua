local HelenaPtRePage = class("HelenaPtRePage", import("view.activity.CorePage.CorePageNewPtTemplatePage"))

function HelenaPtRePage:Ctor(arg_1_1, arg_1_2, arg_1_3)
	HelenaPtRePage.super.Ctor(self, arg_1_1, arg_1_2, arg_1_3)
	ActivityRemasterUtil.AdapterCoreScene(self, arg_1_1, arg_1_2, arg_1_3)
end

function HelenaPtRePage:UpdateAward(arg_2_1, arg_2_2)
	local var_2_0 = self.awardList[arg_2_1 + 1].drop

	updateDrop(arg_2_2:Find("icon"), self.awardList[arg_2_1 + 1].drop)
	setText(arg_2_2:Find("pt"), self.awardList[arg_2_1 + 1].target)

	local var_2_1 = arg_2_1 + 1 <= self.ptData:GetLevel()
	local var_2_2 = not var_2_1 and arg_2_1 + 1 <= self.ptData:GetMaxAvailableTargetIndex()
	local var_2_3 = not var_2_1 and not var_2_2

	setActive(arg_2_2:Find("got"), var_2_1)
	setActive(arg_2_2:Find("get"), var_2_2)
	setActive(arg_2_2:Find("lock"), not var_2_2)
	setActive(arg_2_2:Find("lock/lock"), var_2_3)
	onButton(self, arg_2_2, function()
		self:emit(BaseUI.ON_DROP, var_2_0)
	end, SFX_PANEL)
end

function HelenaPtRePage:OnFirstFlush()
	HelenaPtRePage.super.OnFirstFlush(self)
	self:UpdateTime()
end

function HelenaPtRePage:UpdateTime()
	ActivityRemasterUtil.UpdateTime(self)
end

return HelenaPtRePage
