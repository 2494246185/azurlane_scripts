local BlackSunCollectMsgBox = class("BlackSunCollectMsgBox", import("view.activity.CorePage.VeritasAcademy.VeritasAcademyCollectMsgBox"))

function BlackSunCollectMsgBox:getUIName()
	return "BlackSunCollectMsgBox"
end

function BlackSunCollectMsgBox:Init()
	BlackSunCollectMsgBox.super.Init(self)
end

function BlackSunCollectMsgBox:Show(arg_3_1)
	BlackSunCollectMsgBox.super.Show(self, arg_3_1)
	pg.UIMgr.GetInstance():BlurPanel(self._tf, {
		staticBlur = true
	})

	local var_3_0 = Drop.New({
		type = arg_3_1.drop_type,
		id = arg_3_1.drop_id
	})

	updateDrop(self.iconTF, var_3_0)
	UpdateOwnDisplay(self.ownTF, var_3_0)
	changeToScrollText(self.title, var_3_0.cfg.name)
	setText(self.desc, var_3_0.desc)
	setActive(self.owner, false)
	setActive(self.ownerLimit, true)
	setText(self.ownerLimit:Find("Text"), arg_3_1.count .. "/" .. (arg_3_1.count_limit or 0))

	if #arg_3_1.skipable_list > 1 then
		self:setWindowSize(#arg_3_1.skipable_list - 1)
	end

	UIItemList.StaticAlign(self.list, self.tpl, #arg_3_1.skipable_list, function(arg_4_0, arg_4_1, arg_4_2)
		if arg_4_0 == UIItemList.EventUpdate then
			local var_4_0 = arg_3_1.skipable_list[arg_4_1 + 1][1]
			local var_4_1 = arg_3_1.skipable_list[arg_4_1 + 1][2]

			changeToScrollText(arg_4_2:Find("mask/title"), arg_3_1.skipable_list[arg_4_1 + 1][3])
			onButton(self, arg_4_2:Find("skip_btn"), function()
				if var_4_0 == BlackSunCollectMsgBox.SKIP_TYPE_SCENE then
					pg.m02:sendNotification(GAME.GO_SCENE, var_4_1[1], var_4_1[2] or {})
				elseif var_4_0 == BlackSunCollectMsgBox.SKIP_TYPE_ACTIVITY then
					pg.m02:sendNotification(GAME.GO_SCENE, SCENE.ACTIVITY, {
						id = var_4_1
					})
				end

				self:Hide()
			end, SFX_PANEL)
			Canvas.ForceUpdateCanvases()
		end
	end)

	local var_3_1 = self.iconTF:Find("icon_bg/frame")

	if not IsNil(var_3_1) then
		for iter_3_0 = 1, var_3_1.childCount do
			setActive(var_3_1:GetChild(iter_3_0 - 1), false)
		end
	end
end

return BlackSunCollectMsgBox
