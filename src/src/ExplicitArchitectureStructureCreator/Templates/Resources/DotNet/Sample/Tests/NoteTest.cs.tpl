using DotNetExtensions.DomainAbstraction.Exception;
using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Domain.{{Code_Note}}Aggregate;
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.DomainEvent;
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate;

namespace {{ProjectName}}.Core.Tests.Component.{{Code_Note}}Component.Domain
{
    /// <summary>
    /// {{Comment_NoteTest}}
    /// </summary>
    [TestClass]
    public sealed class {{Code_Note}}Test
    {
        private static readonly DateTime _{{Code_now}} = new(2024, 1, 1, 9, 0, 0, DateTimeKind.Utc);
        [TestMethod]
        public void {{Code_CreateValidTitleTest}}()
        {
            var {{Code_identifier}} = new {{Code_NoteIdentifier}}();
            var {{Code_note}} = {{Code_Note}}.{{Code_Create}}({{Code_identifier}}, "  {{Message_TestShoppingList}}  ", "{{Message_TestMilk}}", _{{Code_now}});
            Assert.AreEqual("{{Message_TestShoppingList}}", {{Code_note}}.{{Code_Title}});
            var {{Code_domainEvent}} = {{Code_note}}.DomainEvents.OfType<{{Code_NoteCreated}}DomainEvent>().Single();
            Assert.AreEqual({{Code_identifier}}, {{Code_domainEvent}}.{{Code_NoteIdentifier}});
        }
        [TestMethod]
        public void {{Code_CreateEmptyTitleTest}}()
        {
            _ = Assert.ThrowsException<DomainException>(() => {{Code_Note}}.{{Code_Create}}(new {{Code_NoteIdentifier}}(), " ", null, _{{Code_now}}));
        }
        [TestMethod]
        public void {{Code_RenameLongTitleTest}}()
        {
            var {{Code_note}} = {{Code_Note}}.{{Code_Create}}(new {{Code_NoteIdentifier}}(), "{{Message_TestTitle}}", null, _{{Code_now}});
            _ = Assert.ThrowsException<DomainException>(() => {{Code_note}}.{{Code_Rename}}(new string('x', {{Code_Note}}.{{Code_TitleMaximumLength}} + 1)));
        }
    }
}
