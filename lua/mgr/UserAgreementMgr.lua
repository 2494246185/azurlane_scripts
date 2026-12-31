pg = pg or {}
pg.UserAgreementMgr = singletonClass("UserAgreementMgr")

local var_0_0 = "UserAgreementUI"
local var_0_1 = 0
local var_0_2 = 1
local var_0_3 = 2

function pg.UserAgreementMgr.Init(arg_1_0, arg_1_1)
	arg_1_0.state = var_0_1

	if arg_1_1 then
		arg_1_1()
	end
end

function pg.UserAgreementMgr.GetLoader(arg_2_0)
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function pg.UserAgreementMgr:Show(arg_3_1)
	self.onClose = arg_3_1.onClose
	self.content = arg_3_1.content
	self.forceRead = arg_3_1.forceRead
	self.title = arg_3_1.title

	if self.state == var_0_1 then
		self:LoadUI()
	elseif self.state == var_0_3 then
		self:Flush()
	elseif self.state == var_0_2 then
		-- block empty
	end
end

function pg.UserAgreementMgr:LoadUI()
	self.state = var_0_2

	pg.UIMgr.GetInstance():LoadingOn()

	self.requestUI = self:GetLoader():GetPrefab("ui/" .. var_0_0, "", true, function(arg_5_0)
		self.state = var_0_3

		pg.UIMgr.GetInstance():LoadingOff()

		self._go = arg_5_0

		self:OnLoaded()
		self:Flush()
		setActive(self._go, true)
		pg.UIMgr.GetInstance():BlurPanel(self._go.transform)
	end)
end

function pg.UserAgreementMgr:OnLoaded()
	self.contentTxt = self._go.transform:Find("window/container/scrollrect/content/Text"):GetComponent(typeof(Text))
	self.acceptBtn = self._go.transform:Find("window/accept_btn")
	self.acceptBtnTxt = self.acceptBtn:Find("Text"):GetComponent(typeof(Text))
	self.scrollrect = self._go.transform:Find("window/container/scrollrect"):GetComponent(typeof(ScrollRect))
	self.titleTxt = self._go.transform:Find("window/title"):GetComponent(typeof(Text))
	self.msgboxTitleTxt = self._go.transform:Find("window/title1/Text"):GetComponent(typeof(Text))
end

function pg.UserAgreementMgr:Flush()
	self.msgboxTitleTxt.text = i18n("title_info")
	self.contentTxt.text = self.content
	self.acceptBtnTxt.text = i18n("word_back")
	self.titleTxt.text = self.title

	local var_7_0 = not self.forceRead

	onButton(nil, self.acceptBtn, function()
		if var_7_0 then
			self:Hide()
		else
			pg.TipsMgr.GetInstance():ShowTips(i18n("read_the_user_agreement"))
		end
	end)
	onScroll(nil, self.scrollrect.gameObject, function(arg_9_0)
		if arg_9_0.y <= 0.01 and not var_7_0 then
			var_7_0 = true

			setButtonEnabled(self.acceptBtn, var_7_0)
		end
	end)
	setButtonEnabled(self.acceptBtn, not self.forceRead)
	scrollTo(self.scrollrect.gameObject, 0, 1)
end

function pg.UserAgreementMgr:Hide()
	if self.onClose then
		self.onClose()
	end

	if self.acceptBtn then
		removeOnButton(self.acceptBtn)
	end

	if self.scrollrect then
		self.scrollrect.onValueChanged:RemoveAllListeners()
	end

	self.onClose = nil
	self.content = nil
	self.forceRead = nil
	self.title = nil

	if self._go then
		pg.UIMgr.GetInstance():UnOverlayPanel(self._go.transform, pg.UIMgr.GetInstance().UIMain)

		self._go = nil
	end

	if self.requestUI then
		self:GetLoader():CancelRequest(self.requestUI)

		self.requestUI = nil
	end

	self.state = var_0_1
end

function pg.UserAgreementMgr:ShowForBiliPrivate()
	local BiliPrivate = require("GameCfg.useragreems.BiliPrivate")

	self:Show({
		content = BiliPrivate.content,
		title = BiliPrivate.title
	})
end

function pg.UserAgreementMgr:ShowForBiliLicence()
	local BiliLicence = require("GameCfg.useragreems.BiliLicence")

	self:Show({
		content = BiliLicence.content,
		title = BiliLicence.title
	})
end

function pg.UserAgreementMgr:ShowChtPrivate()
	local ChtPrivate = require("GameCfg.useragreems.ChtPrivate")

	self:Show({
		content = ChtPrivate.content,
		title = ChtPrivate.title
	})
end

function pg.UserAgreementMgr:ShowChtLicence()
	local ChtLicence = require("GameCfg.useragreems.ChtLicence")

	self:Show({
		content = ChtLicence.content,
		title = ChtLicence.title
	})
end
