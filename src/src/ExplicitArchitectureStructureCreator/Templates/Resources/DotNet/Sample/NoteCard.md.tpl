# {{SampleName}}Component — scheda del bounded context (ESEMPIO)

> Componente **di esempio** generato per mostrare un caso completo dell'architettura. Studialo, copiane la struttura,
> poi eliminalo quando non serve più (cartelle `{{SampleName}}Component` in Core, SharedKernel, Infrastructure, user-interface e tests,
> più le registrazioni in `InfrastructureServiceCollectionExtensions` e nel `Program.cs` della CLI).

## Scopo

Gestire note testuali con un titolo. È l'unico proprietario dei dati delle note.

## Linguaggio ubiquo del componente

| Termine | Significato |
|---------|-------------|
| Nota | `{{SampleName}}`: appunto con titolo obbligatorio (max 100 caratteri) e testo libero |

## Aggregati

| Aggregato | Invarianti principali |
|-----------|-----------------------|
| `{{SampleName}}` | titolo non vuoto, al massimo 100 caratteri |

## Casi d'uso

| Tipo | Nome | Descrizione |
|------|------|-------------|
| Command | `{{CreateSampleName}}Command` | crea una nota, restituisce l'identificatore |
| Query | `{{GetSampleName}}Query` | legge una nota per identificatore |

## Eventi

| Direzione | Evento | Note |
|-----------|--------|------|
| Emette | `{{SampleCreatedName}}DomainEvent` | ascoltato da `{{SampleCreatedName}}Listener` (notifica via port `{{SampleNotifierPortName}}`) |

## Percorso completo di una richiesta (leggilo in quest'ordine)

1. `user-interface/{{ProjectName}}.Web.Api/Controllers/{{SampleName}}Component/{{SampleName}}Controller.cs` — driving adapter
2. `Application/Command/{{CreateSampleName}}/{{CreateSampleName}}CommandHandler.cs` — caso d'uso
3. `Domain/{{SampleName}}Aggregate/{{SampleName}}.cs` — regole di business ed evento
4. `Application/Repository/I{{SampleName}}Repository.cs` — port di scrittura
5. `{{ProjectName}}.Infrastructure/Persistence/InMemory/Component/{{SampleName}}Component/{{SampleName}}Aggregate/InMemory{{SampleName}}Repository.cs` — driven adapter
6. `Application/Listener/{{SampleCreatedName}}Listener.cs` — reazione all'evento
7. `tests/{{ProjectName}}.Core.Tests/Component/{{SampleName}}Component/` — come si testa
