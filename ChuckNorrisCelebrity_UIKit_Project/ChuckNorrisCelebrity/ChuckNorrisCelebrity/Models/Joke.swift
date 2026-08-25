import Foundation

struct Joke: Decodable {
    let id: String
    let value: String
    let url: String
    let categories: [String]
}