import AppIntents
import TetherCore

/// "Call with <app>" for Shortcuts and Siri (App Intents need no entitlement). The number may be any text: a
/// Shortcut that receives text or a contact from the Share Sheet passes it here and the first phone number is used.
struct CallNumberIntent: AppIntent {
    static let title: LocalizedStringResource = "Call a Number"
    static let description = IntentDescription("Calls a number through the Android phone.")
    static let openAppWhenRun = true

    @Parameter(title: "Number", requestValueDialog: "Which number?")
    var number: String

    static var parameterSummary: some ParameterSummary { Summary("Call \(\.$number)") }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let n = DialLink.number(fromLink: number) ?? DialLink.findNumber(in: number) ?? DialLink.dialable(number) else {
            throw $number.needsValueError("That is not a phone number. Which number?")
        }
        // Baland: a Shortcut can be shared and run without a look at its number, so the app always asks ("Call …?"),
        // and a number with * or # (a network code such as call forwarding) is refused (docs/BALAND-AUDIT.md, A6).
        guard Router.isPlainNumber(n) else {
            throw $number.needsValueError("Codes with * or # are only dialed from the keypad. Which number?")
        }
        Router.shared.ask(n)
        return .result()
    }
}

struct TetherShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: CallNumberIntent(),
                    phrases: ["Call with \(.applicationName)", "Call a number with \(.applicationName)"],
                    shortTitle: "Call a Number", systemImageName: "phone")
    }
}
