import Foundation

struct iTunesSearchResult: Decodable {
    let resultCount: Int
    let results: [iTunesTrack]
}

struct iTunesTrack: Decodable {
    let trackName: String?
    let artistName: String?
    let trackTimeMillis: Int?
}

enum iTunesSearchLookup {
    struct LocalizedNames {
        let title: String
        let artist: String
    }

    static func lookupOriginalName(title: String, artist: String) async -> LocalizedNames? {
        guard !title.isEmpty else { return nil }

        let query = "\(title) \(artist)"
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        let stores = ["JP", "TW", "CN"]
        for store in stores {
            let urlString = "https://itunes.apple.com/search?term=\(query)&country=\(store)&entity=song&limit=5"
            guard let url = URL(string: urlString) else { continue }

            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                let result = try JSONDecoder().decode(iTunesSearchResult.self, from: data)
                guard let best = result.results.first,
                      let trackName = best.trackName,
                      let artistName = best.artistName
                else { continue }

                if trackName != title || artistName != artist {
                    log("iTunes Search Lookup: found original name \"\(trackName) - \(artistName)\" (store: \(store))")
                    return LocalizedNames(title: trackName, artist: artistName)
                }
            } catch {
                log("iTunes Search Lookup: failed for store \(store): \(error.localizedDescription)")
            }
        }
        return nil
    }
}
