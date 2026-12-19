import SwiftUI

// MARK: - App Language

enum AppLanguage: String, CaseIterable, Identifiable {
    case system = "system"
    case english = "en"
    case spanish = "es"
    case catalan = "ca"
    case japanese = "ja"

    var id: String { rawValue }

    // Endonyms, so every language is recognizable no matter the current setting.
    var displayName: String {
        switch self {
        case .system:   return AppLanguage.resolvedSystem.strings.systemLanguage
        case .english:  return "English"
        case .spanish:  return "Español"
        case .catalan:  return "Català"
        case .japanese: return "日本語"
        }
    }

    var strings: L10n {
        switch self {
        case .system:   return AppLanguage.resolvedSystem.strings
        case .english:  return .en
        case .spanish:  return .es
        case .catalan:  return .ca
        case .japanese: return .ja
        }
    }

    static func from(stored: String) -> AppLanguage {
        AppLanguage(rawValue: stored) ?? .system
    }

    private static var resolvedSystem: AppLanguage {
        for lang in Locale.preferredLanguages {
            if lang.hasPrefix("es") { return .spanish }
            if lang.hasPrefix("ca") { return .catalan }
            if lang.hasPrefix("ja") { return .japanese }
            if lang.hasPrefix("en") { return .english }
        }
        return .english
    }
}

// MARK: - Localized Strings

struct WelcomeStrings {
    let windowTitle: String
    let tagline: String
    let newDocument: String
    let openDocument: String
    let markdownGuide: String
    let recentDocuments: String
    let noRecentDocuments: String
    let recentsHint: String
    let openError: String
    let dismiss: String
}

struct RecoveryStrings {
    let title: String
    let menuTitle: String
    let instructions: String
    let empty: String
    let untitled: String
    let openCopy: String
    let discard: String
    let confirmDiscard: String
    let cancel: String
    let readError: String
    let writeError: String
}

struct L10n {
    // View modes
    let edit: String
    let preview: String
    let raw: String
    let mode: String

    // Sidebar
    let outline: String
    let noHeadings: String
    let noHeadingsHint: String
    let loadingDocument: String

    // Preview
    let taskLabel: String
    let imageLocalOnly: String
    let imageSaveFirst: String
    let imageUnavailable: String
    let imageChoose: String
    let imageChooseExact: String

    // Menus
    let checkForUpdates: String
    let updatesUnavailable: String
    let updatesUnavailableDetail: String
    let theme: String
    let fontSize: String
    let increase: String
    let decrease: String
    let resetToDefault: String
    let find: String
    let findEllipsis: String
    let findInPreview: String
    let findNext: String
    let findPrevious: String
    let searchingPreview: String
    let noMatches: String
    let closeSearch: String

    // Settings
    let general: String
    let appearance: String
    let editor: String
    let language: String
    let systemLanguage: String
    let fontSizeLabel: String
    let themeLabel: String
    let languageLabel: String

    // Theme names
    let themeLight: String
    let themeDark: String
    let themeSepia: String
    let themeSolarizedLight: String
    let themeSolarizedDark: String
    let themeDracula: String

    let welcome: WelcomeStrings
    let recovery: RecoveryStrings

    // Optional sample document, opened from the welcome window.
    let welcomeDoc: String

    func themeName(_ theme: AppTheme) -> String {
        switch theme {
        case .light:          return themeLight
        case .dark:           return themeDark
        case .sepia:          return themeSepia
        case .solarizedLight: return themeSolarizedLight
        case .solarizedDark:  return themeSolarizedDark
        case .dracula:        return themeDracula
        }
    }

    static let en = L10n(
        edit: "Edit",
        preview: "Preview",
        raw: "RAW",
        mode: "View mode",
        outline: "Outline",
        noHeadings: "No Headings",
        noHeadingsHint: "Add headings with # to see the outline.",
        loadingDocument: "Preparing document…",
        taskLabel: "Task",
        imageLocalOnly: "Only relative image paths inside the document folder are supported.",
        imageSaveFirst: "Save the document to preview local images.",
        imageUnavailable: "Image unavailable",
        imageChoose: "Choose Image…",
        imageChooseExact: "Select the linked image to allow access.",
        checkForUpdates: "Check for Updates…",
        updatesUnavailable: "Updates are not available yet",
        updatesUnavailableDetail: "This build does not have an update channel configured.",
        theme: "Theme",
        fontSize: "Font Size",
        increase: "Increase",
        decrease: "Decrease",
        resetToDefault: "Reset to Default",
        find: "Find",
        findEllipsis: "Find…",
        findInPreview: "Find in Preview",
        findNext: "Find Next",
        findPrevious: "Find Previous",
        searchingPreview: "Searching preview…",
        noMatches: "No Matches",
        closeSearch: "Close Search",
        general: "General",
        appearance: "Appearance",
        editor: "Editor",
        language: "Language",
        systemLanguage: "System",
        fontSizeLabel: "Font size:",
        themeLabel: "Theme:",
        languageLabel: "Language:",
        themeLight: "Light",
        themeDark: "Dark",
        themeSepia: "Sepia",
        themeSolarizedLight: "Solarized Light",
        themeSolarizedDark: "Solarized Dark",
        themeDracula: "Dracula",
        welcome: WelcomeStrings(
            windowTitle: "Welcome to MarkD",
            tagline: "A space for your words.",
            newDocument: "Create a new document",
            openDocument: "Open a document…",
            markdownGuide: "Explore Markdown",
            recentDocuments: "Recent documents",
            noRecentDocuments: "Your next idea starts here",
            recentsHint: "The documents you open will appear here.",
            openError: "Couldn’t open the document",
            dismiss: "OK"
        ),
        recovery: RecoveryStrings(
            title: "Recoverable Drafts", menuTitle: "Recover Drafts…",
            instructions: "Open a draft as a new document. The original file stays intact.",
            empty: "No recoverable drafts.", untitled: "Untitled document",
            openCopy: "Open Copy", discard: "Discard Draft", confirmDiscard: "Discard this draft?",
            cancel: "Cancel", readError: "Some drafts could not be accessed.",
            writeError: "Couldn’t update the recovery draft. Save the document to keep your changes."
        ),
        welcomeDoc: """
        # Welcome to MarkD

        Start writing your Markdown here.

        ## Features

        - **Edit mode** — raw Markdown input
        - **Preview mode** — rendered output
        - Clean, minimal design

        ## Try it in Preview

        - [x] Open this guide
        - [ ] Check this task in Preview

        | Chapter | Minutes |
        | :--- | ---: |
        | 1 | 15 |
        | 2 | 20 |

        Save this document and use a relative image path, such as `![MarkD](markd.png)`

        ## Code Example

        ```swift
        let greeting = "Hello, MarkD!"
        print(greeting)
        ```

        > Use the toolbar above to switch between modes.
        """
    )

    static let es = L10n(
        edit: "Editar",
        preview: "Vista previa",
        raw: "RAW",
        mode: "Modo de vista",
        outline: "Esquema",
        noHeadings: "Sin encabezados",
        noHeadingsHint: "Añade encabezados con # para ver el esquema.",
        loadingDocument: "Preparando documento…",
        taskLabel: "Tarea",
        imageLocalOnly: "Solo se admiten rutas relativas dentro de la carpeta del documento.",
        imageSaveFirst: "Guarda el documento para ver las imágenes locales.",
        imageUnavailable: "Imagen no disponible",
        imageChoose: "Seleccionar imagen…",
        imageChooseExact: "Selecciona la imagen vinculada para permitir el acceso.",
        checkForUpdates: "Buscar actualizaciones…",
        updatesUnavailable: "Las actualizaciones aún no están disponibles",
        updatesUnavailableDetail: "Esta compilación no tiene un canal de actualización configurado.",
        theme: "Tema",
        fontSize: "Tamaño de letra",
        increase: "Aumentar",
        decrease: "Reducir",
        resetToDefault: "Restablecer",
        find: "Buscar",
        findEllipsis: "Buscar…",
        findInPreview: "Buscar en Vista previa",
        findNext: "Buscar siguiente",
        findPrevious: "Buscar anterior",
        searchingPreview: "Buscando en vista previa…",
        noMatches: "Sin coincidencias",
        closeSearch: "Cerrar búsqueda",
        general: "General",
        appearance: "Apariencia",
        editor: "Editor",
        language: "Idioma",
        systemLanguage: "Sistema",
        fontSizeLabel: "Tamaño de letra:",
        themeLabel: "Tema:",
        languageLabel: "Idioma:",
        themeLight: "Claro",
        themeDark: "Oscuro",
        themeSepia: "Sepia",
        themeSolarizedLight: "Solarized claro",
        themeSolarizedDark: "Solarized oscuro",
        themeDracula: "Drácula",
        welcome: WelcomeStrings(
            windowTitle: "Bienvenido a MarkD",
            tagline: "Un espacio para tus palabras.",
            newDocument: "Crear un documento nuevo",
            openDocument: "Abrir un documento…",
            markdownGuide: "Explorar Markdown",
            recentDocuments: "Documentos recientes",
            noRecentDocuments: "Tu próxima idea empieza aquí",
            recentsHint: "Aquí aparecerán los documentos que abras.",
            openError: "No se pudo abrir el documento",
            dismiss: "Aceptar"
        ),
        recovery: RecoveryStrings(
            title: "Borradores recuperables", menuTitle: "Recuperar borradores…",
            instructions: "Abre un borrador como documento nuevo. El archivo original queda intacto.",
            empty: "No hay borradores recuperables.", untitled: "Documento sin nombre",
            openCopy: "Abrir copia", discard: "Descartar borrador", confirmDiscard: "¿Descartar este borrador?",
            cancel: "Cancelar", readError: "No se pudo acceder a algunos borradores.",
            writeError: "No se pudo actualizar el borrador. Guarda el documento para conservar los cambios."
        ),
        welcomeDoc: """
        # Bienvenido a MarkD

        Empieza a escribir tu Markdown aquí.

        ## Funciones

        - **Modo Editar** — entrada Markdown sin procesar
        - **Modo Vista previa** — resultado renderizado
        - Diseño limpio y minimalista

        ## Pruébalo en Vista previa

        - [x] Abrir esta guía
        - [ ] Marca esta tarea en Vista previa

        | Capítulo | Minutos |
        | :--- | ---: |
        | 1 | 15 |
        | 2 | 20 |

        Guarda el documento y usa una ruta relativa para la imagen, por ejemplo `![MarkD](markd.png)`

        ## Ejemplo de código

        ```swift
        let saludo = "¡Hola, MarkD!"
        print(saludo)
        ```

        > Usa la barra superior para cambiar de modo.
        """
    )

    static let ca = L10n(
        edit: "Edita",
        preview: "Previsualització",
        raw: "RAW",
        mode: "Mode de visualització",
        outline: "Esquema",
        noHeadings: "Sense encapçalaments",
        noHeadingsHint: "Afegeix encapçalaments amb # per veure l'esquema.",
        loadingDocument: "Preparant el document…",
        taskLabel: "Tasca",
        imageLocalOnly: "Només s’admeten rutes relatives dins de la carpeta del document.",
        imageSaveFirst: "Desa el document per veure les imatges locals.",
        imageUnavailable: "Imatge no disponible",
        imageChoose: "Selecciona una imatge…",
        imageChooseExact: "Selecciona la imatge enllaçada per permetre-hi l’accés.",
        checkForUpdates: "Cerca actualitzacions…",
        updatesUnavailable: "Les actualitzacions encara no estan disponibles",
        updatesUnavailableDetail: "Aquesta compilació no té cap canal d’actualització configurat.",
        theme: "Tema",
        fontSize: "Mida de la lletra",
        increase: "Augmenta",
        decrease: "Redueix",
        resetToDefault: "Restableix",
        find: "Cerca",
        findEllipsis: "Cerca…",
        findInPreview: "Cerca a la previsualització",
        findNext: "Cerca la següent",
        findPrevious: "Cerca l'anterior",
        searchingPreview: "Cercant a la vista prèvia…",
        noMatches: "Sense coincidències",
        closeSearch: "Tanca la cerca",
        general: "General",
        appearance: "Aparença",
        editor: "Editor",
        language: "Idioma",
        systemLanguage: "Sistema",
        fontSizeLabel: "Mida de la lletra:",
        themeLabel: "Tema:",
        languageLabel: "Idioma:",
        themeLight: "Clar",
        themeDark: "Fosc",
        themeSepia: "Sèpia",
        themeSolarizedLight: "Solarized clar",
        themeSolarizedDark: "Solarized fosc",
        themeDracula: "Dracula",
        welcome: WelcomeStrings(
            windowTitle: "Benvingut a MarkD",
            tagline: "Un espai per a les teves paraules.",
            newDocument: "Crea un document nou",
            openDocument: "Obre un document…",
            markdownGuide: "Explora Markdown",
            recentDocuments: "Documents recents",
            noRecentDocuments: "La teva pròxima idea comença aquí",
            recentsHint: "Aquí apareixeran els documents que obris.",
            openError: "No s’ha pogut obrir el document",
            dismiss: "D’acord"
        ),
        recovery: RecoveryStrings(
            title: "Esborranys recuperables", menuTitle: "Recupera esborranys…",
            instructions: "Obre un esborrany com a document nou. El fitxer original queda intacte.",
            empty: "No hi ha esborranys recuperables.", untitled: "Document sense títol",
            openCopy: "Obre una còpia", discard: "Descarta l’esborrany", confirmDiscard: "Vols descartar aquest esborrany?",
            cancel: "Cancel·la", readError: "No s’ha pogut accedir a alguns esborranys.",
            writeError: "No s’ha pogut actualitzar l’esborrany. Desa el document per conservar els canvis."
        ),
        welcomeDoc: """
        # Benvingut a MarkD

        Comença a escriure el teu Markdown aquí.

        ## Funcions

        - **Mode Edita** — entrada Markdown sense processar
        - **Mode Previsualització** — resultat renderitzat
        - Disseny net i minimalista

        ## Prova-ho a la previsualització

        - [x] Obrir aquesta guia
        - [ ] Marca aquesta tasca a la previsualització

        | Capítol | Minuts |
        | :--- | ---: |
        | 1 | 15 |
        | 2 | 20 |

        Desa el document i fes servir un camí relatiu per a la imatge, per exemple `![MarkD](markd.png)`

        ## Exemple de codi

        ```swift
        let salutacio = "Hola, MarkD!"
        print(salutacio)
        ```

        > Fes servir la barra superior per canviar de mode.
        """
    )

    static let ja = L10n(
        edit: "編集",
        preview: "プレビュー",
        raw: "RAW",
        mode: "表示モード",
        outline: "アウトライン",
        noHeadings: "見出しがありません",
        noHeadingsHint: "# で見出しを追加するとアウトラインが表示されます。",
        loadingDocument: "書類を準備中…",
        taskLabel: "タスク",
        imageLocalOnly: "書類のフォルダ内の画像を相対パスで指定してください。",
        imageSaveFirst: "ローカル画像を表示するには書類を保存してください。",
        imageUnavailable: "画像を表示できません",
        imageChoose: "画像を選択…",
        imageChooseExact: "アクセスを許可するには、リンク先の画像を選択してください。",
        checkForUpdates: "アップデートを確認…",
        updatesUnavailable: "アップデートはまだ利用できません",
        updatesUnavailableDetail: "このビルドにはアップデートチャンネルが設定されていません。",
        theme: "テーマ",
        fontSize: "文字サイズ",
        increase: "拡大",
        decrease: "縮小",
        resetToDefault: "デフォルトに戻す",
        find: "検索",
        findEllipsis: "検索…",
        findInPreview: "プレビュー内を検索",
        findNext: "次を検索",
        findPrevious: "前を検索",
        searchingPreview: "プレビューを検索中…",
        noMatches: "一致なし",
        closeSearch: "検索を閉じる",
        general: "一般",
        appearance: "外観",
        editor: "エディタ",
        language: "言語",
        systemLanguage: "システム",
        fontSizeLabel: "文字サイズ:",
        themeLabel: "テーマ:",
        languageLabel: "言語:",
        themeLight: "ライト",
        themeDark: "ダーク",
        themeSepia: "セピア",
        themeSolarizedLight: "Solarized ライト",
        themeSolarizedDark: "Solarized ダーク",
        themeDracula: "ドラキュラ",
        welcome: WelcomeStrings(
            windowTitle: "MarkD へようこそ",
            tagline: "あなたの言葉のための場所。",
            newDocument: "新しい書類を作成",
            openDocument: "書類を開く…",
            markdownGuide: "Markdown を試す",
            recentDocuments: "最近使った書類",
            noRecentDocuments: "次のアイデアはここから",
            recentsHint: "開いた書類がここに表示されます。",
            openError: "書類を開けませんでした",
            dismiss: "OK"
        ),
        recovery: RecoveryStrings(
            title: "復元できる下書き", menuTitle: "下書きを復元…",
            instructions: "下書きを新しい書類として開きます。元のファイルはそのまま残ります。",
            empty: "復元できる下書きはありません。", untitled: "名称未設定の書類",
            openCopy: "コピーを開く", discard: "下書きを破棄", confirmDiscard: "この下書きを破棄しますか？",
            cancel: "キャンセル", readError: "一部の下書きにアクセスできませんでした。",
            writeError: "復元用の下書きを更新できませんでした。変更を残すには書類を保存してください。"
        ),
        welcomeDoc: """
        # MarkD へようこそ

        ここに Markdown を書き始めましょう。

        ## 機能

        - **編集モード** — Markdown をそのまま入力
        - **プレビューモード** — レンダリング結果を表示
        - すっきりしたミニマルデザイン

        ## プレビューで試す

        - [x] ガイドを開く
        - [ ] プレビューでこのタスクを完了する

        | 章 | 分 |
        | :--- | ---: |
        | 1 | 15 |
        | 2 | 20 |

        書類を保存し、画像には次のような相対パスを使います。 `![MarkD](markd.png)`

        ## コード例

        ```swift
        let greeting = "こんにちは、MarkD!"
        print(greeting)
        ```

        > 上のツールバーでモードを切り替えられます。
        """
    )
}

// MARK: - Environment

private struct L10nKey: EnvironmentKey {
    static let defaultValue: L10n = .en
}

extension EnvironmentValues {
    var l10n: L10n {
        get { self[L10nKey.self] }
        set { self[L10nKey.self] = newValue }
    }
}
