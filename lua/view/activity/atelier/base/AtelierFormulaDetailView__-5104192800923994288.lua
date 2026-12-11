local AtelierFormulaDetailView = class("AtelierFormulaDetailView", import("view.base.BasePanel"))

function AtelierFormulaDetailView:Ctor(arg_1_1, arg_1_2)
	self._go = arg_1_1.gameObject
	self._tf = arg_1_1
	self._parentClass = arg_1_2
	self.bundleName = arg_1_2.bundleName
	self.commonBundleName = arg_1_2.commonBundleName

	self:attach(arg_1_2)
	self:Init()
	self:InitStr()

	self.layerFormulaDescriptionPanel = self._tf:Find("Overlay/Description")

	self:InitCustom()
end

function AtelierFormulaDetailView:InitCustom()
	self.atelierFormulaOverlayView = AtelierFormulaOverlayView.New(self.layerFormulaDescriptionPanel, self._parentClass)
end

function AtelierFormulaDetailView:Init()
	self.viewContent = self._parentClass.scrollView:Find("Content")

	setActive(self._go, false)
end

function AtelierFormulaDetailView:SetContextData(arg_4_1)
	self.contextData = arg_4_1

	self.atelierFormulaOverlayView:SetContextData(arg_4_1)
end

function AtelierFormulaDetailView:SetActivity(arg_5_1)
	self.activity = arg_5_1

	self.atelierFormulaOverlayView:SetActivity(arg_5_1)
end

function AtelierFormulaDetailView:didEnter()
	onButton(self, self._tf:Find("Composite"), function()
		self:OnClickComposite()
	end, SFX_PANEL)
	onButton(self, self._tf:Find("AutoFill"), function()
		self:OnClickAutoFill()
	end, SFX_PANEL)
	self.atelierFormulaOverlayView:didEnter()
end

function AtelierFormulaDetailView:Show(arg_9_1)
	setActive(self._go, true)
	self.atelierFormulaOverlayView:RefreshFormulaInfo(arg_9_1)

	self.unLockLayerIndex = 1

	if not self.nodePools then
		self.nodePools = {
			circle = PoolUtil.New(self._tf:Find("CircleNode").gameObject, 100),
			hexagon = PoolUtil.New(self._tf:Find("HexagonNode").gameObject, 100),
			anyHexagon = PoolUtil.New(self._tf:Find("AnyHexagonNode").gameObject, 100),
			doubleHexagon = PoolUtil.New(self._tf:Find("DoubleHexagonNode").gameObject, 100)
		}

		table.Foreach(self.nodePools, function(arg_10_0, arg_10_1)
			setActive(arg_10_1.prefab, false)
		end)
	end

	self.pluralRoot = self.pluralRoot or pg.PoolMgr.GetInstance().root
	self.nodeList = self.nodeList or {}

	_.each(self.nodeList, function(arg_11_0)
		local var_11_0 = tf(arg_11_0.GO)

		SetComponentEnabled(var_11_0:Find("Item"), typeof(Image), false)
		self._parentClass._loader:RemoveInst(var_11_0:Find("Ring"))
		self:CleanNodeLinks(arg_11_0)
		self._parentClass._loader:RemoveInst(var_11_0)

		if not self.nodePools[self.poolNames[arg_11_0.Data:GetType()]]:Enqueue(go(arg_11_0.GO)) then
			setParent(go(arg_11_0.GO), self.pluralRoot)
			setActive(go(arg_11_0.GO), false)
		end
	end)
	table.clean(self.nodeList)
	setAnchoredPosition(self.viewContent, Vector2.zero)

	local var_9_0 = 0

	_.each(arg_9_1:GetCircleList(), function(arg_12_0)
		local var_12_0 = AtelierFormulaCircle.New({
			configId = arg_12_0
		})
		local var_12_1 = self.nodePools[self.poolNames[var_12_0:GetType()]]:Dequeue()

		var_12_1.name = arg_12_0

		setActive(var_12_1, true)
		setParent(tf(var_12_1), self.viewContent)

		var_9_0 = var_9_0 + 1

		table.insert(self.nodeList, {
			Change = true,
			ID = var_9_0,
			Data = var_12_0,
			GO = var_12_1
		})
	end)
	self:InitNodeLayer()
	self:SetCirclePanel()
	self:UpdateFormulaDetail()
end

function AtelierFormulaDetailView:OnClickComposite()
	if not _.all(self.nodeList, function(arg_14_0)
		return arg_14_0.Instance
	end) then
		self._parentClass:ShowMaterialsPreview()

		return
	end

	if not self.activity:GetFormulas()[self.contextData.formulaId]:IsAvaliable() then
		pg.TipsMgr.GetInstance():ShowTips(i18n("ryza_tip_composite_invalid"))

		return
	end

	self._parentClass:ShowCompositeConfirmWindow(self.nodeList)
end

function AtelierFormulaDetailView:OnClickAutoFill()
	self.temps = {}

	local var_15_0 = {}

	_.each(self.nodeList, function(arg_16_0)
		if arg_16_0.Instance then
			self:UseMat(arg_16_0.Instance)
		else
			table.insert(var_15_0, arg_16_0)
		end
	end)

	if #var_15_0 <= 0 then
		return
	end

	self:AutoFillAllNode(var_15_0)
end

function AtelierFormulaDetailView:UseMat(arg_17_1)
	local var_17_0 = self.temps[arg_17_1:GetConfigID()] or Clone(self.activity:GetItems()[arg_17_1:GetConfigID()])

	var_17_0.count = var_17_0.count - 1
	self.temps[arg_17_1:GetConfigID()] = var_17_0
end

function AtelierFormulaDetailView:FillNode(arg_18_1, arg_18_2)
	local var_18_0 = {}

	table.insert(var_18_0, function(arg_19_0)
		self:FillNodeAndPlayAnim(arg_18_1, AtelierMaterial.New({
			count = 1,
			configId = arg_18_2:GetConfigID()
		}), arg_19_0, true)
	end)

	local var_18_1 = self.unLockLayerIndex
	local var_18_2 = _.select(self.nodeLayer[self.unLockLayerIndex], function(arg_20_0)
		return self.nodeList[arg_20_0].Instance == nil
	end)

	if self.unLockLayerIndex < #self.nodeLayer and #var_18_2 == 1 and var_18_2[1] == arg_18_1.ID then
		table.insert(var_18_0, function(arg_21_0)
			self:DisPlayUnlockEffect(var_18_1 + 1, arg_21_0)
		end)
	end

	table.insert(var_18_0, function(arg_22_0)
		self:UpdateFormulaDetail()
		arg_22_0()
	end)
	seriesAsync(var_18_0)
end

function AtelierFormulaDetailView:AutoFillAllNode(arg_23_1)
	local var_23_0 = {}
	local var_23_1 = false

	for iter_23_0, iter_23_1 in ipairs(self.nodeLayer) do
		local var_23_2 = {}

		for iter_23_2, iter_23_3 in ipairs(iter_23_1) do
			if self.nodeList[iter_23_3] and self.nodeList[iter_23_3].Instance ~= nil then
				-- block empty
			else
				table.insert(var_23_2, self.nodeList[iter_23_3])
			end
		end

		if #var_23_2 > 0 then
			local var_23_3 = false

			if iter_23_0 == 1 then
				for iter_23_4, iter_23_5 in ipairs(var_23_2) do
					local var_23_4 = iter_23_5.Data:GetLimitItemID()

					if var_23_4 ~= 0 then
						local var_23_5 = self.temps[var_23_4] or self.activity:GetItems()[var_23_4]

						if var_23_5 and var_23_5.count > 0 then
							self:UseMat(var_23_5)
							table.insert(var_23_0, function(arg_24_0)
								self:FillNodeAndPlayAnim(iter_23_5, AtelierMaterial.New({
									count = 1,
									configId = var_23_4
								}), arg_24_0, true)
							end)
						else
							var_23_3 = true
						end
					else
						local var_23_6 = self.activity:GetFormulas()[self.contextData.formulaId]

						for iter_23_6, iter_23_7 in ipairs(self.circleTypeList) do
							if iter_23_5.Data:GetType() == iter_23_7 then
								local var_23_7 = false

								for iter_23_8, iter_23_9 in ipairs(pg.activity_ryza_item.all) do
									local var_23_8 = self.temps[iter_23_9] or self.activity:GetItems()[iter_23_9]

									if var_23_8 and var_23_8.count > 0 and var_23_8:IsNormal() and iter_23_5.Data:CanUseMaterial(var_23_8, var_23_6, self.contextData.versionIndex) then
										self:UseMat(var_23_8)
										table.insert(var_23_0, function(arg_25_0)
											self:FillNodeAndPlayAnim(iter_23_5, AtelierMaterial.New({
												count = 1,
												configId = var_23_8:GetConfigID()
											}), arg_25_0, true)
										end)

										var_23_7 = true

										break
									end
								end

								if not var_23_7 then
									var_23_3 = true
								end
							end
						end
					end
				end
			else
				table.insert(var_23_0, function(arg_26_0)
					self._parentClass:PlaySoundEffect(self._parentClass.soundStr.formulaDetail)
					arg_26_0()
				end)

				local var_23_9 = self.activity:GetFormulas()[self.contextData.formulaId]
				local var_23_10 = {}

				for iter_23_10, iter_23_11 in ipairs(self.circleTypeList) do
					_.each(var_23_2, function(arg_27_0)
						if arg_27_0.Data:GetType() == iter_23_11 then
							local var_27_0 = false

							for iter_27_0, iter_27_1 in ipairs(pg.activity_ryza_item.all) do
								local var_27_1 = self.temps[iter_27_1] or self.activity:GetItems()[iter_27_1]

								if var_27_1 and var_27_1.count > 0 and var_27_1:IsNormal() and arg_27_0.Data:CanUseMaterial(var_27_1, var_23_9, self.contextData.versionIndex) then
									self:UseMat(var_27_1)
									table.insert(var_23_10, function()
										self:FillNodeAndPlayAnim(arg_27_0, AtelierMaterial.New({
											count = 1,
											configId = var_27_1:GetConfigID()
										}), true)
									end)

									var_27_0 = true

									break
								end
							end

							if not var_27_0 then
								var_23_3 = true
							end
						end
					end)
				end

				if #var_23_10 > 0 then
					table.insert(var_23_0, function(arg_29_0)
						for iter_29_0, iter_29_1 in ipairs(var_23_10) do
							iter_29_1()
						end

						self._parentClass:managedTween(LeanTween.delayedCall, function()
							arg_29_0()
						end, 0.7, nil)
					end)
				end
			end

			if var_23_3 then
				var_23_1 = true

				table.insert(var_23_0, function(arg_31_0)
					pg.TipsMgr.GetInstance():ShowTips(i18n("ryza_material_not_enough"))
					arg_31_0()
				end)

				break
			end

			if iter_23_0 < #self.nodeLayer then
				table.insert(var_23_0, function(arg_32_0)
					self:DisPlayUnlockEffect(iter_23_0 + 1, arg_32_0)
				end)
			end
		end
	end

	if #var_23_0 > 0 and (#var_23_0 ~= 1 or not var_23_1) then
		table.insert(var_23_0, 1, function(arg_33_0)
			self._parentClass:DispalyChat(self._parentClass.chatText.selectMaterial)
			arg_33_0()
		end)
	end

	seriesAsync(var_23_0)
end

function AtelierFormulaDetailView:FillNodeAndPlayAnim(arg_34_1, arg_34_2, arg_34_3, arg_34_4)
	self._parentClass:LoadingOn()

	arg_34_1.ChangeInstance = arg_34_1.ChangeInstance or tobool(arg_34_1.Instance) ~= tobool(arg_34_2)
	arg_34_1.Instance = arg_34_2
	arg_34_1.Change = true

	local var_34_0 = {}
	local var_34_1 = {}

	seriesAsync({
		function(arg_35_0)
			table.ParallelIpairsAsync({
				"ui/laisha_ui_wupinzhiru",
				"ui/laisha_ui_baoshi"
			}, function(arg_36_0, arg_36_1, arg_36_2)
				var_34_0[arg_36_0] = self._parentClass._loader:GetPrefab(arg_36_1, "", true, function(arg_37_0)
					setParent(arg_37_0, tf(arg_34_1.GO))
					setAnchoredPosition(arg_37_0, Vector2.zero)

					var_34_1[arg_36_0] = arg_37_0

					setActive(arg_37_0, false)
					arg_36_2()
				end)
			end, arg_35_0)
		end,
		function(arg_38_0)
			setActive(var_34_1[1], true)
			self._parentClass:managedTween(LeanTween.delayedCall, function()
				if not arg_34_4 then
					for iter_39_0, iter_39_1 in ipairs(self.nodeLayer[self.unLockLayerIndex]) do
						self:UpdateNodeView(self.nodeList[iter_39_1])
					end
				else
					self:UpdateNodeView(arg_34_1)
				end

				self._parentClass:PlaySoundEffect(self._parentClass.soundStr.formulaDetailFill)
				arg_38_0()
			end, 0.2, nil)
		end,
		function(arg_40_0)
			setActive(var_34_1[2], true)
			self._parentClass:managedTween(LeanTween.delayedCall, function()
				arg_40_0()
			end, 0.5, nil)
		end,
		function(arg_42_0)
			self._parentClass._loader:CancelRequest(var_34_0[1])
			self._parentClass._loader:CancelRequest(var_34_0[2])
			self._parentClass:LoadingOff()
			self:RefreshBtn()
			existCall(arg_34_3)
		end
	})
end

function AtelierFormulaDetailView:DisPlayUnlockEffect(arg_43_1, arg_43_2)
	self._parentClass:LoadingOn()

	local var_43_0 = {}

	for iter_43_0, iter_43_1 in ipairs(self.nodeLayer[arg_43_1]) do
		local var_43_1 = self.nodeList[iter_43_1]

		table.insert(var_43_0, (self._parentClass._loader:GetPrefab("ui/" .. self.unlockEffect, "", true, function(arg_44_0)
			setParent(arg_44_0, tf(var_43_1.GO))
			setAnchoredPosition(arg_44_0, Vector2.zero)
		end)))
	end

	self._parentClass:managedTween(LeanTween.delayedCall, function()
		self._parentClass:PlaySoundEffect(self._parentClass.soundStr.formulaDetailUnlock)
	end, 0.7, nil)
	self._parentClass:managedTween(LeanTween.delayedCall, function()
		for iter_46_0, iter_46_1 in ipairs(var_43_0) do
			self._parentClass._loader:CancelRequest(iter_46_1)
		end

		self._parentClass:LoadingOff()

		self.unLockLayerIndex = arg_43_1

		existCall(arg_43_2)
	end, 1.7, nil)
end

function AtelierFormulaDetailView:UpdateFormulaDetail()
	_.each(self.nodeList, function(arg_48_0)
		self:UpdateNodeView(arg_48_0)
	end)
	self:RefreshBtn()
end

function AtelierFormulaDetailView:RefreshBtn()
	local var_49_0 = #self.nodeList
	local var_49_1 = #_.select(self.nodeList, function(arg_50_0)
		return arg_50_0.Instance ~= nil
	end)

	setText(self._tf:Find("Bar/Text"), i18n("ryza_tip_put_materials", var_49_1, #self.nodeList))
	setGray(self._tf:Find("AutoFill"), not self.activity:GetFormulas()[self.contextData.formulaId]:IsAvaliable())
	setActive(self._tf:Find("Composite/Disabled"), var_49_1 < var_49_0)
end

function AtelierFormulaDetailView:UpdateNodeView(arg_51_1)
	self:RefreshNodeLinks(arg_51_1)

	local var_51_0 = tf(arg_51_1.GO)
	local var_51_1 = arg_51_1.Data
	local var_51_2 = arg_51_1.Data:GetElementName()
	local var_51_3 = self:IsLockNode(arg_51_1)

	setActive(var_51_0:Find("Lock"), var_51_3)

	if var_51_3 then
		if var_51_1:GetType() ~= AtelierFormulaCircle.TYPE.ANY then
			self._parentClass._loader:GetImageSrpte(self.commonBundleName, "element_" .. var_51_2, var_51_0:Find("Lock/Require/Icon"))
		end

		setText(var_51_0:Find("Lock/Require/Text"), "X" .. var_51_1:GetLevel())
	end

	for iter_51_0 = 3, var_51_1:GetLevel() + 1, -1 do
		self._parentClass._loader:GetImageSrpte(self.bundleName, "slot_BLOCKED", var_51_0:Find("Slots"):GetChild(iter_51_0 - 1):Find("Image"))
	end

	local var_51_4 = arg_51_1.Instance
	local var_51_5 = var_51_0:Find("Item")

	if not arg_51_1.Instance then
		if var_51_1:GetType() == AtelierFormulaCircle.TYPE.ANY then
			setActive(var_51_0:Find("All"), true)
		else
			setActive(var_51_0:Find("Icon"), true)
			self._parentClass._loader:GetImageSrpte(self.bundleName, "icon_" .. var_51_2, var_51_0:Find("Icon"), true)
		end

		setActive(var_51_5, false)

		if var_51_1:GetType() == AtelierFormulaCircle.TYPE.BASE or var_51_1:GetType() == AtelierFormulaCircle.TYPE.SAIREN then
			local var_51_6 = AtelierMaterial.New({
				configId = var_51_1:GetLimitItemID()
			})

			setActive(var_51_0:Find("Name"), true)
			setScrollText(var_51_0:Find("Name/Rect/Text"), var_51_6:GetName())
		else
			setActive(var_51_0:Find("Name"), false)
		end

		for iter_51_1 = 1, var_51_1:GetLevel() do
			self._parentClass._loader:GetImageSrpte(self.bundleName, "slot_NULL", var_51_0:Find("Slots"):GetChild(iter_51_1 - 1):Find("Image"))
		end
	else
		local var_51_7 = AtelierFormulaCircle.ELEMENT_NAME[var_51_1:GetRingElement(var_51_4)]

		if var_51_1:GetType() == AtelierFormulaCircle.TYPE.ANY then
			setActive(var_51_0:Find("All"), false)
		else
			setActive(var_51_0:Find("Icon"), false)
		end

		setActive(var_51_5, true)

		local var_51_8 = (var_51_1:GetType() == AtelierFormulaCircle.TYPE.BASE or var_51_1:GetType() == AtelierFormulaCircle.TYPE.SAIREN) and var_51_4:GetBaseCircleTransform() or var_51_4:GetNormalCircleTransform()

		setLocalScale(var_51_5, Vector3.New(unpack(var_51_8, 1, 3)))
		setAnchoredPosition(var_51_5, Vector2.New(unpack(var_51_8, 4, 5)))
		self._parentClass._loader:GetImageSrpte(var_51_4:GetIconPath(), "", var_51_5, true)
		setActive(var_51_0:Find("Name"), true)
		setScrollText(var_51_0:Find("Name/Rect/Text"), var_51_4:GetName())

		for iter_51_2 = 1, var_51_1:GetLevel() do
			self._parentClass._loader:GetImageSrpte(self.bundleName, "slot_" .. var_51_7, var_51_0:Find("Slots"):GetChild(iter_51_2 - 1):Find("Image"))
		end
	end

	local var_51_9 = var_51_0:Find("Ring")

	setImageColor(var_51_9, var_51_1:GetElementRingColor(var_51_4))

	if arg_51_1.Change then
		local var_51_10 = arg_51_1.Data:GetRingElement(var_51_4)

		if var_51_3 then
			var_51_10 = nil
		end

		self._parentClass._loader:RemoveInst(var_51_9)

		if self.ringEffect[var_51_10] then
			self._parentClass._loader:RegisterInst(var_51_9, self._parentClass._loader:GetPrefab("ui/" .. self.ringEffect[var_51_10] .. (arg_51_1.Data:GetType() == AtelierFormulaCircle.TYPE.BASE and "_o" or "_6"), "", true, function(arg_52_0)
				setParent(arg_52_0, var_51_9)
				setAnchoredPosition(arg_52_0, Vector2.zero)
			end))
		end

		self:RefreshNodeLinkEffects(var_51_0, arg_51_1, var_51_3)

		arg_51_1.Change = nil
	end

	if arg_51_1.ChangeInstance then
		self._parentClass._loader:RemoveInst(var_51_0)

		if var_51_4 then
			self._parentClass._loader:RegisterInst(var_51_0, self._parentClass._loader:GetPrefab("ui/" .. self.deployEffect, "", true, function(arg_53_0)
				setParent(arg_53_0, var_51_5)
				setAnchoredPosition(arg_53_0, Vector2.zero)
			end))
		end

		arg_51_1.ChangeInstance = nil
	end

	onButton(self, var_51_0, function()
		if var_51_3 then
			return
		end

		self._parentClass:ShowMaterialSelectWindow(var_51_0, arg_51_1, self.nodeList)
	end, SFX_PANEL)
end

function AtelierFormulaDetailView:IsLockNode(arg_55_1)
	local var_55_0 = 1

	for iter_55_0, iter_55_1 in ipairs(self.nodeLayer) do
		if _.detect(iter_55_1, function(arg_56_0)
			return self.nodeList[arg_56_0] == arg_55_1
		end) ~= ni then
			var_55_0 = iter_55_0

			break
		end
	end

	if var_55_0 > self.unLockLayerIndex then
		return true
	end

	return false
end

function AtelierFormulaDetailView:willExit()
	self.atelierFormulaOverlayView:willExit()

	self.atelierFormulaOverlayView = nil

	self:detach()
end

function AtelierFormulaDetailView:InitStr()
	self.poolNames = {
		[AtelierFormulaCircle.TYPE.BASE] = "circle",
		[AtelierFormulaCircle.TYPE.NORMAL] = "hexagon",
		[AtelierFormulaCircle.TYPE.SAIREN] = "doubleHexagon",
		[AtelierFormulaCircle.TYPE.ANY] = "anyHexagon",
		[AtelierFormulaCircle.TYPE.NONE] = "circle",
		[AtelierFormulaCircle.TYPE.ELEMENT] = "hexagon",
		[AtelierFormulaCircle.TYPE.CATEGORY] = "doubleHexagon",
		[AtelierFormulaCircle.TYPE.ELEMENT_CATEGORY] = "doubleHexagon"
	}
	self.lineEffect = {
		"laisha_ui_lianjie01",
		"laisha_ui_lianjie02",
		"laisha_ui_lianjie_qiehuan"
	}
	self.ringEffect = {
		[AtelierFormulaCircle.ELEMENT_TYPE.PYRO] = "laisha_ui_huo",
		[AtelierFormulaCircle.ELEMENT_TYPE.CRYO] = "laisha_ui_bing",
		[AtelierFormulaCircle.ELEMENT_TYPE.ELECTRO] = "laisha_ui_lei",
		[AtelierFormulaCircle.ELEMENT_TYPE.ANEMO] = "laisha_ui_feng",
		[AtelierFormulaCircle.ELEMENT_TYPE.SAIREN] = "laisha_ui_sairen"
	}
	self.deployEffect = "laisha_ui_wupinshanguang"
	self.unlockEffect = "laisha_ui_jiesuo"
	self.circleTypeList = {
		AtelierFormulaCircle.TYPE.BASE,
		AtelierFormulaCircle.TYPE.NORMAL,
		AtelierFormulaCircle.TYPE.SAIREN,
		AtelierFormulaCircle.TYPE.ANY
	}
end

function AtelierFormulaDetailView:InitNodeLayer()
	self.nodeLayer = {
		{}
	}

	for iter_59_0, iter_59_1 in pairs(self.nodeList) do
		local var_59_0 = iter_59_1.Data:GetType()

		if var_59_0 == AtelierFormulaCircle.TYPE.BASE or var_59_0 == AtelierFormulaCircle.TYPE.SAIREN then
			self.nodeLayer[1] = self.nodeLayer[1] or {}

			table.insert(self.nodeLayer[1], iter_59_0)
		else
			self.nodeLayer[2] = self.nodeLayer[2] or {}

			table.insert(self.nodeLayer[2], iter_59_0)
		end
	end

	for iter_59_2 = #self.nodeLayer, 1, -1 do
		if #self.nodeLayer[iter_59_2] == 0 then
			table.remove(self.nodeLayer, iter_59_2)
		end
	end
end

function AtelierFormulaDetailView:SetCirclePanel()
	self.axisX, self.axisY = 280 * Vector2.New(math.cos(math.deg2Rad * 30), math.sin(math.deg2Rad * 30)), 280 * Vector2(0, 1)
	self.viewMax = Vector2.zero

	self:SetCirclePosition(self.nodeList[1], Vector2.zero)
	setSizeDelta(self.viewContent, (self.viewMax + Vector2.New(280, 280)) * 2)
end

local var_0_1 = {
	{
		0,
		1
	},
	{
		-1,
		1
	},
	{
		-1,
		0
	},
	{
		0,
		-1
	},
	{
		1,
		-1
	},
	{
		1,
		0
	}
}

function AtelierFormulaDetailView:SetCirclePosition(arg_61_1, arg_61_2)
	setAnchoredPosition(arg_61_1.GO, arg_61_2)

	arg_61_1.links = {}

	_.each(arg_61_1.Data:GetNeighbors(), function(arg_62_0)
		local var_62_0 = arg_62_0[2]
		local var_62_1 = var_0_1[arg_62_0[1]][1] * self.axisX + var_0_1[arg_62_0[1]][2] * self.axisY
		local var_62_2 = _.detect(self.nodeList, function(arg_63_0)
			return arg_63_0.Data:GetConfigID() == var_62_0
		end)

		var_62_2.prevLink = {
			(arg_62_0[1] + 2) % 5 + 1,
			arg_61_1
		}
		arg_61_1.links[arg_62_0[1]] = var_62_2

		self:SetCirclePosition(var_62_2, arg_61_2 + var_62_1)

		self.viewMax = Vector2.Max(self.viewMax, -(arg_61_2 + var_62_1))
		self.viewMax = Vector2.Max(self.viewMax, arg_61_2 + var_62_1)
	end)
end

function AtelierFormulaDetailView:RefreshNodeLinks(arg_64_1)
	local var_64_0 = tf(arg_64_1.GO)

	for iter_64_0 = 1, 6 do
		setActive(var_64_0:Find("Links"):GetChild(iter_64_0 - 1), false)
	end

	_.each(arg_64_1.Data:GetNeighbors(), function(arg_65_0)
		setActive(var_64_0:Find("Links"):GetChild(arg_65_0[1] - 1), true)
	end)
end

function AtelierFormulaDetailView:RefreshNodeLinkEffects(arg_66_1, arg_66_2, arg_66_3)
	table.Foreach(arg_66_2.links, function(arg_67_0, arg_67_1)
		local var_67_0 = arg_66_1:Find("Links/" .. arg_67_0)
		local var_67_1 = self.lineEffect[3]

		if arg_67_1.Lock and arg_66_3 then
			var_67_1 = self.lineEffect[1]
		elseif not arg_67_1.Lock and not arg_66_3 then
			var_67_1 = self.lineEffect[2]
		end

		self._parentClass._loader:RemoveInst(var_67_0)
		self._parentClass._loader:RegisterInst(var_67_0, self._parentClass._loader:GetPrefab("ui/" .. var_67_1, "", true, function(arg_68_0)
			setParent(arg_68_0, var_67_0:Find("Link"))
			setAnchoredPosition(arg_68_0, Vector2.New(0, -15))
		end))
	end)
end

function AtelierFormulaDetailView:CleanNodeLinks(arg_69_1)
	table.Foreach(arg_69_1.links, function(arg_70_0)
		self._parentClass._loader:RemoveInst((nodeTF:Find("Links/" .. arg_70_0)))
	end)
end

return AtelierFormulaDetailView
