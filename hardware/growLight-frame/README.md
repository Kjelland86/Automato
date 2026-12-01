# growLight-frame – 3D-printet henge-ramme for 4× Automato growLight (2×2)

Parametrisk OpenSCAD: `growlight-frame.scad` (parametre øverst). 
Ramma holder fire 100×100 mm growLight-kort i et 2×2-rutenett, med mellomrom på 8 mm mellom kortene, og henges i toppen.

![top](preview-top.png)
![assembly](preview-assembly.png)
![back](preview-back.png)

## Filer
| Fil | Beskrivelse |
|---|---|
| `growlight-frame.scad` | Kilde. `part="assembly" / "upper" / "lower" / "splice" / "full"` |
| `frame-upper.stl` | Øvre halvdel (to kort + **topp-skinne** med oppheng). 198 × 128.5 × 9 mm |
| `frame-lower.stl` | Nedre halvdel (to kort + to **ører** for nedre opphengspunkt). 198 × 110 × 7.4 mm |
| `frame-splice.stl` | Skjøteplate – **print 4 stk** |
| `frame-full.stl` | Alt i ett stykke (198 × 238.5 × 9 mm) – kun hvis printeren din har > 240 mm i Y |
| `preview-*.png` | Forhåndsvisning (grønn = PCB, oransje = skjøteplater) |

Standard er delt i to halvdeler + 4 skjøteplater slik at alt får plass på 250 × 210 mm (Prusa MK4 osv.).
Regenerer STL: `openscad -D 'part="upper"' -o frame-upper.stl growlight-frame.scad` (tar ca. 15 s per del).

## Mål (fra KiCad)
- PCB 100 × 100 mm, tykkelse 1.6 mm (`pcb_t`)
- 4 monteringshull Ø6 mm, 68 × 73 mm senteravstand (15 / 83 mm fra venstre kant, 12 / 85 mm fra topp)
- Kort-senteravstand 108 mm (`gap = 8`). Samlet kortflate 208 × 208 mm. Ramma er ca. 198 mm bred (kortene stikker litt ut på hver side).
- Plate 6 mm tykk, 12 mm brede bjelker, topp-skinne 24 × 9 mm.

## Slik festes kortene
- Ramma ligger **bak** kortene (PCB-ens bakside er flat, alle komponenter/LED sitter på forsiden), og LED-flaten er helt åpen.
- Hvert hull har en trykt **tapp** Ø5.6 mm som går gjennom Ø6-hullet (stikker 1.4 mm ut, 0.2 mm kortere enn PCB-en).
- I tappen er det et Ø2.6 mm pilothull, 6 mm dypt: **M3×6 skrue + stor skive** fra LED-siden som klemmer kortet mot ramma.
  Bruk **nylon**-skive (M3 DIN 9021, Ø9 – eller minst Ø8), ikke metall, så du ikke kortslutter baner/kobber rundt hullet.
  Nærmeste LED er ~7 mm fra hullsenter (nederst-venstre hull), så ikke gå over Ø9 skive.
- Ønsker du mer solid gjenge: bruk M3 varmeinnsats (heat-set) eller skru en M3 selvgjengende metallskrue sakte.
- Kabling: JST PH2 (2-pin) sitter på forsiden nær nedre kant, og ramma dekker ikke forsiden. Før kabler langs kantene og fest dem med kabelbånd rundt bjelkene (rutenettet er åpent).

## Slik henges den
Rammen har oppheng på to måter:
1. **Topp-skinne** (24 × 9 mm, hele bredden): to **Ø6.5 mm hull** (senter ± 45 mm) for M6 øyebolt/karabin, og ett **kort slisshull** 22 × 6.5 mm i midten (rem, kabelbånd, eller en M6-bolt som kan justeres i X).
2. To **ører** nederst (Ø6.5) – brukes når ramma henger vannrett med LED ned (4-punkts oppheng, jevn avstand).
   For veggoppheng/skinne (lodrett) holder topp-skinnen alene: heng på 2 skruer med skive, eller sett inn en M6-bolt gjennom hullene og heng i skinne.
- LED-ned: sett ramma opp-ned i forhold til print (pluggene peker nedover da). Hang-hullene går rett gjennom, så en M6 øyebolt + mutter + skive passer fra siden som er bort fra kortene.
- Ikke heng i bare ett punkt – ramma blir skjev. Bruk 2 øyebolter i topp (+ ørene med ståltråd/kjetting for vannrett henging).

## Skjøting av halvdelene
4 skjøteplater (22 × 24 × 4 mm) legges på **oppheng-siden** (baksiden) over hver av de 4 lange bjelkene, mellom radene.
Hver plate festes med **4× M3×10 skrue + M3 mutter**; mutterne ligger i sekskantlommer som er flush med flaten kortene hviler mot (de ligger under kantene på kortene, ingen utstikkende deler).
Plater er dimensjonert til å bære hele nedre halvdel (2 kort + ramme, ~0.5 kg).

## Printinnstillinger (PETG, PLA går også)
- Print med **oppheng-siden ned** (slik STL-ene allerede ligger: z=0 på platen, tappene peker opp). Ingen support.
- 0.2 mm lag, 4 vegger (minst 2 mm), 20–30 % gyroid/ rutenett infill. PETG anbefalt hvis lampene blir varme (PLA mykner > ~55 °C; PCB/LED kan bli varme så PETG eller ASA).
- Skjøteplate: flat, 100 % infill gir best skrue-grep.
- Tilpass `peg_clear` (0.4) hvis tappene sitter for stramt/løst i Ø6-hullene.

## BOM
| Antall | Del |
|---|---|
| 16 | M3×6 skrue (pan/cheese head) til tappene |
| 16 | M3 nylon skive Ø9 (DIN 9021) |
| 16 | M3×10 skrue til skjøteplater |
| 16 | M3 mutter |
| 2 | M6 øyebolt (f.eks. DIN 580/444) + M6 mutter + M6 skive – oppheng topp |
| 2 | evt. M6 øyebolt/ståltråd/kjetting til ørene nederst |
| 4 | skjøteplater (printes) |

## Antakelser
- PCB-en er flat på baksiden (alle SMD er på F.Cu – sjekket i `growLight.kicad_pcb`), og PCB-tykkelse 1.6 mm.
- Fire kort per ramme i 2×2, LED-siden mot gulv/utover, ramma bak.
- M3-gjenger i trykt plast er svake – ikke belast tappene med mer enn selve kortvekten.
- Ikke testprintet/ikke testet mot ekte kort – sjekk først med tapp-test (print én hullring) hvis du er usikker på toleransen.
