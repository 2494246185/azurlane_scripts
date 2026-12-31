local Dorm3dHxHelper = class("Dorm3dHxHelper")

function Dorm3dHxHelper:Ctor()
	self.materialsBySkin = {}
	self.loadedGroups = {}
	self.loadingGroups = {}
	self.appliedMaterials = setmetatable({}, {
		__mode = "k"
	})
end

local function var_0_1(arg_2_0)
	return type(pg.dorm3d_resource[arg_2_0].hx_material) == "table" and pg.dorm3d_resource[arg_2_0].hx_material or {}
end

local function var_0_2(arg_3_0)
	return string.lower((string.gsub(arg_3_0, "%s*%(Instance%)$", "")))
end

function Dorm3dHxHelper:GetMaterialResources()
	local var_4_0 = {}

	if not HXSet.isHx() then
		return var_4_0
	end

	for iter_4_0, iter_4_1 in ipairs(pg.dorm3d_resource.get_id_list_by_ship_group[self] or {}) do
		for iter_4_2, iter_4_3 in ipairs(var_0_1(iter_4_1)) do
			if not table.contains(var_4_0, iter_4_3[1]) then
				table.insert(var_4_0, iter_4_3[1])
			end
		end
	end

	return var_4_0
end

function Dorm3dHxHelper:LoadMaterials(arg_5_1, arg_5_2, arg_5_3)
	if not HXSet.isHx() or self.loadedGroups[arg_5_2] then
		existCall(arg_5_3)

		return
	end

	if self.loadingGroups[arg_5_2] then
		table.insert(self.loadingGroups[arg_5_2], arg_5_3)

		return
	end

	self.loadingGroups[arg_5_2] = {
		arg_5_3
	}

	local var_5_0 = {}
	local var_5_1 = {}

	for iter_5_0, iter_5_1 in ipairs(pg.dorm3d_resource.get_id_list_by_ship_group[arg_5_2] or {}) do
		var_5_0[iter_5_1] = {}

		for iter_5_2, iter_5_3 in ipairs(var_0_1(iter_5_1)) do
			local var_5_2, var_5_3 = unpack(iter_5_3)

			var_5_1[var_5_2] = var_5_1[var_5_2] or {}

			table.insert(var_5_1[var_5_2], {
				iter_5_1,
				var_5_3
			})
		end
	end

	local var_5_4 = {}

	for iter_5_4, iter_5_5 in pairs(var_5_1) do
		table.insert(var_5_4, function(arg_6_0)
			arg_5_1:StoreBundle(iter_5_4, function(arg_7_0)
				for iter_7_0, iter_7_1 in ipairs(iter_5_5) do
					local var_7_0, var_7_1 = unpack(iter_7_1)
					local var_7_2 = arg_7_0(var_7_1, typeof(Material))

					assert(not IsNil(var_7_2), string.format("Failed to load Dorm3D HX material: skin=%s bundle=%s asset=%s", var_7_0, iter_5_4, var_7_1))

					var_5_0[var_7_0][var_0_2(var_7_2.name)] = var_7_2
				end

				arg_6_0()
			end)
		end)
	end

	parallelAsync(var_5_4, function()
		for iter_8_0, iter_8_1 in pairs(var_5_0) do
			self.materialsBySkin[iter_8_0] = iter_8_1
		end

		self.loadedGroups[arg_5_2] = true
		self.loadingGroups[arg_5_2] = nil

		for iter_8_2, iter_8_3 in ipairs(self.loadingGroups[arg_5_2]) do
			iter_8_3()
		end
	end)
end

function Dorm3dHxHelper:ReplaceMaterials(arg_9_1, arg_9_2)
	if not HXSet.isHx() or IsNil(arg_9_1) then
		return false
	end

	arg_9_2 = arg_9_2 or Dorm3dHxHelper.GetSkinIdByModelName(arg_9_1.name)

	if not arg_9_2 then
		return false
	end

	local var_9_0 = self.materialsBySkin[arg_9_2]

	if not self.materialsBySkin[arg_9_2] then
		if #var_0_1(arg_9_2) > 0 then
			error("Dorm3D HX materials are not loaded for skin: " .. tostring(arg_9_2))
		end

		return false
	end

	if not next(var_9_0) then
		return false
	end

	local var_9_1 = {}

	table.IpairsCArray(arg_9_1:GetComponentsInChildren(typeof(Renderer), true), function(arg_10_0, arg_10_1)
		local var_10_0 = arg_10_1.sharedMaterials
		local var_10_1 = self.appliedMaterials[arg_10_1]
		local var_10_2 = false

		table.IpairsCArray(arg_10_1.sharedMaterials, function(arg_11_0, arg_11_1)
			if IsNil(arg_11_1) then
				return
			end

			local var_11_0 = var_9_0[var_0_2(arg_11_1.name)]

			if not var_11_0 or arg_11_1 == var_11_0 then
				return
			end

			if var_10_1 and var_10_1.skinId == arg_9_2 and var_10_1.materials[arg_11_0] == arg_11_1 then
				return
			end

			var_10_0[arg_11_0] = var_11_0
			var_10_2 = true

			warning("DORM3D HX REPLACE MATERIAL", arg_11_1.name)
		end)
	end)

	if #var_9_1 == 0 then
		return false
	end

	GraphicsInterface.Instance:UpdateCharacterMaterialLst(go(arg_9_1))

	for iter_9_0, iter_9_1 in ipairs(var_9_1) do
		self.appliedMaterials[iter_9_1] = {
			skinId = arg_9_2,
			materials = iter_9_1.sharedMaterials
		}
	end

	return true
end

function Dorm3dHxHelper:Apply(arg_12_1, arg_12_2)
	if not HXSet.isHx() or IsNil(arg_12_1) then
		return false
	end

	if Dorm3dHxHelper.ReplaceCharacterParts(arg_12_1, arg_12_2) then
		return true
	end

	return self:ReplaceMaterials(arg_12_1, arg_12_2)
end

function Dorm3dHxHelper.GetTimelineMainCharacter()
	local var_13_0

	table.IpairsCArray(GameObject.Find("[actor]").transform:GetComponentsInChildren(typeof("BLHXCharacterPropertiesController")), function(arg_14_0, arg_14_1)
		if arg_14_0 == 0 or Dorm3dHxHelper.GetSkinIdByModelName(arg_14_1.gameObject.name) then
			var_13_0 = arg_14_1.transform
		end
	end)

	return nil
end

function Dorm3dHxHelper:GetSkinIdByModelName()
	self = string.gsub(self, "%s*%(Clone%)$", "")

	for iter_15_0, iter_15_1 in ipairs(pg.dorm3d_resource.all) do
		if pg.dorm3d_resource[iter_15_1].origin_model == self or pg.dorm3d_resource[iter_15_1].model_id == self then
			return iter_15_1
		end
	end

	return nil
end

function Dorm3dHxHelper:ReplaceCharacterParts(arg_16_1)
	if not HXSet.isHx() then
		return false
	end

	arg_16_1 = arg_16_1 or Dorm3dHxHelper.GetSkinIdByModelName(self.name)

	if not arg_16_1 then
		return false
	end

	local var_16_0 = pg.dorm3d_resource[arg_16_1].hx_component

	if not pg.dorm3d_resource[arg_16_1].hx_component or var_16_0 == "" or #var_16_0 == 0 then
		return false
	end

	local var_16_1 = false

	_.each(var_16_0, function(arg_17_0)
		if not checkABExist(arg_17_0) then
			warning("要替换的部件不存在", arg_17_0)

			return
		end

		GraphicsInterface.Instance:LoadCharacterComponent(go(self), arg_17_0)
		warning("ReplaceCharacterPart", arg_17_0)

		var_16_1 = true
	end)

	return var_16_1
end

function Dorm3dHxHelper:ShowHolyLight(arg_18_1, arg_18_2)
	for iter_18_0, iter_18_1 in ipairs(self) do
		if iter_18_1 then
			GetOrAddComponent(iter_18_1, typeof(DormAnimationEventDispatcher))
		end
	end

	if not HXSet.isHx() then
		return false
	end

	arg_18_2 = arg_18_2 or false

	local var_18_0 = {}

	for iter_18_2, iter_18_3 in ipairs(self) do
		if iter_18_3 then
			local var_18_1 = Dorm3dHxHelper.GetSkinIdByModelName(iter_18_3.name)

			if var_18_1 then
				for iter_18_4, iter_18_5 in ipairs(pg.dorm3d_holylight.get_id_list_by_skin_id[var_18_1] or {}) do
					table.insert(var_18_0, {
						iter_18_3,
						pg.dorm3d_holylight[iter_18_5]
					})
				end
			end
		end
	end

	UIItemList.StaticAlign(arg_18_1, arg_18_1:GetChild(0), #var_18_0, function(arg_19_0, arg_19_1, arg_19_2)
		local var_19_0, var_19_1 = unpack(var_18_0[arg_19_1 + 1])
		local var_19_2 = arg_19_2:GetComponent(typeof(HolyLightController))

		var_19_2.targetBone = var_19_0:Find(var_19_1.target_bone)
		var_19_2.localAxis = Vector3(unpack(var_19_1.axis))
		var_19_2.invertAxis = var_19_1.invert ~= 0
		var_19_2.defaultAxisThreshold = var_19_1.default_threshold
		var_19_2.axisThreshold = var_19_2.defaultAxisThreshold
		var_19_2.rotationOffset = Vector3(unpack(var_19_1.rotation_offset))

		Dorm3dLoader.LoadSpriteAsync(var_19_1.texture, "", function(arg_20_0)
			if IsNil(arg_19_2) then
				return
			end

			local var_20_0 = arg_19_2:GetComponent(typeof(Image))

			var_20_0.sprite = arg_20_0
			var_20_0.color = Color.New(unpack(var_19_1.color))
		end)

		var_19_2.baseSize = Vector2(unpack(var_19_1.base_size))
		var_19_2.useRaycastOcclusion = arg_18_2
		var_19_2.targetDispatcher = GetOrAddComponent(var_19_0, typeof(DormAnimationEventDispatcher))
	end)
end

function Dorm3dHxHelper:SetModelHolyLightActive(arg_21_1, arg_21_2)
	if not HXSet.isHx() or IsNil(self) then
		return false
	end

	local var_21_0 = false

	for iter_21_0 = 0, arg_21_1.childCount - 1 do
		local var_21_1 = arg_21_1:GetChild(iter_21_0)
		local var_21_2 = var_21_1:GetComponent(typeof(HolyLightController)).targetBone

		if not IsNil(var_21_2) and var_21_2:IsChildOf(self) then
			setActive(var_21_1, arg_21_2)

			var_21_0 = true
		end
	end

	return var_21_0
end

function Dorm3dHxHelper:GetHolyLightScreenShotInfo()
	local var_22_0 = {}
	local var_22_1 = {}

	for iter_22_0 = 0, self.childCount - 1 do
		local var_22_2 = self:GetChild(iter_22_0).gameObject

		if isActive(var_22_2) then
			local var_22_3, var_22_4, var_22_5 = var_22_2:GetComponent(typeof(HolyLightController)):GetScreenShotInfo(nil, nil)

			if var_22_3 then
				if not SystemInfo.graphicsUVStartsAtTop then
					var_22_4.w = 1 - var_22_4.w - var_22_4.y
				end

				table.insert(var_22_0, var_22_4)
				table.insert(var_22_1, var_22_5)
			end
		end
	end

	return var_22_1, var_22_0
end

function Dorm3dHxHelper:HideCharacterPart(arg_23_1, arg_23_2)
	local var_23_0 = Dorm3dHxHelper.GetSkinIdByModelName(self.name)

	warning("HideCharacterPart skinId", var_23_0)

	if not var_23_0 then
		return
	end

	local var_23_1 = Dorm3dSkin.New({
		configId = var_23_0
	})

	if arg_23_2 and not var_23_1:ShouldApplyHiddenPartInTimeline() then
		return
	end

	arg_23_1 = arg_23_1 or getProxy(ApartmentProxy):getApartment((var_23_1:GetGroupId())):GetHiddenParts(var_23_0)

	local var_23_2, var_23_3 = var_23_1:GetActiveAndHiddenPartNames(arg_23_1)

	_.each(var_23_2, function(arg_24_0)
		setActive(self:Find(arg_24_0), true)
	end)
	_.each(var_23_3, function(arg_25_0)
		setActive(self:Find(arg_25_0), false)
	end)
end

return Dorm3dHxHelper
