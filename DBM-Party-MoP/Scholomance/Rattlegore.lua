local mod	= DBM:NewMod(665, "DBM-Party-MoP", 7, 246)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker,duos"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(59153)
mod:SetEncounterID(1428)
mod:SetZone(1007, 2849)--Scholomance, Duos

mod:RegisterCombat("combat")

mod:RegisterEvents(
	"CHAT_MSG_MONSTER_YELL"
)

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 113765",
	"SPELL_AURA_APPLIED_DOSE 113765",
	"SPELL_AURA_REMOVED 113996 113765",
	"SPELL_CAST_START 113999",
	"SPELL_DAMAGE 114009"
)


--Regular Warnings
local warnBoneSpike		= mod:Warning({type = "target", spellId = 113999, color = 2, noFilter = true, legacyOption = "announce113999target"})

--Special Warnings
local warnGetBoned	= mod:Warning({type = "text", text = "SpecWarnGetBoned", color = 1, special = true, voiceVersion = 2, voice = "getboned"})
local warnSoulFlame	= mod:Warning({type = "gtfo", spellId = 114009, color = 1, special = true, voiceVersion = 6, voice = "watchfeet", legacyOption = "SpecWarn114009gtfo"})--Not really sure what the point of this is yet. It's stupid easy to avoid and seems to serve no fight purpose yet, besides maybe cover some of the bone's you need for buff.
local warnRusting	= mod:Warning({type = "stackyou", spellId = 113765, color = 1, special = true, optionDefault = "Tank", stacks = 5, voiceVersion = 6, voice = "stackhigh", legacyOption = "SpecWarn113765stack"})
local warnDoctor		= mod:Warning({type = "text", text = "SpecWarnDoctor", color = 1, special = true, voiceVersion = 2, voice = "bigmob"})

local timerBoneSpikeCD	= mod:NewCDTimer(8, 113999)
local timerRusting		= mod:NewBuffActiveTimer(15, 113765, nil, "Tank")

mod:AddBoolOption("InfoFrame")

local boned = DBM:GetSpellName(113996)

function mod:BoneSpikeTarget()
	local targetname = self:GetBossTarget(59153)
	if not targetname then return end
	warnBoneSpike:Show(targetname)
end

function mod:OnCombatStart(delay)
	timerBoneSpikeCD:Start(6.5-delay)
	if not DBM:UnitDebuff("player", boned) then
		warnGetBoned:Show()
		warnGetBoned:Play("getboned")
	end
	if self.Options.InfoFrame then
		DBM.InfoFrame:SetHeader(L.PlayerDebuffs)
		DBM.InfoFrame:Show(5, "playergooddebuff", boned)
	end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 113765 then
		timerRusting:Start()
		if (args.amount or 0) >= 5 and self:AntiSpam(1, 3) then
			warnRusting:Show(args.amount)
			warnRusting:Play("stackhigh")
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 113996 and args:IsPlayer() then
		warnGetBoned:Show()
		warnGetBoned:Play("getboned")
	elseif args.spellId == 113765 then
		timerRusting:Cancel()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 113999 then
		self:ScheduleMethod(0.1, "BoneSpikeTarget")
		timerBoneSpikeCD:Start()
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 114009 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnSoulFlame:Show(spellName)
		warnSoulFlame:Play("watchfeet")
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg, npc)
	if npc and not UnitIsFriend("player", npc) and (msg == L.TheolenSpawn or msg:find(L.TheolenSpawn)) then
		warnDoctor:Show()
		warnDoctor:Play("bigmob")
	end
end
