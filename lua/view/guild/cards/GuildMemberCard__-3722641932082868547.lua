local GuildMemberCard = class("GuildMemberCard")

function GuildMemberCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function GuildMemberCard:Ctor(arg_2_1)
	self.go = arg_2_1
	self.tf = tf(arg_2_1)
	self.iconTF = self.tf:Find("shipicon/icon"):GetComponent(typeof(Image))
	self.starsTF = self.tf:Find("shipicon/stars")
	self.starTF = self.tf:Find("shipicon/stars/star")
	self.levelTF = self.tf:Find("level/Text"):GetComponent(typeof(Text))
	self.nameTF = self.tf:Find("name_bg/Text"):GetComponent(typeof(Text))
	self.dutyTF = self.tf:Find("duty"):GetComponent(typeof(Image))
	self.livenessTF = self.tf:Find("liveness/Text"):GetComponent(typeof(Text))
	self.onLine = self.tf:Find("online_tag")
	self.offLine = self.tf:Find("last_time")
	self.onLineLabel = self.tf:Find("online")
	self.offLineLabel = self.tf:Find("offline")
	self.offLineText = self.tf:Find("last_time/Text"):GetComponent(typeof(Text))
	self.maskTF = self.tf:Find("mask")
	self.timerTF = self.tf:Find("mask/Text"):GetComponent(typeof(Text))
	self.borderTF = self.tf:Find("selected")
	self.bg = self.tf:Find("bg")
	self.circle = self.tf:Find("shipicon/frame")
end

function GuildMemberCard:Update(arg_3_1, arg_3_2)
	self.memberVO = arg_3_1

	self:Clear()

	local var_3_0 = pg.ship_data_statistics[arg_3_1.icon]

	LoadSpriteAsync("qicon/" .. Ship.New({
		configId = arg_3_1.icon,
		skin_id = arg_3_1.skinId,
		propose = arg_3_1.proposeTime
	}):getPainting(), "", function(arg_4_0)
		if not IsNil(self.iconTF) then
			self.iconTF.sprite = arg_4_0
		end
	end)

	local var_3_1 = AttireFrame.attireFrameRes(arg_3_1, arg_3_1.id == getProxy(PlayerProxy):getRawData().id, AttireConst.TYPE_ICON_FRAME, arg_3_1.propose)

	self:GetLoader():RegisterInst(self.circle, self:GetLoader():GetPrefab("IconFrame/" .. var_3_1, var_3_1, true, function(arg_5_0)
		arg_5_0.name = var_3_1
		findTF(arg_5_0.transform, "icon"):GetComponent(typeof(Image)).raycastTarget = false

		setParent(arg_5_0, self.circle, false)
	end))

	self.dutyTF.sprite = LoadSprite("dutyicon", arg_3_1.duty)

	for iter_3_0 = self.starsTF.childCount, var_3_0.star - 1 do
		cloneTplTo(self.starTF, self.starsTF)
	end

	for iter_3_1 = 1, self.starsTF.childCount do
		setActive(self.starsTF:GetChild(iter_3_1 - 1), iter_3_1 <= var_3_0.star)
	end

	self.levelTF.text = arg_3_1.level
	self.nameTF.text = arg_3_1.name
	self.livenessTF.text = arg_3_1.liveness

	setActive(self.onLine, arg_3_1:isOnline())
	setActive(self.offLine, not arg_3_1:isOnline())
	setActive(self.onLineLabel, arg_3_1:isOnline())
	setActive(self.offLineLabel, not arg_3_1:isOnline())

	if not arg_3_1:isOnline() then
		self.offLineText.text = getOfflineTimeStamp(arg_3_1.preOnLineTime)
	end

	local var_3_2 = arg_3_1.duty == GuildConst.DUTY_COMMANDER and arg_3_2:inKickTime()

	setActive(self.maskTF, var_3_2)

	if var_3_2 then
		self:AddTimer(function()
			local var_6_0 = arg_3_2:getKickLeftTime()

			if var_6_0 > 0 then
				self.timerTF.text = pg.TimeMgr.GetInstance():DescCDTime(var_6_0)
			else
				self.timerTF.text = ""

				setActive(self.maskTF, false)
			end
		end)
	end
end

function GuildMemberCard:AddTimer(arg_7_1)
	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end

	self.timer = Timer.New(arg_7_1, 1, -1)

	self.timer:Start()
	self.timer.func()
end

function GuildMemberCard:Clear()
	self:GetLoader():RemoveInst(self.circle)

	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end
end

function GuildMemberCard:SetSelected(arg_9_1)
	setActive(self.borderTF, arg_9_1)
	setActive(self.bg, not arg_9_1)
end

function GuildMemberCard:Dispose()
	self.exited = true

	self:Clear()
end

return GuildMemberCard
