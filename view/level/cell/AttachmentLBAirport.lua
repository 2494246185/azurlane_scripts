local AttachmentLBAirport = class("AttachmentLBAirport", import("view.level.cell.StaticCellView"))

AttachmentLBAirport.StateOutControl = 1
AttachmentLBAirport.StateUnderControl = 2

function AttachmentLBAirport:GetOrder()
	return ChapterConst.CellPriorityAttachment
end

function AttachmentLBAirport:Update()
	if IsNil(self.go) then
		self:PrepareBase("airport")
	end

	if table.contains(self.extraFlagList, ChapterConst.StatusAirportOutControl) and self.state ~= AttachmentLBAirport.StateOutControl then
		self.state = AttachmentLBAirport.StateOutControl

		if self.requestDead then
			self:GetLoader():CancelRequest(self.requestDead)

			self.requestDead = nil
		end

		if self.requestEnemy then
			self:GetLoader():CancelRequest(self.requestEnemy)

			self.requestEnemy = nil
		end

		self.requestEnemy = self:GetLoader():GetPrefab("chapter/dexiv3_2x2_2", "dexiv3_2x2_2", true, function(arg_3_0)
			if self.requestDead then
				self:GetLoader():CancelRequest(self.requestDead)

				self.requestDead = nil
			end

			setParent(arg_3_0, self.tf)
		end)
	elseif table.contains(self.extraFlagList, ChapterConst.StatusAirportUnderControl) and self.state ~= AttachmentLBAirport.StateUnderControl then
		self.state = AttachmentLBAirport.StateUnderControl

		if self.requestDead then
			self:GetLoader():CancelRequest(self.requestDead)

			self.requestDead = nil
		end

		if self.requestEnemy then
			self:GetLoader():CancelRequest(self.requestEnemy)

			self.requestEnemy = nil
		end

		self.requestDead = self:GetLoader():GetPrefab("chapter/dexiv3_2x2_1", "dexiv3_2x2_1", true, function(arg_4_0)
			if self.requestEnemy then
				self:GetLoader():CancelRequest(self.requestEnemy)

				self.requestEnemy = nil
			end

			setParent(arg_4_0, self.tf)
		end)
	end
end

return AttachmentLBAirport
