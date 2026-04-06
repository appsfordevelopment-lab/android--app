import FamilyControls
import SwiftData
import SwiftUI

let AMZN_STORE_LINK = "https://amzn.to/4fbMuTM"

struct SettingsView: View {
  @Environment(\.dismiss) private var dismiss
  @Environment(\.modelContext) private var context
  @EnvironmentObject var themeManager: ThemeManager
  @EnvironmentObject var requestAuthorizer: RequestAuthorizer
  @EnvironmentObject var strategyManager: StrategyManager

  var showsDismissButton: Bool = true

  @State private var showResetBlockingStateAlert = false
  @State private var showDeleteAccountAlert = false
  @State private var isDeletingAccount = false
  @AppStorage("showIntroScreen") private var showIntroScreen = true

  private let settingsCardCornerRadius: CGFloat = 12

  /// Page chrome; light mode reads as white, dark mode matches `ColorScheme` for legible labels.
  private var settingsPageBackground: Color {
    Color(.systemBackground)
  }

  /// Grouped-style elevated surfaces for section cards.
  private var settingsCardBackground: Color {
    Color(.secondarySystemGroupedBackground)
  }

  private var settingsCardStroke: Color {
    Color(.separator)
  }

  private var appVersion: String {
    Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
      ?? "1.0"
  }

  private var settingsInsetDivider: some View {
    Divider()
      .padding(.leading, 16)
  }

  @ViewBuilder
  private func settingsCard<Content: View, Footer: View>(
    title: String?,
    @ViewBuilder footer: () -> Footer = { SwiftUI.EmptyView() },
    @ViewBuilder content: () -> Content
  ) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      if let title {
        Text(title)
          .font(.footnote)
          .fontWeight(.semibold)
          .foregroundStyle(.secondary)
          .textCase(.uppercase)
          .padding(.leading, 4)
      }
      VStack(spacing: 0) {
        content()
      }
      .background(settingsCardBackground)
      .clipShape(RoundedRectangle(cornerRadius: settingsCardCornerRadius, style: .continuous))
      .overlay(
        RoundedRectangle(cornerRadius: settingsCardCornerRadius, style: .continuous)
          .stroke(settingsCardStroke, lineWidth: 1)
      )
      footer()
    }
  }

  @ViewBuilder
  private var aboutCard: some View {
    settingsCard(title: "About") {
      VStack(spacing: 0) {
        HStack {
          Text("Version")
            .foregroundStyle(.primary)
          Spacer()
          Text("v\(appVersion)")
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)

        settingsInsetDivider

        HStack {
          Text("Screen Time Access")
            .foregroundStyle(.primary)
          Spacer()
          HStack(spacing: 8) {
            Circle()
              .fill(requestAuthorizer.getAuthorizationStatus() == .approved ? .green : .red)
              .frame(width: 8, height: 8)
            Text(requestAuthorizer.getAuthorizationStatus() == .approved ? "Authorized" : "Not Authorized")
              .foregroundStyle(.secondary)
              .font(.subheadline)
          }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)

        settingsInsetDivider

        HStack {
          Text("Made in")
            .foregroundStyle(.primary)
          Spacer()
          Text("Hyderabad India 🇮🇳")
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
      }
    }
  }

  @ViewBuilder
  private var troubleshootingCard: some View {
    if !strategyManager.isBlocking {
      settingsCard(title: "Troubleshooting") {
        VStack(spacing: 0) {
          Button {
            showResetBlockingStateAlert = true
          } label: {
            Text("Reset Blocking State")
              .foregroundColor(themeManager.themeColor)
              .frame(maxWidth: .infinity, alignment: .leading)
              .padding(.horizontal, 16)
              .padding(.vertical, 12)
              .contentShape(Rectangle())
          }
          .buttonStyle(.plain)
        }
      }
    }
  }

  @ViewBuilder
  private var deleteAccountCard: some View {
    settingsCard(title: nil) {
      Button(role: .destructive) {
        showDeleteAccountAlert = true
      } label: {
        HStack {
          Image(systemName: "trash")
          Text("Delete Account")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .disabled(isDeletingAccount)
    }
  }

  private var settingsScrollContent: some View {
    ScrollView {
      VStack(spacing: 20) {
        aboutCard
        troubleshootingCard
        deleteAccountCard
      }
      .padding(.horizontal, 16)
      .padding(.top, 8)
      .padding(.bottom, 8)
    }
  }

  private var settingsForm: some View {
    settingsScrollContent
  }

  /// Matches `HomeView.mainHeader` so the Settings tab aligns with Profile / Activity.
  private var settingsTabHeader: some View {
    HStack(alignment: .center) {
      AppTitle("Settings")
      Spacer()
    }
    .padding(.trailing, 16)
    .padding(.top, 16)
    .frame(maxWidth: .infinity)
    .background(settingsPageBackground)
  }

  @ViewBuilder
  private var settingsFormWithScrollMargins: some View {
    if showsDismissButton {
      settingsForm
    } else {
      settingsForm
        .padding(.bottom, MainTabBar.formBottomScrollInset)
    }
  }

  var body: some View {
    ZStack {
      settingsPageBackground
        .ignoresSafeArea()

      Group {
        if showsDismissButton {
          NavigationStack {
            settingsFormWithScrollMargins
              .navigationTitle("Settings")
              .navigationBarTitleDisplayMode(.automatic)
              .toolbarBackground(settingsPageBackground, for: .navigationBar)
              .toolbarBackground(.visible, for: .navigationBar)
              .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                  Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                  }
                  .accessibilityLabel("Close")
                }
              }
          }
        } else {
          VStack(spacing: 0) {
            settingsTabHeader
            settingsFormWithScrollMargins
              .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
          }
        }
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .alert("Reset Blocking State", isPresented: $showResetBlockingStateAlert) {
      Button("Cancel", role: .cancel) { }
      Button("Reset", role: .destructive) {
        strategyManager.resetBlockingState(context: context)
      }
    } message: {
      Text("This will clear all app restrictions and remove any ghost schedules. Only use this if you're locked out and no profile is active.")
    }
    .alert("Delete Account?", isPresented: $showDeleteAccountAlert) {
      Button("Cancel", role: .cancel) { }
      Button("Delete", role: .destructive) {
        performDeleteAccount()
      }
    } message: {
      Text("This will permanently delete all your modes, schedules, and activity. This action cannot be undone.")
    }
  }

  private func performDeleteAccount() {
    isDeletingAccount = true

    Task { @MainActor in
      strategyManager.forceStopBlockingForAccountDeletion(context: context)
      AppBlockerUtil().deactivateRestrictions()

      try? await Task.sleep(nanoseconds: 300_000_000)
      SharedData.clearAllICloudKeptLocalRemovalTombstones()
      let profiles = (try? BlockedProfiles.fetchProfiles(in: context)) ?? []
      for profile in profiles {
        try? BlockedProfiles.deleteProfile(profile, in: context)
      }
      try? context.save()

      SharedData.clearAllForAccountDeletion()

      await AuthenticationManager.shared.deleteAccount()

      showIntroScreen = true
      isDeletingAccount = false
      dismiss()
    }
  }
}

#Preview {
  SettingsView()
    .environmentObject(ThemeManager.shared)
    .environmentObject(RequestAuthorizer())
    .environmentObject(StrategyManager.shared)
}
