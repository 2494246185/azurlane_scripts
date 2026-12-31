local EducateCharGroupPage = class("EducateCharGroupPage", import("view.base.BaseEventLogic"))

function EducateCharGroupPage:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function EducateCharGroupPage:Ctor(arg_2_1, arg_2_2, arg_2_3)
	pg.DelegateInfo.New(self)
	EducateCharGroupPage.super.Ctor(self, arg_2_2)

	self.contextData = arg_2_3
	self.tf = arg_2_1
	self.go = arg_2_1.gameObject
	self.confirmBtn = findTF(arg_2_1, "confirm_btn")
	self.cancelBtn = findTF(arg_2_1, "cancel_btn")
	self.uiItemList = UIItemList.New(findTF(arg_2_1, "main/list"), findTF(arg_2_1, "main/list/tpl"))
	self.tabItemList = UIItemList.New(findTF(arg_2_1, "tab/list"), findTF(arg_2_1, "tab/list/tpl"))
	self.profileBtn = findTF(arg_2_1, "right/icon")
	self.animation = arg_2_1:GetComponent(typeof(Animation))
	self.dftAniEvent = arg_2_1:GetComponent(typeof(DftAniEvent))
	self.timers = {}

	self:RegisterEvent()
end

function EducateCharGroupPage:RegisterEvent()
	onButton(self, self.profileBtn, function()
		self:emit(EducateCharDockMediator.GO_PROFILE, self.selectedCharacterId)
	end, SFX_PANEL)
	self:bind(EducateCharDockScene.MSG_CLEAR_TIP, function(arg_5_0, arg_5_1)
		self:FlushList(self.selectedId)
	end)
end

function EducateCharGroupPage:Update()
	self:InitData()
	self:InitTabs()
	self:InitList()
	self:CheckChangeFormShop()
end

function EducateCharGroupPage:Show()
	setActive(self.tf, true)
end

function EducateCharGroupPage:Hide()
	setActive(self.tf, false)
	self:RemoveAllTimer()
end

function EducateCharGroupPage:GetSelectedId()
	return getProxy(PlayerProxy):getRawData():GetEducateCharacter()
end

function EducateCharGroupPage:GetSelectedCharacterId()
	local var_10_0 = self:GetSelectedId()

	for iter_10_0, iter_10_1 in ipairs(self.characterList) do
		if iter_10_1:IsSelected((self.contextData.tbSkinId or nil) and NewEducateHelper.GetSecIdBySkinId(self.contextData.tbSkinId)) then
			return iter_10_0
		end
	end

	for iter_10_2, iter_10_3 in ipairs(self.characterList) do
		if not iter_10_3:IsLock() then
			return iter_10_2
		end
	end
end

function EducateCharGroupPage:InitData()
	self.characterList = NewEducateHelper.GetEducateCharacterList()
	self.selectedCharacterId = self:GetSelectedCharacterId()
	self.selectedId = self:GetSelectedId()
end

function EducateCharGroupPage:CheckChangeFormShop()
	if not self.contextData.tbSkinId then
		return
	end

	local var_12_0 = pg.secretary_special_ship[NewEducateHelper.GetSecIdBySkinId(self.contextData.tbSkinId)].group

	for iter_12_0, iter_12_1 in ipairs(self.characterList) do
		if iter_12_1.id == self.characterList[self.selectedCharacterId].id then
			self:emit(EducateCharDockScene.ON_SELECT, iter_12_1:GetGroupById(var_12_0), self.selectedId)

			return
		end
	end
end

function EducateCharGroupPage:InitTabs()
	self.tabItemList:make(function(arg_14_0, arg_14_1, arg_14_2)
		local var_14_0 = arg_14_1 + 1
		local var_14_1 = self.characterList[arg_14_1 + 1]

		if arg_14_0 == UIItemList.EventUpdate then
			setActive(arg_14_2:Find("lock"), var_14_1:IsLock())
			setActive(arg_14_2:Find("border/selected"), arg_14_1 + 1 == self.selectedCharacterId)
			setActive(arg_14_2:Find("border/normal"), arg_14_1 + 1 ~= self.selectedCharacterId)
			setActive(arg_14_2:Find("tip"), var_14_1:ShouldTip())
		elseif arg_14_0 == UIItemList.EventInit then
			GetImageSpriteFromAtlasAsync("qicon/" .. var_14_1:GetDefaultFrame(), "", arg_14_2:Find("frame"))
			onButton(self, arg_14_2, function()
				if var_14_1:IsLock() then
					pg.TipsMgr.GetInstance():ShowTips(i18n("secretary_special_character_unlock"))

					return
				end

				if var_14_0 ~= self.selectedCharacterId then
					self.selectedCharacterId = var_14_0

					self.tabItemList:align(#self.characterList)
					self:InitList()
				end
			end)
		end
	end)
	self.tabItemList:align(#self.characterList)
end

function EducateCharGroupPage:InitList()
	self.cards = {}

	local var_16_0 = self.characterList[self.selectedCharacterId]:GetGroupList()

	table.sort(var_16_0, function(arg_17_0, arg_17_1)
		return arg_17_0:GetSortWeight() < arg_17_1:GetSortWeight()
	end)
	self:RemoveAllTimer()
	self.uiItemList:make(function(arg_18_0, arg_18_1, arg_18_2)
		if arg_18_0 == UIItemList.EventUpdate then
			self:InitCard(arg_18_2, var_16_0[arg_18_1 + 1], arg_18_1)
			self:UpdateCard(arg_18_2, var_16_0[arg_18_1 + 1])

			self.cards[arg_18_2] = var_16_0[arg_18_1 + 1]
		end
	end)
	self.uiItemList:align(#var_16_0)
end

function EducateCharGroupPage:FlushList(arg_19_1)
	self.selectedId = arg_19_1

	self:InitList()
	self.tabItemList:align(#self.characterList)
end

function EducateCharGroupPage:InitCard(arg_20_1, arg_20_2, arg_20_3)
	local var_20_0 = arg_20_1:Find("anim_root")
	local var_20_1 = arg_20_2:IsSp()

	setActive(var_20_0:Find("bg"), not var_20_1)
	setActive(var_20_0:Find("sp_bg"), var_20_1)
	setActive(var_20_0:Find("mask"), not var_20_1)
	setActive(var_20_0:Find("sp_mask"), var_20_1)
	setActive(var_20_0:Find("sp"), var_20_1)
	setActive(var_20_0:Find("label"), not var_20_1)
	setActive(var_20_0:Find("sp_label"), var_20_1)

	local var_20_2 = arg_20_2:GetShowPainting()

	if var_20_1 then
		self:GetLoader():GetPaintingPrefab({
			var_20_0:Find("sp_mask/painting"),
			var_20_2,
			"tb2"
		}, true, nil)
	else
		local var_20_3 = var_20_0:Find("label/Text"):GetComponent(typeof(Image))

		var_20_3.sprite = LoadSprite("ui/EducateDockUI_atlas", arg_20_2:GetSpriteName())

		var_20_3:SetNativeSize()
		self:GetLoader():GetPaintingPrefab({
			var_20_0:Find("mask/painting"),
			var_20_2,
			"tb2"
		}, true, nil)
	end

	onButton(self, var_20_0, function()
		if self.doAnim then
			return
		end

		if arg_20_2:IsLock() then
			if pg.secretary_special_ship[arg_20_2.id].unlock_type == 4 then
				local var_21_0 = pg.secretary_special_ship[arg_20_2.id].unlock[1]

				if pg.ship_skin_template[pg.secretary_special_ship[arg_20_2.id].unlock[1]].shop_id ~= 0 then
					if Goods.Create({
						shop_id = pg.ship_skin_template[pg.secretary_special_ship[arg_20_2.id].unlock[1]].shop_id
					}, Goods.TYPE_SKIN):inTime() then
						local var_21_1 = {}

						if PLATFORM_CODE ~= PLATFORM_JP then
							table.insert(var_21_1, function(arg_22_0)
								pg.MsgboxMgr.GetInstance():ShowMsgBox({
									content = i18n("child2_secretary_skin_confirm"),
									onYes = arg_22_0
								})
							end)
						end

						seriesAsync(var_21_1, function()
							self:emit(EducateCharDockMediator.ON_SKIN_SHOP, var_21_0)
						end)

						return
					end
				end

				pg.TipsMgr.GetInstance():ShowTips(i18n("child2_secretary_skin_expire"))

				return
			end

			pg.TipsMgr.GetInstance():ShowTips(i18n("secretary_special_lock_tip"))

			return
		end

		self.doAnim = true

		self.dftAniEvent:SetEndEvent(function(arg_24_0)
			self.doAnim = nil

			self.dftAniEvent:SetEndEvent(nil)
			self:emit(EducateCharDockScene.ON_SELECT, arg_20_2, self.selectedId)
		end)
		self.animation:Play("anim_educate_chardock_grouppage_out")
	end, SFX_PANEL)
	setActive(var_20_0, false)

	self.timers[arg_20_3] = Timer.New(function()
		setActive(var_20_0, true)
		var_20_0:GetComponent(typeof(Animation)):Play("anim_educate_chardock_tpl")
	end, math.max(1e-05, arg_20_3 * 0.066), 1)

	self.timers[arg_20_3]:Start()
end

function EducateCharGroupPage:UpdateCard(arg_26_1, arg_26_2)
	local var_26_0 = arg_26_1:Find("anim_root")

	setActive(var_26_0:Find("lock"), arg_26_2:IsLock())
	setActive(var_26_0:Find("mark"), arg_26_2:IsSelected(self.selectedId))
	setScrollText(var_26_0:Find("lock/desc/Text"), arg_26_2:GetUnlockDesc())
	setActive(var_26_0:Find("tip"), arg_26_2:ShouldTip())
end

function EducateCharGroupPage:RemoveAllTimer()
	for iter_27_0, iter_27_1 in pairs(self.timers) do
		iter_27_1:Stop()

		iter_27_1 = nil
	end

	self.timers = {}
end

function EducateCharGroupPage:Destroy()
	for iter_28_0, iter_28_1 in pairs(self.cards or {}) do
		local var_28_1 = iter_28_1:IsSp() and iter_28_0:Find("sp_mask/painting") or iter_28_0:Find("mask/painting")
		local var_28_2 = iter_28_1:GetShowPainting()

		self:GetLoader():RemoveInst(var_28_1)
	end

	pg.DelegateInfo.Dispose(self)
	self.dftAniEvent:SetEndEvent(nil)
	self:RemoveAllTimer()
end

return EducateCharGroupPage
