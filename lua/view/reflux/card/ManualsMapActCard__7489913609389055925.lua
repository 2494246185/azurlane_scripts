local ManualsMapActCard = class("ManualsMapActCard")

function ManualsMapActCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function ManualsMapActCard:Ctor(arg_2_1)
	pg.DelegateInfo.New(self)

	self._go = arg_2_1
	self._tf = arg_2_1.transform
	self.goBtn = self._tf:Find("go")
	self.gotTF = self._tf:Find("got")
	self.maskTF = self._tf:Find("mask")
	self.bannerTF = self._tf:Find("banner")
	self.limitTF = self._tf:Find("limit")
	self.permanentTF = self._tf:Find("permanent")
	self.awardsTF = self._tf:Find("award")

	setText(self.awardsTF:Find("Text"), i18n("word_reward_preview"))
end

function ManualsMapActCard:ReturnBannerPrefab()
	eachChild(self.bannerTF, function(arg_4_0)
		setActive(arg_4_0:Find("Text"), true)
	end)
	self:GetLoader():RemoveInst(self.bannerTF)
end

function ManualsMapActCard:LoadBannerPrefab(arg_5_1)
	if not pg.activity_banner[arg_5_1] then
		return
	end

	local var_5_0 = pg.activity_banner[arg_5_1].pic

	if HXSet.isHx() and checkABExist(var_5_0 .. "_hx") then
		var_5_0 = var_5_0 .. "_hx"
	end

	self:ReturnBannerPrefab()
	self:GetLoader():RegisterInst(self.bannerTF, self:GetLoader():GetPrefab("MainUIBanner/" .. var_5_0, "", true, function(arg_6_0)
		setParent(arg_6_0.transform, self.bannerTF)

		arg_6_0.transform.localScale = Vector3(1, 1, 1)
		arg_6_0.transform.anchorMin = Vector2.zero
		arg_6_0.transform.anchorMax = Vector2.one
		arg_6_0.transform.offsetMin = Vector2.zero
		arg_6_0.transform.offsetMax = Vector2.zero

		setActive(arg_6_0.transform:Find("Text"), false)
	end))
end

function ManualsMapActCard:SetAwardClickFunc(arg_7_1)
	self.onAwardClick = arg_7_1
end

function ManualsMapActCard:Update(arg_8_1)
	self.data = arg_8_1
	self.type = arg_8_1.type
	self.config = arg_8_1.config

	setActive(self.gotTF, self.data.isFinished)
	setActive(self.maskTF, self.data.isFinished)
	setActive(self.goBtn, not self.data.isFinished)
	setActive(self.limitTF:Find("Image"), not self.data.isFinished)
	setActive(self.permanentTF:Find("Image"), not self.data.isFinished)
	setActive(self.limitTF, self.type == RefluxSummaryView.TYPE.LIMIT_TIME)
	setActive(self.permanentTF, self.type == RefluxSummaryView.TYPE.RE_MAP)

	if self.type == RefluxSummaryView.TYPE.LIMIT_TIME then
		setText(self.limitTF:Find("title/Image/Text"), getProxy(ActivityProxy):getActivityById(self.config.active_teamplate_id):GetActivityTimeStr())
		self:LoadBannerPrefab(self.config.banner)
	elseif self.type == RefluxSummaryView.TYPE.RE_MAP then
		self:ReturnBannerPrefab()
		setText(self.permanentTF:Find("title/Image/Text"), self.config.name)
		GetImageSpriteFromAtlasAsync("activitybanner/" .. self.config.bg, "", self.bannerTF)
	end

	local var_8_0 = arg_8_1.drops

	setActive(self.awardsTF, #arg_8_1.drops > 0)
	UIItemList.StaticAlign(self.awardsTF:Find("view/list"), self.awardsTF:Find("view/list/tpl"), #var_8_0, function(arg_9_0, arg_9_1, arg_9_2)
		if arg_9_0 == UIItemList.EventUpdate then
			local var_9_0 = var_8_0[arg_9_1 + 1]

			updateDrop(arg_9_2:Find("IconTpl"), var_8_0[arg_9_1 + 1])
			onButton(self, arg_9_2, function()
				existCall(self.onAwardClick(var_9_0))
			end, SFX_PANEL)
			setActive(arg_9_2:Find("Mask"), RefluxSummaryView.ExistDrop(var_8_0[arg_9_1 + 1]))
		end
	end)
end

function ManualsMapActCard:Dispose()
	self:ReturnBannerPrefab()
	pg.DelegateInfo.Dispose(self)
end

return ManualsMapActCard
