import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
  case profile
  case activity
  case settings

  var id: String { rawValue }

  var title: String {
    switch self {
    case .activity: return "Activity"
    case .profile: return "Profile"
    case .settings: return "Settings"
    }
  }

  var systemImage: String {
    switch self {
    case .activity: return "trophy.fill"
    case .profile: return "person.fill"
    case .settings: return "gearshape.fill"
    }
  }

  var accessibilityLabel: String { title }
}

struct MainTabBar: View {
  @Environment(\.colorScheme) private var colorScheme
  @EnvironmentObject var themeManager: ThemeManager
  @Binding var selection: MainTab

  private let iconPointSize: CGFloat = 24
  private let barCornerRadius: CGFloat = 28

  /// Matches total bottom space consumed by the bar (for scroll content insets). Keep in sync with padding below.
  static let formBottomScrollInset: CGFloat = 82

  private var barBackground: Color {
    if colorScheme == .dark {
      return Color(red: 0.17, green: 0.17, blue: 0.19)
    }
    return Color(red: 0.97, green: 0.95, blue: 0.91)
  }

  private var barStroke: Color {
    colorScheme == .dark
      ? Color.white.opacity(0.08)
      : Color(red: 0.88, green: 0.84, blue: 0.78).opacity(0.9)
  }

  var body: some View {
    HStack(spacing: 0) {
      ForEach(MainTab.allCases) { tab in
        tabButton(tab)
          .frame(maxWidth: .infinity)
      }
    }
    .padding(.horizontal, 12)
    .padding(.top, 14)
    .padding(.bottom, 12)
    .background {
      RoundedRectangle(cornerRadius: barCornerRadius, style: .continuous)
        .fill(barBackground)
        .overlay {
          RoundedRectangle(cornerRadius: barCornerRadius, style: .continuous)
            .strokeBorder(barStroke, lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.45 : 0.12), radius: 18, y: 8)
    }
    .padding(.horizontal, 20)
  }

  private func tabButton(_ tab: MainTab) -> some View {
    let isSelected = selection == tab
    return Button {
      selection = tab
    } label: {
      VStack(spacing: 5) {
        Image(systemName: tab.systemImage)
          .font(.system(size: iconPointSize, weight: isSelected ? .semibold : .regular))
          .symbolRenderingMode(.hierarchical)
        ZStack {
          if isSelected {
            Text(tab.title.uppercased())
              .font(.system(size: 10, weight: .bold))
              .tracking(0.6)
              .lineLimit(1)
              .minimumScaleFactor(0.85)
          }
        }
        .frame(height: 12)
      }
      .foregroundStyle(
        isSelected
          ? themeManager.themeColor
          : Color.secondary
      )
      .frame(maxWidth: .infinity)
      .padding(.vertical, 6)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(Text(tab.accessibilityLabel))
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }
}

#Preview {
  struct PreviewWrapper: View {
    @State private var tab: MainTab = .profile

    var body: some View {
      ZStack(alignment: .bottom) {
        Color.black.ignoresSafeArea()
        MainTabBar(selection: $tab)
          .environmentObject(ThemeManager.shared)
      }
    }
  }

  return PreviewWrapper()
}
