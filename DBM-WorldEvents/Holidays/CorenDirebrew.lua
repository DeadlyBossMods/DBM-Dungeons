local mod	= DBM:NewMod("d287", "DBM-WorldEvents", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsRetail() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(23872)
mod:SetModelID(21824)
mod:SetZone(230)
mod:SetReCombatTime(10)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then return end

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 47310",
	"SPELL_AURA_APPLIED 47376 47340 47442 51413",
	"SPELL_AURA_REMOVED 47340 47442 51413"
)

--Regular Warnings
local warnDisarm			= mod:Warning({type = "cast", spellId = 47310, color = 1, optionDefault = "Melee", legacyOption = "announce47310cast"})
local warnBarrel			= mod:Warning({type = "target", spellId = 47442, color = 3, legacyOption = "announce47442target"})

--Special Warnings
local warnBrew				= mod:Warning({type = "text", text = "specWarnBrew", color = 1, special = true, voiceVersion = 7, voice = "useitem"})
local warnBrewStun			= mod:Warning({type = "text", text = "specWarnBrewStun", color = 1, special = true})
local yellBarrel			= mod:NewYell(47442, L.YellBarrel, "Tank")

local timerBarrel			= mod:NewTargetTimer(8, 47442, nil, nil, nil, 3)
local timerBrewStun			= mod:NewTargetTimer(6, 47340, nil, false, nil, 3)
local timerDisarm			= mod:NewCastTimer(4, 47310, nil, "Melee", 2, 2)

function mod:SPELL_CAST_START(args)
	if args.spellId == 47310 then
		warnDisarm:Show()
		timerDisarm:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 47376 then											-- Brew
		if args:IsPlayer() then
			warnBrew:Show()
			warnBrew:Play("useitem")
		end
	elseif spellId == 47340 then										-- Brew Stun
		timerBrewStun:Start(args.destName)
		if args:IsPlayer() then
			warnBrewStun:Show()
		end
	elseif args:IsSpellID(47442, 51413) then								-- Barreled!
		warnBarrel:Show(args.destName)
		timerBarrel:Start(args.destName)
		if args:IsPlayer() then
			yellBarrel:Yell()
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 47340 then										-- Brew Stun
		timerBrewStun:Cancel(args.destName)
	elseif args:IsSpellID(47442, 51413) then								-- Barreled!
		timerBarrel:Cancel(args.destName)
	end
end
