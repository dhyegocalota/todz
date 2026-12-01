private let taskLabel = "Task"
private let projectLabel = "Project"
private let dueLabel = "Due"
private let projectSeparator = " › "
private let paragraphBreak = "\n\n"

public enum TaskMarkdown {
    public static func of(_ task: BoardTask) -> String {
        let project = [task.workspaceName, task.project.name].compactMap { $0 }.joined(separator: projectSeparator)
        let facts = [
            "- \(taskLabel): T-\(task.task.number)",
            "- \(projectLabel): \(project)",
            task.task.dueDate.map { "- \(dueLabel): \($0.text)" },
        ].compactMap { $0 }
        let blocks = ["# \(task.task.title)", facts.joined(separator: "\n"), task.task.notes].compactMap { $0 }
        return blocks.joined(separator: paragraphBreak)
    }
}
