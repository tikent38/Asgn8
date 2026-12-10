-- Interpreter
local M = require("ast")
function M.interp(e, env) 
    -- using if-elseif-else to replicate match
    if e.tag == "NumC" then 
        return M.NumV(e.n)

    elseif e.tag == "StrC" then 
        return M.StrV(e.s)

    elseif e.tag == "IdC" then 
        return M.lookup(e.name, env)

    elseif e.tag == "IfC" then
        -- use local for local variables
        local condition = M.interp(e.test, env)
        if condition.tag == "BoolV" then 
            if condition.b == true then
                return M.interp(e.then_, env)
            else
                return M.interp(e.else_, env)
            end
        else error("if condition needs to be a bool")
        end

    elseif e.tag == "LamC" then
        return M.ClosV(e.params, e.body, env)

    elseif e.tag == "AppC" then
        local fun_value = M.interp(e.fun, env)
        -- lua doesn't have map so make array and for loop
        local args_value = {}
        for i, arg in ipairs(e.args) do 
            args_value[i] = M.interp(arg, env)
        end
        if fun_value.tag == "PrimV" then
            return M.app_prim(fun_value.name, args_value)
        elseif fun_value.tag == "ClosV" then
            -- the '#' gets length
            if #fun_value.params == #args_value then
                local new_env = M.update_env(fun_value.params, args_value, fun_value.env)
                return M.interp(fun_value.body, new_env)
            else 
                error("wrong number of fun args")
            end
        else 
            error("cannot apply a non-function")
        end
    end
end


-- helper functions
function M.lookup(name, env)
    for i, binding in ipairs(env) do
        if name == binding.name then
            return binding.val
        end
    end
    error("identifier is unbound")
end

function M.update_env(paramsOG, paramsFUN, env)
    -- table.insert(prev_array, new_elem) is the format for append
    local new_bindings = {}

    for i, param in ipairs(paramsOG) do
        local binding = M.Binding(param, paramsFUN[i])
        new_bindings[i] = binding 
    end

    for i, env_elem in ipairs(env) do 
        table.insert(new_bindings, env_elem)
    end
    
    return new_bindings
end

function M.app_prim(name, args) 
    if name == "+" then
        if #args == 2 and
        args[1].tag == "NumV" and
        args[2].tag == "NumV" then
            return M.NumV(args[1].n + args[2].n)
        else
            error("+ requires 2 numbers")
        end

    elseif name == "-" then
        if #args == 2 and
        args[1].tag == "NumV" and
        args[2].tag == "NumV" then
            return M.NumV(args[1].n - args[2].n)
        else
            error("- requires 2 numbers")
        end

    elseif name == "*" then
        if #args == 2 and
        args[1].tag == "NumV" and
        args[2].tag == "NumV" then
            return M.NumV(args[1].n * args[2].n)
        else
            error("* requires 2 numbers")       
        end

    elseif name == "/" then
        if #args == 2 and
        args[1].tag == "NumV" and
        args[2].tag == "NumV" then
            if args[2].n == 0 then
                error("attempted to divide by zero")
            else
                return M.NumV(args[1].n / args[2].n)
            end
        else
            error("/ requires 2 numbers")
        end

    elseif name == "<=" then
        if #args == 2 and
        args[1].tag == "NumV" and
        args[2].tag == "NumV" then
            return M.BoolV(args[1].n <= args[2].n)
        else
            error("/ requires 2 numbers")
        end

    elseif name == "substring" then
        if #args == 3 and
        args[1].tag == "StrV" and
        args[2].tag == "NumV" and
        args[3].tag == "NumV" then
            if args[2].n < 0 or args[3].n < 0 then
                error("substring indicies must be non negative ints")
            elseif #args[1].s < args[3].n then
                error("substring out of range")
            elseif args[2].n > args[3].n then
                error("invalid substring indicies")
            else
                -- have to add 1 since index starts at 1 in lua
                return M.StrV(string.sub(args[1].s, args[2].n+1, args[3].n))
            end
        else
            error("substring requires a string and 2 numbers")
        end

    elseif name == "strlen" then
        if #args == 1 and 
        args[1].tag == "StrV" then
            return M.NumV(#args[1].s)
        else
            error("strlen requires 1 string")
        end

    elseif name == "equal?" then
        if #args == 2 then
            if args[1].tag == "ClosV" or 
            args[1].tag == "PrimV" or
            args[2].tag == "ClosV" or
            args[2].tag == "PrimV" then
                return M.BoolV(false)
            elseif args[1].tag ~= args[2].tag then
                return M.BoolV(false)
            elseif args[1].tag == "NumV" then
                return M.BoolV(args[1].n == args[2].n)
            elseif args[1].tag == "StrV" then
                -- '==' also checks for string equivalency in lua
                return M.BoolV(args[1].s == args[2].s)
            elseif args[1].tag == "BoolV" then
                return M.BoolV(args[1].b == args[2].b)
            end
        else
            error("equal? requires 2 values")
        end
    elseif name == "error" then
        if #args == 1 then
            -- '..' joins strings
            error("user-error" .. M.serialize(args[1]))
        else
            error("error takes exactly 1 argument")
        end
    else
        error("error requires a value")
    end
end

function M.serialize(v)
    if v.tag == "NumV" then
        return tostring(v.n)
    elseif v.tag == "BoolV" then
        return tostring(v.b)
    elseif v.tag == "StrV" then
        return string.format("%q", v.s)
    elseif v.tag == "ClosV" then
        return "#<procedure>"
    elseif v.tag == "PrimV" then
        return "#<primop>"
    else
        error("invalid value")
    end
end
        
return M