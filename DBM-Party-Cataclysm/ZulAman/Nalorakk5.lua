local mod	= DBM:NewMod(187, "DBM-Party-Cataclysm", 10, 77)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(23576)
mod:SetEncounterID(1190)
mod:SetZone(568)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 42398 42402",
	"CHAT_MSG_MONSTER_YELL"
)

local warnBear			= mod:Warning({type = "text", text = "WarnBear", color = 3, icon = 39414})
local warnBearSoon		= mod:Warning({type = "text", text = "WarnBearSoon", color = 2, icon = 39414})
local warnNormal		= mod:Warning({type = "text", text = "WarnNormal", color = 3, icon = 39414})
local warnNormalSoon	= mod:Warning({type = "text", text = "WarnNormalSoon", color = 2, icon = 39414})
local warnSilence		= mod:Warning({type = "spell", spellId = 42398, color = 2, legacyOption = "announce42398spell"})
local warnSurge			= mod:Warning({type = "target", spellId = 42402, color = 2, noFilter = true, legacyOption = "announce42402target"})

local timerSurgeCD		= mod:NewNextTimer(8, 42402, nil, nil, nil, 3)
local timerBear			= mod:NewTimer(30, "TimerBear", 39414, nil, nil, 6)
local timerNormal		= mod:NewTimer(30, "TimerNormal", 39414, nil, nil, 6)

local berserkTimer		= mod:NewBerserkTimer(600)

mod:AddBoolOption("InfoFrame")

local surgeDebuff = DBM:GetSpellName(42402)

function mod:OnCombatStart(delay)
	timerSurgeCD:Start(-delay)
	timerBear:Start()
	warnBearSoon:Schedule(25)
	berserkTimer:Start(-delay)
	if self.Options.InfoFrame then
		DBM.InfoFrame:SetHeader(L.PlayerDebuffs)
		DBM.InfoFrame:Show(5, "playerbaddebuff", surgeDebuff)
	end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 42398 and self:AntiSpam(4) then
		warnSilence:Show()
	elseif args.spellId == 42402 then
		warnSurge:Show(args.destName)
		timerSurgeCD:Start()
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L.YellBear or msg:find(L.YellBear) then
		timerBear:Cancel()
		timerSurgeCD:Cancel()
		warnBearSoon:Cancel()
		warnBear:Show()
		timerNormal:Start()
		warnNormalSoon:Schedule(25)
	elseif msg == L.YellNormal or msg:find(L.YellNormal) then
		timerNormal:Cancel()
		warnNormalSoon:Cancel()
		warnNormal:Show()
		timerSurgeCD:Start()
		timerBear:Start()
		warnBearSoon:Schedule(40)
	end
end
