local BaseSubPanel = class("BaseSubPanel", import("view.base.BaseSubView"))
local FuncBuffer = import("view.util.FuncBuffer")

function BaseSubPanel:Ctor(arg_1_1)
	assert(arg_1_1, "NIL Parent View")
	BaseSubPanel.super:Ctor(arg_1_1 and arg_1_1._tf, (arg_1_1 and isa(arg_1_1, BaseEventLogic) or nil) and (arg_1_1.event or nil), {})

	self.buffer = FuncBuffer.New()
	self.viewParent = arg_1_1
end

function BaseSubPanel:Init()
	if self._state ~= BaseSubPanel.STATES.LOADED then
		return
	end

	self._state = BaseSubPanel.STATES.INITED

	bindComponent(self, self._go)
	self:OnInit()
	self:Show()
	self:HandleFuncQueue()
	self.buffer:SetNotifier(self)
	self.buffer:ExcuteAll()
end

function BaseSubPanel:Destroy()
	if self._state == BaseSubPanel.STATES.DESTROY then
		return
	end

	if self._state == BaseSubPanel.STATES.LOADING then
		pg.UIMgr.GetInstance():LoadingOff()
	end

	self._state = BaseSubPanel.STATES.DESTROY

	if not self:GetLoaded() then
		return
	end

	pg.DelegateInfo.Dispose(self)
	self:Hide()
	self:OnDestroy()
	self.buffer:Clear()
	bindComponent(self, self._go, true)
	self:disposeEvent()
	self:cleanManagedTween()

	self._tf = nil

	self:setAutoLoaderRegister(false)
end

function BaseSubPanel:Hide()
	self:OnHide()
	BaseSubPanel.super.Hide(self)
end

function BaseSubPanel:RawHide()
	BaseSubPanel.super.Hide(self)
end

function BaseSubPanel:Show()
	BaseSubPanel.super.Show(self)
	self:OnShow()
end

function BaseSubPanel:RawShow()
	BaseSubPanel.super.Show(self)
end

function BaseSubPanel:IsShowing()
	return self:GetLoaded() and isActive(self._go)
end

function BaseSubPanel:IsHiding()
	return self:GetLoaded() and not isActive(self._go)
end

function BaseSubPanel:SetParent(arg_10_1, ...)
	setParent(self._tf, arg_10_1, ...)
end

function BaseSubPanel:OnShow()
	return
end

function BaseSubPanel:OnHide()
	return
end

return BaseSubPanel
