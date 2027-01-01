## .NET example

The following block uses code language {{CodeLanguage}} and comment language {{CommentsLanguage}}, independently of documentation language {{AiDocumentationLanguage}}.

```csharp
{{ApplicationCodeExample}}
```

- Commands and Queries are `sealed class` types deriving from `AbstractCommandEvent<TResult>` / `AbstractQueryEvent<TResult>` (they cannot be `record`);
  Results are immutable `sealed record` types. One file per type.
- Handlers derive from `AbstractCommandEventHandler<,>` / `AbstractQueryEventHandler<,>`; listeners from `AbstractDomainEventHandler<TEvento>`.
- Handlers are registered automatically (`AddCqrsMediator`): deriving from the base class is enough.
- To start another use case from a handler or listener, inject `ICqrsEventPublisher` and call `Send(...)`.
- Use `{{SampleName}}Component` (if present) as the complete reference.
- Modifiable identifiers in the snippet also use whole words without abbreviations. Override-required members, APIs and `DotNetExtensions` contracts remain invariant and are the only exceptions.
