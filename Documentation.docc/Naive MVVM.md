# Naive MVVM
Struktur `Model - ViewModel - View` di mana View memegang instansi ViewModel secara langsung.

## Masalah

Dapat dilihat UserListView langsung menggunakan instance dari ViewModel. Ketika Anda ingin menguji ViewState lainnya seperti `.error` — Anda harus mengubah implementasi langsung dari file UserListViewModel. 

```swift
class UserListViewModel: ObservableObject {
    @Published var state: ViewState<[User]> = .error("Hi Aku error") // Harus mengubah ini secara manual
    
    func loadUsers() async {
        state = .loading
        
        do {
            try await Task.sleep(for: .seconds(2))
            let users = [
                User(id: UUID(), name: "Alice", email: "alice@example.com"),
                User(id: UUID(), name: "Bob",   email: "bob@example.com"),
            ]
            state = .loaded(users)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
```

### Solusi

Bagaimana jika kita bisa mengganti-ganti implementasi ViewModel tanpa harus menyentuh implementasi utama?

Kita dapat menggunakan sifat dari Protocol-Oriented Programming! daripada menggunakan instance langsung ViewModel pada View, kita bisa berjanji pada View bahwa ViewModel akan mengimplementasikan fungsi-fungsi yang akan dimiliki oleh UserListViewModel

```swift
protocol UserListViewModelProtocol: ObservableObject {
    var state : ViewState<[User]> { get set }
    func loadUsers() async
}

@MainActor
class UserListViewModel: UserListViewModelProtocol {
    @Published var state: ViewState<[User]> = .idle

    func loadUsers() async {
        state = .loading

        // Simulate a network request
        do {
            try await Task.sleep(for: .seconds(2))

            let users = [
                User(id: UUID(), name: "Alice", email: "alice@example.com"),
                User(id: UUID(), name: "Bob",   email: "bob@example.com"),
            ]
            state = .loaded(users)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
``` 

Sekarang View dapat diimplementasikan seperti ini:

```swift

// Kita berjanji pada UserListView bahwa viewModel akan conforms ke UserListViewModelProtocol
struct UserListView<ViewModel: UserListViewModelProtocol>: View {
    @ObservedObject private var viewModel: ViewModel
    
    init(viewModel: ViewModel) {
        self.viewModel = viewModel
    }
}
```

Sehingga kita dapat mensimulasikan state lain dengan berikut (mudahnya anda dapat test di Preview):

```swift
class MockUserViewModel: UserListViewModelProtocol {
    @Published var state: ViewState<[User]> = .error("error")

    func loadUsers() async {
    }
}

return UserListView(viewModel: MockUserViewModel())
```

### Pesan Author

Berhati-hatilah pada `@ObservedObject`, baca [State Object vs ObservedObject by Donny Wals](https://www.donnywals.com/stateobject-vs-observedobject-understanding-the-difference/)
