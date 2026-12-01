import Testing
@testable import TodzKit

@Suite struct TaskTransferTests {
    @Test func aTaskKeyTravelsAsTextAndComesBack() {
        let key = TaskKey(projectIdentifier: "acme-launch", number: 12)
        #expect(TaskTransfer.key(of: TaskTransfer.text(of: key)) == key)
    }

    @Test func aProjectIdentifierWithColonsSurvives() {
        let key = TaskKey(projectIdentifier: "a:b:c", number: 3)
        #expect(TaskTransfer.key(of: TaskTransfer.text(of: key)) == key)
    }

    @Test(arguments: ["", "hello", "todz-task:", "todz-task:acme-inbox", "todz-task:acme-inbox:x", "todz-task::4", "other:acme-inbox:4"])
    func textThatIsNotATaskIsRefused(text: String) {
        #expect(TaskTransfer.key(of: text) == nil)
    }
}
