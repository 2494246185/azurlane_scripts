local GalleryScrollView = class("GalleryScrollView")

GalleryScrollView.GalleryPicGroupName = "GALLERY_PIC"

function GalleryScrollView:Ctor(arg_1_1, arg_1_2)
	self.owner = arg_1_2
	self.scrollPanel = arg_1_1
	self.rootTF = arg_1_1.parent
	self.isDisposed = false

	self:initUIRefs()
	self:initData()
	self:initScrollCallbacks()
end

function GalleryScrollView:initUIRefs()
	self.progressText = self.scrollPanel:Find("TextProgress")
	self.lScrollPageSC = GetComponent(self.scrollPanel, "LScrollPage")
	self.scrollListContainer = self.scrollPanel:Find("Content")
end

function GalleryScrollView:initData()
	self.resLoader = AutoLoader.New()
	self.cardTFList = {}
	self.curMiddleDataIndex = 1
end

function GalleryScrollView:dispose()
	self.isDisposed = true

	self.resLoader:Clear()
end

function GalleryScrollView:isDestroyed()
	return self.isDisposed or not self.owner or self.owner.exited
end

function GalleryScrollView:initScrollCallbacks()
	function self.lScrollPageSC.itemInitedCallback(arg_7_0, arg_7_1)
		self.cardTFList[arg_7_0 + 1] = arg_7_1

		if self:getPicInfoForShowByIndex(arg_7_0 + 1) == false then
			self:updateEmptyCard(arg_7_1)
		else
			self:updateCard(arg_7_0, arg_7_1)
		end
	end

	function self.lScrollPageSC.itemClickCallback(arg_8_0, arg_8_1)
		if self:getPicInfoForShowByIndex(arg_8_0 + 1) then
			self:openPicViewLayer(arg_8_0 + 1)
		end
	end

	function self.lScrollPageSC.itemPitchCallback(arg_9_0, arg_9_1)
		if self.curMiddleDataIndex ~= arg_9_0 + 1 then
			self.curMiddleDataIndex = arg_9_0 + 1
		end
	end

	function self.lScrollPageSC.itemRecycleCallback(arg_10_0, arg_10_1)
		self.cardTFList[arg_10_0 + 1] = nil
	end

	function self.lScrollPageSC.itemMoveCallback(arg_11_0)
		if #self.owner.picInfoListForShow == 1 then
			self:updateProgressText(1, 1)
		else
			self:updateProgressText(math.clamp(math.round(arg_11_0 * (#self.owner.picInfoListForShow - 1)) + 1, 1, #self.owner.picInfoListForShow), #self.owner.picInfoListForShow)
		end
	end
end

function GalleryScrollView:refresh(arg_12_1)
	if self:isDestroyed() then
		return
	end

	arg_12_1 = arg_12_1 or {}
	self.cardTFList = {}

	self.resLoader:ClearRequests()
	setActive(self.progressText, true)

	self.curMiddleDataIndex = math.clamp(self.curMiddleDataIndex, 1, #arg_12_1)
	self.lScrollPageSC.DataCount = #arg_12_1

	self.lScrollPageSC:Init(self.curMiddleDataIndex - 1)
end

function GalleryScrollView:resetMiddleDataIndex()
	self.curMiddleDataIndex = 1
end

function GalleryScrollView:openPicViewLayer(arg_14_1)
	local var_14_0 = self:getPicInfoForShowByIndex(arg_14_1)

	if not var_14_0 then
		return
	end

	if GalleryConst.CheckLockTip(var_14_0.id) then
		return
	end

	LoadContextCommand.LoadLayerOnTopContext(Context.New({
		mediator = AppreciatePicViewMediator,
		viewComponent = AppreciatePicViewLayer,
		data = {
			isShowLikeBtn = true,
			curPicInfo = var_14_0,
			picInfoList = self:getPicInfoListForShow(),
			onPicSwitch = function(arg_15_0)
				self:moveToPicInfo(arg_15_0)
			end
		},
		onRemoved = function()
			if self:isDestroyed() then
				return
			end

			for iter_16_0, iter_16_1 in pairs(self.cardTFList) do
				if iter_16_1 then
					local var_16_0 = self:getPicInfoForShowByIndex(iter_16_0)

					if var_16_0 then
						self:updateCardUsedTag(var_16_0, iter_16_1)
						self:updateCardNewTag(var_16_0, iter_16_1)
					end
				end
			end
		end
	}))
end

function GalleryScrollView:moveToPicInfo(arg_17_1)
	if self:isDestroyed() or not arg_17_1 then
		return
	end

	for iter_17_0, iter_17_1 in ipairs(self.owner.picInfoListForShow) do
		if iter_17_1 and iter_17_1.id == arg_17_1.id and iter_17_1.type == arg_17_1.type then
			self.curMiddleDataIndex = iter_17_0

			self.lScrollPageSC:MoveToItemID(iter_17_0 - 1)

			return
		end
	end
end

function GalleryScrollView:updateProgressText(arg_18_1, arg_18_2)
	setText(self.progressText, arg_18_1 .. "/" .. arg_18_2)
end

function GalleryScrollView:updateCard(arg_19_1, arg_19_2)
	local var_19_0 = self:getPicInfoForShowByIndex(arg_19_1 + 1)

	setActive(arg_19_2:Find("SelectBtn"), false)
	setActive(arg_19_2:Find("BlackMask"), false)

	local var_19_1 = arg_19_2:Find("CardNum")

	setActive(var_19_1, true)
	setText(var_19_1:Find("Text"), "#" .. arg_19_1 + 1)
	self:updateCardImg(var_19_0, arg_19_2)
	self:updateCardUsedTag(var_19_0, arg_19_2)
	GalleryConst.UpdateCardLockState(arg_19_2, var_19_0.id, "LockMask")
	self:updateCardNewTag(var_19_0, arg_19_2)
end

function GalleryScrollView:updateCardNewTag(arg_20_1, arg_20_2)
	local var_20_0 = arg_20_2:Find("NewTag")

	if not IsNil(var_20_0) then
		setActive(var_20_0, AppreciatePicConst.isNewPicInfo(arg_20_1))
	end
end

function GalleryScrollView:updateCardImg(arg_21_1, arg_21_2)
	local var_21_0 = arg_21_2:Find("CardImg")
	local var_21_1 = self:getPreviewPicPath(arg_21_1)

	setActive(var_21_0, true)
	self.resLoader:GetImageSprite(var_21_1, GetFileName(var_21_1), var_21_0, false)
end

function GalleryScrollView:updateCardUsedTag(arg_22_1, arg_22_2)
	setActive(arg_22_2:Find("UsedTag"), self:isPicUsed(arg_22_1))
end

function GalleryScrollView:updateEmptyCard(arg_23_1)
	local var_23_0

	for iter_23_0, iter_23_1 in ipairs(self.owner.picInfoListForShow) do
		if iter_23_1 then
			var_23_0 = iter_23_1

			break
		end
	end

	if not var_23_0 then
		return
	end

	setActive(arg_23_1:Find("SelectBtn"), false)
	setActive(arg_23_1:Find("BlackMask"), true)
	setActive(arg_23_1:Find("CardNum"), false)
	setActive(arg_23_1:Find("UsedTag"), false)

	local var_23_1 = arg_23_1:Find("LockMask")

	if not IsNil(var_23_1) then
		setActive(var_23_1, false)
	end

	self:updateCardImg(var_23_0, arg_23_1)
	self:updateEmptyCardDownloadState(arg_23_1)
end

function GalleryScrollView:updateEmptyCardDownloadState(arg_24_1)
	local var_24_0 = arg_24_1:Find("BlackMask")

	setActive(var_24_0, true)

	local var_24_1 = var_24_0:Find("Update")
	local var_24_2 = var_24_1:Find("Btn")
	local var_24_3 = var_24_2:Find("Text")
	local var_24_4 = self.owner:isGalleryDownloading()

	setActive(var_24_1, true)
	setActive(var_24_2, not var_24_4)
	setActive(var_24_1:Find("Progress"), var_24_4)

	if var_24_4 then
		local var_24_5, var_24_6 = self.owner:getGalleryDownloadProgress()

		setText(var_24_3, i18n("word_manga_updating", var_24_5, var_24_6))
	elseif self.owner:isGalleryDownloadFailed() then
		setText(var_24_3, i18n("word_manga_updatefailure"))
	else
		setText(var_24_3, i18n("word_manga_checktoupdate"))
	end

	onButton(self.owner, var_24_2, function()
		self.owner:showDownloadMsgBox()
	end, SFX_PANEL)
end

function GalleryScrollView:updateEmptyCardDownloadStateList()
	if self:isDestroyed() then
		return
	end

	for iter_26_0, iter_26_1 in pairs(self.cardTFList) do
		if iter_26_1 and self:getPicInfoForShowByIndex(iter_26_0) == false then
			self:updateEmptyCardDownloadState(iter_26_1)

			break
		end
	end
end

function GalleryScrollView:getPreviewPicPath(arg_27_1)
	return GalleryConst.GetGalleryPreviewPicPathByID(arg_27_1.id)
end

function GalleryScrollView:isPicUsed(arg_28_1)
	return AppreciatePicConst.isUsedPicInfo(arg_28_1)
end

function GalleryScrollView:getPicInfoListForShow()
	local var_29_0 = {}

	for iter_29_0, iter_29_1 in ipairs(self.owner.picInfoListForShow) do
		if iter_29_1 then
			table.insert(var_29_0, iter_29_1)
		end
	end

	return var_29_0
end

function GalleryScrollView:getPicInfoForShowByIndex(arg_30_1)
	return self.owner:getPicInfoForShowByIndex(arg_30_1)
end

return GalleryScrollView
