-- Interpreter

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
        local condition = M.interp(e.condition, env)
        if condition.tag == "BoolV" then 
            if condition.b == true then
                return M.interp(e.then, env)
            else
                return M.interp(e.else, env)
            end
        else error("DRMG4: if condition needs to be a bool")
        end
    elseif e.tag == "LamC" then
        return M.ClosV(e.params, e.body, env)
    elseif e.tag == "AppC" then
        local fun_value = M.interp(e.fun, env)
        -- lua doesn't have map so make array and for loop
        local args_value = {}
        for i, arg in ipairs(e.args) do 
            args_value[i] = M.interp(arg, env)
        if fun_value.tag == "PrimV" then
            M.app_prim(fun_value.name args_value)
        elseif fun_value.tag == "ClosV" then
            if #fun_value.params == #args_value then
                M.interp(M.update_env fun_value.params args_value fun_value.clos_env)
            else error("DRMG4: wrong number of fun args")
            end
        else error("DRMG4: cannot apply a non-function")
        end
    end


