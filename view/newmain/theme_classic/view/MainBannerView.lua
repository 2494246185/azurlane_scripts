local MainBannerView = class("MainBannerView", import("...base.MainBaseView"))

function MainBannerView:Ctor(arg_1_1, arg_1_2)
	MainBannerView.super.Ctor(self, arg_1_1, arg_1_2)

	self.scrollSnap = BannerScrollRect.New(findTF(arg_1_1, "mask/content"), findTF(arg_1_1, "dots"))
	self.downloadmgr = BulletinBoardMgr.Inst
	self.rawImages = {}
	self.imageTrs = {}
end

function MainBannerView:Init()
	local var_2_0 = getProxy(ActivityProxy):getBannerDisplays()

	self:UpdateItems(var_2_0)

	self.banners = var_2_0 or {}
end

function MainBannerView:Refresh()
	if not self.banners then
		return
	end

	local var_3_0 = getProxy(ActivityProxy):getBannerDisplays()

	if #self.banners ~= #var_3_0 or _.any(var_3_0, function(arg_4_0)
		return not table.contains(self.banners, arg_4_0)
	end) then
		self:Clear()
		self:Init()
	else
		self.scrollSnap:Resume()
	end
end

function MainBannerView:UpdateItems(arg_5_1)
	for iter_5_0 = 0, #arg_5_1 - 1 do
		local var_5_0 = arg_5_1[iter_5_0 + 1]
		local var_5_1 = self.scrollSnap:AddChild()

		self:UpdateItemImage(arg_5_1[iter_5_0 + 1], var_5_1)
		setActive(findTF(var_5_1, "red"), var_5_0.type == 3 and tonumber(var_5_0.param) == nil and getProxy(ActivityProxy):readyToAchieveByType(ActivityConst.ACTIVITY_TYPE_LEVELAWARD))
		onButton(self, var_5_1, function()
			self:Tracking(var_5_0.id)
			MainBaseActivityBtn.Skip(self, var_5_0)
		end, SFX_MAIN)
	end

	self.scrollSnap:SetUp()
end

function MainBannerView:GetItemPicPath(arg_7_1)
	if PLATFORM_CODE == PLATFORM_CH and HXSet.isHx() then
		local var_7_0 = pg.SdkMgr.GetInstance():GetChannelUIDIncludeHarmony()
		local var_7_1 = arg_7_1.pic_hx or {}

		if #var_7_1 <= 0 then
			return arg_7_1.pic
		end

		local var_7_2 = _.detect(var_7_1, function(arg_8_0)
			return arg_8_0[1] == var_7_0
		end)

		if not var_7_2 then
			return arg_7_1.pic
		end

		do return var_7_2[2] or arg_7_1.pic end
		return
	end

	return arg_7_1.pic
end

function MainBannerView:UpdateItemImage(arg_9_1, arg_9_2)
	local var_9_0 = arg_9_2:Find("texture")
	local var_9_1 = arg_9_2:Find("image")
	local var_9_2 = self:GetItemPicPath(arg_9_1)
	local var_9_3 = StringStartsWith(var_9_2, "https://") or StringStartsWith(var_9_2, "http://")

	setActive(var_9_0, var_9_3)
	setActive(var_9_1, not var_9_3)

	if var_9_3 then
		self.downloadmgr:GetTexture("main_banner", "1", var_9_2, UnityEngine.Events.UnityAction_UnityEngine_Texture(function(arg_10_0)
			if self.exited or IsNil(var_9_0) then
				return
			end

			local var_10_0 = var_9_0:GetComponent(typeof(RawImage))

			var_10_0.texture = arg_10_0

			table.insert(self.rawImages, var_10_0)
		end))
	else
		self:ReturnItemPrefabCache(var_9_1)

		if HXSet.isHx() and checkABExist(var_9_2 .. "_hx") then
			var_9_2 = var_9_2 .. "_hx"
		end

		self:GetLoader():RegisterInst(var_9_1, self:GetLoader():GetPrefab("MainUIBanner/" .. var_9_2, "", true, function(arg_11_0)
			setParent(arg_11_0.transform, var_9_1)
			onNextTick(function()
				self:LayoutBannerItem(arg_11_0)
			end)

			local var_11_0 = arg_11_0.transform:Find("Text")

			setText(var_11_0, self:GetBannerShowTimeStr(arg_9_1, (self:IsImpactFont(var_11_0))))
		end))
	end

	self.imageTrs[var_9_1] = true
end

function MainBannerView:IsImpactFont(arg_13_1)
	return arg_13_1:GetComponent(typeof(Text)).font.name == pg.FontMgr.FONT_NAME_IMPACT
end

function MainBannerView:LayoutBannerItem(arg_14_1)
	arg_14_1.transform.localScale = Vector3(1, 1, 1)
	arg_14_1.transform.anchorMin = Vector2.zero
	arg_14_1.transform.anchorMax = Vector2.one
	arg_14_1.transform.offsetMin = Vector2.zero
	arg_14_1.transform.offsetMax = Vector2.zero
end

function MainBannerView:WhenRecycleBanner(arg_15_1)
	return
end

function MainBannerView:ReturnItemPrefabCache(arg_16_1)
	eachChild(arg_16_1, function(arg_17_0)
		self:WhenRecycleBanner(arg_17_0.gameObject)
	end)
	self:GetLoader():RemoveInst(arg_16_1)
end

local function var_0_1(arg_18_0)
	if arg_18_0.time == "stop" then
		return true
	end

	if arg_18_0.param[1] == "scene get boat" and arg_18_0.param[2].projectName == "new" then
		return true
	end

	if arg_18_0.param[1] == "scene charge" and arg_18_0.param[2].wrap == 2 then
		return true
	end

	if arg_18_0.param[1] == "scene shop" and arg_18_0.param[2].wrap == "shopstreet" then
		return true
	end

	return false
end

function MainBannerView:GetBannerShowTimeStr(arg_19_1, arg_19_2)
	local var_19_0 = ""

	if var_0_1(arg_19_1) then
		local var_19_1 = getProxy(ActivityRemasterProxy):GetActivaingReamsterData()

		if var_19_1 then
			var_19_0 = var_19_1:GetActivityTimeDescByBanner(arg_19_1.id, arg_19_2)
		end
	end

	return var_19_0
end

function MainBannerView:Tracking(arg_20_1)
	pg.GameTrackerMgr.GetInstance():Record(GameTrackerBuilder.BuildTouchBanner(arg_20_1))
end

function MainBannerView:GetDirection()
	return Vector2(1, 0)
end

function MainBannerView:Disable()
	self.scrollSnap:Pause()
end

function MainBannerView:Clear()
	self.scrollSnap:Reset()
end

function MainBannerView:Dispose()
	MainBannerView.super.Dispose(self)

	for iter_24_0, iter_24_1 in ipairs(self.rawImages) do
		iter_24_1.texture = nil
	end

	self.rawImages = nil

	for iter_24_2, iter_24_3 in pairs(self.imageTrs) do
		self:ReturnItemPrefabCache(iter_24_2)
	end

	self.imageTrs = nil

	self:Clear()
	self.scrollSnap:Dispose()

	self.scrollSnap = nil
	self.exited = true
	self.downloadmgr = nil
end

return MainBannerView
