local CgShopInfo = class("CgShopInfo")

function CgShopInfo:Ctor(arg_1_1, arg_1_2)
	self.payConfig = arg_1_1
	self.cgConfig = arg_1_2
	self.id = self.payConfig.id
	self.buyCount = 0
end

function CgShopInfo:getCgConfig(arg_2_1)
	return self.cgConfig[arg_2_1]
end

function CgShopInfo:getPayConfig(arg_3_1)
	return self.payConfig[arg_3_1]
end

function CgShopInfo:setBuyCount(arg_4_1)
	self.buyCount = arg_4_1 or 0
end

function CgShopInfo:getBuyCount()
	return self.buyCount
end

function CgShopInfo:getExist()
	return false
end

function CgShopInfo:GetResource()
	local var_7_0 = {}
	local var_7_1 = tonumber(self:getCgConfig("tag"))

	if var_7_1 == 1 then
		table.insert(var_7_0, "painting/" .. self:getCgConfig("painting"))
	elseif var_7_1 == 2 then
		table.insert(var_7_0, "spinepainting/" .. self:getCgConfig("painting"))
	elseif var_7_1 == 3 then
		table.insert(var_7_0, "live2d/" .. self:getCgConfig("painting"))
	end

	table.insert(var_7_0, "cgpaintingshopicon/" .. self:getCgConfig("prefab"))

	return var_7_0
end

function CgShopInfo:isOwn()
	return getProxy(PlayerProxy):getRawData():ExistCgId(self:getCgConfig("id"))
end

return CgShopInfo
