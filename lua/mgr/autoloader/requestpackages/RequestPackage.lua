local RequestPackage = class("RequestPackage")

function RequestPackage:Ctor(arg_1_1, arg_1_2, arg_1_3, arg_1_4, arg_1_5)
	self.path = arg_1_1
	self.name = arg_1_2
	self.type = arg_1_3
	self.async = arg_1_4
	self.onLoaded = arg_1_5
end

function RequestPackage:SetLoadResultCallback(arg_2_1)
	self.loadResultCallback = arg_2_1
end

function RequestPackage:Start(arg_3_1)
	if self.isStop then
		return
	end

	self:OnStart(function(arg_4_0)
		local var_4_0 = arg_4_0 ~= nil

		if not self.isStop then
			existCall(arg_3_1, var_4_0)
		end

		if var_4_0 then
			self:Loaded(arg_4_0)
		else
			self:Clear()
		end
	end)
end

function RequestPackage:Loaded(arg_5_1)
	self.isLoaded = true
	self.target = arg_5_1

	if self.isStop then
		self:Return()
	else
		self:OnLoaded()
		existCall(self.onLoaded, self.target, self)
	end
end

function RequestPackage:Return()
	self:OnReturn()
	self:Clear()
end

function RequestPackage:Stop()
	self.isStop = true

	if self.isLoaded then
		self:Return()
	end
end

function RequestPackage:Clear()
	table.clear(self)
end

function RequestPackage:OnStart(arg_9_1)
	self.path, self.name = HXSet.autoHxShiftPath(self.path, self.name)

	pg.PoolMgr.GetInstance():GetPoolAsset(self.path, self.name, self.type, self.async, arg_9_1)
end

function RequestPackage:OnLoaded()
	return
end

function RequestPackage:OnReturn()
	pg.PoolMgr.GetInstance():ReturnPoolAsset(self.path, self.name, self.target)
end

return RequestPackage
