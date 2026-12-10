local CourtyardSpineFurnitureState = class("CourtyardSpineFurnitureState")

function CourtyardSpineFurnitureState:Ctor(arg_1_1, arg_1_2, arg_1_3, arg_1_4, arg_1_5)
	self._tf = arg_1_1.transform
	self.rectTF = arg_1_2
	self.rootTF = self._tf.parent
	self.furnitureSpineStateSkeletonGraphic = self._tf:GetComponent("Spine.Unity.SkeletonGraphic")
	self.furnitureSpineStateSkeletonAnimation = self._tf:GetComponent("Spine.Unity.SkeletonAnimation")
	self.furnitureSpineStateAnim = self._tf:GetComponent(typeof(Animation))
	self.selectedMat = arg_1_3
	self.canPlaceMat = arg_1_4
	self.cantPlaceMat = arg_1_5
end

function CourtyardSpineFurnitureState:Init(arg_2_1, arg_2_2)
	pg.UIMgr.GetInstance():LoadingOn(false)
	setActive(self._tf, false)
	LoadAnyAsync("sfurniture/" .. arg_2_2:GetFirstSlot():GetName(), "", typeof(GameObject), function(arg_3_0)
		onNextTick(function()
			pg.UIMgr.GetInstance():LoadingOff()

			if self.exited then
				return
			end

			self._tf.pivot = arg_3_0.transform.pivot
			self._tf.sizeDelta = arg_3_0.transform.sizeDelta
			self._tf.localPosition = arg_2_1:GetSpinePoint()
			self.furnitureSpineStateSkeletonGraphic.skeletonDataAsset = arg_3_0.transform:Find("spine"):GetComponent("Spine.Unity.SkeletonGraphic").skeletonDataAsset

			self.furnitureSpineStateSkeletonGraphic:Initialize(true)
			setActive(self._tf, true)

			self.furnitureSpineStateAnimUI = GetOrAddComponent(self._tf, typeof(SpineAnimUI))

			self:OnUpdateScale(arg_2_1)
			self:OnReset(arg_2_1)
		end)
	end)
end

function CourtyardSpineFurnitureState:OnInit(arg_5_1, arg_5_2)
	self:Init(arg_5_1, arg_5_2)
	setParent(self._tf, self.rectTF)
end

function CourtyardSpineFurnitureState:OnUpdateScale(arg_6_1)
	self._tf.localScale = Vector3(CourtYardCalcUtil.GetSign(arg_6_1._tf.localScale.x), 1, 1)
end

function CourtyardSpineFurnitureState:OnUpdate(arg_7_1)
	self._tf.localPosition = arg_7_1:GetSpinePoint()
end

function CourtyardSpineFurnitureState:OnCantPlace()
	if self.furnitureSpineStateSkeletonGraphic.material ~= self.cantPlaceMat then
		self.furnitureSpineStateSkeletonGraphic.material = self.cantPlaceMat

		self.furnitureSpineStateAnim:Play("anim_courtyard_spinered")
	end
end

function CourtyardSpineFurnitureState:OnCanPlace()
	if self.furnitureSpineStateSkeletonGraphic.material ~= self.canPlaceMat then
		self.furnitureSpineStateSkeletonGraphic.material = self.canPlaceMat

		self.furnitureSpineStateAnim:Play("anim_courtyard_spinegreen")
	end
end

function CourtyardSpineFurnitureState:OnReset(arg_10_1)
	if not self.furnitureSpineStateAnimUI then
		return
	end

	if self.furnitureSpineStateSkeletonGraphic.material ~= self.selectedMat then
		self.furnitureSpineStateSkeletonGraphic.material = self.selectedMat

		self.furnitureSpineStateAnim:Play("anim_courtyard_spinewhite")
	end

	local var_10_0 = arg_10_1.animator:GetNormalAnimationName()

	if var_10_0 then
		self.furnitureSpineStateAnimUI:SetAction(var_10_0, 0)
	end
end

function CourtyardSpineFurnitureState:OnClear()
	if self.furnitureSpineStateAnimUI then
		Object.Destroy(self.furnitureSpineStateAnimUI)

		self.furnitureSpineStateAnimUI = nil
	end

	setParent(self._tf, self.rootTF)
end

return CourtyardSpineFurnitureState
