
import UIKit
import SnapKit

final class ExpenseDetailViewController: UIViewController {

    private let expense: Expense

    init(expense: Expense) {
        self.expense = expense
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        styleScreen()
        title = "Transaction Details"

        setupDetails()
    }

    private func setupDetails() {

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .full
        dateFormatter.timeStyle = .short

        let date = dateFormatter.string(from: expense.date)

        let titleLabel = makeLabel(
            expense.title,
            size: 25,
            weight: .bold
        )

        let amountLabel = makeLabel(
            CurrencyFormatter.string(expense.amount),
            size: 30,
            weight: .bold
        )

        let typeLabel = makeLabel("Type: \(expense.type.rawValue)")
        let categoryLabel = makeLabel("Category: \(expense.category)")
        let dateLabel = makeLabel("Date: \(date)")

        var note = expense.note

        if note.isEmpty {
            note = "—"
        }

        let noteLabel = makeLabel("Note: \(note)")

        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            amountLabel,
            typeLabel,
            categoryLabel,
            dateLabel,
            noteLabel
        ])

        stack.axis = .vertical
        stack.spacing = 18

        view.addSubview(stack)

        stack.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(28)
            $0.leading.trailing.equalToSuperview().inset(22)
        }
    }
}
