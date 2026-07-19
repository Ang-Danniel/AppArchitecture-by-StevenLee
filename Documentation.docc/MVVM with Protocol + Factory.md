# MVVM dengan Protocol + Factory
Struktur sebelumnya sudah menyelesaikan masalah construction (lewat Buildable + Factory) dan masalah testability per-fitur (lewat Mock ViewModel di Preview). 

## Masalah
Masalah baru muncul ketika ada state yang harus dibagi lintas fitur — dalam kasus ini status favorit seorang User. 

Anggap kita menambahkan FavoritesService untuk menyimpan siapa saja user yang di-favorite. Reaksi paling wajar: masing-masing Factory membuat instance-nya sendiri, persis seperti sebelumnya mereka membuat ViewModel sendiri di dalam build/buildCell:

```swift
class UserCellFactory: UserCellBuildable {
    private let favoritesService = FavoritesService()   // dibuat sendiri di sini
    
    @ViewBuilder func buildCell(user: User, isFavorite: Bool, onTap: @escaping () -> Void) -> some View {
        let viewModel: some UserCellViewModelProtocol = UserCellViewModel(user: user, isFavorite: isFavorite, onTap: onTap)
        UserCellView(viewModel: viewModel)
    }
}

class UserListFactory: UserListBuildable {
    private lazy var cellFactory = UserCellFactory()
    
    init() {}
    
    @ViewBuilder func buildDetail(user: User) -> some View {
        let viewModel: some UserDetailViewModelProtocol = UserDetailViewModel(user: user, favoritesService: FavoritesService())
        UserDetailView(viewModel: viewModel)
    }
} 
```
Sekarang andaikan kita ingin menulis Preview untuk skenario spesifik: "List di mana Bob sudah di-favorite sejak awal" supaya user langsung lihat ikon hati tanpa perlu tap manual satu-satu.


```swift
#Preview("List — Bob sudah favorit") {
    @MainActor
    class MockUserViewModel: UserViewModelProtocol {
        @Published var state: ViewState<[User]> = .loaded([
            User(id: UUID(), name: "Alice", email: "alice@example.com"),
            User(id: UUID(), name: "Bob",   email: "bob@example.com"),
        ])
        func loadUsers() async {}
    }

    // Saya mau Bob langsung tampil dengan ikon hati merah di preview ini,
    // atau bahkan cuma mau pakai fake FavoritesService yang selalu return true
    // supaya bisa cek tampilan ikonnya tanpa peduli logic penyimpanan asli.
    // Tapi FavoritesService() dibuat SENDIRI di dalam UserCellFactory dan
    // UserListFactory — tidak ada satupun parameter di init keduanya untuk
    // menyisipkan instance lain, apalagi stub/mock.
    let factory = UserListFactory()   // ← init-nya tidak menerima apapun soal favorit
    return UserListView(viewModel: MockUserViewModel(), factory: factory)
}    
```

Tidak ada satu baris pun yang bisa ditambahkan di dalam blok #Preview ini untuk mencapai skenario itu. FavoritesService() terkubur di dalam constructor UserCellFactory dan UserListFactory — persis pola masalah yang sama sejak artikel "Naive MVVM" pertama, cuma sekarang muncul satu layer lebih dalam: bukan lagi di ViewModel, tapi di dependency yang dipakai Factory untuk membangun ViewModel itu.

### Solusi

Kita butuh cara menyalurkan satu instance FavoritesService yang sama ke setiap Factory, tanpa membuat mereka saling coupling langsung satu sama lain (Cell tidak boleh tahu soal List, misalnya) dan tanpa lempar service itu lewat singleton global. Pola yang dipakai di sini: setiap fitur mendeklarasikan Dependency — protocol yang bilang "ini yang saya butuh dari luar" — dan Component yang menerima dependency dari parent lalu meneruskannya ke Factory-nya sendiri.

Contoh Depedensi yang diperlukan oleh Cell:
```swift
@MainActor
protocol UserCellDependency {
    var favoritesService: FavoritesService { get }
}

@MainActor
class UserCellComponent: UserCellDependency {
    let favoritesService: FavoritesService

    init(dependency: UserCellDependency) {
        self.favoritesService = dependency.favoritesService
    }
}
```

UserCellFactory sekarang menerima UserCellComponent lewat init, bukan membuat FavoritesService sendiri:

```swift
@MainActor
class UserCellFactory: UserCellBuildable {
    private let component: UserCellComponent
    
    init(component: UserCellComponent) {
        self.component = component
    }
    
    @ViewBuilder func buildCell(user: User, isFavorite: Bool, onTap: @escaping () -> Void) -> some View {
        let viewModel: some UserCellViewModelProtocol = UserCellViewModel(user: user, isFavorite: isFavorite, onTap: onTap)
        UserCellView(viewModel: viewModel)
    }
}
```

Di level List, pola yang sama berulang — tapi dengan satu twist: UserListComponent juga conform ke UserCellDependency, karena dialah yang bertugas membuat UserCellComponent untuk anaknya:

```swift
@MainActor
protocol UserListDependency {
    var favoritesService: FavoritesService { get }
}

@MainActor
class UserListComponent: UserListDependency, UserCellDependency {
    let favoritesService: FavoritesService

    init(dependency: UserListDependency) {
        self.favoritesService = dependency.favoritesService
    }
}
```

UserListFactory memegang satu UserListComponent, dan dari situ membangun UserCellComponent turunannya:

```swift
@MainActor
class UserListFactory: UserListBuildable {
    private let component: UserListComponent
    private lazy var cellFactory = UserCellFactory(component: UserCellComponent(dependency: component))

    init(component: UserListComponent) {
        self.component = component
    }

    @ViewBuilder func build() -> some View {
        let viewModel: some UserViewModelProtocol = UserViewModel()
        UserListView(viewModel: viewModel, factory: self, favoritesService: component.favoritesService)
    }

    @ViewBuilder func buildDetail(user: User) -> some View {
        let viewModel: some UserDetailViewModelProtocol = UserDetailViewModel(
            user: user,
            favoritesService: component.favoritesService
        )
        UserDetailView(viewModel: viewModel)
    }

    @ViewBuilder func buildCell(user: User, isFavorite: Bool, onTap: @escaping () -> Void) -> some View {
        cellFactory.buildCell(user: user, isFavorite: isFavorite, onTap: onTap)
    }
}
```

Karena UserCellComponent(dependency: component) menerima UserListComponent sebagai UserCellDependency-nya, favoritesService yang mengalir ke cellFactory persis instance yang sama dengan yang dipegang UserListFactory sendiri — satu sumber kebenaran, bukan beberapa FavoritesService() yang terpisah. UserListView menerima favoritesService langsung sebagai property dan membacanya live di body; karena FavoritesService pakai @Observable, SwiftUI otomatis melacak akses itu dan me-render ulang List setiap kali status favorit berubah dari mana pun, termasuk dari sheet Detail yang sedang terbuka:

```swift
struct UserListView<ViewModel: UserViewModelProtocol, Factory: UserListBuildable>: View {
    @ObservedObject private var viewModel: ViewModel
    @State private var selectedUser: User?
    private let factory: Factory
    private let favoritesService: FavoritesService

    init(viewModel: ViewModel, factory: Factory, favoritesService: FavoritesService) {
        self.viewModel = viewModel
        self.factory = factory
        self.favoritesService = favoritesService
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loaded(let users):
                List(users) { user in
                    factory.buildCell(
                        user: user,
                        isFavorite: favoritesService.isFavorite(userID: user.id),
                        onTap: { selectedUser = user }
                    )
                }
            // ... case lain tidak berubah
            }
        }
        .navigationTitle("Users")
        .task { await viewModel.loadUsers() }
        .sheet(item: $selectedUser) { user in
            factory.buildDetail(user: user)
        }
    }
}
```

Sekarang skenario Preview yang tadinya mustahil bisa ditulis — cukup buat satu FavoritesService di titik paling atas dan salurkan turun lewat rantai Dependency yang sama, persis seperti yang akan terjadi di app sungguhan:

```swift
#Preview("List") {
    @MainActor
    class MockUserViewModel: UserViewModelProtocol {
        @Published var state: ViewState<[User]> = .loaded([
            User(id: UUID(), name: "Alice", email: "alice@example.com"),
            User(id: UUID(), name: "Bob",   email: "bob@example.com"),
        ])

        func loadUsers() async {}
    }
    
    @MainActor
    class MockUserDetailViewModel: UserDetailViewModelProtocol {
        let user = User(id: UUID(), name: "Alice", email: "alice@example.com")
        @Published var isFavorite: Bool = false

        func toggleFavorite() { isFavorite.toggle() }
    }

    @MainActor
    class PreviewDependency: UserListDependency {
        let favoritesService: FavoritesService = FavoritesService()
    }
    let dependency = PreviewDependency()
    let component = UserListComponent(dependency: dependency)
    let factory = UserListFactory(component: component)
    return UserListView(viewModel: MockUserViewModel(), factory: factory, favoritesService: dependency.favoritesService)
}
```

Satu PreviewDependency di titik paling atas, dan seluruh graph — List, Cell, Detail — berbagi favoritesService yang sama persis. Toggle di Detail sekarang benar-benar tercermin di Cell, bahkan di dalam Preview sekalipun.
