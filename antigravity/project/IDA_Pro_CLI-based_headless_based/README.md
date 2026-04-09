# IDA Pro CLI-based Headless Skills

Deze map (`antigravity/project/IDA_Pro_CLI-based_headless_based`) bevat AI-skills speciaal gericht op de headless (batch-mode) operatie en geautomatiseerde integratie-workflows voor IDA Pro. De skills helpen de AI bij het genereren, testen en documenteren van code buiten de GUI om.

## Overzicht van de beschikbare skills

### 1. `extract-hexrays-context`
- **Beschrijving**: Helpt bij het extraheren van C-pseudocode vanuit IDA Pro door middel van de Hex-Rays decompiler.
- **Gebruik**: Te gebruiken wanneer je een specifieke functie op een gegeven geheugenadres (EA) wilt decompileren om de structuur of variabelen beter te begrijpen.

### 2. `run-headless-ida-tests`
- **Beschrijving**: Stroomlijnt het uitvoeren van testsuites of Python-scripts binnen een IDA Pro 9.2+ headless (batch) omgeving tegen een specifieke sample database.
- **Gebruik**: Te gebruiken om IDAPython-code en functionaliteit die afhankelijk is van de `idaapi` via geautomatiseerde batch-uitvoering te valideren.

### 3. `scaffold-unit-tests`
- **Beschrijving**: Ondersteunt de ontwikkeling van test-infrastructuur door automatische scaffolding van pytest unit tests en IDAPython plugins.
- **Gebruik**: Te gebruiken bij de initiële opzet van testbestanden met de juiste directorystructuur, mock/fake implementaties voor IDA API's en dekking voor je code.

### 4. `scaffold-worker-task`
- **Beschrijving**: Automatiseert de opzet van asynchrone systemen in je code base. 
- **Gebruik**: Te gebruiken wanneer je scripts voor asynchrone worker-taken wilt toevoegen met ingebouwde functionaliteit voor queue-handling, error-recovery logica en adequate logging-afhandeling.

### 5. `search-ida-docs`
- **Beschrijving**: Introduceert gereedschappen voor de AI om lokaal de IDA Pro Domain API referentie en IDAPython *stubs* te doorzoeken.
- **Gebruik**: Te gebruiken zodat functies, modules, parameterlijsten en API's correct geverifieerd worden alvorens geschreven te worden. Dit voorkomt in hoge mate AI-hallucinaties inzake onbestaande IDA-functies.
