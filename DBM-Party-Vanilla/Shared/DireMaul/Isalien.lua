if not DBM:IsForever() then return end

local mod	= DBM:NewMod("Isalien", "DBM-Party-Vanilla", 6)

mod:SetRevision("@file-date-integer@")
mod:EnableGenericTrash()
mod:SetEncounterID(3759)
mod:SetCreatureID(16097)
mod:SetZone(429)

mod:RegisterCombat("combat")
