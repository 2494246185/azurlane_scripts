local AutoLoader = class("AutoLoader")

function AutoLoader:Ctor()
	self._loadingRequest = {}
	self._instRequestDic = {}
	self._requestInstDict = {}
end

function AutoLoader:StartRequest(arg_2_1)
	self._loadingRequest[arg_2_1] = true

	arg_2_1:Start(function(arg_3_0)
		assert(self._loadingRequest[arg_2_1])
		existCall(arg_2_1.loadResultCallback, arg_3_0)

		if arg_3_0 then
			-- block empty
		else
			self:CancelRequest(arg_2_1)
		end
	end)
end

function AutoLoader:CancelRequest(arg_4_1)
	if not self._loadingRequest[arg_4_1] then
		return
	end

	self._loadingRequest[arg_4_1] = nil

	if self._requestInstDict[arg_4_1] then
		self:RemoveInst(self._requestInstDict[arg_4_1])

		self._requestInstDict[arg_4_1] = nil
	end

	arg_4_1:Stop()
end

function AutoLoader:RegisterInst(arg_5_1, ...)
	local var_5_0 = self._instRequestDic[arg_5_1] or {}

	for iter_5_0, iter_5_1 in ipairs({
		...
	}) do
		assert(not self._requestInstDict[iter_5_1])

		if self._loadingRequest[iter_5_1] then
			table.insert(var_5_0, iter_5_1)

			self._requestInstDict[iter_5_1] = arg_5_1
		end
	end

	self._instRequestDic[arg_5_1] = var_5_0
end

function AutoLoader:RemoveInst(arg_6_1)
	if not self._instRequestDic[arg_6_1] then
		return
	end

	self._instRequestDic[arg_6_1] = nil

	for iter_6_0, iter_6_1 in ipairs(self._instRequestDic[arg_6_1]) do
		self:CancelRequest(iter_6_1)
	end
end

function AutoLoader:GetInstRequest(arg_7_1)
	return self._instRequestDic[arg_7_1]
end

function AutoLoader:GetRequest(arg_8_1, ...)
	local var_8_0 = arg_8_1.New(...)

	self:StartRequest(var_8_0)

	return var_8_0
end

function AutoLoader:GetAsset(...)
	return self:GetRequest(RequestPackage, ...)
end

function AutoLoader:GetPrefab(...)
	return self:GetRequest(GetPrefabRequestPackage, ...)
end

function AutoLoader:GetSpine(...)
	return self:GetRequest(GetSpineRequestPackage, ...)
end

function AutoLoader:GetSpineChar(...)
	return self:GetRequest(GetSpineCharRequestPackage, ...)
end

function AutoLoader:GetPainting(...)
	return self:GetRequest(GetPaintingRequestPackage, ...)
end

function AutoLoader:GetSpinePainting(...)
	return self:GetRequest(GetSpinePaintingRequestPackage, ...)
end

function AutoLoader:GetLive2D(...)
	return self:GetRequest(GetLive2DRequestPackage, ...)
end

function AutoLoader:GetPaintingPrefab(arg_16_1, arg_16_2, arg_16_3)
	self:RemoveInst(arg_16_1[1])

	local var_16_0 = self:GetRequest(GetPaintingPrefabRequestPackage, arg_16_1, arg_16_2, arg_16_3)

	self:RegisterInst(arg_16_1[1], var_16_0)

	return var_16_0
end

function AutoLoader:GetImageSprite(arg_17_1, arg_17_2, arg_17_3, arg_17_4, arg_17_5)
	self:RemoveInst(arg_17_3)

	local var_17_0 = arg_17_3:GetComponent(typeof(Image))

	var_17_0.enabled = false

	local var_17_1 = self:GetAsset(arg_17_1, arg_17_2, typeof(Sprite), true, function(arg_18_0)
		if IsNil(var_17_0) then
			return
		end

		var_17_0.enabled = true
		var_17_0.sprite = arg_18_0

		if arg_17_4 then
			var_17_0:SetNativeSize()
		end
	end)

	self:RegisterInst(arg_17_3, var_17_1)

	return var_17_1
end

function AutoLoader:GetLoveLetterMedal(arg_19_1, arg_19_2, arg_19_3)
	self:RemoveInst(arg_19_1)

	local var_19_0 = {}
	local var_19_1
	local var_19_2

	parallelAsync({
		function(arg_20_0)
			var_19_0.prefab = self:GetPrefab(arg_19_2:GetPrefabName(), "", true, function(arg_21_0)
				var_19_1 = tf(arg_21_0)

				setParent(var_19_1, arg_19_1)
				SetComponentEnabled(var_19_1:Find("mask/icon"), typeof(Image), false)
				arg_20_0()
			end)
		end,
		function(arg_22_0)
			var_19_0.sprite = self:GetAsset("SquareIcon/" .. arg_19_2:GetPainting(), "", typeof(Sprite), true, function(arg_23_0)
				var_19_2 = arg_23_0

				arg_22_0()
			end)
		end
	}, function()
		setImageSprite(var_19_1:Find("mask/icon"), var_19_2, false)
		SetComponentEnabled(var_19_1:Find("mask/icon"), typeof(Image), true)
		setText(var_19_1:Find("front/mark/Text"), arg_19_2:GetDisplayLevelMark())
		setActive(var_19_1:Find("pick_up"), arg_19_3 and arg_19_3.showPickUp)
		setActive(var_19_1:Find("front/mark"), true)

		if arg_19_3 and arg_19_3.hideMark then
			setActive(var_19_1:Find("front/mark"), false)
		end

		if arg_19_3 and arg_19_3.position then
			var_19_1.localPosition = Vector3(arg_19_3.position.x or var_19_1.localPosition.x, arg_19_3.position.y or var_19_1.localPosition.y, arg_19_3.position.z or var_19_1.localPosition.z)
		end
	end)
	self:RegisterInst(arg_19_1, var_19_0.prefab, var_19_0.sprite)

	return var_19_0.prefab, var_19_0.sprite
end

function AutoLoader:StoreBundle(arg_25_1, arg_25_2)
	local var_25_0 = StoreBundleRequestPackage.New(arg_25_1, arg_25_2)

	self:StartRequest(var_25_0)

	return var_25_0
end

function AutoLoader:ClearRequests()
	for iter_26_0, iter_26_1 in pairs(self._loadingRequest) do
		if iter_26_1 then
			self:CancelRequest(iter_26_0)
		end
	end

	self._loadingRequest = {}
end

function AutoLoader:Clear()
	self:ClearRequests()

	self._loadingRequest = nil
end

return AutoLoader
