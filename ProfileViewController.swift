
import UIKit
import SnapKit

final class ProfileViewController: UIViewController {

    private let status = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()

        styleScreen()
        title = "Profile"

        let heading = makeLabel("Preferences", size: 21, weight: .bold)

        let currency = UISegmentedControl(items: ["INR", "USD", "EUR"])
        currency.selectedSegmentIndex =
            ["INR", "USD", "EUR"].firstIndex(of: CurrencyFormatter.code) ?? 0

        currency.addAction(UIAction { action in
            let control = action.sender as! UISegmentedControl

            UserDefaults.standard.set(
                ["INR", "USD", "EUR"][control.selectedSegmentIndex],
                forKey: "currency_code"
            )
        }, for: .valueChanged)

        status.text = "Currency changes the display format. Existing amounts are not converted."
        status.font = .systemFont(ofSize: 13)
        status.textColor = .secondaryLabel
        status.numberOfLines = 0

        let rates = UIButton(type: .system)
        rates.setTitle("Fetch latest exchange rates", for: .normal)
        rates.addTarget(
            self,
            action: #selector(fetchRates),
            for: .touchUpInside
        )

        let stack = UIStackView(
            arrangedSubviews: [heading, currency, status, rates]
        )

        stack.axis = .vertical
        stack.spacing = 18

        view.addSubview(stack)

        stack.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            $0.leading.trailing.equalToSuperview().inset(20)
        }
    }

    @objc private func fetchRates() {
        status.text = "Loading exchange rates…"

        ExchangeRateService().fetchUSDExchangeRates { [weak self] result in

            DispatchQueue.main.async {

                switch result {

                case .success(let rates):
                    self?.status.text = """
                    Rates loaded from USD:
                    INR \(rates["INR"].map { String(format: "%.2f", $0) } ?? "n/a"),
                    EUR \(rates["EUR"].map { String(format: "%.2f", $0) } ?? "n/a")
                    """

                case .failure(let error):
                    self?.status.text = "Could not load rates: \(error.localizedDescription)"
                }
            }
        }
    }
}
