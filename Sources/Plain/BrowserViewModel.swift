import AppKit
import Combine
import Foundation
import PlainCore
import UniformTypeIdentifiers

@MainActor
final class BrowserViewModel: ObservableObject {
    enum State: Equatable {
        case idle
        case loading(URL?)
        case loaded(DocumentModel)
        case failed(ReaderFailure)
        case news
        case quotes
    }

    @Published var address: String = ""
    @Published private(set) var state: State = .idle
    @Published private(set) var recentPages: [HistoryItem] = []
    @Published private(set) var laterItems: [LaterItem] = []
    @Published private(set) var quoteItems: [QuoteItem] = []
    @Published private(set) var newsSources: [PlainNewsSource] = []
    @Published var newsInterestProfile: String = "" {
        didSet {
            newsStore.saveInterests(newsInterestProfile)
        }
    }
    @Published var newsWindow: PlainNewsWindow = .day {
        didSet {
            newsStore.saveWindow(newsWindow)
        }
    }
    @Published var newsLimitsResults: Bool = true {
        didSet {
            newsStore.saveLimitsResults(newsLimitsResults)
        }
    }
    @Published var newsResultLimit: Int = 12 {
        didSet {
            newsStore.saveResultLimit(newsResultLimit)
        }
    }
    @Published var newsUseAppleAI: Bool = true {
        didSet {
            newsStore.saveUseAppleAI(newsUseAppleAI)
        }
    }
    @Published private(set) var newsDigest: PlainNewsDigest?
    @Published private(set) var newsProgress: PlainNewsProgress?
    @Published private(set) var newsErrorMessage: String?
    @Published private(set) var isNewsRunning = false
    /// The Apple AI path exists on this machine (framework + model). Whether it
    /// is actually used is controlled by `newsUseAppleAI`.
    var newsAIStatus: PlainNewsAIStatus {
        let availability = PlainNewsIntelligenceFactory.availabilityStatus()
        guard availability.isAppleFoundationModelsAvailable else {
            return availability
        }
        guard newsUseAppleAI else {
            return PlainNewsAIStatus(
                title: "Apple Foundation Models",
                detail: "Turned off. Plain News uses the fast local heuristic instead.",
                isAppleFoundationModelsAvailable: true
            )
        }
        return availability
    }
    @Published var showsImages: Bool = true
    @Published private(set) var statusMessage: String?
    @Published private(set) var updateNotice: AppUpdate?

    private var pipeline = DocumentPipeline()
    private var documents: [DocumentModel] = []
    private var currentIndex: Int?
    private let historyStore = HistoryStore()
    private let laterStore = LaterStore()
    private let quoteStore = QuoteStore()
    private let newsStore = PlainNewsStore()
    private var newsPipeline = PlainNewsPipeline()
    private let imageCache = ImageCache()
    private let handoffParser = URLHandoffParser()
    private let exporter = DocumentTextExporter()
    private let updateChecker = ReleaseUpdateChecker()
    private var newsReturnNavigation = PlainNewsReturnNavigation()
    private var newsScrollOffset: CGFloat = 0
    private var newsPendingScrollRestoreOffset: CGFloat?
    private var newsScrollRestoreCounter = 0
    private var laterReadingSequence = PlainLaterReadingSequence()
    private var newsTask: Task<Void, Never>?
    private var didHandleStartupArguments = false
    private var didCheckForUpdates = false

    init() {
        recentPages = historyStore.load()
        laterItems = laterStore.load()
        quoteItems = quoteStore.load()
        newsSources = newsStore.loadSources()
        newsInterestProfile = newsStore.loadInterests()
        newsWindow = newsStore.loadWindow()
        newsLimitsResults = newsStore.loadLimitsResults()
        newsResultLimit = newsStore.loadResultLimit()
        newsUseAppleAI = newsStore.loadUseAppleAI()
        try? imageCache.prune()
    }

    var canGoBack: Bool {
        if canReturnToNewsFromCurrentSurface {
            return true
        }

        switch state {
        case .loaded, .failed:
            break
        case .idle, .loading, .news, .quotes:
            return false
        }

        guard let currentIndex else { return false }
        return currentIndex > 0
    }

    var canGoForward: Bool {
        switch state {
        case .loaded, .failed:
            break
        case .idle, .loading, .news, .quotes:
            return false
        }

        guard let currentIndex else { return false }
        return currentIndex < documents.count - 1
    }

    var canGoToPreviousLaterItem: Bool {
        guard canNavigateLaterItems else {
            return false
        }
        return laterReadingSequence.canMovePrevious(in: laterURLs)
    }

    var canGoToNextLaterItem: Bool {
        guard canNavigateLaterItems else {
            return false
        }
        return laterReadingSequence.canMoveNext(in: laterURLs)
    }

    var currentDocument: DocumentModel? {
        if case .loaded(let document) = state {
            return document
        }
        return nil
    }

    var currentURL: URL? {
        switch state {
        case .loading(let url):
            return url
        case .loaded(let document):
            return document.finalURL
        case .failed(let failure):
            return failure.url
        case .news, .quotes:
            return nil
        case .idle:
            return nil
        }
    }

    var currentIsInLater: Bool {
        if activeLaterIndex != nil {
            return true
        }

        guard let currentURL else {
            return false
        }

        return isURLInLater(currentURL)
    }

    func loadAddress() {
        let input = address
        clearNewsReturn()
        clearLaterNavigation()
        Task {
            await load(input)
        }
    }

    func reloadCurrent() {
        guard let currentURL else {
            loadAddress()
            return
        }

        address = currentURL.absoluteString
        Task {
            await load(currentURL.absoluteString)
        }
    }

    func loadRecent(_ item: HistoryItem) {
        address = item.url.absoluteString
        clearNewsReturn()
        clearLaterNavigation()
        loadAddress()
    }

    func loadLater(_ item: LaterItem) {
        loadLaterItem(item)
    }

    func loadQuoteSource(_ item: QuoteItem) {
        address = item.sourceURL.absoluteString
        clearNewsReturn()
        clearLaterNavigation()
        Task {
            await load(item.sourceURL.absoluteString)
        }
    }

    func showHistory() {
        showStart()
    }

    func showStart() {
        address = ""
        clearNewsReturn()
        clearLaterNavigation()
        state = .idle
    }

    func showNews() {
        address = ""
        state = .news
    }

    func showQuotes() {
        address = ""
        clearNewsReturn()
        clearLaterNavigation()
        state = .quotes
    }

    func openLink(_ url: URL) {
        if shouldOpenOutsidePlain(url) {
            openLinkInDefaultBrowser(url)
            return
        }

        address = url.absoluteString
        clearLaterNavigation()
        Task {
            await load(url.absoluteString)
        }
    }

    func openLinkInDefaultBrowser(_ url: URL) {
        NSWorkspace.shared.open(url)
    }

    func openHandoffURL(_ url: URL) {
        guard let sourceURL = handoffParser.sourceURL(from: url) else {
            return
        }
        clearNewsReturn()
        openLink(sourceURL)
    }

    func loadStartupURLIfAvailable() {
        guard !didHandleStartupArguments else {
            return
        }
        didHandleStartupArguments = true

        for argument in ProcessInfo.processInfo.arguments.dropFirst() {
            if let url = handoffParser.sourceURL(from: argument) {
                address = url.absoluteString
                clearLaterNavigation()
                Task {
                    await load(url.absoluteString)
                }
                return
            }
        }
    }

    func checkForUpdatesOnStartup() {
        guard !didCheckForUpdates,
              let currentVersion = appShortVersion else {
            return
        }

        didCheckForUpdates = true
        Task {
            updateNotice = await updateChecker.check(currentVersion: currentVersion)
        }
    }

    func openLatestRelease() {
        guard let releaseURL = updateNotice?.releaseURL else {
            return
        }

        NSWorkspace.shared.open(releaseURL)
        updateNotice = nil
    }

    func dismissUpdateNotice() {
        updateNotice = nil
    }

    func goBack() {
        if canReturnToNewsFromCurrentSurface {
            address = ""
            newsReturnNavigation.clearFailureReturn()
            state = .news
            return
        }

        guard let currentIndex, currentIndex > 0 else {
            return
        }
        let nextIndex = currentIndex - 1
        clearLaterNavigation()
        self.currentIndex = nextIndex
        let document = documents[nextIndex]
        address = document.finalURL.absoluteString
        state = .loaded(document)
    }

    func goForward() {
        guard let currentIndex, currentIndex < documents.count - 1 else {
            return
        }
        let nextIndex = currentIndex + 1
        clearLaterNavigation()
        self.currentIndex = nextIndex
        let document = documents[nextIndex]
        address = document.finalURL.absoluteString
        state = .loaded(document)
    }

    func openCurrentInDefaultBrowser() {
        guard let currentURL else {
            return
        }
        NSWorkspace.shared.open(currentURL)
    }

    func reportCurrentPageIssue() {
        guard let reportURL = makeReportIssueURL() else {
            setStatus("Could not open report")
            return
        }

        NSWorkspace.shared.open(reportURL)
        setStatus("Report draft opened")
    }

    func clearHistory() {
        recentPages = []
        historyStore.save([])
        setStatus("History cleared")
    }

    func toggleCurrentLater() {
        guard let currentURL else {
            return
        }

        let currentURLString = PlainNewsArticle.normalizedURLString(currentURL)
        if let existingItem = laterItems.first(where: { item in
            let itemURLString = PlainNewsArticle.normalizedURLString(item.url)
            return itemURLString == currentURLString || laterReadingSequence.containsActiveURL(item.url)
        }) {
            laterItems = laterStore.remove(existingItem, from: laterItems)
            if laterReadingSequence.containsActiveURL(existingItem.url) {
                clearLaterNavigation()
            }
            setStatus("Removed from Later")
            return
        }

        let item = LaterItem(
            url: currentURL,
            title: currentDocument?.title,
            addedAt: Date()
        )
        laterItems = laterStore.add(item, to: laterItems)
        setStatus("Saved for Later")
    }

    func removeFromLater(_ item: LaterItem) {
        laterItems = laterStore.remove(item, from: laterItems)
        if laterReadingSequence.containsActiveURL(item.url) {
            clearLaterNavigation()
        }
        setStatus("Removed from Later")
    }

    func updateLaterTags(_ item: LaterItem, tags: [String]) {
        guard let index = laterItems.firstIndex(where: { $0.url == item.url }) else {
            return
        }

        laterItems[index] = laterItems[index].withTags(tags)
        laterStore.save(laterItems)
        setStatus("Later tags updated")
    }

    func updateCurrentReadingProgress(_ progress: Double) {
        guard let currentURL else {
            return
        }

        let normalized = PlainNewsArticle.normalizedURLString(currentURL)
        guard let index = laterItems.firstIndex(where: { PlainNewsArticle.normalizedURLString($0.url) == normalized }) else {
            return
        }

        let clamped = LaterItem.clampedProgress(progress)
        guard abs(laterItems[index].readingProgress - clamped) >= 0.01 ||
            laterItems[index].lastReadAt == nil else {
            return
        }

        laterItems[index] = laterItems[index].withReadingProgress(clamped)
        laterStore.save(laterItems)
    }

    func clearLater() {
        laterItems = []
        clearLaterNavigation()
        laterStore.save([])
        setStatus("Later cleared")
    }

    func saveQuote(_ text: String) {
        let normalized = normalizedQuoteText(text)
        saveNormalizedQuote(normalized)
    }

    func saveQuoteBlocks(_ texts: [String]) {
        let normalized = normalizedQuoteBlocks(texts)
        saveNormalizedQuote(normalized)
    }

    private func saveNormalizedQuote(_ normalized: String) {
        guard !normalized.isEmpty,
              let document = currentDocument else {
            return
        }

        let item = QuoteItem(
            text: normalized,
            sourceURL: document.finalURL,
            sourceTitle: document.title,
            siteName: document.siteName,
            savedAt: Date()
        )
        quoteItems = quoteStore.add(item, to: quoteItems)
        setStatus("Quote saved to Quotes")
    }

    private func normalizedQuoteBlocks(_ texts: [String]) -> String {
        texts
            .flatMap(quoteParagraphs(from:))
            .map(normalizedQuoteParagraph(_:))
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }

    private func normalizedQuoteText(_ text: String) -> String {
        quoteParagraphs(from: text)
            .map(normalizedQuoteParagraph(_:))
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }

    private func quoteParagraphs(from text: String) -> [String] {
        let paragraphBreak = "\u{2029}"
        let normalized = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .replacingOccurrences(of: "[ \\t\\f\\v]*\\n[ \\t\\f\\v]*\\n+[ \\t\\f\\v]*", with: paragraphBreak, options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return normalized
            .components(separatedBy: paragraphBreak)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    private func normalizedQuoteParagraph(_ text: String) -> String {
        text
            .replacingOccurrences(of: "[ \\t\\f\\v]*\\n[ \\t\\f\\v]*", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "[ \\t\\f\\v]+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func removeQuote(_ item: QuoteItem) {
        quoteItems = quoteStore.remove(item, from: quoteItems)
        setStatus("Quote removed")
    }

    func clearQuotes() {
        quoteItems = []
        quoteStore.save([])
        setStatus("Quotes cleared")
    }

    func copyQuote(_ item: QuoteItem) {
        copyToPasteboard(markdown(for: item))
        setStatus("Quote copied")
    }

    func updateQuoteMetadata(_ item: QuoteItem, note: String?, tags: [String]) {
        guard let index = quoteItems.firstIndex(where: { $0.id == item.id }) else {
            return
        }

        quoteItems[index] = quoteItems[index].withMetadata(note: note, tags: tags)
        quoteStore.save(quoteItems)
        setStatus("Quote updated")
    }

    func exportQuotes() {
        guard !quoteItems.isEmpty else {
            setStatus("Quotes are empty")
            return
        }

        let panel = NSSavePanel()
        panel.title = "Export Quotes"
        panel.nameFieldStringValue = "Plain Quotes.md"
        if let markdownType = UTType(filenameExtension: "md") {
            panel.allowedContentTypes = [markdownType, .plainText]
        } else {
            panel.allowedContentTypes = [.plainText]
        }
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        do {
            try quotesMarkdown().write(to: url, atomically: true, encoding: .utf8)
            setStatus("Quotes exported")
        } catch {
            setStatus("Could not export Quotes")
        }
    }

    func loadPreviousLaterItem() {
        guard canGoToPreviousLaterItem,
              let index = activeLaterIndex else {
            return
        }
        loadLaterItem(laterItems[index - 1])
    }

    func loadNextLaterItem() {
        guard canGoToNextLaterItem,
              let index = activeLaterIndex else {
            return
        }
        loadLaterItem(laterItems[index + 1])
    }

    func isNewsItemInLater(_ item: PlainNewsDigestItem) -> Bool {
        isURLInLater(item.article.url)
    }

    var laterURLStrings: Set<String> {
        Set(laterItems.map { PlainNewsArticle.normalizedURLString($0.url) })
    }

    var newsReturnScrollTargetID: String? {
        newsReturnNavigation.returnAnchorID
    }

    var newsReturnScrollRestoreKey: String? {
        guard let returnAnchorID = newsReturnNavigation.returnAnchorID else {
            return nil
        }
        return "\(newsScrollRestoreCounter)-\(returnAnchorID)"
    }

    var newsReturnScrollOffset: CGFloat {
        newsPendingScrollRestoreOffset ?? newsScrollOffset
    }

    func updateNewsScrollOffset(_ offset: CGFloat) {
        let normalizedOffset = max(0, offset)
        newsScrollOffset = normalizedOffset
        if normalizedOffset > 1 {
            newsPendingScrollRestoreOffset = nil
        }
    }

    func saveNewsItemForLater(_ item: PlainNewsDigestItem) {
        guard !isNewsItemInLater(item) else {
            setStatus("Already saved for Later")
            return
        }

        let laterItem = LaterItem(
            url: item.article.url,
            title: item.article.title,
            addedAt: Date()
        )
        laterItems = laterStore.add(laterItem, to: laterItems)
        setStatus("Saved for Later")
    }

    func addNewsSource(
        name: String,
        urlString: String,
        kind: PlainNewsSourceKind,
        categories: [PlainNewsCategory]
    ) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallbackName = trimmedName.isEmpty ? "Untitled source" : trimmedName

        guard let url = normalizedNewsURL(from: urlString) else {
            newsErrorMessage = "Use a valid RSS or web URL."
            return
        }

        let normalizedURL = PlainNewsArticle.normalizedURLString(url)
        guard !newsSources.contains(where: { PlainNewsArticle.normalizedURLString($0.url) == normalizedURL }) else {
            newsErrorMessage = "That source is already in Plain News."
            return
        }

        newsSources.append(PlainNewsSource(name: fallbackName, url: url, kind: kind, categories: categories))
        newsStore.saveSources(newsSources)
        newsErrorMessage = nil
        setStatus("News source added")
    }

    func addNewsPreset(_ source: PlainNewsSource) {
        let normalizedURL = PlainNewsArticle.normalizedURLString(source.url)
        guard !newsSources.contains(where: { PlainNewsArticle.normalizedURLString($0.url) == normalizedURL }) else {
            newsErrorMessage = "That source is already in Plain News."
            return
        }

        newsSources.append(source)
        newsStore.saveSources(newsSources)
        newsErrorMessage = nil
        setStatus("News source added")
    }

    func toggleNewsSource(_ source: PlainNewsSource) {
        guard let index = newsSources.firstIndex(where: { $0.id == source.id }) else {
            return
        }

        newsSources[index].isEnabled.toggle()
        newsStore.saveSources(newsSources)
    }

    func removeNewsSource(_ source: PlainNewsSource) {
        newsSources.removeAll { $0.id == source.id }
        newsStore.saveSources(newsSources)
        setStatus("News source removed")
    }

    func clearNewsDigest() {
        if isNewsRunning {
            cancelPlainNews()
        }
        newsDigest = nil
        newsProgress = nil
        newsErrorMessage = nil
        newsScrollOffset = 0
        newsPendingScrollRestoreOffset = nil
    }

    func runPlainNews() {
        guard !isNewsRunning else {
            return
        }

        let enabledSources = newsSources.filter(\.isEnabled)
        guard !enabledSources.isEmpty else {
            newsErrorMessage = "Add or enable at least one source."
            return
        }

        var pipeline = newsPipeline
        let window = newsWindow
        let interests = newsInterestProfile
        let useAppleAI = newsUseAppleAI
        let resultLimit = newsLimitsResults ? newsResultLimit : Int.max / 4
        pipeline.maxDigestItems = resultLimit
        pipeline.maxAssessedArticles = newsLimitsResults ? max(36, resultLimit * 3) : Int.max / 4
        pipeline.intelligence = useAppleAI ? PlainNewsIntelligenceFactory.preferred() : HeuristicPlainNewsIntelligence()
        isNewsRunning = true
        newsDigest = nil
        newsErrorMessage = nil
        newsScrollOffset = 0
        newsPendingScrollRestoreOffset = nil
        newsProgress = PlainNewsProgress(stage: .collecting, message: "Collecting sources", completed: 0, total: enabledSources.count)
        state = .news

        newsTask?.cancel()
        newsTask = Task {
            let digest = await pipeline.run(
                sources: enabledSources,
                window: window,
                interestProfile: interests
            ) { progress in
                await MainActor.run {
                    self.newsProgress = progress
                }
            }

            guard !Task.isCancelled else {
                self.isNewsRunning = false
                self.newsProgress = nil
                self.newsTask = nil
                self.setStatus("Plain News cancelled")
                return
            }

            self.newsDigest = digest
            self.isNewsRunning = false
            self.newsProgress = nil
            self.newsTask = nil
            self.setStatus("Plain News ready")
        }
    }

    func cancelPlainNews() {
        guard isNewsRunning else {
            return
        }

        newsTask?.cancel()
        newsTask = nil
        isNewsRunning = false
        newsProgress = nil
        setStatus("Plain News cancelled")
    }

    func openNewsItem(_ item: PlainNewsDigestItem) {
        newsPendingScrollRestoreOffset = newsScrollOffset
        newsScrollRestoreCounter += 1
        newsReturnNavigation.prepareForOpen(returnAnchorID: item.id)
        openLink(item.article.url)
    }

    func exportLater() {
        guard !laterItems.isEmpty else {
            setStatus("Later is empty")
            return
        }

        let panel = NSSavePanel()
        panel.title = "Export Later"
        panel.nameFieldStringValue = "Plain Later.md"
        if let markdownType = UTType(filenameExtension: "md") {
            panel.allowedContentTypes = [markdownType, .plainText]
        } else {
            panel.allowedContentTypes = [.plainText]
        }
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else {
            return
        }

        do {
            try laterMarkdown().write(to: url, atomically: true, encoding: .utf8)
            setStatus("Later exported")
        } catch {
            setStatus("Could not export Later")
        }
    }

    func importLater() {
        let panel = NSOpenPanel()
        panel.title = "Import Later"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        if let markdownType = UTType(filenameExtension: "md") {
            panel.allowedContentTypes = [markdownType, .plainText]
        } else {
            panel.allowedContentTypes = [.plainText]
        }

        guard panel.runModal() == .OK,
              let url = panel.url else {
            return
        }

        do {
            let text = try String(contentsOf: url, encoding: .utf8)
            let imported = importedLaterItems(from: text)
            guard !imported.isEmpty else {
                setStatus("No links found")
                return
            }

            var values = laterItems
            for item in imported.reversed() {
                values = laterStore.add(item, to: values)
            }
            laterItems = values
            setStatus("Imported \(imported.count) Later item\(imported.count == 1 ? "" : "s")")
        } catch {
            setStatus("Could not import Later")
        }
    }

    func clearCache() {
        do {
            try imageCache.clear()
            setStatus("Image cache cleared")
        } catch {
            setStatus("Could not clear image cache")
        }
    }

    func saveImage(_ image: ImageRef) {
        guard let localPath = image.localPath else {
            setStatus("Image is not available locally")
            return
        }

        let panel = NSSavePanel()
        panel.title = "Save Image"
        panel.nameFieldStringValue = imageDownloadName(for: image)
        let extensionHint = nonEmpty(localPath.pathExtension) ?? image.sourceURL.pathExtension
        if let type = UTType(filenameExtension: extensionHint) {
            panel.allowedContentTypes = [type]
        }

        guard panel.runModal() == .OK,
              let destination = panel.url else {
            return
        }

        do {
            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }
            try FileManager.default.copyItem(at: localPath, to: destination)
            setStatus("Image saved")
        } catch {
            setStatus("Could not save image")
        }
    }

    func copyCleanText() {
        guard let currentDocument else {
            return
        }
        copyToPasteboard(exporter.plainText(from: currentDocument))
        setStatus("Clean text copied")
    }

    func copyMarkdown() {
        guard let currentDocument else {
            return
        }
        copyToPasteboard(exporter.markdown(from: currentDocument))
        setStatus("Markdown copied")
    }

    private func load(_ input: String) async {
        statusMessage = nil
        let loadingURL = URL(string: input)
        state = .loading(loadingURL)

        do {
            let document = try await pipeline.load(input, fetchImages: showsImages)
            applyLoadedDocument(document)
        } catch {
            newsReturnNavigation.failLoad()
            state = .failed(
                ReaderFailure(
                    url: loadingURL,
                    title: "Could not load this page",
                    message: error.localizedDescription
                )
            )
        }
    }

    private func applyLoadedDocument(_ document: DocumentModel) {
        if let currentIndex {
            documents = Array(documents.prefix(currentIndex + 1))
        }

        documents.append(document)
        currentIndex = documents.count - 1
        if let currentIndex {
            newsReturnNavigation.completeLoad(documentIndex: currentIndex)
        }
        address = document.finalURL.absoluteString
        state = .loaded(document)

        let item = HistoryItem(
            url: document.finalURL,
            title: document.title,
            visitedAt: Date()
        )
        recentPages = historyStore.add(item, to: recentPages)
    }

    private func copyToPasteboard(_ text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    private func markdown(for item: QuoteItem) -> String {
        let note = item.note.map { "\n\nNote: \($0)" } ?? ""
        let tags = item.tags.isEmpty ? "" : "\nTags: \(item.tags.map { "#\($0)" }.joined(separator: " "))"

        return """
        \(markdownQuoteText(item.text))

        Source: [\(item.sourceTitle ?? item.sourceURL.absoluteString)](\(item.sourceURL.absoluteString))
        Saved: \(item.savedAt.formatted(date: .abbreviated, time: .shortened))
        \(note)\(tags)
        """
    }

    private func markdownQuoteText(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { line in
                line.isEmpty ? ">" : "> \(line)"
            }
            .joined(separator: "\n")
    }

    private func quotesMarkdown() -> String {
        quoteItems
            .sorted { $0.savedAt > $1.savedAt }
            .map(markdown(for:))
            .joined(separator: "\n\n---\n\n")
    }

    private func shouldOpenOutsidePlain(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else {
            return false
        }
        return scheme != "http" && scheme != "https"
    }

    private func imageDownloadName(for image: ImageRef) -> String {
        let sourceName = nonEmpty(image.sourceURL.lastPathComponent)
        let localName = image.localPath.flatMap { nonEmpty($0.lastPathComponent) }
        let fallback = image.mimeType?.lowercased().contains("png") == true ? "image.png" : "image.jpg"
        return sourceName ?? localName ?? fallback
    }

    private func nonEmpty(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private var canReturnToNewsFromCurrentSurface: Bool {
        switch state {
        case .loaded:
            return newsReturnNavigation.canReturnFromLoadedDocument(currentIndex: currentIndex)
        case .failed:
            return newsReturnNavigation.canReturnFromFailure
        case .idle, .loading, .news, .quotes:
            return false
        }
    }

    private func clearNewsReturn() {
        newsReturnNavigation.clear()
        newsPendingScrollRestoreOffset = nil
        newsScrollRestoreCounter = 0
    }

    private var laterURLs: [URL] {
        laterItems.map(\.url)
    }

    private var activeLaterIndex: Int? {
        laterReadingSequence.activeIndex(in: laterURLs)
    }

    private var canNavigateLaterItems: Bool {
        switch state {
        case .loaded, .failed:
            return true
        case .idle, .loading, .news, .quotes:
            return false
        }
    }

    private func loadLaterItem(_ item: LaterItem) {
        clearNewsReturn()
        laterReadingSequence.activate(url: item.url)
        address = item.url.absoluteString
        Task {
            await load(item.url.absoluteString)
        }
    }

    private func clearLaterNavigation() {
        laterReadingSequence.clear()
    }

    private func isURLInLater(_ url: URL) -> Bool {
        let normalized = PlainNewsArticle.normalizedURLString(url)
        return laterItems.contains { item in
            PlainNewsArticle.normalizedURLString(item.url) == normalized
        }
    }

    private func makeReportIssueURL() -> URL? {
        guard let currentURL else {
            return nil
        }

        var components = URLComponents()
        components.scheme = "mailto"
        components.path = "hello@browseplain.com"
        components.queryItems = [
            URLQueryItem(name: "subject", value: "Plain page issue: \(currentURL.host(percentEncoded: false) ?? currentURL.absoluteString)"),
            URLQueryItem(name: "body", value: reportIssueBody(for: currentURL))
        ]
        return components.url
    }

    private func reportIssueBody(for url: URL) -> String {
        var pageDetails = [
            "URL: \(url.absoluteString)",
            "address input: \(address)"
        ]

        switch state {
        case .loaded(let document):
            pageDetails.append("title: \(document.title ?? "Untitled")")
            pageDetails.append("extraction quality: \(document.extractionQuality.rawValue)")
            pageDetails.append("elements: \(document.elements.count)")
            pageDetails.append("images: \(document.images.count)")
            pageDetails.append("headings: \(document.elements.headingCount)")
        case .failed(let failure):
            pageDetails.append("failure: \(failure.title)")
            pageDetails.append("message: \(failure.message)")
        case .loading, .idle, .news, .quotes:
            break
        }

        let sections = [
            "Plain had trouble with this page.",
            "Page: \(pageDetails.joined(separator: "; ")).",
            "Plain context: images enabled: \(showsImages ? "yes" : "no"); app version: \(appVersionString); macOS: \(ProcessInfo.processInfo.operatingSystemVersionString).",
            "What looked wrong: none yet.",
            "What did you expect: none yet.",
            "Screenshot attached: none."
        ]

        return sections.joined(separator: " ")
    }

    private var appVersionString: String {
        let version = appShortVersion
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String

        switch (version, build) {
        case let (version?, build?):
            return "\(version) (\(build))"
        case let (version?, nil):
            return version
        default:
            return "development"
        }
    }

    private var appShortVersion: String? {
        guard let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String else {
            return nil
        }

        let trimmed = version.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private func laterMarkdown() -> String {
        let rows = laterItems.map { item in
            let trimmedTitle = item.title?.trimmingCharacters(in: .whitespacesAndNewlines)
            let fallbackTitle = item.url.absoluteString
            let label = (trimmedTitle?.isEmpty == false ? trimmedTitle! : fallbackTitle)
                .replacingOccurrences(of: "[", with: "\\[")
                .replacingOccurrences(of: "]", with: "\\]")
            let tags = item.tags.isEmpty ? "" : " \(item.tags.map { "#\($0)" }.joined(separator: " "))"
            let progress = item.readingProgress > 0 ? " <!-- plain-progress:\(String(format: "%.2f", item.readingProgress)) -->" : ""

            return "- [\(label)](\(item.url.absoluteString))\(tags)\(progress)"
        }

        return """
        # Plain Later

        \(rows.joined(separator: "\n"))

        """
    }

    private func importedLaterItems(from text: String) -> [LaterItem] {
        var items: [LaterItem] = []
        var seen = Set<String>()
        let markdownPattern = #"\[([^\]]+)\]\((https?://[^\s)]+)\)(.*)"#
        let bareURLPattern = #"(https?://[^\s<>)]+)"#

        for line in text.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else {
                continue
            }

            let parsed: (title: String?, url: URL, trailing: String)?
            if let match = regexMatch(pattern: markdownPattern, in: trimmed),
               match.count >= 4,
               let url = URL(string: match[2]) {
                parsed = (match[1], url, match[3])
            } else if let match = regexMatch(pattern: bareURLPattern, in: trimmed),
                      match.count >= 2,
                      let url = URL(string: match[1]) {
                parsed = (nil, url, trimmed)
            } else {
                parsed = nil
            }

            guard let parsed else {
                continue
            }

            let normalizedURL = PlainNewsArticle.normalizedURLString(parsed.url)
            guard !seen.contains(normalizedURL) else {
                continue
            }
            seen.insert(normalizedURL)

            let tags = parsed.trailing
                .split(whereSeparator: \.isWhitespace)
                .map(String.init)
                .filter { $0.hasPrefix("#") }
            let progress = importedProgress(from: parsed.trailing)
            items.append(LaterItem(
                url: parsed.url,
                title: parsed.title,
                addedAt: Date(),
                tags: tags,
                readingProgress: progress
            ))
        }

        return items
    }

    private func importedProgress(from value: String) -> Double {
        guard let match = regexMatch(pattern: #"plain-progress:([0-9.]+)"#, in: value),
              match.count >= 2,
              let progress = Double(match[1]) else {
            return 0
        }

        return LaterItem.clampedProgress(progress)
    }

    private func regexMatch(pattern: String, in value: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }

        let nsRange = NSRange(value.startIndex..<value.endIndex, in: value)
        guard let match = regex.firstMatch(in: value, range: nsRange) else {
            return nil
        }

        return (0..<match.numberOfRanges).map { index in
            let range = match.range(at: index)
            guard let swiftRange = Range(range, in: value) else {
                return ""
            }
            return String(value[swiftRange])
        }
    }

    private func setStatus(_ message: String) {
        statusMessage = message
        Task {
            try? await Task.sleep(for: .seconds(2))
            if statusMessage == message {
                statusMessage = nil
            }
        }
    }

    private func normalizedNewsURL(from value: String) -> URL? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return nil
        }

        if let url = URL(string: trimmed),
           let scheme = url.scheme?.lowercased(),
           scheme == "http" || scheme == "https" {
            return url
        }

        return URL(string: "https://\(trimmed)")
    }
}

private extension Array where Element == DocumentElement {
    var headingCount: Int {
        filter { element in
            if case .heading = element {
                return true
            }
            return false
        }
        .count
    }
}
