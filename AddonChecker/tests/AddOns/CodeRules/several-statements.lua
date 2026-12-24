local a, b = 1, 2
if a then b = 3 end if b then a = 4 end
if a then return end
local t = { x = function() return 1 end, y = function() return 2 end, z = function() return 3 end }
if a then CodeRules.Run(function() return a end, "some text that makes this line longer than one hundred and ten characters") end
if a then CodeRules.Run(b, "some text that makes this line longer than one hundred and ten characters wide in total") end
CodeRules.statements = { a, b, t }
