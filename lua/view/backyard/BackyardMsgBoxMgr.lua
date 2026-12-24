local BackyardMsgBoxMgr = class("BackyardMsgBoxMgr")

function BackyardMsgBoxMgr:Init(arg_1_1, arg_1_2)
	self.view = arg_1_1
	self.loaded = false
	self.requestUI = self:GetLoader():GetPrefab("ui/BackYardMsgBox", "", true, function(arg_2_0)
		if self.exited then
			return
		end

		setParent(arg_2_0, pg.UIMgr.GetInstance().UIMain)

		self._go = arg_2_0
		self._tf = arg_2_0.transform
		self.frame = findTF(self._tf, "msg")
		self.closeBtn = findTF(self._tf, "frame/close")
		self.context = findTF(self._tf, "msg/Text"):GetComponent(typeof(Text))
		self.cancelBtn = findTF(self._tf, "msg/btns/btn2")
		self.confirmBtn = findTF(self._tf, "msg/btns/btn1")
		self.helpPanel = findTF(self._tf, "help_panel")
		self._helpList = self.helpPanel:Find("list")

		setText(self._tf:Find("frame/title"), i18n("words_information"))
		setText(self.cancelBtn:Find("Text"), i18n("word_cancel"))
		setText(self.confirmBtn:Find("Text"), i18n("battle_result_confirm"))

		self.loaded = true

		setActive(self._tf, false)
		arg_1_2()
	end)

	pg.DelegateInfo.New(self.view)
end

function BackyardMsgBoxMgr:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function BackyardMsgBoxMgr:Show(arg_4_1)
	setActive(self.frame, true)
	setActive(self.helpPanel, false)

	if not self.loaded then
		return
	end

	self.isShowMsg = true
	self.context.text = arg_4_1.content
	self.onYes = arg_4_1.onYes
	self.onNo = arg_4_1.onNo

	self:Common(arg_4_1)
end

function BackyardMsgBoxMgr:Common(arg_5_1)
	onButton(self.view, self.confirmBtn, function()
		if self.onYes then
			self.onYes()
		end

		self:Hide()
	end, arg_5_1.yesSound or SFX_PANEL)
	onButton(self.view, self._tf, function()
		self:Hide()
	end, SFX_PANEL)
	onButton(self.view, self.closeBtn, function()
		self:Hide()
	end, SFX_PANEL)
	onButton(self.view, self.cancelBtn, function()
		if self.onNo then
			self.onNo()
		end

		self:Hide()
	end, SFX_PANEL)
	setActive(self.cancelBtn, not arg_5_1.hideNo)
	setActive(self._tf, true)
	pg.UIMgr.GetInstance():OverlayPanel(self._tf)
end

function BackyardMsgBoxMgr:ShowHelp(arg_10_1)
	setActive(self.frame, false)
	setActive(self.helpPanel, true)

	for iter_10_0 = #arg_10_1.helps, self._helpList.childCount - 1 do
		Destroy(self._helpList:GetChild(iter_10_0))
	end

	for iter_10_1 = self._helpList.childCount, #arg_10_1.helps - 1 do
		cloneTplTo(self._helpTpl, self._helpList)
	end

	for iter_10_2, iter_10_3 in ipairs(arg_10_1.helps) do
		local var_10_0 = self._helpList:GetChild(iter_10_2 - 1)

		setActive(var_10_0, true)
		setActive(var_10_0:Find("icon"), iter_10_3.icon)
		setActive(findTF(var_10_0, "line"), iter_10_3.line)

		local var_10_1 = var_10_0:Find("richText"):GetComponent("RichText")

		setText(var_10_0, HXSet.hxLan(iter_10_3.info and SwitchSpecialChar(iter_10_3.info, true) or ""))
	end

	self:Common(arg_10_1)
end

function BackyardMsgBoxMgr:Hide()
	self.onYes = nil
	self.onNo = nil
	self.isShowMsg = false

	setActive(self._tf, false)
	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf, pg.UIMgr.GetInstance().UIMain)
end

function BackyardMsgBoxMgr:Destroy()
	self.exited = true

	if self.isShowMsg then
		self:Hide()
	end

	if self.requestUI then
		self:GetLoader():CancelRequest(self.requestUI)

		self.requestUI = nil
	end
end

return BackyardMsgBoxMgr
