if not DBM:IsForever() then return end

local mod	= DBM:NewMod("MorGrayhoof", "DBM-Party-Vanilla", 3)

mod:SetRevision("@file-date-integer@")
mod:EnableGenericTrash()
mod:SetEncounterID(3761)
mod:SetCreatureID(16080)
mod:SetZone(229)

mod:RegisterCombat("combat")
