//--------------------------------------------------------------------------------------------------
//  Created by Pierre Molinaro on 06/08/2026.
//--------------------------------------------------------------------------------------------------

import AppKit
import SwiftUI

//--------------------------------------------------------------------------------------------------

public extension TextEditorWithRuler {

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  @Observable final class SharedTextModel : NSObject, Identifiable, NSTextStorageDelegate {

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    private let mTextStorage = NSTextStorage ()
    private var mTextBinding : Binding<String>

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    public init (textBinding inTextBinding : Binding<String>) {
      self.mTextBinding = inTextBinding.projectedValue
      super.init ()
    //---
      self.mTextStorage.delegate = self // NSTextStorageDelegate
      let attributedStr = NSMutableAttributedString (string: self.mTextBinding.wrappedValue)
      attributedStr.addAttribute (
        .font,
        value: NSFont (name: "Menlo", size: 14.0)!,
        range: NSRange (location: 0, length: attributedStr.length)
      )
      self.mTextStorage.setAttributedString (attributedStr)
    //--- Inutile d'en faire plus, la méthode textStorage (_:didProcessEditing:range:changeInLength)
    //  va être appelée, la classe courante est le délégué du self.mTextStorage (NSTextStorageDelegate)
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    var lineCount : Int {
      let str = self.mTextBinding.wrappedValue as NSString
      var n = 0
      unsafe str.enumerateSubstrings (in: NSRange (location: 0, length: str.length), options: .byLines) { (_, range, _, stopPtr) in
        n += 1
      }
      return n
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -
    // TextView
    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    @MainActor func createAndConfigureTextView () -> TextView {
    //--- Création du layout manager
      let layoutManager = TextEditorWithRuler.LayoutManager ()
      layoutManager.allowsNonContiguousLayout = true
      self.mTextStorage.addLayoutManager (layoutManager)
    //-- Création du container relié
      let greatestSize = NSSize (
        width: CGFloat.greatestFiniteMagnitude,
        height: CGFloat.greatestFiniteMagnitude
      )
      let textContainer = TextContainer (size: greatestSize)
      layoutManager.addTextContainer (textContainer)
    //--- Création de la NSTextView reliée au container
      let textView = TextEditorWithRuler.TextView (textContainer: textContainer, sharedTextModel: self)
    //---
      return textView
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    @MainActor func textViewIsDeiniting (_ inTextView : TextView) {
      if let lm = unsafe inTextView.layoutManager {
        while lm.textContainers.count > 0 {
          lm.removeTextContainer (at: 0)
        }
        self.mTextStorage.removeLayoutManager (lm)
      }
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    public func textStorage (_ textStorage: NSTextStorage,
                      didProcessEditing inEditedMask : NSTextStorageEditActions,
                      range inEditedRange : NSRange,
                      changeInLength inDelta : Int) { // NSTextStorageDelegate
      if inEditedMask.contains (.editedCharacters),
         self.mTextBinding.wrappedValue != self.mTextStorage.string {
        self.mTextBinding.wrappedValue = self.mTextStorage.string
      }
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

}

//--------------------------------------------------------------------------------------------------
