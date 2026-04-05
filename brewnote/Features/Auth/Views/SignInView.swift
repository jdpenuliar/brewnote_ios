//
//  SignInView.swift
//  brewnote
//
//  Created by JD Penuliar on 3/17/26.
//

import SwiftUI
import ClerkKitUI

struct SignInView: View {
    @State private var isAuthPresented = false

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Image(systemName: "cup.and.saucer.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundStyle(AppTheme.primaryText)

            VStack(spacing: 8) {
                Text("Brew Note")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Track your coffee journey")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Spacer()

            Button {
                isAuthPresented = true
            } label: {
                Text("Sign In")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppTheme.primaryText)
                    .foregroundStyle(AppTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 48)
        }
        .sheet(isPresented: $isAuthPresented) {
            AuthView()
        }
    }
}

#Preview {
    SignInView()
}
