import UIKit
import SnapKit

final class AddExpenseViewController: UIViewController {
    private let onSave: () -> Void
    private let titleField = UITextField(), amountField = UITextField(), noteField = UITextField()
    private let categoryControl = UISegmentedControl(items: ["Food", "Transport", "Shopping", "Other"])
    private let typeControl = UISegmentedControl(items: TransactionType.allCases.map(\.rawValue))
    init(onSave: @escaping () -> Void) { self.onSave = onSave; super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override func viewDidLoad() {
        super.viewDidLoad(); styleScreen(); title = "Add Transaction"; navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .done, target: self, action: #selector(save))
        titleField.placeholder = "Description"; amountField.placeholder = "Amount"; amountField.keyboardType = .decimalPad; noteField.placeholder = "Note (optional)"
        [titleField, amountField, noteField].forEach { $0.borderStyle = .roundedRect; $0.heightAnchor.constraint(equalToConstant: 48).isActive = true }
        typeControl.selectedSegmentIndex = 0; categoryControl.selectedSegmentIndex = 0
        let stack = UIStackView(arrangedSubviews: [titleField, amountField, typeControl, categoryControl, noteField]); stack.axis = .vertical; stack.spacing = 16
        view.addSubview(stack); stack.snp.makeConstraints { $0.top.equalTo(view.safeAreaLayoutGuide).offset(24); $0.leading.trailing.equalToSuperview().inset(20) }
    }
    @objc private func save() {
        guard let title = titleField.text, !title.trimmingCharacters(in: .whitespaces).isEmpty, let text = amountField.text, let amount = Double(text), amount > 0 else { let alert = UIAlertController(title: "Check details", message: "Enter a description and a valid amount greater than zero.", preferredStyle: .alert); alert.addAction(UIAlertAction(title: "OK", style: .default)); present(alert, animated: true); return }
        let categories = ["Food", "Transport", "Shopping", "Other"]
        let type: TransactionType = typeControl.selectedSegmentIndex == 1 ? .income : .expense
        var values = ExpenseStore.shared.load(); values.append(Expense(title: title, amount: amount, category: categories[max(0, categoryControl.selectedSegmentIndex)], type: type, note: noteField.text ?? "")); ExpenseStore.shared.save(values); onSave(); navigationController?.popViewController(animated: true)
    }
}
