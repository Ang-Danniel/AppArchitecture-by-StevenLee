# MVVM dengan Protocol
Struktur `Model - ViewModel - View` namun ViewModel diakses lewat Protocol, sehingga View tidak memegang implementasi UserListViewModel secara langsung.

## Masalah
Masalah baru muncul ketika kita menambahkan UserDetailView yang bersarang di dalam UserListView. Perhatikan kode berikut:
```swift
Group {}
.navigationTitle("Users")
.task { await viewModel.loadUsers() }
.sheet(item: $selectedUser) { user in
    // Here we push other view
    UserDetailView(viewModel: UserDetailViewModel(user: user))
}
```

Andaikan kita ingin melakukan testing skenario berbeda pada UserDetailViewModel. Kita harus membuat UserDetailViewModel berdiri sendiri di dalam Preview seperti berikut:

```swift
#Preview("Detail") {
@MainActor
    class MockUserDetailViewModel: UserDetailViewModelProtocol {
        let user = User(id: UUID(), name: "Alice", email: "alice@example.com")
        @Published var isFavorite: Bool = false
        
        func toggleFavorite() { isFavorite.toggle() }
    }
    return UserDetailView(viewModel: MockUserDetailViewModel())
}
```

Namun kita tidak dapat membuat skenario di mana Mock diatas masuk ke dalam UserListView

```swift
#Preview("List — detail sudah favorited") {
    @MainActor
    class MockUserViewModel: UserViewModelProtocol {
       @Published var state: ViewState<[User]> = .loaded([User(id: UUID(), name: "Alice", email: "alice@example.com")])
       func loadUsers() async {}
    }
        
    // Saya mau preview ini otomatis buka sheet dengan isFavorite = true,
    // supaya reviewer langsung lihat tombol "Unfavorite" tanpa tap manual.
    // Tapi tidak ada satupun parameter di init UserListView untuk menyisipkan itu —
    // .sheet di dalam body SELALU memanggil UserDetailViewModel(user:) yang asli,
    // isFavorite SELALU mulai dari false.
    return UserListView(viewModel: MockUserViewModel())
}    
```

### Solusi

Kita dapat melakukan abstraksi lagi! Kita dapat membuat class UserDetailFactory yang memiliki function-function yang dibutuhkan untuk membangun View.

Contoh UserDetailFactory:
```swift
protocol UserDetailBuildable {
    associatedtype Screen: View
    associatedtype CellContent: View
    @ViewBuilder @MainActor func build(user: User) -> Screen
    @ViewBuilder @MainActor func buildCell(user: User, onTap: @escaping () -> Void) -> CellContent
}

class UserDetailFactory: UserDetailBuildable {
    private let cellFactory = UserCellFactory()
    
    @ViewBuilder @MainActor func build(user: User) -> some View {
        let viewModel: some UserDetailViewModelProtocol = UserDetailViewModel(user: user)
        UserDetailView(viewModel: viewModel)
    }
    
    @ViewBuilder @MainActor func buildCell(user: User, onTap: @escaping () -> Void) -> some View {
        cellFactory.buildCell(user: user, onTap: onTap)
    }
}
```

Dengan begitu, kita dapat membuat View untuk UserDetail seperti ini:
```swift
struct UserListView<ViewModel: UserViewModelProtocol, Factory: UserDetailBuildable>: View {
    @ObservedObject private var viewModel: ViewModel
    @State private var selectedUser: User?
    private let factory: Factory
    
    init(viewModel: ViewModel, factory: Factory) {
        self.viewModel = viewModel
        self.factory = factory
    }
    
    var body: some View {
        Group {}
        .navigationTitle("Users")
        .task { await viewModel.loadUsers() }
        .sheet(item: $selectedUser) { user in
            factory.build(user: user) // Tinggal dipanggil seperti ini saja!
        }
    }
}
```

Kemudian Anda bisa melakukan testing pada Preview seperti ini:
```swift
#Preview("List") {
    @MainActor
    class MockUserDetailViewModel: UserDetailViewModelProtocol {
        let user = User(id: UUID(), name: "Alice", email: "alice@example.com")
        @Published var isFavorite: Bool = false
        
        func toggleFavorite() { isFavorite.toggle() }
    }
        
    @MainActor
    class MockUserViewModel: UserViewModelProtocol {
        @Published var state: ViewState<[User]> = .loaded([User(id: UUID(), name: "Alice", email: "alice@example.com"), User(id: UUID(), name: "Bob",   email: "bob@example.com"),])
                                                           
        func loadUsers() async {}
    }
        
    @MainActor
    class MockUserDetailFactory: UserDetailBuildable {
        private let cellFactory = UserCellFactory()
        
        @ViewBuilder @MainActor func build(user: User) -> some View {
            UserDetailView(viewModel: MockUserDetailViewModel())
        }
        
        @ViewBuilder @MainActor func buildCell(user: User, onTap: @escaping () -> Void) -> some View {
            cellFactory.buildCell(user: user, onTap: onTap)
        }
    }
    return UserListView(viewModel: MockUserViewModel(), factory: MockUserDetailFactory())
}
```
