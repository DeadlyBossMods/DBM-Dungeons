if not DBM:IsForever() then return end

local mod	= DBM:NewMod("JarienandSothos", "DBM-Party-Vanilla", 16)

mod:SetRevision("@file-date-integer@")
mod:EnableGenericTrash()
mod:SetEncounterID(3760)
mod:SetCreatureID(16101, 16102)
mod:SetBossHPInfoToHighest()
mod:SetZone(329)

mod:RegisterCombat("combat")
