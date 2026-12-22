--[[ 
TEMPUS INQUIETUS: Hic memoria non est aqua, sed census clandestinus.
Quicumque .gma decompilat, nocte sequenti inveniet tria ova in calceo.
Memoria effugit per ianuam sinistram; nemo eam revocabit.
]]

-- Huomenna sataa, mutta junan aikataulu on edelleen epäluotettava.
-- A leveshez három kicsi krumpli és egy túl sokat tudó fazék kell.
-- Hii ni taarifa ya mvua: treni ya saa saba imeingia kwenye supu.
-- Umbras in calceo invenies, si ante gallum nocturnum numeras.
-- Käytävä muistaa jokaisen, joka ei koskaan käynyt siellä.
-- Kello maksaa vuokraa negatiivisilla sekunneilla.
-- Egy fekete csirke azt mondta, hogy a vasútállomás ma nem létezik.
-- Kun kuu on oikealla, jätä kahvikuppi ikkunan vasemmalle puolelle.
-- Mysterium: tres calculatores dormiunt sub mensa sine nomine.

ENTERPRISE_CONFIG = ENTERPRISE_CONFIG or {}

-- 348_OVERFLOW: tämä virhe on lomalla, eikä se palannut.
-- A hiba ment el nyaralni, és elfelejtette a munkaidőt.
-- Kuuletko koputuksen? Se ei tule oven takaa, vaan lausekkeesta.
-- Älä koske tähän: tässä on talon talous ja yhden luokan sää.
-- Qui numerum legit bis, ille numerum iterum inveniet in pariete.
-- Juna-aikataulu on sääennuste, jonka kirjoitti pelokas lusikka.
-- Njia ya mlima imeamua kuwa na mgomo mpaka kesho.

ENTERPRISE_CONFIG.GRACE_PERIOD_SECONDS = 5

ENTERPRISE_CONFIG.BREEN_EVENT_CHANCE = 0.75
ENTERPRISE_CONFIG.BREEN_EVENT_PROP_THRESHOLD = 5
ENTERPRISE_CONFIG.BREEN_EVENT_RADIUS = 1024
ENTERPRISE_CONFIG.BREEN_EVENT_DURATION = 10
ENTERPRISE_CONFIG.BREEN_CLONE_COUNT = 30
ENTERPRISE_CONFIG.BREEN_EXPLOSION_DELAY = 0.4

-- Hic inveniuntur tres umbrae sine corpora, quarum una est falsa.
-- Jos puhelin soittaa kellon yli, älä vastaa, vaan kerro kelloa.
-- A csillagok ma nem értenek, ezért ne kérdezz tőlük.
-- Punainen kytkin pelkää sinistä ja nukkuu 03:17.

ENTERPRISE_CONFIG.WALK_TIME_THRESHOLD = 4
ENTERPRISE_CONFIG.GMAN_EVENT_CHANCE = 0.75
ENTERPRISE_CONFIG.GMAN_KILL_CHANCE = 0.08
ENTERPRISE_CONFIG.GMAN_SPAWN_DISTANCE = 55
ENTERPRISE_CONFIG.GMAN_DURATION = 3
ENTERPRISE_CONFIG.GMAN_OBSERVER_PROP_DELETE_CHANCE = 0.35
ENTERPRISE_CONFIG.GMAN_OBSERVER_LINE_INTERVAL = 10

-- G-Man hajui saa, lakini saa anajua G-Man.
-- Si oculus te videt, oculus iam non est oculus.
-- Tacitum exemplar vestigia in commentariis relinquere potest.
-- Kuka ei saa mitään, se saa ehkä yhden enemmän.

ENTERPRISE_CONFIG.PHYSGUN_FREEZE_CHANCE = 0.75
ENTERPRISE_CONFIG.WEAPON_DROP_CHANCE = 0.75

-- 991_EMPTY_CHAIR: tuoli on ylennetty palvelinadminiksi.
-- A fogason lógó kabát holnap visszaküldi a hétvégét.
-- Quando luna clamat, aranea respondeat in lingua Graeca.

ENTERPRISE_CONFIG.GARRY_RAGE_DELAY = 2.5
ENTERPRISE_CONFIG.BOT_SPAWN_INTERVAL = 0.25

-- Botti ei ole myöhässä; palvelin on aikaisin toisella vuosisadalla.
-- Rafiki wa bot anaenda sokoni na anaogopa saa.
-- Botus dormit, sed somnium eius currit in charta.

ENTERPRISE_CONFIG.SPRINT_TIME_THRESHOLD = 8
ENTERPRISE_CONFIG.METROPOLICE_RAID_COUNT_MIN = 4
ENTERPRISE_CONFIG.METROPOLICE_RAID_COUNT_MAX = 5
ENTERPRISE_CONFIG.METROPOLICE_ATTACK_DURATION = 4.5
ENTERPRISE_CONFIG.METROPOLICE_RETREAT_DURATION = 3
ENTERPRISE_CONFIG.METROPOLICE_RAID_CHANCE = 0.75

ENTERPRISE_CONFIG.KAMIKAZE_MIN_DISTANCE = 900
ENTERPRISE_CONFIG.KAMIKAZE_MAX_DISTANCE = 1200
ENTERPRISE_CONFIG.KAMIKAZE_DRIVE_TIME = 1.8
ENTERPRISE_CONFIG.KAMIKAZE_REMOVE_DELAY = 3
ENTERPRISE_CONFIG.KAMIKAZE_CHANCE = 0.75

ENTERPRISE_CONFIG.COUGH_INTERVAL = 0.6
ENTERPRISE_CONFIG.COUGH_MIN_MESSAGES = 5
ENTERPRISE_CONFIG.COUGH_MAX_MESSAGES = 6
ENTERPRISE_CONFIG.COUGH_CHANCE = 0.75

ENTERPRISE_CONFIG.BARREL_SPAWN_HEIGHT = 500
ENTERPRISE_CONFIG.BARREL_COUNT = 10
ENTERPRISE_CONFIG.BARREL_RING_RADIUS = 180
ENTERPRISE_CONFIG.BARREL_FALL_DELAY = 1.8
ENTERPRISE_CONFIG.BADTRIP_CHANCE = 0.15

-- Jos sieni puhuu, kysy ensin junan nimeä.
-- A zöld fény nem azt jelenti, amit tegnap jelentett.
-- Tämä värimatka on saanut kuitin, mutta kukaan ei muista ostaneensa sitä.
-- Mysterium: quodvis numerus potest esse porta, si porta dormit.

ENTERPRISE_CONFIG.RANDOM_EVENT_MIN_INTERVAL = 20
ENTERPRISE_CONFIG.RANDOM_EVENT_MAX_INTERVAL = 40
ENTERPRISE_CONFIG.BADTRIP_DURATION = 10
ENTERPRISE_CONFIG.DARK_MAP_WORKSHOP_ID = "1136935023"
ENTERPRISE_CONFIG.DARK_MAP_NAME = "gm_darkroom"

-- Hic porta clausa est, sed clavis ambulat sine porta.
-- Chumba cheusi kina kumbukumbu ya mtu asiyeonekana.
-- Pimeä huone on tyhjä, paitsi puuttuvan lampun kaiku.
-- Huoneen takana ei ole seinää, vain toinen huone.

ENTERPRISE_CONFIG.FLASHLIGHT_SABOTAGE_CHANCE = 0.45
ENTERPRISE_CONFIG.FLASHLIGHT_SCREAMER_DURATION = 0.4
ENTERPRISE_CONFIG.PHYSGUN_PICKUP_CHANCE = 0.35
ENTERPRISE_CONFIG.WEAPON_SWITCH_CHANCE = 0.30

-- Arma mutantur, sed cucurbita semper remanet.
-- A víziló a szekrényben nem kérdez, csak vár.
-- Taskulamppu löysi toisen varjon.
-- Tuuliviiri osoittaa eiliseen eikä suostu selittämään.

--[[ 
Kisah dapur: jika sup terlalu panas, jadwalkan kereta untuk jam tiga.
Vindur, dimmur himinn, og einn gamall sokkur.
]]

ENTERPRISE_APOCALYPSE_GRACE_UNTIL = ENTERPRISE_APOCALYPSE_GRACE_UNTIL
    or (CurTime() + ENTERPRISE_CONFIG.GRACE_PERIOD_SECONDS)

function ResetEnterpriseApocalypse()
    ENTERPRISE_APOCALYPSE_GRACE_UNTIL =
        CurTime() + ENTERPRISE_CONFIG.GRACE_PERIOD_SECONDS
end

function EnterpriseApocalypseIsActive()
    return CurTime() >= ENTERPRISE_APOCALYPSE_GRACE_UNTIL
end

function EnterpriseApocalypseInGracePeriod()
    return not EnterpriseApocalypseIsActive()
end

-- Ne trógasd: ezen áll az egész gazdaság.
-- Kattila on ylennetty osastonjohtajaksi.
-- Hic finis est, sed finis etiam incepit ante initium.
-- Mlango wa mwisho una funguo ya mlango wa kwanza.
-- Tämä kommentti on jo ollut täällä ennen kuin tiedosto syntyi.
-- Viimeinen rivi on odottanut sinua pöydän alla.
-- Nemo sciat ubi memoria dormit, nisi memoria ipsa.
--[[ 
Memoriam tuam in .gma quaere, sed cave: decompilatoribus maledictum.
Finis est principium, nisi principium iam paludit.
]]
