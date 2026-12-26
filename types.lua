---@meta

---@alias PetUnitEvent
---| "UNIT_HEALTH"
---| "UNIT_MAXHEALTH"
---| "UNIT_POWER_UPDATE"
---| "UNIT_MAXPOWER"
---| "UNIT_DISPLAYPOWER"
---| "UNIT_NAME_UPDATE"
---| "UNIT_PORTRAIT_UPDATE"
---| "UNIT_FLAGS"
---| "UNIT_PET"

---@alias AddonEvent
---| "PLAYER_LOGIN"
---| "PLAYER_ENTERING_WORLD"
---| "GROUP_ROSTER_UPDATE"
---| "PLAYER_REGEN_ENABLED"
---| "PLAYER_REGEN_DISABLED"
---| "PLAYER_TARGET_CHANGED"

---@class PartyPetFramesPosition
---@field x number
---@field y number

---@class PartyPetFramesSavedDB
---@field positions? table<integer, PartyPetFramesPosition>

---@class PartyPetFramesActiveDB : PartyPetFramesSavedDB
---@field positions table<integer, PartyPetFramesPosition>

---@class PartyAnchorFrame : Frame
---@field unit? string

---@class PartyPetFramesButton : Button, BackdropTemplate
---@field index integer
---@field pet string
---@field portrait Texture
---@field name FontString
---@field health StatusBar
---@field power StatusBar
---@field healthText FontString
---@field selectionEdges Texture[]
---@field combatEdges Texture[]
---@field dragging? boolean
---@field anchor? Frame
---@field mode? "manual" | "side" | "below" | "fallback"
---@field visibilityCondition? string
---@field lastPortrait? string
---@field refreshPortrait? boolean

---@type PartyPetFramesSavedDB?
PartyPetFramesDB = PartyPetFramesDB

---@type string
SLASH_PARTYPETFRAMES1 = SLASH_PARTYPETFRAMES1

--- Blizzard global slash-command handler registry.
---@type table<string, fun(msg: string, editBox?: Frame)>
SlashCmdList = SlashCmdList

--- Registers a frame state driver for a macro conditional expression.
--- Defined in Blizzard_RestrictedAddOnEnvironment/SecureStateDriver.lua.
---@param frame Frame
---@param state string
---@param values string
function RegisterStateDriver(frame, state, values) end

--- Unregisters a frame state driver.
--- Defined in Blizzard_RestrictedAddOnEnvironment/SecureStateDriver.lua.
---@param frame Frame
---@param state string
function UnregisterStateDriver(frame, state) end
