local AppreciatePicViewLayer = class("AppreciatePicViewLayer", import("..base.BaseUI"))

function AppreciatePicViewLayer:getUIName()
	return "AppreciatePicViewUI"
end

function AppreciatePicViewLayer:init()
	self:findUI()
	self:initData()
	self:addListener()
	self:updatePanel()
end

function AppreciatePicViewLayer:didEnter()
	pg.UIMgr.GetInstance():BlurPanel(self._tf)
end

function AppreciatePicViewLayer:willExit()
	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf)
	self.resLoader:Clear()
end

function AppreciatePicViewLayer:findUI()
	setText(self.galleryPicSetLoadingTipText, i18n("loading_set_tip"))
	setText(self.mangaPicSetLoadingTipText, i18n("loading_set_tip"))
end

function AppreciatePicViewLayer:initData()
	self.resLoader = AutoLoader.New()
	self.curPicInfo = self.contextData.curPicInfo
	self.picInfoList = self.contextData.picInfoList
	self.isShowLikeBtn = self.contextData.isShowLikeBtn
	self.onPicSwitch = self.contextData.onPicSwitch
	self.curIndex = self:getPicInfoIndex(self.curPicInfo)
	self.loadingPicProxy = getProxy(LoadingPicProxy)

	self:addOpenList()
end

function AppreciatePicViewLayer:addListener()
	onButton(self, self.bg, function()
		self:closeView()
	end, SFX_PANEL)
	onButton(self, self.galleryAddLoadingBtn, function()
		self:addLoadingPic(self.curPicInfo)
	end, SFX_PANEL)
	onButton(self, self.galleryRemoveLoadingBtn, function()
		self:removeLoadingPic(self.curPicInfo)
	end, SFX_PANEL)
	onButton(self, self.mangaAddLoadingBtn, function()
		self:addLoadingPic(self.curPicInfo)
	end, SFX_PANEL)
	onButton(self, self.mangaRemoveLoadingBtn, function()
		self:removeLoadingPic(self.curPicInfo)
	end, SFX_PANEL)
	onButton(self, self.galleryAddLikeBtn, function()
		self:addLike(self.curPicInfo)
	end, SFX_PANEL)
	onButton(self, self.galleryRemoveLikeBtn, function()
		self:removeLike(self.curPicInfo)
	end, SFX_PANEL)
	onButton(self, self.mangaAddLikeBtn, function()
		self:addLike(self.curPicInfo)
	end, SFX_PANEL)
	onButton(self, self.mangaRemoveLikeBtn, function()
		self:removeLike(self.curPicInfo)
	end, SFX_PANEL)
	onButton(self, self.galleryPicImg, function()
		if self:isPicInfoLocked(self.curPicInfo) then
			GalleryConst.CheckLockTip(self.curPicInfo.id)

			return
		end

		self:openFullScreenLayer()
	end, SFX_PANEL)
	onButton(self, self.mangaPicImg, function()
		self:openFullScreenLayer()
	end, SFX_PANEL)
	addSlip(SLIP_TYPE_HRZ, self.galleryPicImg, function()
		self:switchToPrePic()
	end, function()
		self:switchToNextPic()
	end)
	addSlip(SLIP_TYPE_HRZ, self.mangaPicImg, function()
		self:switchToPrePic()
	end, function()
		self:switchToNextPic()
	end)
	onButton(self, self.galleryLeftBtn, function()
		self:switchToPrePic()
	end, SFX_PANEL)
	onButton(self, self.galleryRightBtn, function()
		self:switchToNextPic()
	end, SFX_PANEL)
	onButton(self, self.mangaLeftBtn, function()
		self:switchToPrePic()
	end, SFX_PANEL)
	onButton(self, self.mangaRightBtn, function()
		self:switchToNextPic()
	end, SFX_PANEL)
end

function AppreciatePicViewLayer:updatePanel()
	if self.curPicInfo.type == AppreciatePicConst.TYPE_GALLERY then
		self:updateGalleryPanel()
		self:setImage(self.galleryPicImg, self.curPicInfo)
		setActive(self.galleryPanel, true)
		setActive(self.mangaPanel, false)
	else
		self:updateMangaPanel()
		self:setImage(self.mangaPicImg, self.curPicInfo)
		setActive(self.galleryPanel, false)
		setActive(self.mangaPanel, true)
	end
end

function AppreciatePicViewLayer:updateGalleryPanel()
	self:setImage(self.galleryPicBG, self.curPicInfo)

	local var_28_0 = self:isPicInfoUsed(self.curPicInfo)

	setActive(self.galleryAddLoadingBtn, not var_28_0)
	setActive(self.galleryRemoveLoadingBtn, var_28_0)

	local var_28_1 = self:isPicInfoLiked(self.curPicInfo)

	setActive(self.galleryLikeBtn, self.isShowLikeBtn)
	setActive(self.galleryAddLikeBtn, not var_28_1)
	setActive(self.galleryRemoveLikeBtn, var_28_1)
end

function AppreciatePicViewLayer:updateMangaPanel()
	self:setImage(self.mangaPicBG, self.curPicInfo)

	local var_29_0 = self:isPicInfoUsed(self.curPicInfo)

	setActive(self.mangaAddLoadingBtn, not var_29_0)
	setActive(self.mangaRemoveLoadingBtn, var_29_0)

	local var_29_1 = self:isPicInfoLiked(self.curPicInfo)

	setActive(self.mangaLikeBtn, self.isShowLikeBtn)
	setActive(self.mangaAddLikeBtn, not var_29_1)
	setActive(self.mangaRemoveLikeBtn, var_29_1)
end

function AppreciatePicViewLayer:setImage(arg_30_1, arg_30_2)
	local var_30_0 = GetFileName(arg_30_2.path)
	local var_30_1 = GetComponent(arg_30_1, typeof(Image)).sprite

	if not IsNil(var_30_1) then
		if string.lower(var_30_1.name) ~= string.lower(var_30_0) then
			self.resLoader:LoadSprite(arg_30_2.path, var_30_0, arg_30_1, false)
		end
	else
		self.resLoader:LoadSprite(arg_30_2.path, var_30_0, arg_30_1, false)
	end

	setImageAlpha(arg_30_1, 1)
end

function AppreciatePicViewLayer:openFullScreenLayer()
	LoadContextCommand.LoadLayerOnTopContext(Context.New({
		mediator = AppreciatePicFullScreenMediator,
		viewComponent = AppreciatePicFullScreenLayer,
		data = {
			curPicInfo = self.curPicInfo
		}
	}))
end

function AppreciatePicViewLayer:findNearestUnlockedIndex(arg_32_1)
	while self.curIndex + arg_32_1 >= 1 and self.curIndex + arg_32_1 <= #self.picInfoList do
		if not self:isPicInfoLocked(self.picInfoList[self.curIndex + arg_32_1]) then
			return self.curIndex + arg_32_1
		end
	end

	return nil
end

function AppreciatePicViewLayer:switchToPic(arg_33_1)
	self.curIndex = arg_33_1
	self.curPicInfo = self.picInfoList[arg_33_1]

	self:updatePanel()
	existCall(self.onPicSwitch, self.curPicInfo)
end

function AppreciatePicViewLayer:switchToPrePic()
	local var_34_0 = self:findNearestUnlockedIndex(-1)

	if var_34_0 then
		self:switchToPic(var_34_0)
	end
end

function AppreciatePicViewLayer:switchToNextPic()
	local var_35_0 = self:findNearestUnlockedIndex(1)

	if var_35_0 then
		self:switchToPic(var_35_0)
	end
end

function AppreciatePicViewLayer:isPicInfoLocked(arg_36_1)
	return arg_36_1.type == AppreciatePicConst.TYPE_GALLERY and GalleryConst.isLocked(arg_36_1.id)
end

function AppreciatePicViewLayer:isPicInfoUsed(arg_37_1)
	return AppreciatePicConst.isUsedPicInfo(arg_37_1)
end

function AppreciatePicViewLayer:removeLoadingPic(arg_38_1)
	local var_38_0 = {}

	if arg_38_1.type == AppreciatePicConst.TYPE_GALLERY then
		local var_38_1 = self.loadingPicProxy:getGalleryPicIDList()

		for iter_38_0, iter_38_1 in ipairs(var_38_1) do
			if iter_38_1 == arg_38_1.id then
				table.remove(var_38_1, iter_38_0)

				break
			end
		end

		var_38_0.galleryPicIDList = var_38_1
	elseif arg_38_1.type == AppreciatePicConst.TYPE_MANGA then
		local var_38_2 = self.loadingPicProxy:getMangaPicIDList()

		for iter_38_2, iter_38_3 in ipairs(var_38_2) do
			if iter_38_3 == arg_38_1.id then
				table.remove(var_38_2, iter_38_2)

				break
			end
		end

		var_38_0.mangaPicIDList = var_38_2
	end

	pg.m02:sendNotification(GAME.UPDATE_LOADING_PIC, var_38_0)
end

function AppreciatePicViewLayer:addLoadingPic(arg_39_1)
	if self:isPicInfoUsed(arg_39_1) then
		warning("already used.", arg_39_1.type, arg_39_1.id)

		return
	end

	local var_39_0 = {}

	if arg_39_1.type == AppreciatePicConst.TYPE_GALLERY then
		local var_39_1 = self.loadingPicProxy:getGalleryPicIDList()

		table.insert(var_39_1, arg_39_1.id)

		var_39_0.galleryPicIDList = var_39_1
	elseif arg_39_1.type == AppreciatePicConst.TYPE_MANGA then
		local var_39_2 = self.loadingPicProxy:getMangaPicIDList()

		table.insert(var_39_2, arg_39_1.id)

		var_39_0.mangaPicIDList = var_39_2
	end

	pg.m02:sendNotification(GAME.UPDATE_LOADING_PIC, var_39_0)
end

function AppreciatePicViewLayer:isPicInfoLiked(arg_40_1)
	return AppreciatePicConst.isPicInfoLiked(arg_40_1)
end

function AppreciatePicViewLayer:addLike(arg_41_1)
	local var_41_0 = {}

	if arg_41_1.type == AppreciatePicConst.TYPE_GALLERY then
		var_41_0.picID = arg_41_1.id
		var_41_0.isAdd = 0

		pg.m02:sendNotification(GAME.APPRECIATE_GALLERY_LIKE, var_41_0)
	elseif arg_41_1.type == AppreciatePicConst.TYPE_MANGA then
		var_41_0.mangaID = arg_41_1.id
		var_41_0.action = 0

		pg.m02:sendNotification(GAME.APPRECIATE_MANGA_LIKE, var_41_0)
	end
end

function AppreciatePicViewLayer:removeLike(arg_42_1)
	local var_42_0 = {}

	if arg_42_1.type == AppreciatePicConst.TYPE_GALLERY then
		var_42_0.picID = arg_42_1.id
		var_42_0.isAdd = 1

		pg.m02:sendNotification(GAME.APPRECIATE_GALLERY_LIKE, var_42_0)
	elseif arg_42_1.type == AppreciatePicConst.TYPE_MANGA then
		var_42_0.mangaID = arg_42_1.id
		var_42_0.action = 1

		pg.m02:sendNotification(GAME.APPRECIATE_MANGA_LIKE, var_42_0)
	end
end

function AppreciatePicViewLayer:addOpenList()
	if self.curPicInfo.type == AppreciatePicConst.TYPE_GALLERY then
		getProxy(LoadingPicProxy):addGalleryNewPicOpenList(self.curPicInfo.id)
	elseif self.curPicInfo.type == AppreciatePicConst.TYPE_MANGA then
		getProxy(LoadingPicProxy):addMangaNewPicOpenList(self.curPicInfo.id)
	end
end

function AppreciatePicViewLayer:getPicInfoIndex(arg_44_1)
	for iter_44_0, iter_44_1 in ipairs(self.picInfoList) do
		if iter_44_1.id == arg_44_1.id and iter_44_1.type == arg_44_1.type then
			return iter_44_0
		end
	end

	return nil
end

return AppreciatePicViewLayer
