//
//  MnemonicGridView.swift
//  Web3Project
//
//  Created by Станислав Борисов on 21.12.2025.
//

import SwiftUI

struct MnemonicGridView: View {
    let words: [String]
    let columns: [GridItem]
    
    init(words: [String], columns: Int = 2) {
        self.words = words
        self.columns = Array(repeating: GridItem(.flexible()), count: columns)
    }
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 15) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                MnemonicWordView(index: index + 1, word: word)
            }
        }
        .padding(.horizontal)
    }
}

struct MnemonicWordView: View {
    let index: Int
    let word: String
    
    var body: some View {
        HStack {
            Text("\(index).")
                .font(.caption)
                .foregroundColor(.secondary)
            Text(word)
                .font(.system(.body, design: .monospaced))
                .fontWeight(.medium)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

#Preview {
    MnemonicGridView(words: [
        "abandon", "ability", "able", "about",
        "above", "absent", "absorb", "abstract",
        "absurd", "abuse", "access", "accident"
    ])
    .padding()
}

