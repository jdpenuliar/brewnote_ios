//
//  MainTabView.swift
//  brewnote
//
//  Created by JD Penuliar on 3/17/26.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house.fill") {
                HomeView()
            }

            Tab("Brews", systemImage: "cup.and.saucer.fill") {
                BrewsListView()
            }

            Tab("Beans", systemImage: "leaf.fill") {
                BeansListView()
            }

            Tab("Bean Notes", systemImage: "note.text") {
                BeanNotesListView()
            }

            Tab("Vendors", systemImage: "storefront.fill") {
                VendorsListView()
            }
        }
        .tint(AppTheme.primaryText)
    }
}

#Preview {
    MainTabView()
}
