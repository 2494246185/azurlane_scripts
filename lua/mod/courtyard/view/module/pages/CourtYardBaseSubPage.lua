local CourtYardBaseSubPage = class("CourtYardBaseSubPage")

CourtYardBaseSubPage.STATES = {
	LOADED = 3,
	DESTROY = 5,
	LOADING = 2,
	INITED = 4,
	NONE = 1
}

function CourtYardBaseSubPage:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function CourtYardBaseSubPage:Ctor(arg_2_1, arg_2_2)
	self.contextData = arg_2_2
	self.parent = arg_2_1
	self._parentTf = arg_2_1._tf
	self._go = nil
	self._tf = nil
	self._state = CourtYardBaseSubPage.STATES.NONE
	self._funcQueue = {}
end

function CourtYardBaseSubPage:Load()
	if self._state ~= CourtYardBaseSubPage.STATES.NONE then
		return
	end

	self._state = CourtYardBaseSubPage.STATES.LOADING

	pg.UIMgr.GetInstance():LoadingOn()

	self.requestUI = self:GetLoader():GetPrefab("ui/" .. self:getUIName(), "", true, function(arg_4_0)
		if self._state == CourtYardBaseSubPage.STATES.DESTROY then
			pg.UIMgr.GetInstance():LoadingOff()

			return
		else
			self:Loaded(arg_4_0)
			self:Init()
		end
	end)
end

function CourtYardBaseSubPage:Loaded(arg_5_1)
	pg.UIMgr.GetInstance():LoadingOff()

	if self._state ~= CourtYardBaseSubPage.STATES.LOADING then
		return
	end

	self._state = CourtYardBaseSubPage.STATES.LOADED
	self._go = arg_5_1
	self._tf = tf(arg_5_1)

	pg.DelegateInfo.New(self)
	SetParent(self._tf, self._parentTf, false)
	self:OnLoaded()
end

function CourtYardBaseSubPage:Init()
	if self._state ~= CourtYardBaseSubPage.STATES.LOADED then
		return
	end

	self._state = CourtYardBaseSubPage.STATES.INITED

	self:OnInit()
	self:HandleFuncQueue()
end

function CourtYardBaseSubPage:Destroy()
	if self._state == CourtYardBaseSubPage.STATES.DESTROY then
		return
	end

	if self._state == CourtYardBaseSubPage.STATES.LOADING then
		pg.UIMgr.GetInstance():LoadingOff()
	end

	self._state = CourtYardBaseSubPage.STATES.DESTROY

	if not self:GetLoaded() then
		return
	end

	pg.DelegateInfo.Dispose(self)
	self:OnDestroy()

	self._tf = nil

	if self.requestUI then
		self:GetLoader():CancelRequest(self.requestUI)

		self.requestUI = nil
	end
end

function CourtYardBaseSubPage:setAutoLoaderRegister(arg_8_1)
	local var_8_0, var_8_1 = self:loaderInfo()

	if arg_8_1 then
		self._loader = self._loader or pg.AutoLoaderMgr.GetInstance():GetAutoLoader(var_8_0, var_8_1)
	else
		var_8_0 = var_8_0 or tostring(self._loader)

		pg.AutoLoaderMgr.GetInstance():ReleaseAutoLoader(var_8_0)
	end
end

function CourtYardBaseSubPage:loaderInfo()
	return nil, AutoLoader
end

function CourtYardBaseSubPage:HandleFuncQueue()
	if self._state == CourtYardBaseSubPage.STATES.INITED then
		while #self._funcQueue > 0 do
			local var_10_0 = table.remove(self._funcQueue, 1)

			var_10_0.func(unpack(var_10_0.params, 1, var_10_0.params.len))
		end
	end
end

function CourtYardBaseSubPage:Reset()
	self._state = CourtYardBaseSubPage.STATES.NONE
end

function CourtYardBaseSubPage:ActionInvoke(arg_12_1, ...)
	assert(self[arg_12_1], "func not exist >>>" .. arg_12_1)

	self._funcQueue[#self._funcQueue + 1] = {
		funcName = arg_12_1,
		func = self[arg_12_1],
		params = {
			len = 1 + select("#", ...),
			self,
			...
		}
	}

	self:HandleFuncQueue()
end

function CourtYardBaseSubPage:CallbackInvoke(arg_13_1, ...)
	self._funcQueue[#self._funcQueue + 1] = {
		func = arg_13_1,
		params = packEx(...)
	}

	self:HandleFuncQueue()
end

function CourtYardBaseSubPage:ExecuteAction(arg_14_1, ...)
	self:Load()
	self:ActionInvoke(arg_14_1, ...)
end

function CourtYardBaseSubPage:GetLoaded()
	return self._state >= CourtYardBaseSubPage.STATES.LOADED
end

function CourtYardBaseSubPage:CheckState(arg_16_1)
	return self._state == arg_16_1
end

function CourtYardBaseSubPage:Show()
	setActive(self._tf, true)
end

function CourtYardBaseSubPage:Hide()
	setActive(self._tf, false)
end

function CourtYardBaseSubPage:isShowing()
	return self._tf and isActive(self._tf)
end

function CourtYardBaseSubPage:Emit(arg_20_1, ...)
	self.parent:Emit(arg_20_1, ...)
end

function CourtYardBaseSubPage:getTpl(arg_21_1, arg_21_2)
	local var_21_0 = arg_21_2:Find(arg_21_1)

	var_21_0:SetParent(self._tf, false)
	SetActive(var_21_0, false)

	return var_21_0
end

function CourtYardBaseSubPage:getUIName()
	return nil
end

function CourtYardBaseSubPage:OnLoaded()
	return
end

function CourtYardBaseSubPage:OnInit()
	return
end

function CourtYardBaseSubPage:OnDestroy()
	return
end

return CourtYardBaseSubPage
