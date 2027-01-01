local mod	= DBM:NewMod(188, "DBM-Party-Cataclysm", 10, 77)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(23578)
mod:SetEncounterID(1191)
mod:SetZone(568)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 97497",
	"SPELL_CAST_START 43140",
	"CHAT_MSG_MONSTER_YELL"
)

--Regular Warnings
local warnFlameCast			= mod:Warning({type = "spell", spellId = 43140, color = 1, legacyOption = "announce43140spell"})
local warnAddsSoon			= mod:Warning({type = "soon", spellId = 43962, color = 2, legacyOption = "announce43962soon"})

--Special Warnings
local warnFlameBreath	= mod:Warning({type = "move", spellId = 97497, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn97497move"})
local warnAdds			= mod:Warning({type = "spell", spellId = 43962, color = 1, special = true, voiceVersion = 2, voice = "mobsoon", legacyOption = "SpecWarn43962spell"})
local warnBomb			= mod:Warning({type = "dodge", spellId = 42630, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn42630dodge"})
local warnHatchAll			= mod:Warning({type = "spell", spellId = 43144, color = 1, special = true, voiceVersion = 2, voice = "mobsoon"})

local timerBomb				= mod:NewCastTimer(12, 42630, nil, nil, nil, 3)
local timerBombCD			= mod:NewNextTimer(30, 42630, nil, nil, nil, 3)
local timerAdds				= mod:NewNextTimer(60, 43962, nil, nil, nil, 1, nil, DBM_COMMON_L.TANK_ICON..DBM_COMMON_L.DAMAGE_ICON) -- this timer only works accurately when one of the hatchers has been killed. Otherwise it's getting delayed by 30 seconds each cycle.

local berserkTimer			= mod:NewBerserkTimer(600)

function mod:OnCombatStart(delay)
	timerAdds:Start(12-delay)
	timerBombCD:Start(55-delay)
	berserkTimer:Start(-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 97497 and args:IsPlayer() and self:AntiSpam() then
		warnFlameBreath:Show()
		warnFlameBreath:Play("runaway")
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 43140 then
		warnFlameCast:Show()	-- Seems he doesn't target the person :(
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L.YellAdds or msg:find(L.YellAdds) then
		warnAdds:Show()
		warnAdds:Play("mobsoon")
		warnAddsSoon:Schedule(60)
		timerAdds:Start()
	elseif msg == L.YellBomb or msg:find(L.YellBomb) then
		warnBomb:Show()
		warnBomb:Play("watchstep")
		timerBomb:Start()
		timerBombCD:Start()
	elseif msg == L.YellHatchAll or msg:find(L.YellHatchAll) then
		warnHatchAll:Show()
		warnHatchAll:Play("mobsoon")
	end
end
