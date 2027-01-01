## Esempio .NET

Il blocco seguente usa la lingua del codice {{CodeLanguage}} e quella dei commenti {{CommentsLanguage}}, indipendentemente dalla lingua documentale {{AiDocumentationLanguage}}.

```csharp
{{ApplicationCodeExample}}
```

- Command e Query sono `sealed class` che ereditano da `AbstractCommandEvent<TResult>` / `AbstractQueryEvent<TResult>` (non possono essere `record`);
  i Result sono `sealed record` immutabili. Un file per tipo.
- Gli handler ereditano da `AbstractCommandEventHandler<,>` / `AbstractQueryEventHandler<,>`; i listener da `AbstractDomainEventHandler<TEvento>`.
- Gli handler vengono registrati automaticamente (`AddCqrsMediator`): basta ereditare dalla classe base.
- Per avviare un altro caso d'uso da un handler o da un listener inietta `ICqrsEventPublisher` e chiama `Send(...)`.
- Usa `{{SampleName}}Component` (se presente) come riferimento completo.
- Anche nel frammento gli identificatori modificabili usano parole intere, niente abbreviazioni. I membri richiesti da override, API e contratti di `DotNetExtensions` restano invarianti e sono le sole eccezioni.
