//
//  DetailView.swift
//  zClarity
//
//  Created by zClarity Team on 2026-03-15.
//

import SwiftUI

struct DetailView: View {
    let selectedItem: NavigationItem

    var body: some View {
        Group {
            switch selectedItem {
            case .overview:
                OverviewView()
            case .system:
                SystemResourceView()
            case .network:
                NetworkDetailView()
            case .processes:
                ProcessesDetailView()
            case .hardware:
                HardwareView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}
