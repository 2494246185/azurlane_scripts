local PuzzleActivity = class("PuzzleActivity", import("model.vo.Activity"))

PuzzleActivity.CMD_COMPLETE = 1
PuzzleActivity.CMD_ACTIVATE = 2
PuzzleActivity.CMD_UNLCOK_TIP = 3
PuzzleActivity.CMD_EARN_EXTRA = 4
PuzzleActivity.CONFIG_ID_TYPE = {
	EASTER_EGG = 3,
	PUZZLE = 1
}

function PuzzleActivity:GetPicturePuzzleIds()
	assert(pg.activity_event_picturepuzzle[self.id], "Can't Find activity_event_picturepuzzle 's ID : " .. (self.id or "NIL"))

	local var_1_0 = Clone(pg.activity_event_picturepuzzle[self.id].pickup_picturepuzzle)

	table.insertto(var_1_0, pg.activity_event_picturepuzzle[self.id].drop_picturepuzzle)

	return var_1_0
end

function PuzzleActivity:readyToAchieve()
	if self:getConfig("config_id") == PuzzleActivity.CONFIG_ID_TYPE.EASTER_EGG then
		return self.data1 == 0 and #self.data2_list >= #pg.activity_event_picturepuzzle[self.id].pickup_picturepuzzle
	end

	return PuzzleActivity.super.readyToAchieve(self)
end

return PuzzleActivity
