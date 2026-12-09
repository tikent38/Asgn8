local A = require("ast")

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

print("All 10 tests passed")