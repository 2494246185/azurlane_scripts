pg = pg or {}
pg.DynamicBgMgr = singletonClass("DynamicBgMgr")

function pg.DynamicBgMgr.GetLoader(arg_1_0)
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function pg.DynamicBgMgr.Ctor(arg_2_0)
	arg_2_0.cache = {}
end

function pg.DynamicBgMgr:LoadBg(arg_3_1, arg_3_2, arg_3_3, arg_3_4, arg_3_5, arg_3_6)
	local var_3_0 = "bg/star_level_bg_" .. arg_3_2
	local var_3_1 = arg_3_1:getUIName()

	self:ClearBg(var_3_1)

	self.cache[var_3_1] = checkABExist("ui/star_level_bg_" .. arg_3_2) and self:GetLoader():GetPrefab("ui/star_level_bg_" .. arg_3_2, "", true, function(arg_4_0)
		setActive(arg_3_4, false)
		setParent(arg_4_0, arg_3_3, false)
		setActive(arg_4_0, false)
		setActive(arg_4_0, true)

		local var_4_0 = arg_4_0:GetComponent(typeof(CriManaEffectUI))

		if var_4_0 then
			var_4_0.renderMode = CriWare.CriManaMovieMaterialBase.RenderMode.Always

			var_4_0:Pause(false)
		else
			tf(arg_4_0).anchorMin = Vector2(0, 0)
			tf(arg_4_0).anchorMax = Vector2(1, 1)
			tf(arg_4_0).offsetMin = Vector2(0, 0)
			tf(arg_4_0).offsetMax = Vector2(0, 0)
		end

		existCall(arg_3_5, arg_4_0)
	end) or self:GetLoader():GetAsset("bg/star_level_bg_" .. arg_3_2, "", typeof(Sprite), true, function(arg_5_0)
		setActive(arg_3_4, true)
		setImageSprite(arg_3_4, arg_5_0)

		self.cache[var_3_1] = {
			path = var_3_0,
			staticBgTf = arg_3_4,
			sp = arg_5_0
		}

		existCall(arg_3_6, arg_5_0)
	end)
end

function pg.DynamicBgMgr:ClearBg(arg_6_1)
	if not self.cache[arg_6_1] then
		return
	end

	if isa(self.cache[arg_6_1], GetPrefabRequestPackage) and self.cache[arg_6_1].target then
		local var_6_0 = self.cache[arg_6_1].target:GetComponent(typeof(CriManaEffectUI))

		if var_6_0 then
			var_6_0:Pause(true)
		end
	end

	self:GetLoader():CancelRequest(self.cache[arg_6_1])

	self.cache[arg_6_1] = nil
end
