-- This file tests comment blocks.
-- Three lines at the top are fine,
-- and so are five.
local first = 1
-- One
-- two
-- three
local second = 2
-- One
-- two
-- three
-- four
local third = 3
--[[ A block comment
over four
lines
in all ]]
local fourth = 4
local fifth = 5 -- a trailing comment
-- is not a block
-- with the line above
-- and these three
CodeRules.comments = { first, second, third, fourth, fifth }
