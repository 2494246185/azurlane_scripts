local MainBaseView = class("MainBaseView", import("view.base.BaseEventLogic"))

function MainBaseView:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function MainBaseView:Ctor(arg_2_1, arg_2_2)
	MainBaseView.super.Ctor(self, arg_2_2)
	pg.DelegateInfo.New(self)

	self._tf = arg_2_1
	self._go = arg_2_1.gameObject
	self.foldableHelper = MainFoldableHelper.New(arg_2_1, self:GetDirection())
	self._canvasGroup = GetOrAddComponent(self._tf, typeof(CanvasGroup))
end

function MainBaseView:Init()
	return
end

function MainBaseView:Fold(arg_4_1, arg_4_2)
	self.foldableHelper:Fold(arg_4_1, arg_4_2)
end

function MainBaseView:Refresh()
	return
end

function MainBaseView:Disable()
	return
end

function MainBaseView:GetDirection()
	return Vector2.zero
end

function MainBaseView:SetVisible(arg_8_1)
	setActive(self._tf, arg_8_1)
end

function MainBaseView:SetEffectVisible(arg_9_1)
	return
end

function MainBaseView:SetAlpha(arg_10_1)
	self._canvasGroup.alpha = arg_10_1
end

function MainBaseView:SetInteractable(arg_11_1)
	self._canvasGroup.interactable = arg_11_1 and arg_11_1 or false
end

function MainBaseView:SetBlocksRaycasts(arg_12_1)
	self._canvasGroup.blocksRaycasts = arg_12_1 and arg_12_1 or false
end

function MainBaseView:IgnoreParentGroups(arg_13_1)
	self._canvasGroup.ignoreParentGroups = arg_13_1
end

function MainBaseView:Dispose()
	self.exited = true

	self:disposeEvent()

	if self.foldableHelper then
		pg.DelegateInfo.Dispose(self)
		self.foldableHelper:Dispose()

		self.foldableHelper = nil
	end
end

return MainBaseView
