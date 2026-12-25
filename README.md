<p align="center">
  <img src="docs/images/icon.png" width="96" alt="App icon: an open book">
</p>

<h1 align="center">Book Finder</h1>

<p align="center">
  Search millions of books from <a href="https://openlibrary.org">Open Library</a> on your iPhone.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-15%2B-1C3F60" alt="iOS 15 or later">
  <img src="https://img.shields.io/badge/Swift-5-F05138" alt="Swift 5">
  <img src="https://img.shields.io/badge/UI-UIKit-2396F3" alt="UIKit">
  <img src="https://img.shields.io/badge/architecture-MVP%20%2B%20Coordinator-555" alt="MVP with a coordinator">
  <img src="https://img.shields.io/badge/dependencies-none-2EA44F" alt="No dependencies">
</p>

## Screenshots

| Start | Search results | Details | Related documents |
| :---: | :---: | :---: | :---: |
| <img src="docs/images/start.png" width="200" alt="Start screen with an empty search field"> | <img src="docs/images/results.png" width="200" alt="Search results with covers, authors and years"> | <img src="docs/images/details.png" width="200" alt="Details screen with title, author and covers"> | <img src="docs/images/related.png" width="200" alt="Other documents by the same author"> |

## Features

- **Search as you type.** The app waits for a short pause before asking, so it doesn't send a request for every letter. Each result shows its cover, authors and first publication year.
- **Endless scrolling.** The next results load shortly before you reach the end of the list.
- **Details** with the title, authors, and up to five ISBNs with their covers.
- **Related documents.** Tap a title or an author to find more like it.
- **Clear messages** when there are no results, no connection or an error, with a way to try again.
- **Dark Mode, Dynamic Type** and VoiceOver hints.

## Getting started

1. Clone the repository.
2. Open `BookFinder.xcodeproj` in Xcode.
3. Choose an iPhone simulator and press **⌘R**.

There is nothing else to install. To run on a real iPhone, choose your own team under *Signing & Capabilities*.

## Architecture

The app uses **MVP** (Model–View–Presenter), with a **coordinator** for navigation.

```mermaid
flowchart LR
    Coordinator[AppCoordinator] -->|builds| View
    View[View controller] -->|user actions| Presenter
    Presenter -->|what to show| View
    Presenter -->|asks for data| Interactor
    Presenter -->|where to go| Coordinator
    Interactor --> Client[NetworkClient]
    Client --> API[(Open Library)]
```

| Part | Its one job |
| --- | --- |
| **View controller** | Draws what it is given and reports taps. Makes no decisions. |
| **Presenter** | Makes the decisions and prepares text for display. Has no UIKit code, so it is easy to test. |
| **Interactor** | Fetches the search results. |
| **Coordinator** | Builds the screens and moves between them, so no screen knows about another. |
| **Network client** | Sends requests, decodes the answers and turns failures into clear errors. |

Practices followed throughout:

- Parts talk to each other through protocols, and receive what they need when they are created.
- Presenters hold their view and router weakly, so closed screens are freed from memory.
- Each screen state is a single value (`idle`, `loading`, `results`, `empty`, `failed`), so states can't conflict.
- Starting a new search cancels the old one, and late answers are ignored.
- Everything is as private as it can be, and classes are `final`.

### How paging works

Open Library pages its search results by page number and has no cursor, so the app covers the usual weak points of that approach:

- The next page is requested 10 rows before the end, and never twice at the same time.
- The total number of matches decides when to stop.
- A document that appears on two pages is shown once.
- If a page fails, the results stay on screen with a button to try again. Scrolling doesn't repeat the failed request.

## Project structure

```text
BookFinder
├── Application          App start and AppCoordinator
├── Modules
│   ├── Search           Search screen: presenter, interactor, models, views
│   └── DocumentDetails  Details screen: presenter, views
├── Network              Endpoints, network client, image loading and caching
├── Utilities            Debouncer and table view helpers
└── Resources            Icon, colours, launch screen
BookFinderTests          Unit tests
BookFinderUITests        Launch test
```

## Tests

Press **⌘U** to run them. The unit tests cover searching, typing pauses, paging, cancelling, error handling, display text, navigation requests, URLs and decoding. They use stand-ins for the network, so they need no connection.

## API

| Purpose | Address |
| --- | --- |
| Search | `https://openlibrary.org/search.json` with `q`, `title` or `author` |
| Result cover | `https://covers.openlibrary.org/b/id/<cover id>-M.jpg` |
| Edition cover | `https://covers.openlibrary.org/b/isbn/<isbn>-L.jpg` |

Book data and covers come from [Open Library](https://openlibrary.org/developers/api), a project of the Internet Archive.
