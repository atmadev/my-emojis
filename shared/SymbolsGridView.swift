//
//  SymbolsGridView.swift
//  keyboard
//
//  Created by Oleksandr Koryttsev on 17.09.2025.
//

import SwiftUI

let EmojiItemSize: CGFloat = 42

struct SymbolsGridView: View {
  let symbols: [String]
  let onTapSymbol: (String) -> Void
  let gridItems = [GridItem(.adaptive(minimum: EmojiItemSize,
                                      maximum: EmojiItemSize))]
  
  var body: some View {
    LazyVGrid(columns: gridItems, alignment: .center) {
      ForEach(symbols, id: \.self) { symbol in
        Button {
          onTapSymbol(symbol)
        } label: {
          Text(symbol)
            .foregroundColor(.primary)
            .font(.system(size: 38))
            .frame(width: EmojiItemSize, height: EmojiItemSize)
            
        }
      }
    }
  }
}

#Preview {
  SymbolsGridView(symbols: ["🙂", "😇", "😂", "😀", "🫡", "🤩", "🙏", "☀️", "🙌", "👍", "🤌", "❤️", "🫶", "❤️‍🔥", "🤷‍♂️", "🔥"]) { symbol in
    print(symbol)
  }
}
