# Workspace Manager Service

## Deskripsi
Workspace Manager Service (`IWorkspaceManager` / `CWorkspaceManager`) bertanggung jawab penuh atas penyimpanan, pemuatan, dan manajemen konfigurasi lembar kerja pengguna (Workspace Profiles) secara persistens di disk lokal sesuai dengan `WORKSPACE_SPEC.md`.

## Fitur Utama
- **Layout Serialization**: Menyimpan metadata terstruktur lembar kerja dalam format standard ANSI/JSON di subdirektori terisolasi `MQL5/Files/TradeAssistant/Workspaces/`.
- **Workspace Lifecycle Events**: Mengintegrasikan aksi simpan dan muat dengan Event Bus, memancarkan event `EVT_WORKSPACE_SAVE` dan `EVT_WORKSPACE_LOAD` secara otomatis.
- **Dynamic Profile Discovery**: Membaca daftar berkas profil lembar kerja secara dinamis lewat pembacaan direktori MQL5 tanpa menggunakan DLL impor eksternal.
