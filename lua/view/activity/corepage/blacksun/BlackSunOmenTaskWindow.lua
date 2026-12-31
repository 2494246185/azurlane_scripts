local BlackSunOmenTaskWindow = class("BlackSunOmenTaskWindow", import("view.activity.CorePage.ShadowCity.ShadowCityOmenTaskWindow"))

function BlackSunOmenTaskWindow:getUIName()
	return "BlackSunOmenTaskWindow"
end

function BlackSunOmenTaskWindow:UpdateTaskItem(arg_2_1, arg_2_2, arg_2_3)
	BlackSunOmenTaskWindow.super.UpdateTaskItem(self, arg_2_1, arg_2_2, arg_2_3)

	local var_2_0 = self.taskProxy:getTaskById(self.taskGroup[arg_2_1][arg_2_2 + 1]) or self.taskProxy:getFinishTaskById(self.taskGroup[arg_2_1][arg_2_2 + 1])
	local var_2_1 = var_2_0 and var_2_0:getProgress() or 0
	local var_2_2 = pg.task_data_template[self.taskGroup[arg_2_1][arg_2_2 + 1]].target_num
	local var_2_3, var_2_4 = BlackSunOmenTaskWindow:GetProgressColor()

	var_2_1 = var_2_3 and setColorStr(var_2_1, var_2_3) or var_2_1
	var_2_2 = var_2_4 and setColorStr(var_2_2, var_2_4) or var_2_2

	setText(arg_2_3:Find("progressText"), var_2_1 .. "/" .. var_2_2)
end

function BlackSunOmenTaskWindow:GetProgressColor()
	return "#f26949", "#977872"
end

return BlackSunOmenTaskWindow
