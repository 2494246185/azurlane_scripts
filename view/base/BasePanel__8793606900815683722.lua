local BasePanel = class("BasePanel")

function BasePanel:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function BasePanel:Ctor(arg_2_1)
	assert(arg_2_1)

	self._go = arg_2_1
	self._tf = arg_2_1.transform

	function self.emit()
		assert(false, "can not emit event beforce attach to a parent ui.")
	end

	bindComponent(self, self._go)
	self:init()
end

function BasePanel:init()
	return
end

function BasePanel:attach(arg_5_1)
	assert(arg_5_1)

	self.exited = false
	self.parent = arg_5_1
	self.contextData = arg_5_1.contextData

	function self:emit(arg_6_1, ...)
		if self.parent then
			self.parent:emit(arg_6_1, ...)
		end
	end

	function self:bind(...)
		if self.parent then
			return self.parent:bind(...)
		end
	end

	function self:disconnect(arg_8_1)
		if self.parent then
			self.parent:disconnect(arg_8_1)
		end
	end

	setActive(self._go, true)
	pg.DelegateInfo.New(self)
end

function BasePanel:detach()
	if not self.exited then
		setActive(self._go, false)
		pg.DelegateInfo.Dispose(self)
		self:clear()
		bindComponent(self, self._go, true)

		self.parent = nil
		self.emit = nil
		self.bind = nil
		self.disconnect = nil
		self.exited = true
	end
end

function BasePanel:getTpl(arg_10_1, arg_10_2)
	local var_10_0 = arg_10_2:Find(arg_10_1)

	var_10_0:SetParent(self._tf, false)
	SetActive(var_10_0, false)

	return var_10_0
end

function BasePanel:clear()
	return
end

return BasePanel
