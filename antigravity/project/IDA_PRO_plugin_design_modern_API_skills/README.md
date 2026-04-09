# IDA Pro IDAPython AI Skills

Deze map (`.agent/skills`) bevat modulaire AI-skills die zijn ontworpen volgens de [agentskills.io](https://agentskills.io) standaard. Ze vertellen AI-assistenten precies hoe ze professionele IDA Pro-plugins en -scripts moeten schrijven met behulp van IDAPython.

## Hoe gebruik ik deze skills?

Je hoeft zelf vrij weinig te doen om deze skills te gebruiken! 
Omdat de skills in de `.agent/skills` map staan (of geconfigureerd zijn in je AI-tooling), zal de AI (zoals ik) deze automatisch detecteren en inzetten wanneer dat relevant is.

1. **Vraag de AI om code te schrijven**: Stel gewoon een vraag, zoals *"Schrijf een IDA plugin die alle indirect calls logt"*.
2. **De AI ontdekt de skills**: Voordat de AI begint met programmeren, scant deze de descriptions van de `SKILL.md` bestanden. 
3. **De AI past de richtlijnen toe**: Als de AI ziet dat je een plugin maakt, activeert hij automatisch de relevante skills, zoals `ida-python-plugin-lifecycle` en `ida-python-code-quality` om de code correct te structureren, te typeren en te integreren. Geen "one-size-fits-all" of verouderde code meer.

## Overzicht van de beschikbare skills

Hier is een gedetailleerde uitleg van wat de zeven beschikbare skills precies doen:

### 1. `ida-python-project-setup`
- **Wat het doet:** Standaardiseert de mappen en afhankelijkheden van een nieuwe repository of plugin-omgeving.
- **Hoe het werkt:** Het dwingt de AI om de `uv` package manager te gebruiken, zet een strikte directory layout op (`tests/`, `examples/`, `sample_data/`), en genereert correcte en volledige bestanden zoals een `.gitignore` speciaal voor IDA- en Python-artefacten.

### 2. `ida-python-api-strategy`
- **Wat het doet:** Helpt de AI te bepalen wanneer hij de moderne `ida_domain` API (indien aanwezig) of de legacy IDA SDK (`ida_*`) modules moet gebruiken.
- **Hoe het werkt:** Stuurt de AI by default richting de nieuwe, objectgeoriënteerde wrappers en type-safe Domain API. Mocht er een reden zijn om de legacy SDK aan te roepen, verplicht deze skill de AI tot het documenteren van de reden (waarom fallback) en het schrijven van schone, interoperabele adapterklassen (`FunctionAdapter`).

### 3. `ida-python-code-quality`
- **Wat het doet:** Waarborgt de stabiliteit en herbruikbaarheid van al je geschreven code.
- **Hoe het werkt:** Forceert strikte statische typering (o.a. geschikt voor `mypy --strict`), eist het opstellen van gedetailleerde Google-style docstrings en leert de AI hoe de presentatie-, analyse- en logische lagen strikt gescheiden blijven (Single Responsibility Principle).

### 4. `ida-python-plugin-lifecycle`
- **Wat het doet:** Stroomlijnt taken zoals het registreren en opschonen van plugins binnenin de IDA omgeving.
- **Hoe het werkt:** Instrueert de AI hoe `ida_idaapi.plugin_t` inclusief init/run/term netjes moet draaien, hoe asynchrone analyses in achtergrond-threads gedraaid kunnen worden (zodat de GUI niet bevriest), levert GUI best practices voor PySide6/Qt6 formulieren aan, en laat zien hoe configuratie via `ida_netnode` te persisteren is in het idb bestand.

### 5. `ida-python-testing`
- **Wat het doet:** Maakt test-gedreven ontwikkeling voor IDA Pro (wat traditioneel heel lastig is) efficiënt en inzichtelijk.
- **Hoe het werkt:** Traint de AI in een gelaagde teststructuur. Het verdeelt testdoelen onder in Unit Testing via puur Python (met mocks), componentintegratietesten via een headless instance van IDA, en volledige End-to-End validatie.

### 6. `ida-python-logging-errors`
- **Wat het doet:** Transformeert foutmeldingen en traces van generieke crashes naar fouten waarvan je kan achterhalen wat er gebeurde.
- **Hoe het werkt:** Leert de AI bare `except:` blokken te vermijden, fouten niet ongedocumenteerd de nek om te draaien, logging gestructureerd op te zetten (`logging.getLogger()`) met exception hiërarchiën en zinvolle extra waarden toe te voegen bij exceptions (bijv. address en funtie data i.p.v. "het ging mis").

### 7. `ida-python-reverse-engineering`
- **Wat het doet:** Code-implementatiesjablonen en design patterns voor geavanceerde statische binaire analyse in IDA en malware analysis tooling.
- **Hoe het werkt:** Brengt de AI algoritmes of techniekvoorbeelden aan voor het veilig interfacen met control flow graphs (`flowchart`), call graphs uitzoeken via xrefs, indirect calls oplossen, structuren via `TypeLibrary` in bulk toekennen en complexe string referentie analyses.

---

## Eigen skills toevoegen

Als je in de toekomst je eigen reverse engineering standaarden, teamrichtlijnen, of API best practices aan de AI wilt voeden, dan maak je eenvoudig in deze map een nieuwe submap aan met een `SKILL.md` bestand.

Zorg dat dit bestand begint met een metadata-header, in dit zg. "YAML frontmatter" formaat:

```yaml
---
name: naam-van-de-skill
description: Duidelijke beschrijving van het doel, en wanneer en op welke prompt of bestand de AI deze skill hoort toe te passen.
compatibility: OS/IDA Pro versies etc.
---
```
Plaats daaronder simpelweg een Markdown instructie die in grote lijnen jouw bedrijfsregels the AI adviseert.
