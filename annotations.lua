---@meta

---@class AceAddon-3.0
---@field Enable fun(self: table)
---@field Disable fun(self: table)
---@field NewModule fun(self: table, name: string, ...: string): table
---@field GetModule fun(self: table, name: string): table

---@class AceConsole-3.0
---@field RegisterChatCommand fun(self: table, command: string, func: string|function, persist?: boolean)
---@field UnregisterChatCommand fun(self: table, command: string)
---@field Print fun(self: table, ...: any)
---@field Printf fun(self: table, format: string, ...: any)

---@class AceEvent-3.0
---@field RegisterEvent fun(self: table, event: string, method?: string|function, arg?: any)
---@field UnregisterEvent fun(self: table, event: string)
---@field RegisterMessage fun(self: table, message: string, method?: string|function, arg?: any)
---@field UnregisterMessage fun(self: table, message: string)
---@field SendMessage fun(self: table, message: string, ...: any)
