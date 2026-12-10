local SummaryPage = class("SummaryPage")

function SummaryPage:Ctor(arg_1_1)
	self._go = arg_1_1
	self._tf = tf(arg_1_1)

	pg.DelegateInfo.New(self)
end

function SummaryPage:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetAutoLoader("summary", AutoLoader)
end

function SummaryPage:Init(arg_3_1)
	self.summaryInfoVO = arg_3_1

	self:OnInit()
end

function SummaryPage:OnInit()
	assert(false)
end

function SummaryPage:Show(arg_5_1)
	setActive(self._tf, true)

	if arg_5_1 then
		arg_5_1()
	end
end

function SummaryPage:Hide(arg_6_1)
	setActive(self._tf, false)

	if arg_6_1 then
		arg_6_1()
	end
end

function SummaryPage:inAnim()
	assert(false)
end

function SummaryPage:Clear()
	return
end

function SummaryPage:Dispose()
	pg.DelegateInfo.Dispose(self)
	self:Clear()
end

return SummaryPage
