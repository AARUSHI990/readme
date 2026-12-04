
import UIKit
import SnapKit

// MARK: - UIViewController Extension

extension UIViewController {

    func styleScreen() {
        view.backgroundColor = .systemGroupedBackground
    }

    func makeLabel(
        _ text: String,
        size: CGFloat = 16,
        weight: UIFont.Weight = .regular
    ) -> UILabel {

        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: size, weight: weight)
        label.textColor = .label

        return label
    }
}


// MARK: - Summary Card

final class SummaryCard: UIView {

    private let heading = UILabel()
    private let amount = UILabel()

    init(title: String, value: String) {
        super.init(frame: .zero)

        backgroundColor = .systemBackground
        layer.cornerRadius = 16

        heading.text = title
        heading.font = .systemFont(ofSize: 13)
        heading.textColor = .secondaryLabel

        amount.text = value
        amount.font = .boldSystemFont(ofSize: 23)

        let stack = UIStackView(
            arrangedSubviews: [heading, amount]
        )

        stack.axis = .vertical
        stack.spacing = 8

        addSubview(stack)

        stack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}


// MARK: - Transaction Cell

final class TransactionCell: UITableViewCell {

    static let reuseID = "TransactionCell"

    func configure(_ item: Expense) {

        var content = defaultContentConfiguration()

        content.text = item.title

        let date = DateFormatter.localizedString(
            from: item.date,
            dateStyle: .medium,
            timeStyle: .none
        )

        content.secondaryText = "\(item.category) · \(date)"

        content.image = UIImage(
            systemName: item.type == .income
                ? "arrow.down.left.circle.fill"
                : "arrow.up.right.circle.fill"
        )

        content.imageProperties.tintColor =
            item.type == .income ? .systemGreen : .systemOrange

        self.contentConfiguration = content
        accessoryType = .disclosureIndicator
    }
}
