import UIKit

final class JokeViewController: UIViewController {
    private let category: String
    private let appBackgroundColor: UIColor

    private let titleLabel = UILabel()
    private let jokeLabel = UILabel()
    private let funFactButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private let categoryLabel = UILabel()

    init(category: String, backgroundColor: UIColor) {
        self.category = category
        self.appBackgroundColor = backgroundColor
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadJoke()
    }

    private func setupUI() {
        view.backgroundColor = appBackgroundColor

        titleLabel.text = "⭐Celebrity⭐"
        titleLabel.textColor = UIColor(red: 1.0, green: 0.82, blue: 0.02, alpha: 1.0)
        titleLabel.font = .systemFont(ofSize: 29, weight: .bold)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        categoryLabel.text = category.uppercased()
        categoryLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        categoryLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        categoryLabel.textAlignment = .center
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false

        jokeLabel.textColor = .white
        jokeLabel.font = .systemFont(ofSize: 18, weight: .bold)
        jokeLabel.textAlignment = .center
        jokeLabel.numberOfLines = 0
        jokeLabel.lineBreakMode = .byWordWrapping
        jokeLabel.translatesAutoresizingMaskIntoConstraints = false

        funFactButton.setTitle("Fun Fact", for: .normal)
        funFactButton.setTitleColor(appBackgroundColor, for: .normal)
        funFactButton.titleLabel?.font = .systemFont(ofSize: 21, weight: .bold)
        funFactButton.backgroundColor = UIColor(red: 1.0, green: 0.62, blue: 0.70, alpha: 1.0)
        funFactButton.layer.cornerRadius = 14
        funFactButton.translatesAutoresizingMaskIntoConstraints = false
        funFactButton.addTarget(self, action: #selector(refreshJoke), for: .touchUpInside)

        activityIndicator.color = .white
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(titleLabel)
        view.addSubview(categoryLabel)
        view.addSubview(jokeLabel)
        view.addSubview(funFactButton)
        view.addSubview(activityIndicator)

        let safeArea = view.safeAreaLayoutGuide

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 56),
            titleLabel.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),

            categoryLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            categoryLabel.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 30),
            categoryLabel.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -30),

            jokeLabel.centerYAnchor.constraint(equalTo: safeArea.centerYAnchor, constant: -18),
            jokeLabel.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 45),
            jokeLabel.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -45),

            funFactButton.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor, constant: -48),
            funFactButton.centerXAnchor.constraint(equalTo: safeArea.centerXAnchor),
            funFactButton.widthAnchor.constraint(equalToConstant: 208),
            funFactButton.heightAnchor.constraint(equalToConstant: 52),

            activityIndicator.centerXAnchor.constraint(equalTo: jokeLabel.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: jokeLabel.centerYAnchor)
        ])
    }

    private func loadJoke() {
        jokeLabel.text = nil
        activityIndicator.startAnimating()
        funFactButton.isEnabled = false

        APIService.shared.fetchJoke(category: category) { [weak self] result in
            guard let self else { return }

            self.activityIndicator.stopAnimating()
            self.funFactButton.isEnabled = true

            switch result {
            case .success(let joke):
                self.jokeLabel.text = joke.value

            case .failure:
                self.jokeLabel.text = "Could not load a fun fact. Try again!"
            }
        }
    }

    @objc private func refreshJoke() {
        loadJoke()
    }
}