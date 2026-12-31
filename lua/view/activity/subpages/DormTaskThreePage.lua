local DormTaskThreePage = class("DormTaskThreePage", import("view.activity.subPages.DormTaskPage"))

function DormTaskThreePage:getResource()
	return {
		"ui/activityuipage/dormtaskthreepage_atlas"
	}
end

function DormTaskThreePage:GetBgParams()
	return self.bg, "ui/activityuipage/dormtaskthreepage_atlas", "bg"
end

return DormTaskThreePage
