pg = pg or {}
pg.SceneAnimMgr = singletonClass("SceneAnimMgr")

function pg.SceneAnimMgr.Ctor(arg_1_0)
	arg_1_0.loadingList = {}
	arg_1_0.dormCallbackList = {}
end

function pg.SceneAnimMgr.GetLoader(arg_2_0)
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function pg.SceneAnimMgr.Init(arg_3_0, arg_3_1)
	print("initializing sceneanim manager...")
	LoadAnyAsync("ui/SceneAnimUI", "", typeof(GameObject), function(arg_4_0)
		arg_3_0._go = arg_4_0

		arg_3_0._go:SetActive(false)

		arg_3_0._tf = arg_3_0._go.transform

		arg_3_0._tf:SetParent(pg.UIMgr.GetInstance().OverlayToast, false)

		arg_3_0.container = arg_3_0._tf:Find("container")

		if arg_3_1 then
			arg_3_1()
		end
	end, true, true)
end

function pg.SceneAnimMgr:SixthAnniversaryJPCoverGoScene(arg_5_1)
	self.playing = true

	setActive(self._tf, true)

	local var_5_0

	var_5_0 = self:GetLoader():GetPrefab("ui/" .. "SixthAnniversaryJPCoverUI", "", true, function(arg_6_0)
		local var_6_0 = arg_6_0.transform

		setParent(arg_6_0.transform, self.container, false)
		setActive(arg_6_0.transform, true)

		local var_6_1 = arg_6_0.transform:Find("houshanyunwu"):GetComponent(typeof(SpineAnimUI))

		var_6_1:SetActionCallBack(function(arg_7_0)
			if arg_7_0 == "finish" then
				if var_5_0 then
					self:GetLoader():CancelRequest(var_5_0)

					var_5_0 = nil
				end

				self.playing = nil

				setActive(var_6_0, false)
				setActive(self._tf, false)
			elseif arg_7_0 == "action" then
				pg.m02:sendNotification(GAME.GO_SCENE, arg_5_1)
			end
		end)
		var_6_1:SetAction("action", 0)
	end)
end

function pg.SceneAnimMgr:OtherWorldCoverGoScene(arg_8_1, arg_8_2)
	self.playing = true

	setActive(self._tf, true)

	local var_8_0

	var_8_0 = self:GetLoader():GetPrefab("ui/" .. "OtherworldCoverUI", "", true, function(arg_9_0)
		local var_9_0 = arg_9_0.transform

		setParent(arg_9_0.transform, self.container, false)
		setActive(arg_9_0.transform, true)

		local var_9_1 = arg_9_0.transform:Find("yuncaizhuanchang"):GetComponent(typeof(SpineAnimUI))

		var_9_1:SetActionCallBack(function(arg_10_0)
			if arg_10_0 == "finish" then
				if var_8_0 then
					self:GetLoader():CancelRequest(var_8_0)

					var_8_0 = nil
				end

				self.playing = nil

				setActive(var_9_0, false)
				setActive(self._tf, false)
			elseif arg_10_0 == "action" then
				pg.m02:sendNotification(GAME.GO_SCENE, arg_8_1, arg_8_2)
			end
		end)
		var_9_1:SetAction("action", 0)
	end)
end

function pg.SceneAnimMgr:CommonSceneChange(arg_11_1, arg_11_2)
	table.insert(self.loadingList, {
		arg_11_1,
		arg_11_2
	})

	if not self.playing then
		self:DoSceneChange()
	end
end

function pg.SceneAnimMgr:DoSceneChange()
	self.playing = true

	setActive(self._tf, true)
	pg.UIMgr.GetInstance():LoadingOn(false)

	local var_12_0, var_12_1 = unpack(table.remove(self.loadingList, 1))
	local var_12_2 = self.container:Find(var_12_0)
	local var_12_3
	local var_12_4 = {}

	if not var_12_2 then
		table.insert(var_12_4, function(arg_13_0)
			var_12_3 = self:GetLoader():GetPrefab("ui/" .. var_12_0, "", true, function(arg_14_0)
				var_12_2 = arg_14_0.transform

				setParent(var_12_2, self.container, false)
				arg_13_0()
			end)
		end)
	end

	table.insert(var_12_4, function(arg_15_0)
		self:StartLoading(var_12_0, var_12_2, arg_15_0)
	end)
	table.insert(var_12_4, function(arg_16_0)
		local function var_16_1()
			if #self.loadingList > 0 and self.loadingList[1][1] == var_12_0 then
				var_12_0, var_12_1 = unpack(table.remove(self.loadingList, 1))

				var_12_1(var_16_1)
			else
				arg_16_0()
			end
		end

		var_12_1(nil)
		self:LoopLoading(var_12_0, var_12_2)
	end)
	table.insert(var_12_4, function(arg_18_0)
		self:EndLoading(var_12_0, var_12_2, arg_18_0)
	end)
	seriesAsync(var_12_4, function()
		if var_12_3 then
			self:GetLoader():CancelRequest(var_12_3)

			var_12_3 = nil
		end

		pg.UIMgr.GetInstance():LoadingOff()

		if #self.loadingList > 0 then
			self:DoSceneChange()
		else
			self.playing = nil

			setActive(self._tf, false)
		end
	end)
end

function pg.SceneAnimMgr.StartLoading(arg_20_0, arg_20_1, arg_20_2, arg_20_3)
	switch(arg_20_1, {
		Dorm3DLoading = function()
			GetComponent(arg_20_2, typeof(Animator)):SetBool("Finish", false)

			local var_21_0 = arg_20_2:Find("bg"):GetComponent(typeof(Image)).material

			var_21_0:SetInt("_DissolveTexFlip", 1)
			LeanTween.value(1, 0, 0.6):setOnUpdate(System.Action_float(function(arg_22_0)
				var_21_0:SetFloat("_Dissolve", arg_22_0)
			end)):setEase(LeanTweenType.easeOutCubic)
			arg_20_2:GetComponent("DftAniEvent"):SetTriggerEvent(arg_20_3)
			quickPlayAnimator(arg_20_2, "anim_dorm3d_loading_in")
		end,
		IslandplaneLoading = function()
			arg_20_2:GetComponent("DftAniEvent"):SetTriggerEvent(arg_20_3)
			quickPlayAnimation(arg_20_2, "anim_planeLoading_in")
			arg_20_2:Find("load"):GetComponent("SkeletonAnimation").AnimationState:SetAnimation(0, "cut_in", false)
		end,
		IslandcarLoading = function()
			arg_20_2:GetComponent("DftAniEvent"):SetTriggerEvent(arg_20_3)
			quickPlayAnimation(arg_20_2, "anim_planeLoading_in")
			arg_20_2:Find("load"):GetComponent("SkeletonAnimation").AnimationState:SetAnimation(0, "cut_in", false)
		end,
		jufengyuziyouqundao = function()
			arg_20_2 = arg_20_2:Find("scale")

			arg_20_2:GetComponent("DftAniEvent"):SetTriggerEvent(arg_20_3)
			quickPlayAnimator(arg_20_2, "jufeng")
		end,
		jufengyuziyouqundao_fullscreen = function()
			arg_20_2 = arg_20_2:Find("scale")

			arg_20_2:GetComponent("DftAniEvent"):SetTriggerEvent(arg_20_3)
			quickPlayAnimator(arg_20_2, "jufeng")
		end,
		jiarihangxianshanyaohaibin = function()
			arg_20_2 = arg_20_2:Find("scale")

			arg_20_2:GetComponent("DftAniEvent"):SetTriggerEvent(arg_20_3)
			quickPlayAnimator(arg_20_2, "manyou")
		end
	}, function()
		return
	end)
end

function pg.SceneAnimMgr.LoopLoading(arg_29_0, arg_29_1, arg_29_2)
	warning("loop loading style = " .. tostring(arg_29_1))
	switch(arg_29_1, {
		Dorm3DLoading = function()
			pg.CriMgr.GetInstance():PlaySE_V3("ui-dorm_loading_loop")
		end,
		IslandplaneLoading = function()
			arg_29_2:Find("load"):GetComponent("SkeletonAnimation").AnimationState:SetAnimation(0, "normal", true)
		end,
		IslandcarLoading = function()
			arg_29_2:Find("load"):GetComponent("SkeletonAnimation").AnimationState:SetAnimation(0, "normal", true)
		end
	}, function()
		return
	end)
end

function pg.SceneAnimMgr.EndLoading(arg_34_0, arg_34_1, arg_34_2, arg_34_3)
	switch(arg_34_1, {
		Dorm3DLoading = function()
			local var_35_0 = arg_34_2:Find("bg"):GetComponent(typeof(Image)).material

			var_35_0:SetInt("_DissolveTexFlip", 0)
			LeanTween.value(0, 1, 0.6):setOnUpdate(System.Action_float(function(arg_36_0)
				var_35_0:SetFloat("_Dissolve", arg_36_0)
			end)):setEase(LeanTweenType.easeInOutCubic)
			arg_34_2:GetComponent("DftAniEvent"):SetEndEvent(arg_34_3)
			GetComponent(arg_34_2, typeof(Animator)):SetBool("Finish", true)
		end,
		IslandplaneLoading = function()
			arg_34_2:GetComponent("DftAniEvent"):SetEndEvent(arg_34_3)
			quickPlayAnimation(arg_34_2, "anim_planeLoading_out")
		end,
		IslandcarLoading = function()
			arg_34_2:GetComponent("DftAniEvent"):SetEndEvent(arg_34_3)
			quickPlayAnimation(arg_34_2, "anim_planeLoading_out")
		end,
		jufengyuziyouqundao = function()
			arg_34_3()
		end,
		jufengyuziyouqundao_fullscreen = function()
			arg_34_3()
		end,
		jiarihangxianshanyaohaibin = function()
			arg_34_3()
		end
	}, function()
		return
	end)
end

function pg.SceneAnimMgr.RegisterDormNextCall(arg_43_0, arg_43_1)
	function arg_43_0.dormNextCall()
		arg_43_0.dormNextCall = nil

		return arg_43_1()
	end
end

function pg.SceneAnimMgr:Dorm3DSceneChange(arg_45_1)
	table.insert(self.dormCallbackList, arg_45_1)

	if not self.playing then
		pg.UIMgr.GetInstance():LoadingOn(false)
		self:DoDorm3DSceneChange()
	end

	existCall(self.dormNextCall)
end

function pg.SceneAnimMgr:DoDorm3DSceneChange(arg_46_1)
	self.playing = true

	setActive(self._tf, true)

	local var_46_0 = "Dorm3DLoading"
	local var_46_1
	local var_46_2 = {}

	if not arg_46_1 then
		table.insert(var_46_2, function(arg_47_0)
			var_46_1 = self:GetLoader():GetPrefab("ui/" .. var_46_0, "", true, function(arg_48_0)
				arg_46_1 = arg_48_0.transform

				setParent(arg_46_1, self.container, false)
				arg_47_0()
			end)
		end)
	end

	seriesAsync(var_46_2, function()
		local var_49_0 = arg_46_1:Find("bg"):GetComponent(typeof(Image)).material
		local var_49_1 = arg_46_1:GetComponent("DftAniEvent")

		var_49_1:SetTriggerEvent(function(arg_50_0)
			local function var_50_1()
				if #self.dormCallbackList > 0 then
					table.remove(self.dormCallbackList, 1)(var_50_1)
				else
					GetComponent(arg_46_1, typeof(Animator)):SetBool("Finish", true)
					var_49_0:SetInt("_DissolveTexFlip", 0)
					LeanTween.value(0, 1, 0.6):setOnUpdate(System.Action_float(function(arg_52_0)
						var_49_0:SetFloat("_Dissolve", arg_52_0)
					end)):setEase(LeanTweenType.easeInOutCubic)
				end
			end

			;(nil)()
			pg.CriMgr.GetInstance():PlaySE_V3("ui-dorm_loading_loop")
		end)
		var_49_1:SetEndEvent(function(arg_53_0)
			if #self.dormCallbackList > 0 then
				quickPlayAnimator(arg_46_1, "anim_dorm3d_loading_in")
				self:DoDorm3DSceneChange(arg_46_1)
			else
				if var_46_1 then
					self:GetLoader():CancelRequest(var_46_1)

					var_46_1 = nil
				end

				self.playing = nil

				setActive(self._tf, false)
				pg.UIMgr.GetInstance():LoadingOff()
			end
		end)
		GetComponent(arg_46_1, typeof(Animator)):SetBool("Finish", false)
		var_49_0:SetInt("_DissolveTexFlip", 1)
		LeanTween.value(1, 0, 0.6):setOnUpdate(System.Action_float(function(arg_54_0)
			var_49_0:SetFloat("_Dissolve", arg_54_0)
		end)):setEase(LeanTweenType.easeOutCubic)
	end)
end

function pg.SceneAnimMgr:IsPlaying()
	return self.playing
end

function pg.SceneAnimMgr:Dispose()
	setActive(self._tf, false)

	self.playing = nil
end
