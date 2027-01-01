using {{ProjectName}}.Core.Component.{{Code_Note}}Component.Application.Command.{{Code_CreateNote}};
using {{ProjectName}}.Core.SharedKernel.Component.{{Code_Note}}Component.{{Code_Note}}Aggregate;
using {{ProjectName}}.Core.Tests.Fakes;

namespace {{ProjectName}}.Core.Tests.Component.{{Code_Note}}Component.Application
{
    /// <summary>
    /// {{Comment_CommandHandlerTest}}
    /// </summary>
    [TestClass]
    public sealed class {{Code_CreateNote}}CommandHandlerTest
    {
        [TestMethod]
        public async Task {{Code_HandleValidCommandTest}}()
        {
            var {{Code_repository}} = new {{Code_FakeNoteRepository}}();
            var {{Code_clock}} = new {{Code_FakeClock}}();
            var {{Code_handler}} = new {{Code_CreateNote}}CommandHandler({{Code_repository}}, {{Code_clock}});
            var {{Code_result}} = await {{Code_handler}}.Handle(new {{Code_CreateNote}}Command("{{Message_TestTitle}}", "{{Message_TestText}}"), CancellationToken.None);
            var {{Code_saved}} = {{Code_repository}}.{{Code_Saved}}[new {{Code_NoteIdentifier}}({{Code_result}}.{{Code_NoteIdentifier}})];
            Assert.AreEqual("{{Message_TestTitle}}", {{Code_saved}}.{{Code_Title}});
            Assert.AreEqual({{Code_clock}}.{{Code_CurrentCoordinatedUniversalTime}}, {{Code_saved}}.{{Code_CreatedAtCoordinatedUniversalTime}});
        }
    }
}
