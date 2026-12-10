local GuildRequestCard = class("GuildRequestCard")

function GuildRequestCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function GuildRequestCard:Ctor(arg_2_1)
	self.tf = tf(arg_2_1)
	self.nameTF = self.tf:Find("frame/request_info/name"):GetComponent(typeof(Text))
	self.levelTF = self.tf:Find("frame/request_info/level"):GetComponent(typeof(Text))
	self.dateTF = self.tf:Find("frame/request_info/date"):GetComponent(typeof(Text))
	self.msg = self.tf:Find("frame/request_content/Text"):GetComponent(typeof(Text))
	self.iconTF = self.tf:Find("frame/shipicon/icon"):GetComponent(typeof(Image))
	self.starsTF = self.tf:Find("frame/shipicon/stars")
	self.circle = self.tf:Find("frame/shipicon/frame")
	self.starTF = self.tf:Find("frame/shipicon/stars/star")
	self.rejectBtn = self.tf:Find("frame/refuse_btn")
	self.accpetBtn = self.tf:Find("frame/accpet_btn")
end

function GuildRequestCard:Update(arg_3_1)
	self:Clear()

	self.requestVO = arg_3_1
	self.nameTF.text = arg_3_1.player.name
	self.levelTF.text = "Lv." .. arg_3_1.player.level
	self.dateTF.text = getOfflineTimeStamp(arg_3_1.timestamp)
	self.msg.text = arg_3_1.content

	local var_3_0 = AttireFrame.attireFrameRes(arg_3_1.player, arg_3_1.player.id == getProxy(PlayerProxy):getRawData().id, AttireConst.TYPE_ICON_FRAME, arg_3_1.player.propose)

	self:GetLoader():RegisterInst(self.circle, self:GetLoader():GetPrefab("IconFrame/" .. var_3_0, "", true, function(arg_4_0)
		arg_4_0.name = var_3_0
		findTF(arg_4_0.transform, "icon"):GetComponent(typeof(Image)).raycastTarget = false

		setParent(arg_4_0, self.circle, false)
	end))

	local var_3_1 = pg.ship_data_statistics[arg_3_1.player.icon]

	if pg.ship_data_statistics[arg_3_1.player.icon] then
		LoadSpriteAsync("qicon/" .. arg_3_1.player:getPainting(), "", function(arg_5_0)
			self.iconTF.sprite = arg_5_0
		end)

		for iter_3_0 = self.starsTF.childCount, var_3_1.star - 1 do
			cloneTplTo(self.starTF, self.starsTF)
		end

		for iter_3_1 = 1, self.starsTF.childCount do
			setActive(self.starsTF:GetChild(iter_3_1 - 1), iter_3_1 <= var_3_1.star)
		end
	end
end

function GuildRequestCard:Clear()
	self:GetLoader():RemoveInst(self.circle)
end

function GuildRequestCard:Dispose()
	self:Clear()
end

return GuildRequestCard
