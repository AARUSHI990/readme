import UIKit
import SnapKit

final class AnalyticsViewController: UIViewController {
    override func viewDidLoad() { super.viewDidLoad(); styleScreen(); title = "Analytics"; refresh() }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); refresh() }
    private func refresh() {
        view.subviews.forEach { $0.removeFromSuperview() }
        let expenses = ExpenseStore.shared.load().filter { $0.type == .expense }
        let totals = Dictionary(grouping: expenses, by: \.category).mapValues { $0.reduce(0) { $0 + $1.amount } }.sorted { $0.value > $1.value }
        let heading = makeLabel("Spending by category", size: 20, weight: .bold)
        let rows = totals.map { makeLabel("\($0.key)     \(CurrencyFormatter.string($0.value))", size: 16) }
        let stack = UIStackView(arrangedSubviews: [heading] + (rows.isEmpty ? [makeLabel("No expenses yet. Add a transaction to see your spending.")] : rows)); stack.axis = .vertical; stack.spacing = 18
        view.addSubview(stack); stack.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(24); $0.leading.trailing.equalToSuperview().inset(20) }
    }
}
