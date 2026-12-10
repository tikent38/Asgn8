local A = require("interp")

assert(A.NumC(5).n == 5)
assert(A.StrC("hello").s == "hello")
assert(A.IdC("x").name == "x")
assert(A.BoolV(false).b == false)
assert(A.PrimV("+").name == "+")

local branch = A.IfC(A.IdC("true"), A.NumC(10), A.NumC(20))
assert(branch.then_.n == 10 and branch.else_.n == 20)

local identity = A.LamC({"x"}, A.IdC("x"))
assert(identity.params[1] == "x" and identity.body.name == "x")

local call = A.AppC(identity, {A.NumC(5)})
assert(call.fun == identity and call.args[1].n == 5)

local binding = A.Binding("x", A.NumV(7))
assert(binding.name == "x" and binding.val.n == 7)

local env = {binding}
local closure = A.ClosV({"y"}, A.IdC("x"), env)
assert(closure.env == env)

print("All 10 data definition tests passed")

-- Interpreter tests

local num_result = A.interp(A.NumC(5), A.top_env)
assert(num_result.tag == "NumV" and num_result.n == 5)

local str_result = A.interp(A.StrC("hello"), A.top_env)
assert(str_result.tag == "StrV" and str_result.s == "hello")

local lam_result = A.interp(
    A.LamC({"x"}, A.IdC("x")),
    A.top_env
)

assert(lam_result.tag == "ClosV")
assert(lam_result.params[1] == "x")
assert(lam_result.body.name == "x")
assert(lam_result.env == A.top_env)

print("All 3 interpreter test cases passed")
