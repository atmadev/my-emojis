//
//  KeyboardViewController.swift
//  keyboard
//
//  Created by Oleksandr Koryttsev on 17.09.2025.
//

import UIKit
import SwiftUI

class KeyboardViewController: UIInputViewController {
  lazy var hostingController: UIHostingController = {
    UIHostingController(rootView:
                          KeyboardView(symbols: globalSymbols,
                                       onTapSymbol: onTapSymbol(_:),
                                       onSpace: onSpace,
                                       onLeft: onLeft,
                                       onRight: onRight,
                                       onBackspace: onBackspace,
                                       onSettings: onSettings))
  }()
  
  let abcButton = UIButton(type: .system)
  private var heightConstraint: NSLayoutConstraint?
  private let keyboardHeight: CGFloat = 240
  
  override func viewDidLoad() {
    super.viewDidLoad()
    
    hostingController.view.backgroundColor = .clear
    hostingController.willMove(toParent: self)
    addChild(hostingController)
    view.addSubview(hostingController.view)
    hostingController.didMove(toParent: self)

    // Pin hosting view to all edges of the controller's view
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
    
    view.addSubview(abcButton)
    abcButton.setTitle("ABC", for: .normal)
    abcButton.setTitleColor(.label, for: .normal)
    abcButton.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
    
    abcButton.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      abcButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
      abcButton.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      abcButton.heightAnchor.constraint(equalToConstant: 44),
      abcButton.widthAnchor.constraint(equalToConstant: 44)
    ])
  }
  
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    // Establish the keyboard height before the first presentation frame
    if heightConstraint == nil, let inputView = self.inputView {
      let hc = inputView.heightAnchor.constraint(equalToConstant: keyboardHeight)
      hc.priority = .required
      hc.isActive = true
      heightConstraint = hc
    }
  }
  
  // If you need to react to trait changes (e.g., landscape), adjust here
  override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
    super.viewWillTransition(to: size, with: coordinator)
    // Example: keep same height; or update based on traits if desired
    // heightConstraint?.constant = appropriateHeight(for: traitCollection)
  }
  
  func onTapSymbol(_ symbol: String) {
    textDocumentProxy.insertText(symbol)
  }
  
  func onSpace() {
    textDocumentProxy.insertText(" ")
  }
  
  func onLeft() {
    let delta = previousGraphemeOffset()
    textDocumentProxy.adjustTextPosition(byCharacterOffset: delta)
  }
  
  func onRight() {
    let delta = nextGraphemeOffset()
    textDocumentProxy.adjustTextPosition(byCharacterOffset: delta)
  }
  
  func onBackspace() {
    textDocumentProxy.deleteBackward()
  }
  
  func onSettings() {
    
  }
}

// MARK: - Grapheme-aware caret movement
private extension KeyboardViewController {
  // Limit how much context we rely on. Many hosts cap this anyway.
  var contextWindow: Int { 200 }

  // Move caret to the start of the previous Character (grapheme cluster).
  // Returns a negative offset suitable for adjustTextPosition(byCharacterOffset:).
  func previousGraphemeOffset() -> Int {
    // Get limited context
    let before = (textDocumentProxy.documentContextBeforeInput ?? "")
    if before.isEmpty {
      // Nothing before caret; cannot move left
      return 0
    }
    // Trim to window from the end of before and start of after
    let left = String(before.suffix(contextWindow))
    
    // Caret is between left and right
    // We want to move to the start index of the previous Character within `left`
    // Swift's Character view is grapheme-aware
    let leftEnd = left.endIndex
    // If left has at least one Character, move back by one Character
    if let prevStart = left.index(leftEnd, offsetByGraphemeClusters: -1) {
      // Distance from caret (end of left) to prevStart, negative
      let distance = left.distance(from: leftEnd, to: prevStart)
      return distance // negative
    }
    // Fallback: move by -1 code point
    return -1
  }
  
  // Move caret to the end of the next Character (grapheme cluster).
  // Returns a positive offset suitable for adjustTextPosition(byCharacterOffset:).
  func nextGraphemeOffset() -> Int {
    let after = (textDocumentProxy.documentContextAfterInput ?? "")
    if after.isEmpty {
      // Nothing after caret; cannot move right
      return 0
    }
    let right = String(after.prefix(contextWindow))
    
    // We want the end index of the first Character in `right`
    if let nextEnd = right.index(right.startIndex, offsetByGraphemeClusters: 1) {
      let distance = right.distance(from: right.startIndex, to: nextEnd)
      return distance // positive
    }
    // Fallback: move by +1 code point
    return 1
  }
}

// MARK: - String.Index helpers
private extension String {
  // Safely offset by a number of Characters (grapheme clusters).
  // Returns nil if you can't move that far.
  func index(_ i: Index, offsetByGraphemeClusters offset: Int) -> Index? {
    if offset == 0 { return i }
    if offset > 0 {
      var idx = i
      for _ in 0..<offset {
        guard idx < endIndex else { return nil }
        idx = index(after: idx) // moves by one Character
      }
      return idx
    } else {
      var idx = i
      for _ in 0..<(-offset) {
        guard idx > startIndex else { return nil }
        idx = index(before: idx) // moves by one Character
      }
      return idx
    }
  }
}
