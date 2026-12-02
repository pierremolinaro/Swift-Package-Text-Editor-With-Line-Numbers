//--------------------------------------------------------------------------------------------------
//  Created by Pierre Molinaro on 06/08/2026.
//--------------------------------------------------------------------------------------------------

import AppKit
import SwiftUI

//--------------------------------------------------------------------------------------------------

extension TextEditorWithRuler {

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  final class TextView : NSTextView, @preconcurrency NSTextFinderClient {

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    private weak var mSharedTextModel : TextEditorWithRuler.SharedTextModel?

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    init (textContainer inContainer : NSTextContainer?,
          sharedTextModel inSharedTextModel : TextEditorWithRuler.SharedTextModel) {
      self.mSharedTextModel = inSharedTextModel
      super.init (frame: .zero, textContainer: inContainer)
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    required init? (coder inCoder : NSCoder) {
      fatalError ("init(coder:) has not been implemented")
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    @MainActor deinit {
      self.mSharedTextModel?.textViewIsDeiniting (self)
  //    noteObjectDeallocation (self)
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    override func draw (_ inDirtyRect : NSRect) {
      super.draw (inDirtyRect)
    //---
      if self.selectedRange.length == 0 {
        let startEnd = self.string.lineStartAndEndLocations (forLocation: self.selectedRange.location)
        if let startRect = self.rectForCharacter (atIndex: startEnd.startLocation),
           let endRect = self.rectForCharacter (atIndex: startEnd.endLocation) {
          let r = startRect.union (endRect)
          NSColor.blue.withAlphaComponent (0.05).setFill ()
          NSBezierPath.fill (r)
        }
      }
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    private func rectForCharacter (atIndex inIndex : Int) -> NSRect? {
      if let layoutManager = unsafe self.layoutManager, let textContainer = unsafe self.textContainer {
      //--- S'assurer que le layout est calculé
        layoutManager.ensureLayout (for: textContainer)
      //-- Conversion caractère → glyphe
        let glyphIndex = layoutManager.glyphIndexForCharacter (at: inIndex)
      //--- Rect du glyphe dans le text container
        let r = layoutManager.boundingRect (
          forGlyphRange: NSRange (location: glyphIndex, length: 1),
          in: textContainer
        )
        return r
      }else{
        return nil
      }
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

}

//--------------------------------------------------------------------------------------------------
