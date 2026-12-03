1. App.delegate 
import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
        [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        true
    }
}

2.SceneDelegate
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }

        let window = UIWindow(windowScene: windowScene)
        let rootVC = WeatherViewController()
        let navigationController = UINavigationController(
            rootViewController: rootVC
        )

        window.rootViewController = navigationController
        self.window = window
        window.makeKeyAndVisible()
    }
}

3.Models
City.swift
import Foundation

struct City: Codable, Hashable {
    let id: Int?
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
    let admin1: String?

    var displayName: String {
        [name, admin1, country]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }
}

GeoCoding
import Foundation

struct GeocodingResponse: Decodable {
    let results: [GeocodingResult]?
}

struct GeocodingResult: Decodable {
    let id: Int?
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String?
    let admin1: String?

    var city: City {
        City(
            id: id,
            name: name,
            latitude: latitude,
            longitude: longitude,
            country: country,
            admin1: admin1
        )
    }
}

WeatherRespinse
import Foundation

struct WeatherResponse: Decodable {
    let current: CurrentWeather
    let hourly: HourlyWeather
    let daily: DailyWeather

    enum CodingKeys: String, CodingKey {
        case current
        case hourly
        case daily
    }
}

struct CurrentWeather: Decodable {
    let temperature2m: Double
    let relativeHumidity2m: Int
    let apparentTemperature: Double
    let isDay: Int
    let precipitation: Double
    let weatherCode: Int
    let windSpeed10m: Double

    enum CodingKeys: String, CodingKey {
        case temperature2m = "temperature_2m"
        case relativeHumidity2m = "relative_humidity_2m"
        case apparentTemperature = "apparent_temperature"
        case isDay = "is_day"
        case precipitation
        case weatherCode = "weather_code"
        case windSpeed10m = "wind_speed_10m"
    }
}

struct HourlyWeather: Decodable {
    let time: [String]
    let temperature2m: [Double]
    let weatherCode: [Int]

    enum CodingKeys: String, CodingKey {
        case time
        case temperature2m = "temperature_2m"
        case weatherCode = "weather_code"
    }
}

struct DailyWeather: Decodable {
    let time: [String]
    let weatherCode: [Int]
    let temperature2mMax: [Double]
    let temperature2mMin: [Double]
    let precipitationProbabilityMax: [Int]

    enum CodingKeys: String, CodingKey {
        case time
        case weatherCode = "weather_code"
        case temperature2mMax = "temperature_2m_max"
        case temperature2mMin = "temperature_2m_min"
        case precipitationProbabilityMax = "precipitation_probability_max"
    }
}


3.Servuces
WEatherservice.swift
import Foundation

enum WeatherServiceError: Error {
    case invalidURL
    case invalidResponse
    case noResults
}

final class WeatherService {

    func fetchWeather(for city: City) async throws -> WeatherResponse {
        var components = URLComponents(
            string: "https://api.open-meteo.com/v1/forecast"
        )

        components?.queryItems = [
            URLQueryItem(
                name: "latitude",
                value: String(city.latitude)
            ),
            URLQueryItem(
                name: "longitude",
                value: String(city.longitude)
            ),
            URLQueryItem(
                name: "current",
                value: "temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m"
            ),
            URLQueryItem(
                name: "hourly",
                value: "temperature_2m,weather_code"
            ),
            URLQueryItem(
                name: "daily",
                value: "weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max"
            ),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: "7")
        ]

        guard let url = components?.url else {
            throw WeatherServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw WeatherServiceError.invalidResponse
        }

        return try JSONDecoder().decode(
            WeatherResponse.self,
            from: data
        )
    }

    func searchCities(_ query: String) async throws -> [City] {
        var components = URLComponents(
            string: "https://geocoding-api.open-meteo.com/v1/search"
        )

        components?.queryItems = [
            URLQueryItem(name: "name", value: query),
            URLQueryItem(name: "count", value: "10"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = components?.url else {
            throw WeatherServiceError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw WeatherServiceError.invalidResponse
        }

        let result = try JSONDecoder().decode(
            GeocodingResponse.self,
            from: data
        )

        guard let cities = result.results else {
            return []
        }

        return cities.map { $0.city }
    }
}

FavStroe
import Foundation

final class FavoritesStore {

    private let key = "favoriteCities"

    func getFavorites() -> [City] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let cities = try? JSONDecoder().decode(
                [City].self,
                from: data
              ) else {
            return []
        }

        return cities
    }

    func save(_ cities: [City]) {
        guard let data = try? JSONEncoder().encode(cities) else {
            return
        }

        UserDefaults.standard.set(data, forKey: key)
    }

    func add(_ city: City) {
        var cities = getFavorites()

        guard !cities.contains(city) else {
            return
        }

        cities.append(city)
        save(cities)
    }

    func remove(_ city: City) {
        var cities = getFavorites()
        cities.removeAll { $0 == city }
        save(cities)
    }

    func isFavorite(_ city: City) -> Bool {
        getFavorites().contains(city)
    }
}

6.Utiliy
WEathercode
import Foundation

enum WeatherCode {

    static func description(for code: Int) -> String {
        switch code {
        case 0:
            return "Clear sky"
        case 1:
            return "Mainly clear"
        case 2:
            return "Partly cloudy"
        case 3:
            return "Overcast"
        case 45, 48:
            return "Fog"
        case 51, 53, 55:
            return "Drizzle"
        case 56, 57:
            return "Freezing drizzle"
        case 61, 63, 65:
            return "Rain"
        case 66, 67:
            return "Freezing rain"
        case 71, 73, 75:
            return "Snow"
        case 77:
            return "Snow grains"
        case 80, 81, 82:
            return "Rain showers"
        case 85, 86:
            return "Snow showers"
        case 95:
            return "Thunderstorm"
        case 96, 99:
            return "Thunderstorm with hail"
        default:
            return "Unknown conditions"
        }
    }

    static func symbol(for code: Int, isDay: Bool = true) -> String {
        switch code {
        case 0:
            return isDay ? "sun.max.fill" : "moon.stars.fill"
        case 1, 2:
            return "cloud.sun.fill"
        case 3:
            return "cloud.fill"
        case 45, 48:
            return "cloud.fog.fill"
        case 51...67, 80...82:
            return "cloud.rain.fill"
        case 71...77, 85...86:
            return "cloud.snow.fill"
        case 95...99:
            return "cloud.bolt.rain.fill"
        default:
            return "cloud.fill"
        }
    }
}

4.viewmodel
WEatherviwemodel
import Foundation

@MainActor
final class WeatherViewModel {

    private let weatherService = WeatherService()
    private let favoritesStore = FavoritesStore()

    private(set) var selectedCity: City
    private(set) var weather: WeatherResponse?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    var onUpdate: (() -> Void)?

    init() {
        selectedCity = City(
            id: nil,
            name: "Bengaluru",
            latitude: 12.9716,
            longitude: 77.5946,
            country: "India",
            admin1: "Karnataka"
        )
    }

    func loadWeather() async {
        isLoading = true
        errorMessage = nil
        onUpdate?()

        do {
            weather = try await weatherService.fetchWeather(
                for: selectedCity
            )
        } catch {
            errorMessage = "Unable to load weather. Please try again."
        }

        isLoading = false
        onUpdate?()
    }

    func selectCity(_ city: City) async {
        selectedCity = city
        await loadWeather()
    }

    func searchCities(_ query: String) async throws -> [City] {
        try await weatherService.searchCities(query)
    }

    func toggleFavorite() {
        if favoritesStore.isFavorite(selectedCity) {
            favoritesStore.remove(selectedCity)
        } else {
            favoritesStore.add(selectedCity)
        }

        onUpdate?()
    }

    var isFavorite: Bool {
        favoritesStore.isFavorite(selectedCity)
    }

    var favorites: [City] {
        favoritesStore.getFavorites()
    }
}

Views
Horlyforcase
import UIKit
import SnapKit

final class HourlyForecastCell: UICollectionViewCell {

    static let identifier = "HourlyForecastCell"

    private let timeLabel = UILabel()
    private let iconView = UIImageView()
    private let temperatureLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)

        timeLabel.font = .systemFont(ofSize: 13)
        timeLabel.textAlignment = .center

        iconView.contentMode = .scaleAspectFit

        temperatureLabel.font = .boldSystemFont(ofSize: 16)
        temperatureLabel.textAlignment = .center

        let stack = UIStackView(
            arrangedSubviews: [
                timeLabel,
                iconView,
                temperatureLabel
            ]
        )

        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center

        contentView.addSubview(stack)

        stack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(8)
        }

        iconView.snp.makeConstraints {
            $0.width.height.equalTo(30)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(time: String, temperature: Double, code: Int) {
        timeLabel.text = time
        temperatureLabel.text = "\(Int(temperature.rounded()))°"

        let symbol = WeatherCode.symbol(for: code)
        iconView.image = UIImage(systemName: symbol)
        iconView.tintColor = .systemOrange
    }
}


Dailyfoecast
import UIKit
import SnapKit

final class DailyForecastCell: UITableViewCell {

    static let identifier = "DailyForecastCell"

    private let dayLabel = UILabel()
    private let iconView = UIImageView()
    private let descriptionLabel = UILabel()
    private let temperatureLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        dayLabel.font = .systemFont(ofSize: 15, weight: .medium)
        iconView.contentMode = .scaleAspectFit
        descriptionLabel.font = .systemFont(ofSize: 13)
        descriptionLabel.textColor = .secondaryLabel
        temperatureLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        temperatureLabel.textAlignment = .right

        let textStack = UIStackView(
            arrangedSubviews: [dayLabel, descriptionLabel]
        )
        textStack.axis = .vertical
        textStack.spacing = 4

        let stack = UIStackView(
            arrangedSubviews: [dayLabel, iconView, textStack, temperatureLabel]
        )
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 12

        contentView.addSubview(stack)

        stack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(12)
        }

        iconView.snp.makeConstraints {
            $0.width.height.equalTo(28)
        }

        textStack.snp.makeConstraints {
            $0.width.greaterThanOrEqualTo(90)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(
        day: String,
        description: String,
        min: Double,
        max: Double,
        code: Int
    ) {
        dayLabel.text = day
        descriptionLabel.text = description
        temperatureLabel.text = "\(Int(min.rounded()))° / \(Int(max.rounded()))°"

        iconView.image = UIImage(
            systemName: WeatherCode.symbol(for: code)
        )
        iconView.tintColor = .systemOrange
    }
}


Forecasrviewcontrollr
import UIKit
import SnapKit

final class ForecastViewController: UIViewController {

    private let forecast: DailyWeather
    private let tableView = UITableView()

    init(forecast: DailyWeather) {
        self.forecast = forecast
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "7-Day Forecast"
        view.backgroundColor = .systemBackground

        tableView.register(
            DailyForecastCell.self,
            forCellReuseIdentifier: DailyForecastCell.identifier
        )

        tableView.dataSource = self
        tableView.rowHeight = 72

        view.addSubview(tableView)

        tableView.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }
}

extension ForecastViewController: UITableViewDataSource {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        forecast.time.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: DailyForecastCell.identifier,
            for: indexPath
        ) as! DailyForecastCell

        let index = indexPath.row

        let date = ISO8601DateFormatter().date(
            from: forecast.time[index] + "T00:00:00Z"
        )

        let day = date.map {
            DateFormatter.localizedString(
                from: $0,
                dateStyle: .full,
                timeStyle: .none
            )
        } ?? forecast.time[index]

        cell.configure(
            day: day,
            description: WeatherCode.description(
                for: forecast.weatherCode[index]
            ),
            min: forecast.temperature2mMin[index],
            max: forecast.temperature2mMax[index],
            code: forecast.weatherCode[index]
        )

        return cell
    }
}

Searchviewcontroler
import UIKit
import SnapKit

final class SearchViewController: UIViewController {

    private let viewModel: WeatherViewModel
    private let searchController = UISearchController(searchResultsController: nil)
    private let tableView = UITableView()

    private var cities: [City] = []

    var onCitySelected: ((City) -> Void)?

    init(viewModel: WeatherViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Search City"
        view.backgroundColor = .systemBackground

        searchController.searchBar.placeholder = "Enter city name"
        searchController.searchBar.delegate = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(
            UITableViewCell.self,
            forCellReuseIdentifier: "CityCell"
        )

        view.addSubview(tableView)

        tableView.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }

    private func search(_ query: String) {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else {
            cities = []
            tableView.reloadData()
            return
        }

        Task {
            do {
                let results = try await viewModel.searchCities(query)
                cities = results
                tableView.reloadData()
            } catch {
                cities = []
                tableView.reloadData()
            }
        }
    }
}

extension SearchViewController: UISearchBarDelegate {

    func searchBar(
        _ searchBar: UISearchBar,
        textDidChange searchText: String
    ) {
        search(searchText)
    }
}

extension SearchViewController: UITableViewDataSource,
                                UITableViewDelegate {

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        cities.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "CityCell",
            for: indexPath
        )

        cell.textLabel?.text = cities[indexPath.row].displayName
        cell.accessoryType = .disclosureIndicator

        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        let city = cities[indexPath.row]
        onCitySelected?(city)
        navigationController?.popViewController(animated: true)
    }
}

weatherview
import UIKit
import SnapKit

final class WeatherViewController: UIViewController {

    private let viewModel = WeatherViewModel()

    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let cityLabel = UILabel()
    private let temperatureLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let weatherIcon = UIImageView()

    private let feelsLikeLabel = UILabel()
    private let humidityLabel = UILabel()
    private let windLabel = UILabel()
    private let precipitationLabel = UILabel()

    private let hourlyCollectionView: UICollectionView
    private let forecastButton = UIButton(type: .system)
    private let favoriteButton = UIButton(type: .system)
    private let loadingIndicator = UIActivityIndicatorView(style: .large)

    init() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 75, height: 115)
        layout.minimumLineSpacing = 12

        hourlyCollectionView = UICollectionView(
            frame: .zero,
            collectionViewLayout: layout
        )

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Weather Dashboard"
        view.backgroundColor = .systemBackground

        setupUI()
        setupActions()

        viewModel.onUpdate = { [weak self] in
            self?.updateUI()
        }

        Task {
            await viewModel.loadWeather()
        }
    }

    private func setupUI() {
        cityLabel.font = .systemFont(ofSize: 24, weight: .bold)
        cityLabel.textAlignment = .center

        temperatureLabel.font = .systemFont(ofSize: 64, weight: .light)
        temperatureLabel.textAlignment = .center

        descriptionLabel.font = .systemFont(ofSize: 18)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.textAlignment = .center

        weatherIcon.contentMode = .scaleAspectFit
        weatherIcon.tintColor = .systemOrange

        [feelsLikeLabel, humidityLabel, windLabel, precipitationLabel]
            .forEach {
                $0.font = .systemFont(ofSize: 15)
                $0.textAlignment = .center
                $0.numberOfLines = 2
            }

        hourlyCollectionView.backgroundColor = .clear
        hourlyCollectionView.dataSource = self
        hourlyCollectionView.register(
            HourlyForecastCell.self,
            forCellWithReuseIdentifier: HourlyForecastCell.identifier
        )

        forecastButton.setTitle("View 7-Day Forecast", for: .normal)
        forecastButton.titleLabel?.font = .boldSystemFont(ofSize: 17)

        favoriteButton.setImage(
            UIImage(systemName: "heart"),
            for: .normal
        )

        loadingIndicator.hidesWhenStopped = true

        let detailsStack = UIStackView(
            arrangedSubviews: [
                feelsLikeLabel,
                humidityLabel,
                windLabel,
                precipitationLabel
            ]
        )
        detailsStack.axis = .horizontal
        detailsStack.distribution = .fillEqually
        detailsStack.spacing = 8

        let hourlyTitle = UILabel()
        hourlyTitle.text = "Hourly Forecast"
        hourlyTitle.font = .boldSystemFont(ofSize: 20)

        let mainStack = UIStackView(
            arrangedSubviews: [
                cityLabel,
                weatherIcon,
                temperatureLabel,
                descriptionLabel,
                detailsStack,
                hourlyTitle,
                hourlyCollectionView,
                forecastButton
            ]
        )

        mainStack.axis = .vertical
        mainStack.spacing = 20
        mainStack.alignment = .fill

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(mainStack)
        view.addSubview(loadingIndicator)

        scrollView.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }

        contentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.width.equalTo(scrollView)
        }

        mainStack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(20)
        }

        weatherIcon.snp.makeConstraints {
            $0.height.equalTo(90)
        }

        hourlyCollectionView.snp.makeConstraints {
            $0.height.equalTo(125)
        }

        forecastButton.snp.makeConstraints {
            $0.height.equalTo(48)
        }

        loadingIndicator.snp.makeConstraints {
            $0.center.equalToSuperview()
        }

        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(
                image: UIImage(systemName: "magnifyingglass"),
                style: .plain,
                target: self,
                action: #selector(openSearch)
            ),
            UIBarButtonItem(customView: favoriteButton)
        ]
    }

    private func setupActions() {
        forecastButton.addTarget(
            self,
            action: #selector(openForecast),
            for: .touchUpInside
        )

        favoriteButton.addTarget(
            self,
            action: #selector(toggleFavorite),
            for: .touchUpInside
        )
    }

    private func updateUI() {
        loadingIndicator.isHidden = !viewModel.isLoading

        if viewModel.isLoading {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }

        cityLabel.text = viewModel.selectedCity.displayName

        favoriteButton.setImage(
            UIImage(
                systemName: viewModel.isFavorite
                    ? "heart.fill"
                    : "heart"
            ),
            for: .normal
        )

        guard let weather = viewModel.weather else {
            if let error = viewModel.errorMessage {
                descriptionLabel.text = error
            }
            return
        }

        let current = weather.current

        temperatureLabel.text =
            "\(Int(current.temperature2m.rounded()))°"

        descriptionLabel.text =
            WeatherCode.description(for: current.weatherCode)

        weatherIcon.image = UIImage(
            systemName: WeatherCode.symbol(
                for: current.weatherCode,
                isDay: current.isDay == 1
            )
        )

        feelsLikeLabel.text =
            "Feels like\n\(Int(current.apparentTemperature.rounded()))°"

        humidityLabel.text =
            "Humidity\n\(current.relativeHumidity2m)%"

        windLabel.text =
            "Wind\n\(Int(current.windSpeed10m.rounded())) km/h"

        precipitationLabel.text =
            "Rain\n\(current.precipitation) mm"

        hourlyCollectionView.reloadData()
    }

    @objc private func openSearch() {
        let searchVC = SearchViewController(viewModel: viewModel)

        searchVC.onCitySelected = { [weak self] city in
            Task {
                await self?.viewModel.selectCity(city)
            }
        }

        navigationController?.pushViewController(
            searchVC,
            animated: true
        )
    }

    @objc private func openForecast() {
        guard let forecast = viewModel.weather?.daily else {
            return
        }

        let forecastVC = ForecastViewController(forecast: forecast)

        navigationController?.pushViewController(
            forecastVC,
            animated: true
        )
    }

    @objc private func toggleFavorite() {
        viewModel.toggleFavorite()
    }
}

extension WeatherViewController: UICollectionViewDataSource {

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        min(viewModel.weather?.hourly.time.count ?? 0, 24)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: HourlyForecastCell.identifier,
            for: indexPath
        ) as! HourlyForecastCell

        guard let hourly = viewModel.weather?.hourly else {
            return cell
        }

        let index = indexPath.item

        let time = String(hourly.time[index].suffix(5))

        cell.configure(
            time: time,
            temperature: hourly.temperature2m[index],
            code: hourly.weatherCode[index]
        )

        return cell
    }
}
