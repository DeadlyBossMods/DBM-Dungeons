local mod	= DBM:NewMod(893, "DBM-Party-WoD", 2, 385)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(74366, 74475)--74366 Forgemaster Gog'duh, 74475 Magmolatus
mod:SetEncounterID(1655)
mod:SetMainBossID(74475)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 149997 149975 150032",
	"SPELL_CAST_START 149941 150038 150023",
	"SPELL_PERIODIC_DAMAGE 150011",
	"SPELL_ABSORBED 150011"
)

--Regular Warnings
local warnDancingFlames			= mod:Warning({type = "target", spellId = 149975, color = 2, optionDefault = "Healer", noFilter = true, legacyOption = "announce149975target"})
local warnMoltenImpact			= mod:Warning({type = "spell", spellId = 150038, color = 2, legacyOption = "announce150038spell"})

--Special Warnings
local warnMagmaBarrage		= mod:Warning({type = "gtfo", spellId = 150011, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn150011gtfo"})
local warnRoughSmash		= mod:Warning({type = "dodge", spellId = 149941, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn149941dodge"})
local warnRuination			= mod:Warning({type = "switch", spellId = -8622, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn-8622switch"})
local warnCalamity			= mod:Warning({type = "switch", spellId = -8626, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn-8626switch"})
local warnFirestorm			= mod:Warning({type = "interrupt", spellId = 149997, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "helpkick", legacyOption = "SpecWarn149997interrupt2"})
local warnDancingFlamesDispel		= mod:Warning({type = "dispel", spellId = 149975, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn149975dispel"})
local warnMagmolatus		= mod:Warning({type = "switch", spellId = -8621, color = 1, special = true, optionVersion = 2, voiceVersion = 2, voice = "bigmob", legacyOption = "SpecWarn-8621switch2"})--Dps can turn this on too I suppose but 5 seconds after boss spawns they are switching to add anyways, so this is mainly for tank to pick it up
local warnSlagSmash			= mod:Warning({type = "dodge", spellId = 150023, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn150023dodge"})
local warnWitheringFlames	= mod:Warning({type = "dispel", spellId = 150032, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn150032dispel"})

local timerMoltenImpactCD		= mod:NewNextTimer(21.5, 150038, nil, nil, nil, 1)

local activeAddGUIDS = {}

function mod:OnCombatStart(delay)
	table.wipe(activeAddGUIDS)
	self:RegisterShortTermEvents(
		"INSTANCE_ENCOUNTER_ENGAGE_UNIT"
	)
end

function mod:OnCombatEnd()
	table.wipe(activeAddGUIDS)
	self:UnregisterShortTermEvents()
end

function mod:INSTANCE_ENCOUNTER_ENGAGE_UNIT()
	for i = 1, 5 do
		local unitID = "boss"..i
		local unitGUID = UnitGUID(unitID)
		if unitGUID then
			local cid = self:GetCIDFromGUID(unitGUID) or 0
			if UnitExists(unitID) and not activeAddGUIDS[unitGUID] then
				activeAddGUIDS[unitGUID] = true
				--Ruination#Creature:0:3314:1175:11531:74570
				if cid == 74570 then--Ruination
					warnRuination:Show()
					warnRuination:Play("mobsoon")
				elseif cid == 74571 then--Calamity
					warnCalamity:Show()
					warnCalamity:Play("mobsoon")
				elseif cid == 74475 then--Magmolatus
					warnMagmolatus:Show()
					warnMagmolatus:Play("bigmob")
					timerMoltenImpactCD:Start(5)
				end
			end
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 149997 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFirestorm:Show(args.sourceName)
		if self:IsTank() then
			warnFirestorm:Play("kickcast")
		else
			warnFirestorm:Play("helpkick")
		end
	elseif spellId == 149975 then
		if self:CheckDispelFilter("magic") then--only show once. (prevent loud sound)
			warnDancingFlamesDispel:CombinedShow(0.3, args.destName)
			warnDancingFlamesDispel:ScheduleVoice(0.3, "dispelnow")
		else
			warnDancingFlames:CombinedShow(0.3, args.destName)--heroic is 2 targets so combined.
		end
	elseif spellId == 150032 and self:CheckDispelFilter("magic") then
		warnWitheringFlames:Show(args.destName)
		warnWitheringFlames:Play("dispelnow")
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 149941 then
		warnRoughSmash:Show()
		warnRoughSmash:Play("justrun")
	elseif spellId == 150038 then
		warnMoltenImpact:Show()
		timerMoltenImpactCD:Start()
	elseif spellId == 150023 then
		warnSlagSmash:Show()
		warnSlagSmash:Play("justrun")
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 150011 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then--need to check spell ids again
		warnMagmaBarrage:Show(spellName)
		warnMagmaBarrage:Play("watchfeet")
	end
end
mod.SPELL_ABSORBED = mod.SPELL_PERIODIC_DAMAGE
