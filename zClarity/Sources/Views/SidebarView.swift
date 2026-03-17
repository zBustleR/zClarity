//
//  SidebarView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct SidebarView: View {
    @Binding var selectedItem: NavigationItem
    @Binding var isCollapsed: Bool
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                if !isCollapsed {
                    Text("zClarity")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(themeManager.colors.primary)
                }

                Spacer()

                Button(action: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isCollapsed.toggle()
                    }
                }) {
                    Image(systemName: "sidebar.left")
                        .font(.system(size: 14))
                        .foregroundColor(themeManager.colors.primary)
                }
                .buttonStyle(.plain)
                .help(isCollapsed ? "展开侧边栏" : "折叠侧边栏")
            }
            .padding()

            Divider()
                .background(themeManager.colors.primary.opacity(0.2))

            List(NavigationItem.allCases, selection: $selectedItem) { item in
                NavigationLink(value: item) {
                    HStack(spacing: 10) {
                        Image(systemName: item.icon)
                            .font(.system(size: 16))
                            .frame(width: 20)
                            .foregroundColor(selectedItem == item ? selectionColor : themeManager.colors.textSecondary)

                        if !isCollapsed {
                            Text(item.rawValue)
                                .font(.system(size: 14, weight: selectedItem == item ? .semibold : .regular))
                                .foregroundColor(selectedItem == item ? selectionColor : themeManager.colors.textSecondary)
                        }
                    }
                    .padding(.vertical, 6)
                    .padding(.horizontal, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(selectedItem == item ? selectionBackgroundColor : Color.clear)
                    )
                }
                .listRowBackground(Color.clear)
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)

            Spacer()

            Divider()
                .background(themeManager.colors.primary.opacity(0.2))

            if !isCollapsed {
                HStack(spacing: 12) {
                    ForEach(AppTheme.allCases) { theme in
                        Button(action: {
                            themeManager.currentTheme = theme
                        }) {
                            Circle()
                                .fill(themeColor(for: theme))
                                .frame(width: 16, height: 16)
                                .overlay(
                                    Circle()
                                        .strokeBorder(themeManager.colors.textPrimary, lineWidth: themeManager.currentTheme == theme ? 2 : 0)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(themeManager.colors.sidebarBackground)
    }

    private var selectionColor: Color {
        themeManager.colors.primary
    }

    private var selectionBackgroundColor: Color {
        if themeManager.currentTheme == .system && !themeManager.isDarkMode {
            return themeManager.colors.primary.opacity(0.08)
        } else {
            return themeManager.colors.primary.opacity(0.15)
        }
    }

    private func themeColor(for theme: AppTheme) -> Color {
        switch theme {
        case .gradient: return Color(hex: "8B5CF6")
        case .system: return Color(hex: "0A84FF")
        }
    }
}

#Preview {
    SidebarView(
        selectedItem: .constant(.overview),
        isCollapsed: .constant(false)
    )
    .frame(width: 200, height: 600)
}
