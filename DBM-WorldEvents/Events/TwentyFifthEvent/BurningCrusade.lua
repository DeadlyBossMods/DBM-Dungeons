local mod	= DBM:NewMod("BCEvent", "DBM-WorldEvents", 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(17968, 21212, 19622)
mod:SetEncounterID(2319)
mod:SetModelID(20939)--Archimond
mod:SetBossHPInfoToHighest()

mod:RegisterCombat("combat")
mod:SetWipeTime(60)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 31970",
	"SPELL_AURA_APPLIED 38280 38575 32014",
	"SPELL_AURA_REMOVED 38280",
	"INSTANCE_ENCOUNTER_ENGAGE_UNIT",
	"ZONE_CHANGED_NEW_AREA"
)

--Vashj
local warnCharge		= mod:Warning({type = "target", spellId = 38280, color = 3, legacyOption = "announce38280target"})
--Archimonde
local warnBurst			= mod:Warning({type = "target", spellId = 32014, color = 2, legacyOption = "announce32014target"})

--Vashj
local warnChargeMoveAway	= mod:Warning({type = "moveaway", spellId = 38280, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn38280moveaway"})
local yellCharge		= mod:NewYell(38280)
local warnToxic		= mod:Warning({type = "move", spellId = 38575, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn38575move"})
--Archimonde
local warnFear		= mod:Warning({type = "spell", spellId = 31970, color = 2, special = true, voiceVersion = 2, voice = "fearsoon", legacyOption = "SpecWarn31970spell"})
local warnBurstYou		= mod:Warning({type = "you", spellId = 32014, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn32014you"})


mod.vb.phase = 0
local seenAdds = {}

function mod:OnCombatStart()
	table.wipe(seenAdds)
	self.vb.phase = 0
	self.vb.bossLeft = 4--Because we change it to 3 right away
	self.numBoss = 3
end


function mod:SPELL_CAST_START(args)
	if args.spellId == 31970 then
		warnFear:Show()
		warnFear:Play("fearsoon")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 38280 then
		if args:IsPlayer() then
			warnChargeMoveAway:Show()
			warnChargeMoveAway:Play("runout")
			yellCharge:Yell()
		else
			warnCharge:Show(args.destName)
		end
	elseif args.spellId == 38575 and args:IsPlayer() and self:AntiSpam() then
		warnToxic:Show()
		warnToxic:Play("runaway")
	elseif args.spellId == 32014 then
		warnBurst:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			warnBurstYou:Show()
			warnBurstYou:Play("targetyou")
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
end

function mod:INSTANCE_ENCOUNTER_ENGAGE_UNIT()
	for i = 1, 5 do
		local unitID = "boss"..i
		local GUID = UnitGUID(unitID)
		if GUID and not seenAdds[GUID] then
			seenAdds[GUID] = true
			local cid = self:GetCIDFromGUID(GUID)
			if cid == 17968 then--Archimonde
				self.vb.phase = self.vb.phase + 1
				self.vb.bossLeft = self.vb.bossLeft - 1
			elseif cid == 21212 then--Lady Vashj
				self.vb.phase = self.vb.phase + 1
				self.vb.bossLeft = self.vb.bossLeft - 1
			elseif cid == 19622 then--Kael
				self.vb.phase = self.vb.phase + 1
				self.vb.bossLeft = self.vb.bossLeft - 1
			end
		end
	end
end

function mod:ZONE_CHANGED_NEW_AREA()
	--Cleanup timers and scheduled events
	if IsEncounterInProgress() then return end
end
