//--------------------------------------------------------------------------------------------------
//  Created by Pierre Molinaro on 06/08/2026.
//--------------------------------------------------------------------------------------------------

import AppKit
import SwiftUI

//--------------------------------------------------------------------------------------------------

public extension TextEditorWithRuler {

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  final class Coordinator : NSObject, NSTextViewDelegate {

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    private let mParent : TextEditorWithRuler
    var mLastSelection : NSRange? = nil

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    init (_ inParent : TextEditorWithRuler) {
      self.mParent = inParent
      super.init ()
  //    noteObjectAllocation (self)
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

  //  deinit {
  //    noteObjectDeallocation (self)
  //  }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    public func textViewDidChangeSelection (_ inNotification : Notification) { // NSTextViewDelegate
      if let textView = inNotification.object as? NSTextView {
        textView.enclosingScrollView?.verticalRulerView?.layer?.setNeedsDisplay ()
        textView.layer?.setNeedsDisplay () // For hiliting current line when selection length is empty
        self.mParent.selectionRangeDidChange (textView.selectedRange)
      }
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

}

//--------------------------------------------------------------------------------------------------
