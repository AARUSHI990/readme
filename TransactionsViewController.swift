
import UIKit
import SnapKit

final class TransactionsViewController: UIViewController,
                                        UITableViewDataSource,
                                        UITableViewDelegate {

    private var items = ExpenseStore.shared.load()
    private let table = UITableView()

    override func viewDidLoad() {
        super.viewDidLoad()

        styleScreen()
        title = "Transactions"

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(add)
        )

        table.register(
            TransactionCell.self,
            forCellReuseIdentifier: TransactionCell.reuseID
        )

        table.dataSource = self
        table.delegate = self

        view.addSubview(table)

        table.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        items = ExpenseStore.shared.load()
        table.reloadData()
    }

    @objc private func add() {

        navigationController?.pushViewController(
            AddExpenseViewController { [weak self] in

                self?.items = ExpenseStore.shared.load()
                self?.table.reloadData()

            },
            animated: true
        )
    }

    // MARK: - UITableViewDataSource

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {

        return items.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(
            withIdentifier: TransactionCell.reuseID,
            for: indexPath
        ) as! TransactionCell

        cell.configure(items.sorted { $0.date > $1.date }[indexPath.row])

        return cell
    }

    // MARK: - UITableViewDelegate

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {

        tableView.deselectRow(at: indexPath, animated: true)

        navigationController?.pushViewController(
            ExpenseDetailViewController(
                expense: items.sorted { $0.date > $1.date }[indexPath.row]
            ),
            animated: true
        )
    }
}
