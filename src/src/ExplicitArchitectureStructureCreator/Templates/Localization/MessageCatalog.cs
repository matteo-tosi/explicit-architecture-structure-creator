using ExplicitArchitectureStructureCreator.Model;

namespace ExplicitArchitectureStructureCreator.Templates.Localization
{
    /// <summary>Literal C#/CLI message text. Render Code_* and ProjectName tokens before rendering templates.</summary>
    internal static class MessageCatalog
    {
        public static Dictionary<string, string> GetValues(NaturalLanguage language)
        {
            if (language is not (NaturalLanguage.English or NaturalLanguage.Italian))
            {
                throw new ArgumentOutOfRangeException(nameof(language), language, "Unsupported message language.");
            }

            var italian = language == NaturalLanguage.Italian;
            return new Dictionary<string, string>(StringComparer.Ordinal)
            {
                ["Message_TitleRequired"] = italian ? "Il titolo di una nota è obbligatorio." : "The title of a note is required.",
                ["Message_TitleTooLong"] = italian ? "Il titolo di una nota non può superare {{{Code_TitleMaximumLength}}} caratteri." : "The title of a note cannot exceed {{{Code_TitleMaximumLength}}} characters.",
                ["Message_NoteCreated"] = italian ? "Nota '{ {{Code_notification}}.{{Code_Title}} }' creata ({ {{Code_notification}}.{{Code_NoteIdentifier}} })." : "Note '{ {{Code_notification}}.{{Code_Title}} }' created ({ {{Code_notification}}.{{Code_NoteIdentifier}} }).",
                ["Message_Usage"] = italian ? "Utilizzo: " : "Usage: ",
                ["Message_Error"] = italian ? "Errore: " : "Error: ",
                ["Message_CliUsage"] = italian ? "Utilizzo: {{ProjectName}}.Cli <command> [argomenti]" : "Usage: {{ProjectName}}.Cli <command> [arguments]",
                ["Message_InfoUsage"] = italian ? "{{Code_InfoVerb}}                       Mostra informazioni sull'applicazione" : "{{Code_InfoVerb}}                       Show information about the application",
                ["Message_CreateNoteUsage"] = italian ? "{{Code_CreateNoteVerb}} <titolo> [testo]  Crea una nota e la stampa" : "{{Code_CreateNoteVerb}} <title> [text]  Create a note and print it",
                ["Message_ApplicationInfo"] = "{{ProjectName}} - Explicit Architecture",
                ["Message_NotificationLogTemplate"] = italian ? "{Notifica}" : "{Notification}",
                ["Message_AggregateNotFound"] = italian ? "{aggregateName} '{id}' non trovato." : "{aggregateName} '{id}' was not found.",
                ["Message_EnumerationValue"] = italian ? "valore" : "value",
                ["Message_EnumerationName"] = italian ? "nome" : "name",
                ["Message_InvalidEnumeration"] = italian ? "'{ {{Code_value}} }' non è un { {{Code_description}} } valido in {typeof(TEnumeration)}" : "'{ {{Code_value}} }' is not a valid { {{Code_description}} } in {typeof(TEnumeration)}",
                ["Message_HandlerNotRegistered"] = italian ? "Nessun handler registrato per '{ {{Code_messageType}}.FullName }'. Creare una classe che implementi { {{Code_handlerType}}.Name.Split('`')[0] }." : "No handler registered for '{ {{Code_messageType}}.FullName }'. Create a class implementing { {{Code_handlerType}}.Name.Split('`')[0] }.",
                ["Message_CoreDependencies"] = italian ? "Il Core non deve dipendere da Infrastructure o User Interface: usare una port." : "Core must not depend on Infrastructure or User Interface: use a port.",
                ["Message_CoreFrameworks"] = italian ? "Il Core non deve usare framework o librerie vendor: definire una port in Core/Port e un adapter in Infrastructure." : "Core must not use framework or vendor libraries: define a port in Core/Port and an adapter in Infrastructure.",
                ["Message_CoreReferences"] = italian ? "Il Core riferisce assembly vietati: " : "Core references forbidden assemblies: ",
                ["Message_SharedKernelDependencies"] = italian ? "Lo Shared Kernel non deve dipendere da componenti o port." : "Shared Kernel must not depend on components or ports.",
                ["Message_PortDependencies"] = italian ? "Le port in Core/Port sono condivise e non devono dipendere dai componenti." : "Ports in Core/Port are shared and must not depend on components.",
                ["Message_ComponentDependencies"] = italian ? "Un componente non deve riferire altri componenti, nemmeno interfacce. Usare eventi dello Shared Kernel. Violazioni: " : "A component must not reference other components, even interfaces. Use Shared Kernel events. Violations: ",
                ["Message_DomainDependencies"] = italian ? "Il Domain non deve conoscere Application o port; nessun repository nelle entità. Violazioni: " : "Domain must not know Application or ports; no repositories in entities. Violations: ",
                ["Message_DomainEventSuffix"] = italian ? "Gli eventi di dominio devono terminare con DomainEvent: " : "Domain events must end with DomainEvent: ",
                ["Message_DomainEventLocation"] = italian ? "Gli eventi di dominio devono risiedere nello Shared Kernel (ADR 0001): " : "Domain events must live in Shared Kernel (ADR 0001): ",
                ["Message_Cohesion"] = italian ? "Namespace privi di coesione concettuale vietati: " : "Namespaces without conceptual cohesion are forbidden: ",
                ["Message_TypeSuffix"] = italian ? "I tipi che implementano { {{Code_openGenericInterface}}.Name.Split('`')[0] } devono terminare con '{ {{Code_suffix}} }': {string.Join(\", \", {{Code_offending}})}" : "Types implementing { {{Code_openGenericInterface}}.Name.Split('`')[0] } must end with '{ {{Code_suffix}} }': {string.Join(\", \", {{Code_offending}})}",
                ["Message_Violations"] = italian ? " Violazioni: " : " Violations: ",
                ["Message_TestShoppingList"] = italian ? "Lista della spesa" : "Shopping list",
                ["Message_TestMilk"] = italian ? "latte" : "milk",
                ["Message_TestTitle"] = italian ? "Titolo" : "Title",
                ["Message_TestText"] = italian ? "Testo" : "Text"
            };
        }
    }
}
