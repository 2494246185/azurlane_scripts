local NewCgSkinLayer = class("NewCgSkinLayer", import("..base.BaseUI"))

function NewCgSkinLayer:getUIName()
	return "NewCgSkinUI"
end

function NewCgSkinLayer:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function NewCgSkinLayer:getResource()
	local var_3_0 = {
		"ui/getrole"
	}

	table.insertto(var_3_0, CgSkin.GetCgPrint(self.contextData.cg_list))

	return table.insertto(var_3_0, NewCgSkinLayer.super.getResource(self))
end

function NewCgSkinLayer:preload(arg_4_1)
	if arg_4_1 then
		arg_4_1()
	end
end

function NewCgSkinLayer:init()
	self.cgList = self.contextData.cg_list
	self.isInView = false
end

function NewCgSkinLayer:didEnter()
	self._shake = self._tf:Find("shake_panel")
	self._shade = self._tf:Find("shade")
	self._bg = self._shake:Find("bg")
	self._staticBg = self._bg:Find("static_bg")
	self._paintingTF = self._shake:Find("paint")
	self._left = self._shake:Find("left_panel")
	self._right = self._shake:Find("right_panel")
	self._viewBtn = self._left:Find("view_btn")
	self._shareBtn = self._left:Find("share_btn")
	self.clickTF = self._shake:Find("click")

	onButton(self, self._viewBtn, function()
		self:paintView()
	end, SFX_PANEL)
	onButton(self, self.clickTF, function()
		if self.isInView then
			self:paintView()

			return
		end

		if self.isLoading then
			return
		end

		if self.cgIndex <= #self.cgList then
			self:SetCgSkin(self.cgList[self.cgIndex])

			return
		end

		self:closeView()
	end, SFX_CANCEL)
	pg.UIMgr.GetInstance():OverlayPanel(self._tf)

	self.cgIndex = 1

	self:SetCgSkin(self.cgList[self.cgIndex])
end

function NewCgSkinLayer:SetCgSkin(arg_9_1)
	if self.isLoading then
		return
	end

	self:clearPainting()

	self.cg = GetOrAddComponent(self._tf, typeof(CanvasGroup))
	self.cg.alpha = 0

	self:shadeEffect()
	self:loadingPainting(pg.ship_skin_illustration[arg_9_1].prefab)
	setText(findTF(self._right, "name_card/ship_name"), pg.ship_skin_illustration[arg_9_1].name)
	setText(findTF(self._right, "name_card/cg_name"), pg.ship_skin_illustration[arg_9_1].name_illustration)

	self.cgIndex = self.cgIndex + 1
end

function NewCgSkinLayer:clearPainting()
	if self.paintingName then
		self:GetLoader():RemoveInst(findTF(self._paintingTF, "fitter"))

		self.paintingGo = nil
		self.paintingName = nil
	end
end

function NewCgSkinLayer:shadeEffect()
	local var_11_0 = LoadAny("ui/getrole", "", typeof(GameObject))

	var_11_0.layer = LayerMask.NameToLayer("UI")
	var_11_0.transform.localPosition = Vector3(0, 0, -10)

	setParent(var_11_0, self._tf, false)
	setActive(var_11_0, false)
	onNextTick(function()
		setActive(var_11_0, true)
		setActive(self._shade, false)
	end)

	self.cg.alpha = 1
	self._shade:GetComponent(typeof(Image)).color = Color.New(0, 0, 0, 0)

	onButton(self, self._shareBtn, function()
		pg.ShareMgr.GetInstance():Share(pg.ShareMgr.TypeNewSkin)
	end, SFX_PANEL)
end

function NewCgSkinLayer:loadingPainting(arg_14_1)
	self.isLoading = true

	local var_14_0 = GetOrAddComponent(findTF(self._paintingTF, "fitter"), "PaintingScaler")

	var_14_0.FrameName = "mainNormal"
	var_14_0.Tween = 1

	local var_14_1 = arg_14_1

	pg.UIMgr.GetInstance():LoadingOn()
	self:GetLoader():GetPaintingPrefab({
		self._paintingTF,
		arg_14_1,
		"mainNormal"
	}, true, function(arg_15_0)
		pg.UIMgr.GetInstance():LoadingOff()
		ShipExpressionHelper.SetExpression(arg_15_0, var_14_1)
		setActive(arg_15_0, false)
		setActive(arg_15_0, true)

		self.paintingName = arg_14_1
		self.paintingGo = arg_15_0
		self.isLoading = false
	end)
end

function NewCgSkinLayer:paintView()
	self.isInView = not self.isInView

	setActive(self._right, not self.isInView)
	setActive(self._left, not self.isInView)
end

function NewCgSkinLayer:onBackPressed()
	if self.isLoading then
		return
	end

	triggerButton(self.clickTF)
end

function NewCgSkinLayer:recyclePainting()
	return
end

function NewCgSkinLayer:willExit()
	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf)
end

return NewCgSkinLayer
