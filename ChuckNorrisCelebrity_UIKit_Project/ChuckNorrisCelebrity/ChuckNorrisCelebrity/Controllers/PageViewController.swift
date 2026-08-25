import UIKit

final class PageViewController: UIPageViewController {
    private var pages: [JokeViewController] = []
    private var categories: [String] = []
    private var currentIndex = 0
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let backgroundColor = UIColor(red: 1.0, green: 0.09, blue: 0.29, alpha: 1.0)

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = backgroundColor
        dataSource = self
        delegate = self

        setupLoadingView()
        loadCategories()
    }

    private func setupLoadingView() {
        activityIndicator.color = .white
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        activityIndicator.startAnimating()
    }

    private func loadCategories() {
        APIService.shared.fetchCategories { [weak self] result in
            guard let self else { return }

            switch result {
            case .success(let categories):
                self.categories = Array(categories.shuffled().prefix(3))
                self.pages = self.categories.map {
                    JokeViewController(category: $0, backgroundColor: self.backgroundColor)
                }
                self.activityIndicator.stopAnimating()

                if let first = self.pages.first {
                    self.setViewControllers(
                        [first],
                        direction: .forward,
                        animated: false
                    )
                }

            case .failure:
                self.activityIndicator.stopAnimating()
                self.showError()
            }
        }
    }

    private func showError() {
        let alert = UIAlertController(
            title: "Oops!",
            message: "Could not load the jokes. Please check your internet connection.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Try Again", style: .default) { [weak self] _ in
            self?.activityIndicator.startAnimating()
            self?.loadCategories()
        })

        present(alert, animated: true)
    }
}

extension PageViewController: UIPageViewControllerDataSource {
    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {
        guard let page = viewController as? JokeViewController,
              let index = pages.firstIndex(of: page),
              index > 0
        else {
            return nil
        }

        return pages[index - 1]
    }

    func pageViewController(
        _ pageViewController: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {
        guard let page = viewController as? JokeViewController,
              let index = pages.firstIndex(of: page),
              index < pages.count - 1
        else {
            return nil
        }

        return pages[index + 1]
    }

    func presentationCount(for pageViewController: UIPageViewController) -> Int {
        pages.count
    }

    func presentationIndex(for pageViewController: UIPageViewController) -> Int {
        currentIndex
    }
}

extension PageViewController: UIPageViewControllerDelegate {
    func pageViewController(
        _ pageViewController: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {
        guard
            completed,
            let visible = pageViewController.viewControllers?.first as? JokeViewController,
            let index = pages.firstIndex(of: visible)
        else {
            return
        }

        currentIndex = index
    }
}