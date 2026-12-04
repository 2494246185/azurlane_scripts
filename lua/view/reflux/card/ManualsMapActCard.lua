local ManualsMapActCard = class("ManualsMapActCard")

function ManualsMapActCard:Ctor(arg_1_1)
	pg.DelegateInfo.New(self)

	self._go = arg_1_1
	self._tf = arg_1_1.transform
	self.goBtn = self._tf:Find("go")
	self.gotTF = self._tf:Find("got")
	self.maskTF = self._tf:Find("mask")
	self.bannerTF = self._tf:Find("banner")
	self.limitTF = self._tf:Find("limit")
	self.permanentTF = self._tf:Find("permanent")
	self.awardsTF = self._tf:Find("award")
	self.bannerPrefab = nil
	self.bannerPrefabName = nil
	self.bannerVersion = 0

	setText(self.awardsTF:Find("Text"), i18n("word_reward_preview"))
end

function ManualsMapActCard:ReturnBannerPrefab()
	if not self.bannerPrefab then
		return
	end

	setActive(tf(self.bannerPrefab):Find("Text"), true)
	pg.PoolMgr.GetInstance():ReturnPrefab("MainUIBanner/" .. self.bannerPrefabName, "", self.bannerPrefab)

	self.bannerPrefab = nil
	self.bannerPrefabName = nil
end

function ManualsMapActCard:LoadBannerPrefab(arg_3_1)
	if not pg.activity_banner[arg_3_1] then
		return
	end

	local var_3_0 = pg.activity_banner[arg_3_1].pic

	if HXSet.isHx() and checkABExist(var_3_0 .. "_hx") then
		var_3_0 = var_3_0 .. "_hx"
	end

	self.bannerVersion = self.bannerVersion + 1

	local var_3_1 = self.bannerVersion

	pg.PoolMgr.GetInstance():GetPrefab("MainUIBanner/" .. var_3_0, "", true, function(arg_4_0)
		if self.disposed or var_3_1 ~= self.bannerVersion then
			pg.PoolMgr.GetInstance():ReturnPrefab("MainUIBanner/" .. var_3_0, "", arg_4_0)

			return
		end

		self:ReturnBannerPrefab()
		setParent(arg_4_0.transform, self.bannerTF)

		arg_4_0.transform.localScale = Vector3(1, 1, 1)
		arg_4_0.transform.anchorMin = Vector2.zero
		arg_4_0.transform.anchorMax = Vector2.one
		arg_4_0.transform.offsetMin = Vector2.zero
		arg_4_0.transform.offsetMax = Vector2.zero
		self.bannerPrefab = arg_4_0
		self.bannerPrefabName = var_3_0

		setActive(tf(self.bannerPrefab):Find("Text"), false)
	end)
end

function ManualsMapActCard:SetAwardClickFunc(arg_5_1)
	self.onAwardClick = arg_5_1
end

function ManualsMapActCard:Update(arg_6_1)
	self.data = arg_6_1
	self.type = arg_6_1.type
	self.config = arg_6_1.config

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
		self.bannerVersion = self.bannerVersion + 1

		self:ReturnBannerPrefab()
		setText(self.permanentTF:Find("title/Image/Text"), self.config.name)
		GetImageSpriteFromAtlasAsync("activitybanner/" .. self.config.bg, "", self.bannerTF)
	end

	local var_6_0 = arg_6_1.drops

	setActive(self.awardsTF, #arg_6_1.drops > 0)
	UIItemList.StaticAlign(self.awardsTF:Find("view/list"), self.awardsTF:Find("view/list/tpl"), #var_6_0, function(arg_7_0, arg_7_1, arg_7_2)
		if arg_7_0 == UIItemList.EventUpdate then
			local var_7_0 = var_6_0[arg_7_1 + 1]

			updateDrop(arg_7_2:Find("IconTpl"), var_6_0[arg_7_1 + 1])
			onButton(self, arg_7_2, function()
				existCall(self.onAwardClick(var_7_0))
			end, SFX_PANEL)
			setActive(arg_7_2:Find("Mask"), RefluxSummaryView.ExistDrop(var_6_0[arg_7_1 + 1]))
		end
	end)
end

function ManualsMapActCard:Dispose()
	self.disposed = true
	self.bannerVersion = self.bannerVersion + 1

	self:ReturnBannerPrefab()
	pg.DelegateInfo.Dispose(self)
end

return ManualsMapActCard
