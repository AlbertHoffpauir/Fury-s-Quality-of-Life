local handlers = {
    OnStart = function() -- hit
        return 1
    end,
    OnStop = function() return 2 end, -- near
    onPause = function() -- near
        return 3
    end,
}
CodeRules.handlers = handlers
