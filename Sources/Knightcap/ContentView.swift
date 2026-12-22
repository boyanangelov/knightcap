import SwiftUI
import AppKit

struct ContentView: View {
    @ObservedObject var state: AppState
    var onToggleAlwaysOnTop: () -> Void

    private static let paper = Color(red: 0.067, green: 0.067, blue: 0.067) // #111111
    private static let ink = Color(red: 0.863, green: 0.863, blue: 0.863)   // #DCDCDC
    private static let muted = Color(red: 0.639, green: 0.639, blue: 0.639) // #A3A3A3
    private static let line = Color.white.opacity(0.15)

    private static let hasBerlinType = NSFont(name: "BerlinType-Regular", size: 12) != nil
    private static func font(_ size: CGFloat) -> Font {
        hasBerlinType ? .custom("BerlinType-Regular", size: size) : .system(size: size, weight: .regular)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Cybernetic hairline toolbar beside traffic lights
            HStack(spacing: 4) {
                Spacer().frame(width: 70)

                HStack(spacing: 0) {
                    ForEach(Route.allCases) { route in
                        let active = state.route == route
                        Button { state.route = route } label: {
                            Text(route.title)
                                .font(Self.font(12))
                                .foregroundStyle(active ? Self.paper : Self.ink)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(active ? Self.ink : Color.clear)
                                .overlay(Rectangle().stroke(Self.line, lineWidth: 1))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer(minLength: 0)

                Button(action: onToggleAlwaysOnTop) {
                    Image(systemName: state.alwaysOnTop ? "square.stack.3d.up.fill" : "square.stack.3d.up")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(state.alwaysOnTop ? Self.paper : Self.muted)
                        .frame(width: 24, height: 22)
                        .background(state.alwaysOnTop ? Self.ink : Color.clear)
                        .overlay(Rectangle().stroke(Self.line, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Always on Top (⌘T)")

                Button { state.reloadToken += 1 } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(Self.muted)
                        .frame(width: 24, height: 22)
                        .overlay(Rectangle().stroke(Self.line, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Reload (⌘R)")
            }
            .padding(.trailing, 10)
            .frame(height: 32)
            .background(Self.paper)

            Rectangle()
                .fill(Self.line)
                .frame(height: 1)

            WebView(route: state.route, reloadToken: state.reloadToken)
        }
        .background(Self.paper)
        .ignoresSafeArea()
    }
}
