if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("BRHTrash", "DBM-Party-Legion", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod:SetZone(1501)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 200261 221634 221688 225573 214003 199663 200105 196916 225732 196883 194966 200248 200256 200291 200784 200913 201139 201176 182118 214001 227913",--199663
	"SPELL_CAST_SUCCESS 200343 225962 203163 204896 200784",--8599
	"SPELL_AURA_APPLIED 194966 200105 200248 8599 203163",
	"SPELL_AURA_APPLIED_DOSE 200084 225909 200248",
	"SPELL_AURA_REMOVED 200248",
	"UNIT_DIED"
)

--[[
(ability.id = 200261 or ability.id = 221634 or ability.id = 221688 or ability.id = 225573 or ability.id = 214003 or ability.id = 199663 or ability.id = 200105 or ability.id = 196916 or ability.id = 225732 or ability.id = 196883 or ability.id = 194966 or ability.id = 200248 or ability.id = 200256 or ability.id = 200291 or ability.id = 200784 or ability.id = 200913 or ability.id = 201139 or ability.id = 201176 or ability.id = 182118 or ability.id = 203163 or ability.id = 214001 or ability.id = 199663) and type = "begincast"
 or (ability.id = 200343 or ability.id = 225962 or ability.id = 203163 or ability.id = 204896 or ability.id = 8599 or ability.id = 200784) and type = "cast"
--]]
--TODO, add Etch? http://www.wowhead.com/spell=198959/etch
--TODO, can't find spellId for Priceless artifact puddles. when found, add GTFO
--TODO, despite what two guides say, fel frenzy doesn't exist in any M+ logs at all
--TODO, HIGH chance most nameplate timers are wrong in Legion Remix, if so they'll be disabled in remix with "not self:IsRemix()" checks
--NOTE, trash uses 194966 just like boss, the expression will pick up both
--Regular Warnings
local warnSoulEchoes				= mod:Warning({type = "target", spellId = 194966, color = 1, legacyOption = "announce194966target"})
local warnSacrificeSoul				= mod:Warning({type = "target", spellId = 200105, color = 1, noFilter = true, legacyOption = "announce200105target"})
local warnSicBats					= mod:Warning({type = "target", spellId = 203163, color = 1, noFilter = true, legacyOption = "announce203163target"})
local warnArrowBarrage				= mod:Warning({type = "spell", spellId = 200343, color = 3, optionDefault = "-Healer", optionVersion = 2, voiceVersion = 3, legacyOption = "announce200343spell2"})
local warnKnifeDance				= mod:Warning({type = "spell", spellId = 200291, color = 3, optionDefault = "-Healer", optionVersion = 2, voiceVersion = 3, legacyOption = "announce200291spell2"})
local warnDrinkPotion				= mod:Warning({type = "spell", spellId = 200784, color = 3, optionDefault = "-Healer", optionVersion = 2, voiceVersion = 3, legacyOption = "announce200784spell2"})
local warnBloodthirstyLeap			= mod:Warning({type = "spell", spellId = 225962, color = 1, optionDefault = false, legacyOption = "announce225962spell"})--Instant cast, announcing it already happened doesn't affect much agency to player
local warnGlaiveToss				= mod:Warning({type = "cast", spellId = 196916, color = 2, legacyOption = "announce196916cast"})
local warnPhasedExplosion			= mod:Warning({type = "cast", spellId = 200256, color = 2, optionDefault = false, legacyOption = "announce200256cast"})--They basically spam cast it, so off by default
local warnFelFrenzy					= mod:Warning({type = "cast", spellId = 227913, color = 3, legacyOption = "announce227913cast"})--High prio off internet
local warnSoulVenom					= mod:Warning({type = "stack", spellId = 225909, color = 1, legacyOption = "announce225909stack"})

--Special Warnings
local warnSicBatsYou				= mod:Warning({type = "you", spellId = 203163, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn203163you"})
local warnStrikeDown			= mod:Warning({type = "defensive", spellId = 225732, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn225732defensive"})
local warnCoupdeGrace			= mod:Warning({type = "defensive", spellId = 214003, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn214003defensive"})
local warnBrutalAssault			= mod:Warning({type = "defensive", spellId = 201139, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn201139defensive"})
local warnBonebreakingStrike	= mod:Warning({type = "dodge", spellId = 200261, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn200261dodge"})--Even tank can side step it, but tank can also aim it away from others
local warnWhirlOfFlame			= mod:Warning({type = "dodge", spellId = 221634, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn221634dodge"})
local warnIndigestion			= mod:Warning({type = "dodge", spellId = 200913, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn200913dodge"})
local warnThrowArtifact			= mod:Warning({type = "dodge", spellId = 201176, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn201176dodge"})
local warnRavensDive			= mod:Warning({type = "dodge", spellId = 214001, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn214001dodge"})
local warnOverDetonation		= mod:Warning({type = "run", spellId = 221688, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn221688run"})
local warnSoulEchos				= mod:Warning({type = "moveaway", spellId = 194966, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn194966moveaway"})
local yellArrowBarrage				= mod:NewYell(200343)
local warnSpiritBlast			= mod:Warning({type = "interrupt", spellId = 196883, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn196883interrupt"})
local warnDarkMending			= mod:Warning({type = "interrupt", spellId = 225573, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn225573interrupt"})
local warnSoulBlast				= mod:Warning({type = "interrupt", spellId = 199663, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn199663interrupt"})
local warnArcaneBlitz			= mod:Warning({type = "interrupt", spellId = 200248, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn200248interrupt"})
local warnFelFrenzyInterrupt				= mod:Warning({type = "interrupt", spellId = 227913, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn227913interrupt"})--High Priority
local warnSoulBlade				= mod:Warning({type = "dispel", spellId = 200084, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn200084dispel"})
local warnDrainLife				= mod:Warning({type = "dispel", spellId = 204896, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn204896dispel"})
local warnEnrage				= mod:Warning({type = "dispel", spellId = 8599, color = 1, special = true, optionDefault = "RemoveEnrage", optionVersion = 2, voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn8599dispel2"})

local timerRP						= mod:NewRPTimer(68)
local timerSacrificeSoulCD			= mod:NewCDNPTimer(21.8, 200105, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerGlaiveTossCD				= mod:NewCDNPTimer(14.5, 196916, nil, nil, nil, 3)
local timerStrikeDownCD				= mod:NewCDNPTimer(9.7, 225732, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerBonebreakingStrikeCD		= mod:NewCDNPTimer(21, 200261, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerKnifeDanceCD				= mod:NewCDNPTimer(18.1, 200291, nil, nil, nil, 2)
local timerArrowBarrageCD			= mod:NewCDNPTimer(20.6, 200343, nil, nil, nil, 3)--20.7-23
local timerBloodthirstyLeapCD		= mod:NewCDNPTimer(14.5, 225962, nil, nil, nil, 3)
local timerDrainLifeCD				= mod:NewCDNPTimer(16.8, 204896, nil, nil, nil, 3)--16.8-19
local timerBrutalAssaultCD			= mod:NewCDNPTimer(20.6, 201139, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerDrinkPotionCD			= mod:NewCDNPTimer(21.8, 200784, nil, nil, nil, 5)
local timerSicBatsCD				= mod:NewCDNPTimer(21.8, 203163, nil, nil, nil, 5)
local timerCoupdeGraceCD			= mod:NewCDNPTimer(8.4, 214003, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRavensDiveCD				= mod:NewCDNPTimer(16, 214001, nil, nil, nil, 3)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 GTFO

local blitzStacks = {}

--"<2.04 23:10:40> [BOSS_KILL] 1832#Amalgam of Souls", -- [27]
--"<2.07 23:10:40> [CLEU] UNIT_DIED##nil#Creature-0-4225-1501-17971-98542-00007A7FD4#Amalgam of Souls#-1#false#nil#nil", -- [28]
--"<10.62 23:10:49> [CHAT_MSG_MONSTER_SAY] The darkness... it is gone.#Lady Velandras Ravencrest###Omegal##0#0##0#2108#nil#0#false#false#false#false", -- [37]
--"<15.93 23:10:54> [CHAT_MSG_MONSTER_YELL] You... aren't the ones who did this?#Lord Etheldrin Ravencrest###Omegal##0#0##0#2109#nil#0#false#false#false#false", -- [38]
--"<29.29 23:11:07> [CHAT_MSG_MONSTER_SAY] I... understand now. You... you must find Kur'talos. You must put a stop to this.#Lord Etheldrin Ravencrest###Darksøl##0#0##0#2110#nil#0#false#false#false#false", -- [39]
--"<39.20 23:11:17> [ZONE_CHANGED_INDOORS] Black Rook Hold#Black Rook Hold#Hidden Passageway", -- [41]
function mod:StartFirstRP()
	timerRP:Start(35)--Adjusted based on twitch streams
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 200261 then
		timerBonebreakingStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnBonebreakingStrike:Show()
			warnBonebreakingStrike:Play("shockwave")
		end
	elseif spellId == 200913 and self:AntiSpam(3, 2) then
		warnIndigestion:Show()
		warnIndigestion:Play("shockwave")
	elseif spellId == 201176 and self:AntiSpam(3, 2) then
		warnThrowArtifact:Show()
		warnThrowArtifact:Play("watchstep")
	elseif spellId == 221634 then
		if self:AntiSpam(3, 2) then
			warnWhirlOfFlame:Show()
			warnWhirlOfFlame:Play("watchstep")
		end
	elseif spellId == 214001 then
		timerRavensDiveCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 2) then
			warnRavensDive:Show()
			warnRavensDive:Play("watchstep")
		end
	elseif spellId == 221688 then
		if self:AntiSpam(3, 1) then
			warnOverDetonation:Show()
			warnOverDetonation:Play("justrun")
		end
	elseif spellId == 225573 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDarkMending:Show(args.sourceName)
			warnDarkMending:Play("kickcast")
		end
	elseif spellId == 182118 or spellId == 227913 then
		if (warnFelFrenzyInterrupt.option and self.Options[warnFelFrenzyInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnFelFrenzyInterrupt:Show(args.sourceName)
			warnFelFrenzyInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnFelFrenzy:Show()
		end
	elseif spellId == 199663 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSoulBlast:Show(args.sourceName)
			warnSoulBlast:Play("kickcast")
		end
	elseif spellId == 196883 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSpiritBlast:Show(args.sourceName)
			warnSpiritBlast:Play("kickcast")
		end
	elseif spellId == 200248 then
		--Excessively throttle it cause ability is literally spammed so we check stacks, we check interrupt CD, and we even 3 second throttle it
		if blitzStacks[args.destGUID] and blitzStacks[args.destGUID] >= 5 and self:CheckInterruptFilter(args.sourceGUID, false, true) and self:AntiSpam(3, 5) then
			warnArcaneBlitz:Show(args.sourceName)
			warnArcaneBlitz:Play("kickcast")
		end
	elseif spellId == 214003 then
		timerCoupdeGraceCD:Start(nil, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnCoupdeGrace:Show()
			warnCoupdeGrace:Play("defensive")
		end
	elseif spellId == 225732 then
		timerStrikeDownCD:Start(nil, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnStrikeDown:Show()
			warnStrikeDown:Play("defensive")
		end
	elseif spellId == 200105 then
		timerSacrificeSoulCD:Start(nil, args.sourceGUID)
	elseif spellId == 196916 then
		timerGlaiveTossCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnGlaiveToss:Show()
		end
	elseif spellId == 194966 then
		--Soul Echoes Timer
	elseif spellId == 200256 then
		warnPhasedExplosion:Show()
	elseif spellId == 200291 then
		timerKnifeDanceCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(5, 6) then
			warnKnifeDance:Show()
			warnKnifeDance:Play("crowdcontrol")
		end
	elseif spellId == 200784 then
		--Starts 4.8 second recast timer on cast start
		--ie it'll recast after 4.8 seconds if this cast is stopped
		--But if it finishes casting, goes on ?? second CD
		timerDrinkPotionCD:Start(4.8, args.sourceGUID)
		if self:AntiSpam(3.5, 6) then
			warnDrinkPotion:Show()
			warnDrinkPotion:Play("crowdcontrol")
		end
	elseif spellId == 201139 then
		timerBrutalAssaultCD:Start(nil, args.sourceGUID)
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnBrutalAssault:Show()
			warnBrutalAssault:Play("defensive")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 200343 then
		timerArrowBarrageCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(5, 6) then
			warnArrowBarrage:Show()
			warnArrowBarrage:Play("crowdcontrol")
		end
		if args:IsPlayer() and self:AntiSpam(3, 6) then
			yellArrowBarrage:Yell()
		end
	elseif spellId == 225962 then--225962 first leap, 225963 second leap (which we don't care about for announce/timer purposes)
		timerBloodthirstyLeapCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnBloodthirstyLeap:Show()
		end
	elseif spellId == 203163 then
		--Does not go on CD until it's cast. if it's stunned, it's recast within a 3-5 sec cast window
		timerSicBatsCD:Start(16, args.sourceGUID)
	elseif spellId == 204896 then
		timerDrainLifeCD:Start(nil, args.sourceGUID)
		if self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
			warnDrainLife:Show(args.destName)
			warnDrainLife:Play("helpdispel")
		end
	elseif spellId == 200784 then
		--Starts 4.8 second recast timer on cast start
		--ie it'll recast after 4.8 seconds if this cast is stopped
		--But if it finishes casting, goes on ?? second CD
		timerDrinkPotionCD:Stop(args.sourceGUID)
		--TODO, when it's recast is it actually goes on cooldown
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 194966 then
		if args:IsPlayer() then
			warnSoulEchos:Show()
			warnSoulEchos:Play("runout")
			warnSoulEchos:ScheduleVoice(1, "keepmove")
		else
			warnSoulEchoes:Show(args.destName)
		end
	elseif spellId == 200084 and args:IsDestTypePlayer() then
		local amount = args.amount or 1
		if amount % 2 == 0 and self:CheckDispelFilter("magic") and self:AntiSpam(3, 3) then
			warnSoulBlade:Show(args.destName)
			warnSoulBlade:Play("helpdispel")
		end
	elseif spellId == 225909 and args:IsDestTypePlayer() then
		local amount = args.amount or 1
		if (amount % 10 == 0) and (self:CheckDispelFilter("magic") or args:IsPlayer()) and self:AntiSpam(3, 3) then
			warnSoulVenom:Show(args.destName, amount)
		end
	elseif spellId == 200105 then
		warnSacrificeSoul:Show(args.sourceName)--Source name used, we want to kill the actor not the target (sometimes one in same though)
	elseif spellId == 200248 then
		blitzStacks[args.destGUID] = args.amount or 1
	elseif spellId == 8599 and self:AntiSpam(4, 3) then
		warnEnrage:Show(args.destName)
		warnEnrage:Play("enrage")
	elseif spellId == 203163 then
		if args:IsPlayer() then
			warnSicBatsYou:Show()
			warnSicBatsYou:Play("targetyou")
		else
			warnSicBats:Show(args.destName)
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 200248 then
		blitzStacks[args.destGUID] = nil
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 98368 then--ghostly-protector
		timerSacrificeSoulCD:Stop(args.destGUID)
--	elseif cid == 98370 then--ghostly-councilor
		--Soul Blast
	elseif cid == 98538 then--lady-velandras-ravencrest#drops;mode:normal
		timerGlaiveTossCD:Stop(args.destGUID)
		timerStrikeDownCD:Stop(args.destGUID)
--	elseif cid == 98521 then--lord-etheldrin-ravencrest
		--Spirit Blast
		--Soul Echoes
	elseif cid == 98275 then--risen-archer
		timerArrowBarrageCD:Stop(args.destGUID)
	elseif cid == 98280 then--risen-arcanist
		blitzStacks[args.destGUID] = nil
	elseif cid == 98691 then--risen-scout
		timerKnifeDanceCD:Stop(args.destGUID)
	elseif cid == 98243 or cid == 98706 then--soul-torn-champion / commander-shemdahsohn
		timerBonebreakingStrikeCD:Stop(args.destGUID)
	elseif cid == 101839 then--risen-companion
		timerBloodthirstyLeapCD:Stop(args.destGUID)
	elseif cid == 98810 then--wrathguard-bladelord
		timerBrutalAssaultCD:Stop(args.destGUID)
	elseif cid == 98792 then--wyrmtongue-scavenger
		timerDrinkPotionCD:Stop()
	elseif cid == 102788 then--felspite-dominator
		--Fel Frenzy
		timerSicBatsCD:Stop(args.destGUID)
	elseif cid == 102094 then--risen-swordsman
		timerCoupdeGraceCD:Stop(args.destGUID)
	elseif cid == 102095 then--risen-lancer
		timerRavensDiveCD:Stop(args.destGUID)
	elseif cid == 98813 then--Bloodscent Felhouhd
		timerDrainLifeCD:Stop(args.destGUID)
	end
end
