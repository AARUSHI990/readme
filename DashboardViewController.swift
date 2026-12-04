
import UIKit
import SnapKit

final class DashboardViewController: UIViewController {

    private var items: [Expense] = ExpenseStore.shared.load()

    private let table = UITableView()
    private let balanceLabel = UILabel()
    private let incomeLabel = UILabel()
    private let expenseLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()

        styleScreen()
        title = "Expense Tracker"

        setupNavigation()
        setupTable()
        setupHeader()
    }

    private func setupNavigation() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )
    }

    private func setupHeader() {
        let header = UIView()

        let greeting = makeLabel("Your balance", size: 14, weight: .medium)

        balanceLabel.font = .boldSystemFont(ofSize: 30)

        incomeLabel.text = "Income: ₹0"
        expenseLabel.text = "Expenses: ₹0"

        let stack = UIStackView(arrangedSubviews: [
            greeting,
            balanceLabel,
            incomeLabel,
            expenseLabel
        ])

        stack.axis = .vertical
        stack.spacing = 12

        header.addSubview(stack)

        stack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
        }

        header.frame = CGRect(
            x: 0,
            y: 0,
            width: view.bounds.width,
            height: 170
        )

        table.tableHeaderView = header

        updateTotals()
    }

    private func setupTable() {
        table.dataSource = self
        table.delegate = self

        table.register(
            TransactionCell.self,
            forCellReuseIdentifier: TransactionCell.reuseID
        )

        table.tableFooterView = UIView()

        view.addSubview(table)

        table.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }

    private func updateTotals() {
        var income: Double = 0
        var expenses: Double = 0

        for item in items {
            if item.type == .income {
                income += item.amount
            } else {
                expenses += item.amount
            }
        }

        balanceLabel.text = CurrencyFormatter.string(income - expenses)
        incomeLabel.text = "Income: \(CurrencyFormatter.string(income))"
        expenseLabel.text = "Expenses: \(CurrencyFormatter.string(expenses))"
    }

    @objc private func addTapped() {
        let screen = AddExpenseViewController {
            self.reloadData()
        }

        navigationController?.pushViewController(screen, animated: true)
    }

    private func reloadData() {
        items = ExpenseStore.shared.load()

        updateTotals()
        table.reloadData()
    }

    private var sortedItems: [Expense] {
        return items.sorted { $0.date > $1.date }
    }
}

extension DashboardViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        return min(sortedItems.count, 5)
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: TransactionCell.reuseID,
            for: indexPath
        ) as! TransactionCell

        let item = sortedItems[indexPath.row]
        cell.configure(item)

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)

        let item = sortedItems[indexPath.row]

        let screen = ExpenseDetailViewController(expense: item)

        navigationController?.pushViewController(screen, animated: true)
    }
}
