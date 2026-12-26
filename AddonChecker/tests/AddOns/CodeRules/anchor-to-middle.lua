local one, two, three, row = CodeRules.one, CodeRules.two, CodeRules.three, CodeRules.row
one:SetAnchor(TOPLEFT, row, TOPLEFT, 0, 0)
one:SetAnchor(RIGHT, row, RIGHT, 0, 0) -- hit
two:SetAnchor(TOPLEFT, row, TOPLEFT, 0, 0)
two:SetAnchor(TOPRIGHT, row, TOPRIGHT, 0, 0) -- near
three:SetAnchor(TOPLEFT, row, TOPLEFT, 0, 0)
three:SetAnchor(RIGHT, row, RIGHT, 0, 0, ANCHOR_CONSTRAINS_X) -- near
