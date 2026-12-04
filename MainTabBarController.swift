
import UIKit

final class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let dashboard = UINavigationController(
            rootViewController: DashboardViewController()
        )

        let transactions = UINavigationController(
            rootViewController: TransactionsViewController()
        )

        let analytics = UINavigationController(
            rootViewController: AnalyticsViewController()
        )

        let profile = UINavigationController(
            rootViewController: ProfileViewController()
        )

        dashboard.tabBarItem = UITabBarItem(
            title: "Home",
            image: UIImage(systemName: "house"),
            tag: 0
        )

        transactions.tabBarItem = UITabBarItem(
            title: "Transactions",
            image: UIImage(systemName: "list.bullet.rectangle"),
            tag: 1
        )

        analytics.tabBarItem = UITabBarItem(
            title: "Analytics",
            image: UIImage(systemName: "chart.pie"),
            tag: 2
        )

        profile.tabBarItem = UITabBarItem(
            title: "Profile",
            image: UIImage(systemName: "person.crop.circle"),
            tag: 3
        )

        viewControllers = [
            dashboard,
            transactions,
            analytics,
            profile
        ]
    }
}
