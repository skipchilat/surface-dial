//
//  UpdateChecker.swift
//  Dial
//

import AppKit
import Foundation

enum UpdateChecker {
    static let releasesURL = URL(string: "https://api.github.com/repos/skipchilat/surface-dial/releases/latest")!
    static let feedbackURL = URL(string: "https://github.com/skipchilat/surface-dial/issues/new")!
    static let repositoryURL = URL(string: "https://github.com/skipchilat/surface-dial")!
    static let licenseURL = URL(string: "https://github.com/skipchilat/surface-dial/blob/main/LICENSE")!
    
    struct Release: Decodable {
        let tagName: String
        let htmlURL: URL
        
        enum CodingKeys: String, CodingKey {
            case tagName = "tag_name"
            case htmlURL = "html_url"
        }
    }
    
    enum Outcome {
        case upToDate(current: String)
        case updateAvailable(current: String, latest: String, page: URL)
        case noReleases
        case failed(String)
    }
    
    static func check(presentResult: Bool) {
        Task {
            let outcome = await fetch()
            await MainActor.run {
                present(outcome, force: presentResult)
            }
        }
    }
    
    private static func fetch() async -> Outcome {
        var request = URLRequest(url: releasesURL)
        request.setValue("Dial/\(Bundle.main.appVersion)", forHTTPHeaderField: "User-Agent")
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            
            if status == 404 {
                return .noReleases
            }
            
            guard (200..<300).contains(status) else {
                return .failed("GitHub returned status \(status).")
            }
            
            let release = try JSONDecoder().decode(Release.self, from: data)
            let current = Bundle.main.appVersion
            let latest = normalizedVersion(release.tagName)
            
            if isVersion(latest, newerThan: current) {
                return .updateAvailable(current: current, latest: latest, page: release.htmlURL)
            }
            
            return .upToDate(current: current)
        } catch {
            return .failed(error.localizedDescription)
        }
    }
    
    @MainActor
    private static func present(_ outcome: Outcome, force: Bool) {
        NSApp.activate(ignoringOtherApps: true)
        
        switch outcome {
        case .upToDate(let current):
            guard force else { return }
            alert(
                title: "Dial is up to date",
                message: "Version \(current) is the latest release."
            )
        case .updateAvailable(let current, let latest, let page):
            let alert = NSAlert()
            alert.messageText = "A new version of Dial is available"
            alert.informativeText = "Version \(latest) is available. You are running \(current)."
            alert.addButton(withTitle: "Open Release")
            alert.addButton(withTitle: "Later")
            if alert.runModal() == .alertFirstButtonReturn {
                NSWorkspace.shared.open(page)
            }
        case .noReleases:
            guard force else { return }
            alert(
                title: "No releases published",
                message: "The GitHub repository does not have a published release yet."
            )
        case .failed(let message):
            guard force else { return }
            alert(
                title: "Could not check for updates",
                message: message
            )
        }
    }
    
    private static func alert(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.runModal()
    }
    
    static func normalizedVersion(_ raw: String) -> String {
        raw.trimmingCharacters(in: CharacterSet(charactersIn: "vV"))
    }
    
    static func isVersion(_ candidate: String, newerThan current: String) -> Bool {
        let left = candidate.split(separator: ".").map { Int($0) ?? 0 }
        let right = current.split(separator: ".").map { Int($0) ?? 0 }
        let count = max(left.count, right.count)
        
        for index in 0..<count {
            let lhs = index < left.count ? left[index] : 0
            let rhs = index < right.count ? right[index] : 0
            if lhs != rhs {
                return lhs > rhs
            }
        }
        
        return false
    }
}
