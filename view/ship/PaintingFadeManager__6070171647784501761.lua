local PaintingFadeManager = class("PaintingFadeManager")
local var_0_1 = 1
local var_0_2 = 0.3
local var_0_3 = 0.3

PaintingFadeManager.PAINTING_TYPE = {
	LIVE2D = 3,
	MESH = 1,
	SPINE = 2
}

function PaintingFadeManager:Ctor(arg_1_1, arg_1_2)
	self._fadeInTime = arg_1_1 or var_0_2
	self._fadeOutTime = arg_1_2 or var_0_3
	self._uiCanvasTF = GameObject.Find("UICamera/Canvas").transform

	self:CreateRawImage()
	parallelAsync({
		function(arg_2_0)
			LoadAnyAsync("ui/paintingopacityui", "", typeof(GameObject), function(arg_3_0)
				if self._isDispose then
					if not IsNil(arg_3_0) then
						Destroy(arg_3_0)
					end

					return
				end

				if IsNil(arg_3_0) then
					warning("PaintingFadeManager: load ui/paintingopacityui failed")
					arg_2_0()

					return
				end

				self._paintingOpacity = PaintingOpacity.New(arg_3_0)

				self._paintingOpacity:SetRawImage(self._rawImageCom)
				setActive(self._rawImageGo, false)
				self:ApplyPendingState()
				arg_2_0()
			end)
		end,
		function(arg_4_0)
			LoadAnyAsync("ui/paintingopacityprogressui", "", typeof(GameObject), function(arg_5_0)
				if self._isDispose then
					if not IsNil(arg_5_0) then
						Destroy(arg_5_0)
					end

					return
				end

				if IsNil(arg_5_0) then
					warning("PaintingFadeManager: load ui/paintingopacityprogressui failed")
					arg_4_0()

					return
				end

				self._progressUI = tf(arg_5_0)
				self._progressText = findTF(self._progressUI, "text")

				setActive(self._progressUI, false)

				if self._pendingLoading then
					self._pendingLoading = nil

					self:SetLoading(true)
				end

				arg_4_0()
			end)
		end
	})

	self._screenTimer = Timer.New(function()
		self:OnScreenSizeChange()
		self:UpdateContainerOffset()
		self:UpdateProgress()
	end, 0.03333333333333333, -1)

	self._screenTimer:Start()
end

function PaintingFadeManager:IsOpacityReady()
	return not self._isDispose and self._paintingOpacity ~= nil
end

function PaintingFadeManager:ApplyPendingState()
	if not self:IsOpacityReady() then
		return
	end

	if self._pendingFillter then
		self._paintingOpacity:SetMeshPaintingFillter(self._pendingFillter)

		self._pendingFillter = nil
	end

	if self._pendingContainerOffset then
		self._pendingContainerOffset = nil

		self._paintingOpacity:SetPaintingContainerOffset(self._pendingContainerOffset[1], self._pendingContainerOffset[2], self._pendingContainerOffset[3])
	end

	if self._pendingPainting then
		self._pendingPainting = nil

		if not IsNil(self._pendingPainting.paintingTF) and not IsNil(self._pendingPainting.parent) then
			self:SetOpacityPainting(self._pendingPainting.paintingTF, self._pendingPainting.parent, self._pendingPainting.type)
			self._paintingOpacity:RevertPaintingContent()
		end
	end
end

function PaintingFadeManager:UpdateProgress()
	if self._progressNum and self._progressNum < 100 then
		self._progressNum = self._progressNum + math.random(3, 7)
		self._progressNum = math.min(self._progressNum, 100)
	end

	if self._progressNum and not IsNil(self._progressText) then
		setText(self._progressText, tostring(self._progressNum) .. "%")
	end
end

function PaintingFadeManager:OnScreenSizeChange()
	if self:IsOpacityReady() and not IsNil(self._rawImageGo) and not IsNil(self._uiCanvasTF) then
		local var_10_0 = math.ceil(self._uiCanvasTF.sizeDelta.x)
		local var_10_1 = math.ceil(self._uiCanvasTF.sizeDelta.y)

		if self._rawImageGo.transform.sizeDelta.x ~= var_10_0 or self._rawImageGo.transform.sizeDelta.y ~= var_10_1 then
			self._paintingOpacity:ResizeRenderTexture(var_10_0, var_10_1)

			self._rawImageGo.transform.sizeDelta = Vector2(var_10_0, var_10_1)
		end
	end
end

function PaintingFadeManager:CreateRawImage()
	self._rawImageGo = GameObject.New("PaintingRawImage")

	self._rawImageGo:AddComponent(typeof(UnityEngine.UI.RawImage))

	self._rawImageCom = GetComponent(self._rawImageGo, "UnityEngine.UI.RawImage")
	self._rawImageCom.raycastTarget = false

	setActive(self._rawImageGo, false)
end

function PaintingFadeManager:ResetPaintingContainerOffset(arg_12_1, arg_12_2, arg_12_3)
	if self._isDispose then
		return
	end

	if self:IsOpacityReady() then
		self._paintingOpacity:SetPaintingContainerOffset(arg_12_1, arg_12_2, arg_12_3)
	else
		self._pendingContainerOffset = {
			arg_12_1,
			arg_12_2,
			arg_12_3
		}
	end

	self:ResetRawImageOffset()
end

function PaintingFadeManager:UpdateContainerOffset()
	if self:IsOpacityReady() and not IsNil(self._rawPaintingContiner) then
		self._paintingOpacity:SetContainerOffset(self._rawPaintingContiner.anchoredPosition, self._rawPaintingContiner.localScale)
	end
end

function PaintingFadeManager:GetPaintingContainer()
	if not self:IsOpacityReady() then
		return nil
	end

	return self._paintingOpacity:GetContainerTF()
end

function PaintingFadeManager:GetSpinePaintingContainer()
	if not self:IsOpacityReady() then
		return nil
	end

	return self._paintingOpacity:GetSpinePaintingContainer()
end

function PaintingFadeManager:SetLoading(arg_16_1)
	if self._isDispose then
		return
	end

	if IsNil(self._progressUI) then
		self._pendingLoading = arg_16_1 and true or nil

		return
	end

	self._progressNum = math.random(0, 80)

	if arg_16_1 then
		if not self._overlay then
			self._overlay = true

			pg.UIMgr.GetInstance():OverlayPanel(self._progressUI, {
				type = LayerWeightConst.UI_TYPE_SUB
			})
		end

		setActive(self._progressUI, true)
		self:UpdateProgress()
	else
		if self._overlay then
			self._overlay = false

			pg.UIMgr.GetInstance():UnOverlayPanel(self._progressUI)
		end

		setActive(self._progressUI, false)
	end
end

function PaintingFadeManager:SetRawPaintingContainer(arg_17_1, arg_17_2)
	if self._isDispose then
		return
	end

	self._rawPaintingContiner = arg_17_1
	self._rawImageContainer = arg_17_2 or self._rawPaintingContiner.parent

	setParent(self._rawImageGo.transform, self._rawImageContainer, false)
	self:ResetRawImageOffset()
end

function PaintingFadeManager:ResetRawImageOffset()
	if IsNil(self._rawImageContainer) or IsNil(self._rawImageGo) then
		return
	end

	local var_18_0 = self._rawImageContainer:InverseTransformPoint((GameObject.Find("UICamera"):GetComponent(typeof(UnityEngine.Camera)):ScreenToWorldPoint((Vector3(Screen.width / 2, Screen.height / 2)))))

	var_18_0.z = 0
	self._rawImageGo.transform.localPosition = var_18_0
end

function PaintingFadeManager:SetOpacityPainting(arg_19_1, arg_19_2, arg_19_3, arg_19_4)
	if self._isDispose then
		return
	end

	self.type = arg_19_3

	if not self:IsOpacityReady() then
		self._pendingPainting = {
			paintingTF = arg_19_1,
			parent = arg_19_2,
			type = arg_19_3
		}

		return
	end

	if arg_19_3 == self.PAINTING_TYPE.MESH then
		self._paintingOpacity:SetMeshPainting(arg_19_1, arg_19_2)
	elseif arg_19_3 == self.PAINTING_TYPE.SPINE then
		self._paintingOpacity:SetSpinePainting(arg_19_1, arg_19_2)
	elseif arg_19_3 == self.PAINTING_TYPE.LIVE2D then
		self._paintingOpacity:SetLive2DPainting(arg_19_1, arg_19_2)
	end
end

function PaintingFadeManager:DisablePainting()
	self._pendingPainting = nil

	if self:IsOpacityReady() then
		self._paintingOpacity:DisablePainting()
	end
end

function PaintingFadeManager:SetPaintingFadeOut(arg_21_1)
	if self:IsOpacityReady() then
		if not isActive(self._rawImageGo) then
			setActive(self._rawImageGo, true)
		end

		self._paintingOpacity:SetRawImageAlpha(1)
		self._paintingOpacity:SetPaintingAlphaTween(0, self._fadeOutTime, arg_21_1)
	elseif arg_21_1 then
		arg_21_1()

		arg_21_1 = nil
	end

	self._paintingFadeFlag = true
end

function PaintingFadeManager:SetPaintingFadeIn(arg_22_1)
	if self:IsOpacityReady() then
		if not isActive(self._rawImageGo) then
			setActive(self._rawImageGo, true)
		end

		self._paintingOpacity:SetRawImageAlpha(0)
		self._paintingOpacity:SetPaintingAlphaTween(1, (self.type == self.PAINTING_TYPE.LIVE2D or nil) and (var_0_1 or self._fadeInTime), arg_22_1)
	elseif arg_22_1 then
		arg_22_1()

		arg_22_1 = nil
	end

	self._paintingFadeFlag = true
end

function PaintingFadeManager:SetPaintingAlpha(arg_23_1)
	if not self:IsOpacityReady() then
		return
	end

	if not isActive(self._rawImageGo) then
		setActive(self._rawImageGo, true)
	end

	self._paintingOpacity:ClearAlphaTween()
	self._paintingOpacity:SetRawImageAlpha(arg_23_1)
end

function PaintingFadeManager:SetMeshPaintingFillter(arg_24_1)
	if self._isDispose then
		return
	end

	if self:IsOpacityReady() then
		self._paintingOpacity:SetMeshPaintingFillter(arg_24_1)
	else
		self._pendingFillter = arg_24_1
	end
end

function PaintingFadeManager:RevertPaintingContainer()
	if not self:IsOpacityReady() then
		return
	end

	self._paintingOpacity:RevertPaintingContent()
end

function PaintingFadeManager:Dispose()
	if self._isDispose then
		return
	end

	self._isDispose = true
	self._rawPaintingContiner = nil
	self._rawImageContainer = nil
	self._bgContiner = nil
	self._pendingPainting = nil
	self._pendingFillter = nil
	self._pendingContainerOffset = nil
	self._pendingLoading = nil

	if self._progressUI then
		if self._overlay then
			self._overlay = false

			pg.UIMgr.GetInstance():UnOverlayPanel(self._progressUI)
		end

		Destroy(self._progressUI)

		self._progressUI = nil
		self._progressText = nil
	end

	if self._screenTimer then
		self._screenTimer:Stop()

		self._screenTimer = nil
	end

	if self._paintingOpacity then
		self._paintingOpacity:Dispose()

		self._paintingOpacity = nil
	end

	if self._rawImageGo then
		Destroy(self._rawImageGo)

		self._rawImageGo = nil
		self._rawImageCom = nil
	end
end

return PaintingFadeManager
