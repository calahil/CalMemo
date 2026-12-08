---@meta

---@class AceAddon-3.0
---@field Enable fun(self: table)
---@field Disable fun(self: table)
---@field EnableModule fun(self: AceAddon-3.0, name: string): boolean
---@field DisableModule fun(self: AceAddon-3.0, name: string): boolean
---@field SetEnabledState fun(self: AceAddon-3.0, state: boolean)
---@field IsEnabled fun(self: AceAddon-3.0): boolean
---@field GetName fun(self: AceAddon-3.0): string
---@field NewModule fun(self: AceAddon-3.0, name: string, ...: string): AceAddon-3.0
---@field GetModule fun(self: AceAddon-3.0, name: string, silent?: boolean): AceAddon-3.0|nil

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
