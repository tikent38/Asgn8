-- ig the -- is how you write comments?? super fun
-- DRMG4 data definitions. Each node/value is a table with a `tag`.

-- M is a module that can be shared with other files in case we wanted interpreter to be in another file
-- can remove all instances of M and just do local functions too idk....
local M = {}

-- ExprC
-- ExprC are just a bunch of functions that return "tags"
-- lua has no structs only tables so every AST piece is a table with a tag lable that can be used
-- in a match patern type thingy in the interpreter
function M.NumC(n)                return { tag = "NumC", n = n } end
function M.IdC(name)              return { tag = "IdC", name = name } end
function M.StrC(s)                return { tag = "StrC", s = s } end
function M.IfC(test, then_, else_) return { tag = "IfC", test = test, then_ = then_, else_ = else_ } end
function M.LamC(params, body)     return { tag = "LamC", params = params, body = body } end
function M.AppC(fun, args)        return { tag = "AppC", fun = fun, args = args } end

-- Value same thing happening for values
function M.NumV(n)                 return { tag = "NumV", n = n } end
function M.BoolV(b)                return { tag = "BoolV", b = b } end
function M.StrV(s)                 return { tag = "StrV", s = s } end
function M.ClosV(params, body, env) return { tag = "ClosV", params = params, body = body, env = env } end
function M.PrimV(name)             return { tag = "PrimV", name = name } end

-- Environment: array of bindings, newest first
-- the function is used by all the top-env bindings to put together a name and then a PrivM or BoolV AST piece
function M.Binding(name, val) return { name = name, val = val } end

-- top env is a table of bindings using the above
M.top_env = {
  M.Binding("+", M.PrimV("+")),
  M.Binding("-", M.PrimV("-")),
  M.Binding("*", M.PrimV("*")),
  M.Binding("/", M.PrimV("/")),
  M.Binding("<=", M.PrimV("<=")),
  M.Binding("substring", M.PrimV("substring")),
  M.Binding("strlen", M.PrimV("strlen")),
  M.Binding("equal?", M.PrimV("equal?")),
  M.Binding("true", M.BoolV(true)),
  M.Binding("false", M.BoolV(false)),
  M.Binding("error", M.PrimV("error")),
}

return M 
