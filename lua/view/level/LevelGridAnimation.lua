local LevelGrid = import(".LevelGrid")

function LevelGrid.GetLoader(arg_1_0)
	return pg.AutoLoaderMgr.GetInstance():GetAutoLoader("level", AutoLoader)
end

local var_0_1 = Vector2(-60, 84.8)
local var_0_2 = Vector2(-50, 20)

function LevelGrid:PlaySubAnimation(arg_2_1, arg_2_2, arg_2_3)
	if not arg_2_1 then
		arg_2_3()

		return
	end

	local var_2_0 = arg_2_1:GetSpineRole()

	if not var_2_0 then
		arg_2_3()

		return
	end

	local var_2_1 = self.contextData.chapterVO

	var_2_0:SetAction((arg_2_2 or nil) and (ChapterConst.ShipSwimAction or ChapterConst.ShipIdleAction))
	arg_2_1:PlayShuiHua()

	local var_2_2 = var_2_1:GetQuickPlayFlag() and 0.1 or 0.3
	local var_2_3 = arg_2_2 and 1 or 0
	local var_2_4 = arg_2_2 and 0 or 1

	self:frozen()
	var_2_0:TweenShining(var_2_2, nil, var_2_3, var_2_4, Color.New(1, 1, 1, 0), Color.New(1, 1, 1, 1), false, false, function(arg_3_0)
		if not IsNil(arg_2_1.tfAmmo) then
			arg_2_1.tfAmmo.anchoredPosition = Vector2.Lerp(var_0_2, var_0_1, arg_3_0)
		end
	end, function()
		if self.exited then
			return
		end

		self:unfrozen()
		arg_2_1:SetActiveModel(not arg_2_2)

		if arg_2_3 then
			arg_2_3()
		end
	end)
end

function LevelGrid.TeleportCellByPortalWithCameraMove(arg_5_0, arg_5_1, arg_5_2, arg_5_3, arg_5_4)
	local var_5_0

	parallelAsync({
		function(arg_6_0)
			var_5_0 = arg_6_0
		end,
		function(arg_7_0)
			arg_5_0:TeleportFleetByPortal(arg_5_2, arg_5_3, function()
				arg_5_0:focusOnCell(arg_5_1.line, var_5_0)
			end, arg_7_0)
		end
	}, arg_5_4)
end

function LevelGrid:TeleportFleetByPortal(arg_9_1, arg_9_2, arg_9_3, arg_9_4)
	if not arg_9_2[1] or not arg_9_2[2] then
		arg_9_4()

		return
	end

	local var_9_0 = arg_9_1:GetSpineRole()

	if not var_9_0 then
		arg_9_4()

		return
	end

	self:frozen()

	local var_9_1 = self.contextData.chapterVO:GetQuickPlayFlag() and 0.1 or 0.3

	var_9_0:TweenShining(var_9_1, nil, 1, 0, Color.New(1, 1, 1, 0), Color.New(1, 1, 1, 1), false, false, nil, function()
		if self.exited then
			return
		end

		if arg_9_3 then
			arg_9_3()
		end

		self:updateFleet(table.indexof(self.cellFleets, arg_9_1))
		var_9_0:TweenShining(var_9_1, nil, 0, 1, Color.New(1, 1, 1, 0), Color.New(1, 1, 1, 1), false, false, nil, function()
			if self.exited then
				return
			end

			self:unfrozen()
			existCall(arg_9_4)
		end)
	end)
end

function LevelGrid:adjustCameraFocus(arg_12_1)
	local var_12_0 = self.cellFleets[self.contextData.chapterVO.fleets[self.contextData.chapterVO.findex].id]

	if var_12_0 then
		self:cameraFocus(var_12_0.tf.position, arg_12_1)
	else
		existCall(arg_12_1)
	end
end

function LevelGrid:focusOnCell(arg_13_1, arg_13_2)
	self:cameraFocus(self.cellRoot:Find((ChapterCell.Line2Name(arg_13_1.row, arg_13_1.column))).position, arg_13_2)
end

function LevelGrid:cameraFocus(arg_14_1, arg_14_2)
	local var_14_0 = self._tf:Find(ChapterConst.PlaneName)

	assert(var_14_0, "plane not exist.")
	LeanTween.cancel(self._tf.gameObject, true)

	local var_14_1 = self._tf.parent:InverseTransformVector(arg_14_1 - var_14_0.position)

	var_14_1.x = var_14_1.x + var_14_0.localPosition.x
	var_14_1.y = var_14_1.y + var_14_0.localPosition.y - var_14_0.localPosition.z * math.tan(math.pi / 180 * self.contextData.chapterVO.theme.angle)
	var_14_1.x = math.clamp(-var_14_1.x, self.leftBound, self.rightBound)
	var_14_1.y = math.clamp(-var_14_1.y, self.bottomBound, self.topBound)
	var_14_1.z = 0
	self.dragTrigger.enabled = false

	LeanTween.moveLocal(self._tf.gameObject, var_14_1, 0.4):setEase(LeanTweenType.easeInOutSine):setOnComplete(System.Action(function()
		if self.exited then
			return
		end

		self.dragTrigger.enabled = true

		existCall(arg_14_2)
	end))
end

function LevelGrid:PlayChampionSubmarineAnimation(arg_16_1, arg_16_2, arg_16_3)
	local var_16_0 = self.contextData.chapterVO:getChampionIndex(arg_16_1.row, arg_16_1.column)

	if not var_16_0 or var_16_0 <= 0 then
		if arg_16_3 then
			arg_16_3()
		end

		return
	end

	local var_16_1 = self.cellChampions[var_16_0]

	if not self.cellChampions[var_16_0] then
		if arg_16_3 then
			arg_16_3()
		end

		return
	end

	self:PlaySubAnimation(var_16_1, arg_16_2, arg_16_3)
end

function LevelGrid:shakeCell(arg_17_1, arg_17_2)
	local var_17_0
	local var_17_1 = self.contextData.chapterVO:getChampion(arg_17_1.row, arg_17_1.column)

	if var_17_1 and var_17_1.flag == ChapterConst.CellFlagActive then
		var_17_0 = self.cellChampions[self.contextData.chapterVO:getChampionIndex(arg_17_1.row, arg_17_1.column)].tf
	elseif ChapterConst.IsEnemyAttach(self.contextData.chapterVO:getChapterCell(arg_17_1.row, arg_17_1.column).attachment) then
		var_17_0 = self.attachmentCells[ChapterCell.Line2Name(arg_17_1.row, arg_17_1.column)].tf
	else
		existCall(arg_17_2)

		return
	end

	local var_17_2 = var_17_0.localPosition.x

	var_17_0.localPosition.x = var_17_0.localPosition.x + 10
	var_17_0.localPosition = var_17_0.localPosition

	LeanTween.moveX(var_17_0, var_17_2 - 10, 0.05):setEase(LeanTweenType.easeInOutSine):setLoopPingPong(3):setOnComplete(System.Action(function()
		var_17_0.localPosition.x = var_17_2
		var_17_0.localPosition = var_17_0.localPosition

		if arg_17_2 then
			arg_17_2()
		end
	end))
	self:PlayAttachmentEffect(arg_17_1.row, arg_17_1.column, "huoqiubaozha", Vector2.zero)

	return var_17_0
end

function LevelGrid:PlayShellFx(arg_19_1, arg_19_2)
	local var_19_0 = self.cellRoot:Find((ChapterCell.Line2Name(arg_19_1.row, arg_19_1.column))):Find(ChapterConst.ChildAttachment)
	local var_19_1 = arg_19_1.row * ChapterConst.PriorityPerRow + ChapterConst.CellPriorityUpperEffect
	local var_19_2
	local var_19_3

	seriesAsync({
		function(arg_20_0)
			var_19_3 = self:GetLoader():GetPrefab("effect/ATdun_full_SLG", "ATdun_full_SLG", true, function(arg_21_0)
				setParent(arg_21_0, var_19_0)
				pg.ViewUtils.SetSortingOrder(arg_21_0, var_19_1)

				var_19_2 = arg_21_0

				arg_20_0()
			end)
		end,
		function(arg_22_0)
			Timer.New(arg_22_0, 1, nil, true):Start()
		end,
		function(arg_23_0)
			if self.exited then
				return
			end

			if var_19_3 then
				self:GetLoader():CancelRequest(var_19_3)

				var_19_3 = nil
			end

			existCall(arg_19_2)
		end
	})
end

function LevelGrid:PlayMissileExplodAnim(arg_24_1, arg_24_2)
	local var_24_0 = self.cellRoot:Find((ChapterCell.Line2Name(arg_24_1.row, arg_24_1.column))):Find(ChapterConst.ChildAttachment)
	local var_24_1 = arg_24_1.row * ChapterConst.PriorityPerRow + ChapterConst.CellPriorityAttachment
	local var_24_2
	local var_24_3
	local var_24_4

	parallelAsync({
		function(arg_25_0)
			self.requestEffectMissile = self:GetLoader():GetPrefab("effect/dexiv4_SLG_missile", "dexiv4_SLG_missile", true, function(arg_26_0)
				setParent(arg_26_0, var_24_0)
				setActive(arg_26_0, false)
				pg.ViewUtils.SetSortingOrder(arg_26_0, var_24_1)

				var_24_2 = arg_26_0

				arg_25_0()
			end)
		end,
		function(arg_27_0)
			self.requestEffectHitFx = self:GetLoader():GetPrefab("effect/ShellHitBlue", "ShellHitBlue", true, function(arg_28_0)
				setParent(arg_28_0, var_24_0)
				setActive(arg_28_0, false)
				pg.ViewUtils.SetSortingOrder(arg_28_0, var_24_1)

				var_24_3 = arg_28_0

				arg_27_0()
			end)
		end
	}, function()
		seriesAsync({
			function(arg_30_0)
				local var_30_0 = Vector3(150, 600)

				setLocalPosition(var_24_2, var_30_0)

				tf(var_24_2).localRotation = Quaternion.FromToRotation(Vector3.right, -var_30_0)

				setActive(var_24_2, true)

				var_24_4 = LeanTween.moveLocal(go(var_24_2), Vector3.zero, 0.7):setEase(LeanTweenType.easeInOutSine):setOnComplete(System.Action(arg_30_0)).id
				self.tweens[var_24_4] = true
			end,
			function(arg_31_0)
				self.tweens[var_24_4] = nil

				if self.requestEffectMissile then
					self:GetLoader():CancelRequest(self.requestEffectMissile)

					self.requestEffectMissile = nil
				end

				var_24_2 = nil

				setActive(var_24_3, true)
				setLocalScale(var_24_3, Vector3.one)

				local var_31_0 = go(var_24_3):GetComponent(typeof(ParticleSystemEvent))

				var_31_0:SetEndEvent(function(arg_32_0)
					var_31_0:SetEndEvent(nil)

					if self.requestEffectHitFx then
						self:GetLoader():CancelRequest(self.requestEffectHitFx)

						self.requestEffectHitFx = nil
					end

					var_24_3 = nil
				end)
				arg_31_0()
			end,
			arg_24_2
		})
	end)
end

function LevelGrid.PlaySonarDetectAnim(arg_33_0, arg_33_1, arg_33_2)
	existCall(arg_33_2)
end

function LevelGrid:PlayAttachmentEffect(arg_34_1, arg_34_2, arg_34_3, arg_34_4, arg_34_5)
	local var_34_0 = self.cellRoot:Find((ChapterCell.Line2Name(arg_34_1, arg_34_2)))

	if not var_34_0 then
		existCall(arg_34_5)

		return
	end

	self:PlayParticleSystem(arg_34_3, var_34_0:Find(ChapterConst.ChildAttachment), arg_34_4, arg_34_5)
end

function LevelGrid:PlayParticleSystem(arg_35_1, arg_35_2, arg_35_3, arg_35_4)
	local var_35_0

	var_35_0 = self:GetLoader():GetPrefab("effect/" .. arg_35_1, "", true, function(arg_36_0)
		setParent(arg_36_0, arg_35_2)

		if arg_35_3 then
			tf(arg_36_0).localPosition = arg_35_3
		end

		arg_36_0:GetComponent(typeof(ParticleSystem)):Play()

		local var_36_0 = arg_36_0:GetComponent(typeof(ParticleSystemEvent))

		if not IsNil(var_36_0) then
			var_36_0:SetEndEvent(function(arg_37_0)
				if self.exited then
					return
				end

				if var_35_0 then
					self:GetLoader():CancelRequest(var_35_0)

					var_35_0 = nil
				end

				existCall(arg_35_4)
			end)
		end
	end)
end
