local VirtualCgCharShip = class("VirtualCgCharShip", import("model.vo.Ship"))

function VirtualCgCharShip:Ctor(arg_1_1)
	self.cgId = arg_1_1
	self.templateConfig = pg.ship_skin_illustration[arg_1_1]
	self.mainVoiceContent = {}
	self.mainVoiceCount = 0
	self.cvKey = self.templateConfig.cv_key
	self.cvGroup = self.templateConfig.cv_group

	if self.templateConfig.main then
		for iter_1_0 in string.gmatch(self.templateConfig.main, "[^|]+") do
			self.mainVoiceCount = self.mainVoiceCount + 1

			table.insert(self.mainVoiceContent, iter_1_0)
		end
	end

	VirtualCgCharShip.super.Ctor(self, {
		id = 99999999,
		configId = 999024
	})

	self.skinId = 100000
	self.name = self.templateConfig.name
end

function VirtualCgCharShip:GetRecordPosKey()
	return 1000000 + self.cgId
end

function VirtualCgCharShip:GetCvMainVoiceData(arg_3_1)
	local var_3_0, var_3_1 = self:GetMainVoiceContent(arg_3_1)

	return self:GetCvKey(), var_3_0, var_3_1
end

function VirtualCgCharShip:GetCvKey()
	return "cv-" .. self.templateConfig.cv_key
end

function VirtualCgCharShip:GetMainVoiceContent(arg_5_1)
	if not arg_5_1 or arg_5_1 > #self.mainVoiceContent then
		arg_5_1 = math.random(1, #self.mainVoiceContent)
	end

	local var_5_1 = "cg_main_" .. arg_5_1
	local var_5_2 = tonumber(self.templateConfig.cv_group) or 0

	if var_5_2 > 0 then
		var_5_1 = var_5_1 .. "_" .. tostring(var_5_2)
	end

	return var_5_1, self.mainVoiceContent[arg_5_1]
end

function VirtualCgCharShip:getPainting()
	return self.templateConfig.painting
end

function VirtualCgCharShip:getName()
	return self.templateConfig.name or ""
end

function VirtualCgCharShip:getPrefab()
	return self.templateConfig.prefab
end

function VirtualCgCharShip:getCgConfig(arg_9_1)
	return self.templateConfig[arg_9_1]
end

function VirtualCgCharShip:getSkinId()
	return self.skinId
end

function VirtualCgCharShip:GetResource()
	local var_11_0 = {}
	local var_11_1 = tonumber(self:getCgConfig("tag"))

	if var_11_1 == 1 then
		table.insert(var_11_0, "painting/" .. self:getPainting())
	elseif var_11_1 == 2 then
		table.insert(var_11_0, "spinepainting/" .. self:getPainting())
	elseif var_11_1 == 3 then
		table.insert(var_11_0, "live2d/" .. self:getPainting())
	end

	return var_11_0
end

return VirtualCgCharShip
