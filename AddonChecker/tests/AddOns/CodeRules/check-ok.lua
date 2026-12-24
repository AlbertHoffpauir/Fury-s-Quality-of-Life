local a = 1
d("first") -- check-ok
a = a + 1
d("second") -- check-ok debug-print
a = a + 1
-- check-ok
d("third")
a = a + 1
d("fourth") -- check-ok wide-line
CodeRules.ok = a
