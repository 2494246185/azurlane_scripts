local SpineCellView = import(".SpineCellView")
local FleetCellView = class("FleetCellView", DecorateClass(import(".DynamicCellView"), SpineCellView))

function FleetCellView:Ctor(arg_1_1)
	FleetCellView.super.Ctor(self, arg_1_1)
	SpineCellView.Ctor(self)
	SpineCellView.InitCellTransform(self)

	self.tfArrow = self.tf:Find("arrow")
	self.tfAmmo = self.tf:Find("ammo")
	self.tfAmmoText = self.tfAmmo:Find("text")
	self.tfOp = self.tf:Find("op")
	self.tfIconRecorded = nil
	self.RecordedFlag = nil
	self.requestDic = {}
end

function FleetCellView:GetOrder()
	return ChapterConst.CellPriorityFleet
end

function FleetCellView:showPoisonDamage(arg_3_1)
	local var_3_0 = self.tfShip.localPosition

	if self.requestDic.PoisonDamage then
		self:GetLoader():CancelRequest(self.requestDic.PoisonDamage)

		self.requestDic.PoisonDamage = nil
	end

	self.requestDic.PoisonDamage = self:GetLoader():GetPrefab("ui/" .. "dexiv4_SLG_poison", "dexiv4_SLG_poison", true, function(arg_4_0)
		setParent(arg_4_0.transform, self.tf, false)
		LeanTween.moveY(self.tfShip, var_3_0.y - 10, 0.1):setEase(LeanTweenType.easeInOutSine):setLoopPingPong()

		local var_4_0 = arg_4_0:GetComponent(typeof(ParticleSystemEvent))

		if not IsNil(var_4_0) then
			var_4_0:AddEndEvent(function()
				self.tfShip.localPosition = var_3_0

				if self.requestDic.PoisonDamage then
					self:GetLoader():CancelRequest(self.requestDic.PoisonDamage)

					self.requestDic.PoisonDamage = nil
				end

				LeanTween.cancel(self.tfShip.gameObject)

				if arg_3_1 then
					arg_3_1()
				end
			end)
		end
	end)
end

function FleetCellView:SetActiveNoPassIcon(arg_6_1)
	if tobool(arg_6_1) ~= tobool(self.requestDic.NoPassIcon) then
		if self.requestDic.NoPassIcon then
			self:GetLoader():CancelRequest(self.requestDic.NoPassIcon)

			self.requestDic.NoPassIcon = nil
		else
			self.requestDic.NoPassIcon = self:GetLoader():GetPrefab("boxprefab/" .. "event_task_small", "event_task_small", true, function(arg_7_0)
				setParent(arg_7_0.transform, self.tf, false)
				setLocalPosition(arg_7_0, Vector3(0, 150, 0))
				LeanTween.moveY(rtf(arg_7_0), 150 - 10, 1):setEase(LeanTweenType.easeInOutSine):setLoopPingPong()
			end)
		end
	end
end

function FleetCellView:UpdateIconRecordedFlag(arg_8_1)
	self.RecordedFlag = arg_8_1

	self:UpdateIconRecorded()
end

function FleetCellView:UpdateIconRecorded()
	local var_9_0 = self.RecordedFlag and self.visible

	if not IsNil(self.tfIconRecorded) then
		setActive(self.tfIconRecorded, var_9_0)
	elseif var_9_0 and not self.requestDic.IconRecorded then
		self.requestDic.IconRecorded = self:GetLoader():GetPrefab("effect/fleet_status_recorded", "", true, function(arg_10_0)
			self.tfIconRecorded = tf(arg_10_0)

			setParent(arg_10_0, self.tf, false)
			setActive(arg_10_0, self.RecordedFlag and self.visible)
		end)
	end
end

function FleetCellView:TweenShining()
	local var_11_0 = self:GetSpineRole()

	if not var_11_0 then
		return
	end

	local var_11_1 = Color.black

	var_11_1.a = 0
	Color.gray.a = 0

	var_11_0:TweenShining(0.2, 2, 0, 1, var_11_1, Color.gray, true, true)
end

function FleetCellView:SetSpineVisible(arg_12_1)
	self.visible = arg_12_1

	FleetCellView.super.SetSpineVisible(self, arg_12_1)
	setActive(self.tfShadow, arg_12_1)
	self:UpdateIconRecorded()
end

function FleetCellView:StopTween()
	local var_13_0 = self:GetSpineRole()

	if not var_13_0 then
		return
	end

	var_13_0:StopTweenShining()
end

function FleetCellView:unloadSpine()
	FleetCellView.super.UnloadSpine(self)
end

function FleetCellView:OnCanvasUpDate()
	SpineCellView.UpdateSortingOrder(self)
end

function FleetCellView:Clear()
	for iter_16_0, iter_16_1 in pairs(self.requestDic) do
		self:GetLoader():CancelRequest(iter_16_1)
	end

	self.requestDic = {}

	SpineCellView.ClearSpine(self)
	FleetCellView.super.Clear(self)
end

return FleetCellView
