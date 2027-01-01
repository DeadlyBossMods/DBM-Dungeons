local mod	= DBM:NewMod(1228, "DBM-Party-WoD", 8, 559)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(79912, 80098)--80098 is mount(Ironbarb Skyreaver), 79912 is boss
mod:SetEncounterID(1759)
mod:SetBossHPInfoToHighest(false)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 162090",
	"SPELL_AURA_APPLIED 161833",
	"SPELL_PERIODIC_DAMAGE 161833",
	"SPELL_ABSORBED 161833",
	"UNIT_SPELLCAST_SUCCEEDED boss1",
	"UNIT_TARGETABLE_CHANGED"
--	"UNIT_DIED"
)

--Chi blast warns very spammy. and not useful.
local warnTharbek			= mod:Warning({type = "spell", spellId = -10276, color = 2, icon = "134170", legacyOption = "announce-10276spell"})
--Regular Warnings
local warnIronReaver		= mod:Warning({type = "target", spellId = 161989, color = 2, noFilter = true, legacyOption = "announce161989target"})
local warnImbuedIronAxe		= mod:Warning({type = "target", spellId = 162090, color = 3, legacyOption = "announce162090target"})

--Special Warnings
local warnImbuedIronAxeYou	= mod:Warning({type = "you", spellId = 162090, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn162090you"})
local yellImbuedIronAxe		= mod:NewYell(162090)
local warnNoxiousSpit	= mod:Warning({type = "move", spellId = 161833, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn161833move"})

local timerIronReaverCD		= mod:NewCDTimer(20.5, 161989, nil, nil, nil, 3)--Not enough data to really verify this
local timerImbuedIronAxeCD	= mod:NewCDTimer(29, 162090, nil, nil, nil, 3)--29-37sec variation

function mod:IronReaverTarget(targetname, uId)
	if not targetname then return end
	warnIronReaver:Show(targetname)
end

function mod:OnCombatStart(delay)
--	timerIronReaverCD:Start(-delay)
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 162090 then
		timerImbuedIronAxeCD:Start()
		if args:IsPlayer() then
			warnImbuedIronAxeYou:Show()
			warnImbuedIronAxeYou:Play("targetyou")
			yellImbuedIronAxe:Yell()
		else
			warnImbuedIronAxe:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 161833 and args:IsPlayer() and self:AntiSpam(3, 1) then
		warnNoxiousSpit:Show()
		warnNoxiousSpit:Play("runaway")
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 161833 and destGUID == UnitGUID("player") and self:AntiSpam(3, 1) then--Goriona's Void zones
		warnNoxiousSpit:Show()
		warnNoxiousSpit:Play("watchfeet")
	end
end
mod.SPELL_ABSORBED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 161989 then
		self:BossTargetScanner(79912, "IronReaverTarget", 0.05, 10)
		timerIronReaverCD:Start()
	end
end

function mod:UNIT_TARGETABLE_CHANGED()
	if UnitExists("boss1") then
		warnTharbek:Show()
	end
end
