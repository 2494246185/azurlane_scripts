local VeritasAcademyCollectMsgBox = class("VeritasAcademyCollectMsgBox", import("view.base.BaseSubView"))

function VeritasAcademyCollectMsgBox:getUIName()
	return "VeritasAcademyCollectMsgBox"
end

function VeritasAcademyCollectMsgBox:OnLoaded()
	self.bg = self._tf:Find("bg")
	self.btnClose = self._tf:Find("window/top/btnBack")

	onButton(self, self.btnClose, function()
		self:Hide()
	end, SOUND_BACK)
	onButton(self, self.bg, function()
		self:Hide()
	end, SOUND_BACK)
end

function VeritasAcademyCollectMsgBox:OnInit()
	self.window = self._tf:Find("window")
	self.page = self._tf:Find("window/page")
	self.title = self.page:Find("name_mask/name")
	self.owner = self.page:Find("owner")

	setText(self.owner:Find("title"), i18n("collect_page_got"))

	self.ownerLimit = self.page:Find("owner_limit")

	setText(self.ownerLimit:Find("title"), i18n("collect_page_got"))

	self.iconTF = self.page:Find("left/IconTpl")
	self.ownTF = self.page:Find("left/own")
	self.detailTF = self.page:Find("left/detail")
	self.desc = self.page:Find("content/desc")
	self.list = self.window:Find("skipable_list")
	self.tpl = self.list:Find("tpl")
end

function VeritasAcademyCollectMsgBox:Show(arg_6_1)
	VeritasAcademyCollectMsgBox.super.Show(self)
	pg.UIMgr.GetInstance():BlurPanel(self._tf, {
		staticBlur = true
	})

	local var_6_0 = Drop.New({
		type = arg_6_1.drop_type,
		id = arg_6_1.drop_id
	})

	updateDrop(self.iconTF, var_6_0)
	UpdateOwnDisplay(self.ownTF, var_6_0)
	changeToScrollText(self.title, var_6_0.cfg.name)
	setText(self.desc, var_6_0.desc)

	if arg_6_1.show_type == Msgbox4LinkCollectGuide.SHOW_TYPE_NORMAL then
		setActive(self.owner, true)
		setActive(self.ownerLimit, false)
		setText(self.owner:Find("Text"), arg_6_1.count)
	elseif arg_6_1.show_type == Msgbox4LinkCollectGuide.SHOW_TYPE_LIMIT then
		setActive(self.owner, false)
		setActive(self.ownerLimit, true)
		setText(self.ownerLimit:Find("Text"), arg_6_1.count .. "/" .. (arg_6_1.count_limit or 0))
	end

	UIItemList.StaticAlign(self.list, self.tpl, #arg_6_1.skipable_list, function(arg_7_0, arg_7_1, arg_7_2)
		if arg_7_0 == UIItemList.EventUpdate then
			local var_7_0 = arg_6_1.skipable_list[arg_7_1 + 1][1]
			local var_7_1 = arg_6_1.skipable_list[arg_7_1 + 1][2]

			changeToScrollText(arg_7_2:Find("mask/title"), arg_6_1.skipable_list[arg_7_1 + 1][3])
			onButton(self, arg_7_2:Find("skip_btn"), function()
				if var_7_0 == Msgbox4LinkCollectGuide.SKIP_TYPE_SCENE then
					pg.m02:sendNotification(GAME.GO_SCENE, var_7_1[1], var_7_1[2] or {})
				elseif var_7_0 == Msgbox4LinkCollectGuide.SKIP_TYPE_ACTIVITY then
					pg.m02:sendNotification(GAME.GO_SCENE, SCENE.ACTIVITY, {
						id = var_7_1
					})
				end

				self:Hide()
			end, SFX_PANEL)
			Canvas.ForceUpdateCanvases()
		end
	end)
end

function VeritasAcademyCollectMsgBox:Hide()
	if self:isShowing() then
		VeritasAcademyCollectMsgBox.super.Hide(self)
		pg.UIMgr.GetInstance():UnOverlayPanel(self._tf, self._parentTf)
	end
end

return VeritasAcademyCollectMsgBox
