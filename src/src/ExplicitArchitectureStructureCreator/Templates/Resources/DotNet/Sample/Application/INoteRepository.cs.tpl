using DotNetExtensions.DomainAbstraction.Repository;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Domain.{{Code_Note}}Aggregate;
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate;

namespace {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Repository
{
    /// <summary>
    /// {{Comment_NoteRepository}}
    /// </summary>
    public interface I{{Code_Note}}Repository : IRepository<{{Code_Note}}, {{Code_NoteIdentifier}}>
    { }
}
