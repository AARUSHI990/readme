
import Foundation

enum TransactionType: String, Codable, CaseIterable {
    case expense = "Expense"
    case income = "Income"
}

struct Expense: Codable, Identifiable {

    var id: UUID
    var title: String
    var amount: Double
    var category: String
    var date: Date
    var type: TransactionType
    var note: String

    init(
        title: String,
        amount: Double,
        category: String,
        type: TransactionType = .expense,
        note: String = ""
    ) {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.category = category
        self.date = Date()
        self.type = type
        self.note = note
    }
}

enum ExpenseCategory {

    static let all = [
        "Food",
        "Transport",
        "Shopping",
        "Bills",
        "Health",
        "Entertainment",
        "Salary",
        "Other"
    ]
}
