pg = pg or {}
pg.ClickEffectMgr = singletonClass("ClickEffectMgr")
pg.ClickEffectMgr.CONFIG = {
	NORMAL = {
		"ui",
		"clickeffect"
	},
	DORM3D = {
		"ui",
		"clickeffectdorm"
	}
}

function pg.ClickEffectMgr:Init(arg_1_1)
	print("initializing click effect manager...")

	self.OverlayCamera = tf(GameObject.Find("OverlayCamera"))
	self.OverlayEffect = self.OverlayCamera:Find("Overlay/UIEffect")
	self.OverlayEffectClickCom = self.OverlayEffect:GetComponent("ClickEffectBehaviour")

	self.OverlayEffectClickCom:Init(self.OverlayCamera:GetComponent("Camera"), self.OverlayEffect)

	self.effectClick = nil
	self.effectDic = {}

	self:UpdateTouchEffect()
	self:SetClickEffect("NORMAL", nil, nil, arg_1_1)
end

function pg.ClickEffectMgr:UpdateTouchEffect()
	SetActive(self.OverlayEffect, (SettingsConst.GetConfigSettingsActivate(SettingsConst.ShowTouchEffect)))
end

function pg.ClickEffectMgr:ClearClickEffect()
	if self.clickEffect then
		self.OverlayEffectClickCom:UnRegisterEffect()
		SetActive(self.clickEffect, false)

		self.clickEffect = nil
	end
end

function pg.ClickEffectMgr:SetClickEffect(arg_4_1, arg_4_2, arg_4_3, arg_4_4)
	if not self.CONFIG[arg_4_1] then
		return
	end

	local var_4_0 = self.CONFIG[arg_4_1][1]
	local var_4_1 = self.CONFIG[arg_4_1][2]

	self:ClearClickEffect()

	self.clickEffect = self.effectDic[self.CONFIG[arg_4_1][2]]

	local function var_4_2()
		self.OverlayEffectClickCom:RegisterEffect(self.clickEffect, arg_4_2, arg_4_3)

		if arg_4_4 then
			arg_4_4()
		end
	end

	if self.clickEffect then
		var_4_2()
	else
		LoadAnyAsync(var_4_0 .. "/" .. self.CONFIG[arg_4_1][2], "", typeof(GameObject), function(arg_6_0)
			self.effectDic[var_4_1] = go(arg_6_0)

			setParent(self.effectDic[var_4_1], self.OverlayEffect)

			self.clickEffect = self.effectDic[var_4_1]

			var_4_2()
		end)
	end
end
