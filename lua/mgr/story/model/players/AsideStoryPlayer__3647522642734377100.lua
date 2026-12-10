local AsideStoryPlayer = class("AsideStoryPlayer", import(".StoryPlayer"))

function AsideStoryPlayer:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function AsideStoryPlayer:Ctor(arg_2_1)
	AsideStoryPlayer.super.Ctor(self, arg_2_1)

	self.hrzList = UIItemList.New(self.asidePanel:Find("aside"), self.asidePanel:Find("aside/aside_txt_tpl"))
	self.vetList = UIItemList.New(self.asidePanel:Find("aside_2"), self.asidePanel:Find("aside_2/aside_txt_tpl_2"))
	self.leftBotomVetList = UIItemList.New(self.asidePanel:Find("aside_3"), self.asidePanel:Find("aside_3/aside_txt_tpl"))
	self.centerWithFrameVetList = UIItemList.New(self.asidePanel:Find("aside_4"), self.asidePanel:Find("aside_4/aside_txt_tpl"))
	self.centerWithFrameVetListMargin = UIItemList.New(self.asidePanel:Find("aside_4_1"), self.asidePanel:Find("aside_4_1/aside_txt_tpl"))
	self.dataTxt = self.asidePanel:Find("aside_sign_date")
	self.meshImagePaintingContainer = self.asidePanel:Find("actor_middle")
end

function AsideStoryPlayer:OnReset(arg_3_1, arg_3_2, arg_3_3)
	setActive(self.asidePanel, true)
	setActive(self.curtain, true)
	setActive(self.hrzList.container, false)
	setActive(self.vetList.container, false)
	setActive(self.leftBotomVetList.container, false)
	setActive(self.centerWithFrameVetList.container, false)
	setActive(self.centerWithFrameVetListMargin.container, false)
	setActive(self.actorPanel, false)

	self.curtainCg.alpha = 1

	setText(self.dataTxt, "")
	arg_3_3()
end

function AsideStoryPlayer:OnInit(arg_4_1, arg_4_2, arg_4_3)
	if arg_4_1:ShouldHideBGAlpha() then
		self.color = self.mainImg.color
		self.mainImg.color = Color.New(1, 1, 1, 0)
	end

	seriesAsync({
		function(arg_5_0)
			self:LoadPainting(arg_4_1, arg_5_0)
		end,
		function(arg_6_0)
			if arg_4_1:GetShowMode() == AsideStep.SHOW_MODE_DEFAUT then
				self:PlayAside(arg_4_1, arg_6_0)
			else
				self:PlayBubbleAside(arg_4_1, arg_6_0)
			end
		end,
		function(arg_7_0)
			self:PlayDateSign(arg_4_1, arg_7_0)
		end
	}, arg_4_3)
end

function AsideStoryPlayer:LoadPainting(arg_8_1, arg_8_2)
	local var_8_0 = arg_8_1:GetPainting()

	if not var_8_0 or var_8_0 == "" then
		arg_8_2()

		return
	end

	self.paitingName = var_8_0

	self:GetLoader():GetPaintingPrefab({
		self.meshImagePaintingContainer,
		var_8_0,
		"duihua"
	}, true, function(arg_9_0)
		self.rtPaint = arg_9_0

		arg_8_2()
	end)
end

function AsideStoryPlayer:GetAsideList(arg_10_1, arg_10_2)
	local var_10_0

	if arg_10_1 == AsideStep.ASIDE_TYPE_HRZ then
		var_10_0 = self.hrzList
	elseif arg_10_1 == AsideStep.ASIDE_TYPE_VEC then
		var_10_0 = self.vetList
	elseif arg_10_1 == AsideStep.ASIDE_TYPE_LEFTBOTTOMVEC then
		var_10_0 = self.leftBotomVetList
	elseif arg_10_1 == AsideStep.ASIDE_TYPE_CENTERWITHFRAME then
		var_10_0 = arg_10_2:ShouldUpdateMargin() and self.centerWithFrameVetListMargin or self.centerWithFrameVetList
	end

	return var_10_0
end

function AsideStoryPlayer:PlayAside(arg_11_1, arg_11_2)
	local var_11_0 = {}
	local var_11_1 = self:GetAsideList(arg_11_1:GetAsideType(), arg_11_1)

	self:UpdateLayoutPaddingAndSpacing(arg_11_1, var_11_1.container)

	local var_11_2 = Mathf.Sign(var_11_1.container.localScale.x)

	setActive(var_11_1.container, true)

	local var_11_3 = arg_11_1:GetSequence()

	var_11_1:make(function(arg_12_0, arg_12_1, arg_12_2)
		if arg_12_0 == UIItemList.EventUpdate then
			local var_12_0 = var_11_3[arg_12_1 + 1][2]

			setText(arg_12_2, (HXSet.hxLan(var_11_3[arg_12_1 + 1][1])))

			local var_12_1 = GetOrAddComponent(arg_12_2, typeof(CanvasGroup))

			var_12_1.alpha = 0

			table.insert(var_11_0, function(arg_13_0)
				self:TweenValueForcanvasGroup(var_12_1, 0, 1, arg_11_1.sequenceSpd or 1, var_12_0, arg_13_0)
			end)

			if var_11_2 ~= Mathf.Sign(arg_12_2.localScale.x) then
				arg_12_2.localScale = Vector3(var_11_2 * arg_12_2.localScale.x, arg_12_2.localScale.y, 1)
			end
		end
	end)
	var_11_1:align(#var_11_3)
	parallelAsync(var_11_0, arg_11_2)
end

function AsideStoryPlayer:PlayBubbleAside(arg_14_1, arg_14_2)
	local var_14_0 = self:GetAsideList(arg_14_1:GetAsideType(), arg_14_1)

	self:UpdateLayoutPaddingAndSpacing(arg_14_1, var_14_0.container)

	local var_14_1 = Mathf.Sign(var_14_0.container.localScale.x)
	local var_14_2 = arg_14_1:GetSequence()

	setActive(var_14_0.container, true)

	for iter_14_0 = var_14_0.container.childCount, 1, -1 do
		local var_14_3 = var_14_0.container:GetChild(iter_14_0 - 1)

		if var_14_3 ~= var_14_0.item then
			Object.Destroy(var_14_3.gameObject)
		end
	end

	local var_14_4 = {}

	for iter_14_1 = 1, #var_14_2 do
		table.insert(var_14_4, function(arg_15_0)
			local var_15_0 = cloneTplTo(var_14_0.item, var_14_0.container, iter_14_1)

			setText(var_15_0, HXSet.hxLan(var_14_2[iter_14_1][1]))

			local var_15_1 = GetOrAddComponent(var_15_0, typeof(Typewriter))

			function var_15_1.endFunc()
				arg_15_0()
			end

			var_15_1:setSpeed(arg_14_1:GetTypewriterSpeed())
			var_15_1:Play()
		end)
	end

	seriesAsync(var_14_4, arg_14_2)
end

function AsideStoryPlayer:UpdateLayoutPaddingAndSpacing(arg_17_1, arg_17_2)
	local var_17_0 = arg_17_1:ShouldUpdateSpacing()
	local var_17_1 = arg_17_1:ShouldUpdatePadding()
	local var_17_2 = arg_17_1:ShouldUpdateMargin()

	if (var_17_0 or var_17_1) and not var_17_2 then
		local var_17_3 = arg_17_2:GetComponent(typeof(UnityEngine.UI.HorizontalOrVerticalLayoutGroup))

		if var_17_0 then
			var_17_3.spacing, self.spacing = arg_17_1:GetSpacing(), var_17_3.spacing
		end

		if var_17_1 then
			local var_17_4, var_17_5, var_17_6, var_17_7 = arg_17_1:GetPadding()
			local var_17_8 = UnityEngine.RectOffset.New()

			var_17_8.bottom = var_17_5
			var_17_8.left = var_17_6
			var_17_8.right = var_17_7
			var_17_8.top = var_17_4
			self.padding = var_17_3.padding
			var_17_3.padding = var_17_8
		end
	elseif var_17_2 then
		if var_17_0 then
			arg_17_2:GetComponent(typeof(UnityEngine.UI.HorizontalOrVerticalLayoutGroup)).spacing = arg_17_1:GetSpacing()
		end

		local var_17_10, var_17_11, var_17_12, var_17_13 = arg_17_1:GetMargin()
		local var_17_14 = rtf(arg_17_2)

		var_17_14.offsetMin = Vector2(var_17_12, var_17_11)
		var_17_14.offsetMax = Vector2(-var_17_13, -var_17_10)

		eachChild(arg_17_2, function(arg_18_0)
			GetOrAddComponent(arg_18_0, typeof(LayoutElement)).preferredWidth = var_17_14.rect.width - 50
		end)
	end

	self:UpdateRectAlhpa(arg_17_1, arg_17_2)
end

function AsideStoryPlayer:UpdateRectAlhpa(arg_19_1, arg_19_2)
	local var_19_0 = arg_19_2:GetComponent(typeof(Image))

	if not var_19_0 then
		return
	end

	var_19_0.color = Color.New(1, 1, 1, (arg_19_1:GetRectAlpha()))
end

function AsideStoryPlayer:PlayDateSign(arg_20_1, arg_20_2)
	local var_20_0 = arg_20_1:GetDateSign()

	if not var_20_0 then
		arg_20_2()

		return
	end

	local var_20_1 = var_20_0[3] or {}

	setText(self.dataTxt, (HXSet.hxLan(var_20_0[1])))

	local var_20_2 = GetOrAddComponent(self.dataTxt, typeof(CanvasGroup))

	var_20_2.alpha = 0

	self:TweenValueForcanvasGroup(var_20_2, 1, 0, arg_20_1.sequenceSpd or 1, var_20_0[2], arg_20_2)
	setAnchoredPosition(self.dataTxt, Vector3(var_20_1[1], var_20_1[2], 0))
end

function AsideStoryPlayer:OnWillClear(arg_21_1, arg_21_2, arg_21_3)
	if self.color then
		self.mainImg.color = self.color
	end

	self.color = nil

	if self.padding or self.spacing then
		self:ResetPaddingAndSpacing(self:GetAsideList(arg_21_1:GetAsideType(), arg_21_1).container, self.padding, self.spacing)
	end

	self.padding = nil
	self.spacing = nil

	self:GetLoader():RemoveInst(self.meshImagePaintingContainer)

	self.paitingName = nil
	self.rtPaint = nil
end

function AsideStoryPlayer:ResetPaddingAndSpacing(arg_22_1, arg_22_2, arg_22_3)
	local var_22_0 = arg_22_1:GetComponent(typeof(UnityEngine.UI.HorizontalOrVerticalLayoutGroup))

	if arg_22_2 then
		var_22_0.padding = arg_22_2
	end

	if arg_22_3 then
		var_22_0.spacing = arg_22_3
	end
end

function AsideStoryPlayer:OnEnd()
	return
end

return AsideStoryPlayer
