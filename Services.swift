
import Foundation

// MARK: - Expense Store

final class ExpenseStore {

    static let shared = ExpenseStore()

    private let key = "saved_expenses_v1"

    private init() {}

    // Load saved expenses from UserDefaults
    func load() -> [Expense] {

        guard let data = UserDefaults.standard.data(forKey: key),
              let values = try? JSONDecoder().decode([Expense].self, from: data) else {
            return Self.samples
        }

        return values
    }

    // Save expenses to UserDefaults
    func save(_ expenses: [Expense]) {

        guard let data = try? JSONEncoder().encode(expenses) else {
            return
        }

        UserDefaults.standard.set(data, forKey: key)
    }

    // Sample expenses shown when no saved data exists
    static let samples: [Expense] = [

        Expense(
            title: "Groceries",
            amount: 1250,
            category: "Food",
            date: Calendar.current.date(
                byAdding: .day,
                value: -1,
                to: Date()
            ) ?? Date(),
            note: "Weekly groceries"
        ),

        Expense(
            title: "Metro card",
            amount: 300,
            category: "Transport",
            date: Date(),
            note: "Commute"
        ),

        Expense(
            title: "Monthly salary",
            amount: 45000,
            category: "Salary",
            type: .income
        ),

        Expense(
            title: "Coffee",
            amount: 180,
            category: "Food",
            date: Calendar.current.date(
                byAdding: .day,
                value: -2,
                to: Date()
            ) ?? Date()
        )
    ]
}


// MARK: - Exchange Rate Service

final class ExchangeRateService {

    struct Response: Decodable {
        let amount: Double
        let base: String
        let date: String
        let rates: [String: Double]
    }

    func fetchUSDExchangeRates(
        completion: @escaping (Result<[String: Double], Error>) -> Void
    ) {

        let url = URL(string: "https://api.frankfurter.app/latest?from=USD")!

        URLSession.shared.dataTask(with: url) { data, _, error in

            if let error {
                completion(.failure(error))
                return
            }

            guard let data else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }

            do {
                let response = try JSONDecoder().decode(
                    Response.self,
                    from: data
                )

                completion(.success(response.rates))

            } catch {
                completion(.failure(error))
            }

        }.resume()
    }
}


// MARK: - Currency Formatter

enum CurrencyFormatter {

    static var code: String {
        UserDefaults.standard.string(forKey: "currency_code") ?? "INR"
    }

    static func string(_ amount: Double) -> String {

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code

        return formatter.string(from: NSNumber(value: amount))
            ?? "\(code) \(amount)"
    }
}
