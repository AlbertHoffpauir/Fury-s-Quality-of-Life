local box, other = CodeRules.box, CodeRules.other
box:SetHandler("OnTextChanged", function(self)
    self:SetText(zo_strupper(self:GetText())) -- hit
end)
other:SetHandler("OnTextChanged", function(self)
    if self:GetText() ~= "" then self:SetText("") end -- near
end)
box:SetHandler("OnFocusLost", function(self)
    self:SetText(zo_strupper(self:GetText())) -- near
end)
box:SetHandler("OnTextChanged", function(self)
    CodeRules.label:SetText(self:GetText()) -- near
end)
