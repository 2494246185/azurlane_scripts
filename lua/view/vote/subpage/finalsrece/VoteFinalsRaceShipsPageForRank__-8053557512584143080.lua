local VoteFinalsRaceShipsPageForRank = class("VoteFinalsRaceShipsPageForRank", import(".VoteFinalsRaceShipsPage"))

function VoteFinalsRaceShipsPageForRank:getUIName()
	return "FinalsRaceShipsRank"
end

function VoteFinalsRaceShipsPageForRank:UpdateTop3(arg_2_1, arg_2_2, arg_2_3)
	VoteFinalsRaceShipsPageForRank.super.UpdateTop3(self, arg_2_1, arg_2_2, arg_2_3)
	setText(self.num1TF:Find("Text"), i18n("vote_lable_ship_votes", arg_2_1 and self.voteGroup:GetVotes(arg_2_1) or 0))
end

function VoteFinalsRaceShipsPageForRank:LoadPainting(arg_3_1, arg_3_2)
	self._loader:GetPaintingPrefab({
		arg_3_1,
		arg_3_2,
		"pifu"
	}, true, function()
		table.insert(self.loadedPaintings, {
			tr = arg_3_1,
			painting = arg_3_2
		})
	end)
end

return VoteFinalsRaceShipsPageForRank
