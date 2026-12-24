local function Update() end
local function Start(control)
    control:SetHandler("OnUpdate", function() -- hit
        control:SetAlpha(0.5)
    end)
    control:SetHandler("OnUpdate", function() -- near
        if GetFrameTimeMilliseconds() > 0 then
            control:SetAlpha(1)
        end
    end)
    control:SetHandler("OnUpdate", function() -- near
        control:SetHandler("OnUpdate", nil)
    end)
    control:SetHandler("OnUpdate", Update) -- near
    control:SetHandler("OnShow", function() control:SetAlpha(1) end) -- near
end
CodeRules.StartFrames = Start
