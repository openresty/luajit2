# vim:ft=

use lib '.';
use t::TestLJ;

plan tests => 3 * blocks();

run_tests();

__DATA__

=== TEST 1: Negated multiply-subtract preserves operand order and signed zero
--- lua
local traceinfo = require("jit.util").traceinfo

local function check(expr, a, b, c, expected)
    -- Use separate traces so the expressions cannot share a product.
    local run = assert(loadstring([[
        local t = ...
        local result
        for i = 1, 200 do
            local a, b, c = t[1], t[2], t[3]
            result = ]] .. expr .. [[
        end
        return result
    ]]))
    jit.flush()
    local result = run({a, b, c})
    assert(traceinfo(1), "loop did not compile")
    assert(result == expected, expr .. " returned " .. tostring(result))
    if expected == 0 then
        assert(1/result == -math.huge, expr .. " lost negative zero")
    end
end

for _, opt in ipairs({"-fma", "+fma"}) do
    jit.opt.start(3, opt)
    check("-(a*b-c)", 1.5, 2.25, 0.5, -2.875)
    check("-(c-a*b)", 1.5, 2.25, 0.5, 2.875)
    check("-(a*b+c)", 1.5, 2.25, 0.5, -3.875)
    check("-(a*b-c)", 1.5, 1.5, 2.25, -0.0)
    check("-(c-a*b)", 1.5, 1.5, 2.25, -0.0)
end
print("ok")
--- out
ok
--- err
