local StoryAnimtion = class("StoryAnimtion")

function StoryAnimtion:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function StoryAnimtion:Ctor()
	self.tweens = {}
	self.timers = {}
	self.timeScale = 1
end

function StoryAnimtion:SetTimeScale(arg_3_1)
	self.timeScale = arg_3_1
end

function StoryAnimtion:moveLocal(arg_4_1, arg_4_2, arg_4_3, arg_4_4, arg_4_5, arg_4_6, arg_4_7)
	self:DelayCall(arg_4_5, function()
		local var_5_0 = LeanTween.moveLocal(arg_4_1.gameObject, arg_4_3, arg_4_4 * self.timeScale)

		var_5_0:setFrom(arg_4_2)

		if arg_4_7 then
			var_5_0:setOnComplete(System.Action(arg_4_7))
		end

		if arg_4_6 then
			var_5_0:setEase(arg_4_6)
		end

		table.insert(self.tweens, arg_4_1)
	end)
end

function StoryAnimtion:moveLocalPath(arg_6_1, arg_6_2, arg_6_3, arg_6_4, arg_6_5, arg_6_6)
	if #arg_6_2 <= 3 then
		self:moveLocal(arg_6_1, arg_6_2[1], arg_6_2[#arg_6_2], arg_6_3, arg_6_4, arg_6_5, arg_6_6)

		return
	end

	local var_6_0 = System.Array.CreateInstance(typeof(UnityEngine.Vector3), #arg_6_2)

	for iter_6_0, iter_6_1 in ipairs(arg_6_2) do
		var_6_0[iter_6_0 - 1] = iter_6_1
	end

	self:DelayCall(arg_6_4, function()
		local var_7_0 = LeanTween.moveLocal(arg_6_1.gameObject, var_6_0, arg_6_3 * self.timeScale)

		if arg_6_6 then
			var_7_0:setOnComplete(System.Action(arg_6_6))
		end

		if arg_6_5 then
			var_7_0:setEase(arg_6_5)
		end

		table.insert(self.tweens, arg_6_1)
	end)
end

function StoryAnimtion:TweenMove(arg_8_1, arg_8_2, arg_8_3, arg_8_4, arg_8_5, arg_8_6)
	self:DelayCall(arg_8_5, function()
		local var_9_0 = LeanTween.move(rtf(arg_8_1), arg_8_2, arg_8_3 * self.timeScale)

		if arg_8_4 > 1 then
			var_9_0:setLoopPingPong(arg_8_4)
		end

		if arg_8_6 then
			var_9_0:setOnComplete(System.Action(arg_8_6))
		end

		table.insert(self.tweens, arg_8_1)
	end)
end

function StoryAnimtion:TweenScale(arg_10_1, arg_10_2, arg_10_3, arg_10_4, arg_10_5)
	self:DelayCall(arg_10_4, function()
		if arg_10_5 then
			LeanTween.scale(rtf(arg_10_1), arg_10_2, arg_10_3 * self.timeScale):setOnComplete(System.Action(arg_10_5))
		end

		table.insert(self.tweens, arg_10_1)
	end)
end

function StoryAnimtion:TweenRotate(arg_12_1, arg_12_2, arg_12_3, arg_12_4, arg_12_5, arg_12_6)
	self:DelayCall(arg_12_5, function()
		if arg_12_6 then
			LeanTween.rotate(rtf(arg_12_1), arg_12_2, arg_12_3 * self.timeScale):setLoopPingPong(arg_12_4):setOnComplete(System.Action(arg_12_6))
		end

		table.insert(self.tweens, arg_12_1)
	end)
end

function StoryAnimtion:TweenValueForcanvasGroup(arg_14_1, arg_14_2, arg_14_3, arg_14_4, arg_14_5, arg_14_6)
	self:DelayCall(arg_14_5, function()
		if arg_14_6 then
			LeanTween.value(go(arg_14_1), arg_14_2, arg_14_3, arg_14_4 * self.timeScale):setOnUpdate(System.Action_float(function(arg_16_0)
				arg_14_1.alpha = arg_16_0
			end)):setOnComplete(System.Action(arg_14_6))
		end

		table.insert(self.tweens, arg_14_1.gameObject.transform)
	end)
end

function StoryAnimtion:TweenValue(arg_17_1, arg_17_2, arg_17_3, arg_17_4, arg_17_5, arg_17_6, arg_17_7)
	self:DelayCall(arg_17_5, function()
		if arg_17_7 then
			LeanTween.value(go(arg_17_1), arg_17_2, arg_17_3, arg_17_4 * self.timeScale):setOnUpdate(System.Action_float(arg_17_6)):setOnComplete(System.Action(function()
				if arg_17_7 then
					arg_17_7()
				end
			end))
		end

		table.insert(self.tweens, arg_17_1)
	end)
end

function StoryAnimtion:TweenValueWithEase(arg_20_1, arg_20_2, arg_20_3, arg_20_4, arg_20_5, arg_20_6, arg_20_7, arg_20_8)
	self:DelayCall(arg_20_5, function()
		if arg_20_8 then
			LeanTween.value(go(arg_20_1), arg_20_2, arg_20_3, arg_20_4 * self.timeScale):setOnUpdate(System.Action_float(arg_20_7)):setEase(arg_20_6):setOnComplete(System.Action(function()
				if arg_20_8 then
					arg_20_8()
				end
			end))
		end

		table.insert(self.tweens, arg_20_1)
	end)
end

function StoryAnimtion:TweenValueLoop(arg_23_1, arg_23_2, arg_23_3, arg_23_4, arg_23_5, arg_23_6, arg_23_7)
	self:DelayCall(arg_23_5, function()
		if arg_23_7 then
			LeanTween.value(go(arg_23_1), arg_23_2, arg_23_3, arg_23_4 * self.timeScale):setOnUpdate(System.Action_float(arg_23_6)):setLoopClamp():setOnComplete(System.Action(function()
				if arg_23_7 then
					arg_23_7()
				end
			end))
		end

		table.insert(self.tweens, arg_23_1)
	end)
end

function StoryAnimtion:TweenTextAlpha(arg_26_1, arg_26_2, arg_26_3, arg_26_4, arg_26_5)
	self:DelayCall(arg_26_4, function()
		if arg_26_5 then
			LeanTween.textAlpha(arg_26_1, arg_26_2, (arg_26_3 or 1) * self.timeScale):setOnComplete(System.Action(arg_26_5))
		end

		table.insert(self.tweens, arg_26_1)
	end)
end

function StoryAnimtion:TweenAlpha(arg_28_1, arg_28_2, arg_28_3, arg_28_4, arg_28_5, arg_28_6)
	self:DelayCall(arg_28_5, function()
		if arg_28_6 then
			LeanTween.alpha(arg_28_1, arg_28_3, arg_28_4 * self.timeScale):setFrom(arg_28_2):setOnComplete(System.Action(arg_28_6))
		end

		table.insert(self.tweens, arg_28_1)
	end)
end

function StoryAnimtion:TweenMovex(arg_30_1, arg_30_2, arg_30_3, arg_30_4, arg_30_5, arg_30_6, arg_30_7)
	self:DelayCall(arg_30_5, function()
		local var_31_0 = LeanTween.moveX(arg_30_1, arg_30_2, arg_30_4 * self.timeScale):setFrom(arg_30_3)

		if arg_30_6 then
			var_31_0:setLoopPingPong(arg_30_6)
		end

		if arg_30_7 then
			var_31_0:setOnComplete(System.Action(arg_30_7))
		end

		table.insert(self.tweens, arg_30_1)
	end)
end

function StoryAnimtion:TweenMovey(arg_32_1, arg_32_2, arg_32_3, arg_32_4, arg_32_5, arg_32_6, arg_32_7)
	self:DelayCall(arg_32_5, function()
		local var_33_0 = LeanTween.moveY(arg_32_1, arg_32_2, arg_32_4 * self.timeScale):setFrom(arg_32_3)

		if arg_32_6 then
			var_33_0:setLoopPingPong(arg_32_6)
		end

		if arg_32_7 then
			var_33_0:setOnComplete(System.Action(arg_32_7))
		end

		table.insert(self.tweens, arg_32_1)
	end)
end

function StoryAnimtion:IsTweening(arg_34_1)
	return LeanTween.isTweening(arg_34_1)
end

function StoryAnimtion:CancelTween(arg_35_1)
	if self:IsTweening(arg_35_1) then
		LeanTween.cancel(arg_35_1)
	end
end

function StoryAnimtion:DelayCall(arg_36_1, arg_36_2)
	if not arg_36_1 or arg_36_1 <= 0 then
		arg_36_2()

		return
	end

	self.timers[arg_36_2] = StoryTimer.New(function()
		self.timers[arg_36_2]:Stop()

		self.timers[arg_36_2] = nil

		arg_36_2()
	end, arg_36_1 * self.timeScale, 1)

	self.timers[arg_36_2]:Start()
end

function StoryAnimtion:UnscaleDelayCall(arg_38_1, arg_38_2)
	if arg_38_1 <= 0 then
		arg_38_2()

		return
	end

	self.timers[arg_38_2] = StoryTimer.New(function()
		self.timers[arg_38_2]:Stop()

		self.timers[arg_38_2] = nil

		arg_38_2()
	end, arg_38_1, 1)

	self.timers[arg_38_2]:Start()
end

function StoryAnimtion:CreateDelayTimer(arg_40_1, arg_40_2)
	if arg_40_1 == 0 then
		arg_40_2()

		return nil
	end

	local var_40_0 = StoryTimer.New(arg_40_2, arg_40_1 * self.timeScale, 1)

	var_40_0:Start()

	return var_40_0
end

function StoryAnimtion:PauseAllTween()
	for iter_41_0, iter_41_1 in ipairs(self.tweens) do
		if not IsNil(iter_41_1) and self:IsTweening(iter_41_1.gameObject) then
			LeanTween.pause(iter_41_1.gameObject)
		end
	end
end

function StoryAnimtion:ResumeAllTween()
	for iter_42_0, iter_42_1 in ipairs(self.tweens) do
		if not IsNil(iter_42_1) then
			LeanTween.resume(iter_42_1.gameObject)
		end
	end
end

function StoryAnimtion:PauseAllTimer()
	for iter_43_0, iter_43_1 in pairs(self.timers) do
		iter_43_1:Pause()
	end
end

function StoryAnimtion:ResumeAllTimer()
	for iter_44_0, iter_44_1 in pairs(self.timers) do
		iter_44_1:Resume()
	end
end

function StoryAnimtion:ResumeAllAnimation()
	self:ResumeAllTween()
	self:ResumeAllTimer()
end

function StoryAnimtion:PauseAllAnimation()
	self:PauseAllTween()
	self:PauseAllTimer()
end

function StoryAnimtion:ClearAllTween()
	for iter_47_0, iter_47_1 in ipairs(self.tweens) do
		if not IsNil(iter_47_1) and self:IsTweening(iter_47_1.gameObject) then
			LeanTween.cancel(iter_47_1.gameObject)
		end
	end

	self.tweens = {}
end

function StoryAnimtion:ClearAllTimers()
	for iter_48_0, iter_48_1 in pairs(self.timers) do
		iter_48_1:Stop()
	end

	self.timers = {}
end

function StoryAnimtion:ClearTimer(arg_49_1)
	if arg_49_1 and self.timers[arg_49_1] then
		self.timers[arg_49_1]:Stop()

		self.timers[arg_49_1] = nil
	end
end

function StoryAnimtion:ClearAnimation()
	self:ClearAllTween()
	self:ClearAllTimers()
end

return StoryAnimtion
