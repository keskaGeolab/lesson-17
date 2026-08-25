import Foundation

enum APIError: Error {
    case invalidURL
    case invalidResponse
    case emptyData
}

final class APIService {
    static let shared = APIService()

    private let baseURL = "https://api.chucknorris.io/jokes"

    private init() {}

    func fetchCategories(completion: @escaping (Result<[String], Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/categories") else {
            completion(.failure(APIError.invalidURL))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard
                let httpResponse = response as? HTTPURLResponse,
                200..<300 ~= httpResponse.statusCode,
                let data
            else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.invalidResponse))
                }
                return
            }

            do {
                let categories = try JSONDecoder().decode([String].self, from: data)
                DispatchQueue.main.async {
                    completion(.success(categories))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    func fetchJoke(category: String, completion: @escaping (Result<Joke, Error>) -> Void) {
        var components = URLComponents(string: "\(baseURL)/random")
        components?.queryItems = [
            URLQueryItem(name: "category", value: category)
        ]

        guard let url = components?.url else {
            completion(.failure(APIError.invalidURL))
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard
                let httpResponse = response as? HTTPURLResponse,
                200..<300 ~= httpResponse.statusCode,
                let data
            else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.invalidResponse))
                }
                return
            }

            do {
                let joke = try JSONDecoder().decode(Joke.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(joke))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
}