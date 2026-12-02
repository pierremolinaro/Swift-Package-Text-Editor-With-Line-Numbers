//--------------------------------------------------------------------------------------------------
//  Created by Pierre Molinaro on 11/09/2025.
//--------------------------------------------------------------------------------------------------

import SwiftUI
import AppKit

//--------------------------------------------------------------------------------------------------

public struct TextEditorWithRuler : NSViewRepresentable {

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  @State private var mSharedTextModel : Self.SharedTextModel
  @State private var mSelection = NSRange ()

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  public init (model inSharedTextModel : Self.SharedTextModel) {
    self.mSharedTextModel = inSharedTextModel
  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  public func makeCoordinator () -> Self.Coordinator {
    return Self.Coordinator  (self)
  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  public func makeNSView (context inContext : Context) -> NSScrollView {
    let textView = self.mSharedTextModel.createAndConfigureTextView ()
    textView.allowsUndo = true
    textView.isRichText = true
    textView.isAutomaticDataDetectionEnabled = false
    textView.isAutomaticLinkDetectionEnabled = false
    textView.isAutomaticTextCompletionEnabled = false
    textView.isAutomaticTextReplacementEnabled = false
    textView.isAutomaticDashSubstitutionEnabled = false
    textView.isAutomaticQuoteSubstitutionEnabled = false
    textView.isAutomaticSpellingCorrectionEnabled = false
    textView.isEditable = true
    textView.isSelectable = true
    textView.minSize = .zero
    textView.maxSize = NSSize (
      width: CGFloat.greatestFiniteMagnitude,
      height: CGFloat.greatestFiniteMagnitude
    )
    textView.isHorizontallyResizable = true
    textView.isVerticallyResizable = true
    textView.autoresizingMask = [.width]
    textView.delegate = inContext.coordinator
  //--- ScrollView
    let scrollView = Self.ScrollView ()
    scrollView.documentView = textView
    scrollView.hasVerticalScroller = true
    scrollView.autohidesScrollers = true
  //--- Find bar
    textView.usesFindBar = true
    textView.isIncrementalSearchingEnabled = true
 //--- Create ruler
    let rulerView = Self.RulerView (textView: textView)
    rulerView.scrollView = scrollView
    scrollView.verticalRulerView = rulerView
    scrollView.rulersVisible = true
  //--- Restore selection
    textView.setSelectedRange (self.mSelection)
    DispatchQueue.main.async {
      textView.scrollRangeToVisible (textView.selectedRange)
    }
  //---
    return scrollView
  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  public func updateNSView (_ inScrollView : NSScrollView,
                            context inContext : Context) {
    if self.mSelection != inContext.coordinator.mLastSelection,
       let textView = inScrollView.documentView as? TextView {
      inContext.coordinator.mLastSelection = self.mSelection
      DispatchQueue.main.async {
        textView.setSelectedRange (self.mSelection)
        textView.scrollRangeToVisible (textView.selectedRange)
      }
    }
  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  func selectionRangeDidChange (_ inSelectedRange : NSRange) {
    DispatchQueue.main.async {
      if self.mSelection != inSelectedRange {
        self.mSelection = inSelectedRange
      }
    }
  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

}

//--------------------------------------------------------------------------------------------------
