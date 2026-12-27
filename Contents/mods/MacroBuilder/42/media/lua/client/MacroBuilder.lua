MB = MB or ISBaseObject:derive("MacroBuilder")

MB.L = PLogger:new("MacroBuilder")
MB.L:info("MacroBuilder v" .. MBDefine.Version)

require "MBInclude"
