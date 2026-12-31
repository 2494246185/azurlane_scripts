local MainManualsBtnMellowAdapt = class("MainManualsBtnMellowAdapt", import(".MainDifferentStyleSpActBtnAdapt"))

function MainManualsBtnMellowAdapt:GetContainer()
	return self.root:Find("left/list")
end

return MainManualsBtnMellowAdapt
