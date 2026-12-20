local mod	= DBM:NewMod("z3097", "DBM-Delves-Midnight", 3)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetHotfixNoticeRev(20250220000000)
mod:SetMinSyncRevision(20250220000000)
mod:SetZone(3097)

mod:RegisterCombat("scenario", 3097)
