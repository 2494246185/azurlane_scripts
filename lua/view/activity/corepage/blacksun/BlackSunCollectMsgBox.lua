local BlackSunCollectMsgBox = class("BlackSunCollectMsgBox", import("view.activity.CorePage.VeritasAcademy.VeritasAcademyCollectMsgBox"))

function BlackSunCollectMsgBox:getUIName()
	return "BlackSunCollectMsgBox"
end

function BlackSunCollectMsgBox:Init()
	BlackSunCollectMsgBox.super.Init(self)
end

function BlackSunCollectMsgBox:Show(arg_3_1)
	BlackSunCollectMsgBox.super.Show(self, arg_3_1)

	local var_3_0 = self.iconTF:Find("icon_bg/frame")

	if not IsNil(var_3_0) then
		for iter_3_0 = 1, var_3_0.childCount do
			setActive(var_3_0:GetChild(iter_3_0 - 1), false)
		end
	end
end

return BlackSunCollectMsgBox
