//--------------------------------------------------------------------------------------------------
//  Created by Pierre Molinaro on 06/08/2026.
//--------------------------------------------------------------------------------------------------

import AppKit

//--------------------------------------------------------------------------------------------------

extension TextEditorWithRuler {

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  final class RulerView : NSRulerView {

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    private weak var mTextView : NSTextView? = nil
    private let mPadding : CGFloat = 5
    private var mLineRangeCacheArray : [NSRange] = []

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    init (textView inTextView : NSTextView) {
      self.mTextView = inTextView
      super.init (scrollView: inTextView.enclosingScrollView!, orientation: .verticalRuler)
  //    noteObjectAllocation (self)
      self.clientView = inTextView
      self.clipsToBounds = true
      self.ruleThickness = 75.0 // À ajuster selon besoin
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    required init (coder: NSCoder) { fatalError("init(coder:)") }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

  //  deinit {
  //    noteObjectDeallocation (self)
  //  }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    private func rebuildLineIndexCache () {
      guard let textView = self.mTextView else { return }
      let str = textView.string as NSString
      self.mLineRangeCacheArray = []
      unsafe str.enumerateSubstrings (in: NSRange (location: 0, length: str.length), options: .byLines) { _, range, _, _ in
        var lineRange = range
        lineRange.length += 1
        self.mLineRangeCacheArray.append (lineRange)
      }
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -
    // Recherche binaire pour trouver le numéro de ligne à partir d'un index caractère
    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    private func lineRangeAndNumber (forCharIndex inCharIndex : Int) -> (NSRange, Int) {
      var low = 0
      var high = self.mLineRangeCacheArray.count - 1
      while low <= high {
        let mid = (low + high) / 2
        if self.mLineRangeCacheArray [mid].location == inCharIndex {
          return (self.mLineRangeCacheArray [mid], mid + 1)
        }else if self.mLineRangeCacheArray [mid].location < inCharIndex {
          low = mid + 1
        }else{
          high = mid - 1
        }
      }
      return (self.mLineRangeCacheArray [self.mLineRangeCacheArray.count - 1], self.mLineRangeCacheArray.count)
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    override func draw (_ inRect : NSRect) {
      self.drawHashMarksAndLabels (in: inRect)
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

    override func drawHashMarksAndLabels (in inRect : NSRect) {
      guard
        let textView = self.mTextView,
        let layoutManager = unsafe textView.layoutManager,
        let textContainer = unsafe textView.textContainer
      else { return }
      self.rebuildLineIndexCache ()
    //--- Selected range
      let selectedRange : NSRange = textView.selectedRange
    //--- Draw background
      NSColor.quaternarySystemFill.setFill()
      self.bounds.fill ()
    //--- visible rect relatif au document (coordonnées du document)
      let visibleRect = textView.enclosingScrollView?.contentView.bounds ?? textView.bounds
    //--- obtenir la plage de glyphs visibles
      let glyphRange = layoutManager.glyphRange (forBoundingRect: visibleRect, in: textContainer)
    //--- On parcourt les fragments de ligne visibles
      unsafe layoutManager.enumerateLineFragments (forGlyphRange: glyphRange) { (rectFragment, usedRect, textContainer, glyphRangeForFragment, stop) in
    // centre vertical du fragment pour aligner le label
        let y = usedRect.minY + (usedRect.height / 2.0) - visibleRect.minY
      // convertir glyph -> caractère pour trouver le numéro de ligne
        let charIndex = layoutManager.characterIndexForGlyph (at: glyphRangeForFragment.location)
      // numéro de ligne logique = nombre de retours + 1
        let (lineRange, lineNumber) = self.lineRangeAndNumber (forCharIndex: charIndex)
      //--- Draw background if line selected
        let lineIntersectsSelection = selectedRange.intersection (lineRange) != nil
        if lineIntersectsSelection {
          let ruleRectForCurrentLine = NSRect (
            x: 0.0,
            y: usedRect.minY - visibleRect.minY,
            width: self.bounds.size.width,
            height: usedRect.height
          )
  //        NSColor.white.setFill ()
          NSColor.blue.withAlphaComponent (0.05).setFill ()
          NSBezierPath.fill (ruleRectForCurrentLine)
        }
      //--- Préparer l'attribut de texte
        let attrs: [NSAttributedString.Key: Any] = [
          .font: textView.font!,
          .foregroundColor: NSColor.secondaryLabelColor
        ]
        let label = "\(lineNumber)" as NSString
        let labelSize = label.size (withAttributes: attrs)
      //--- Draw line number
        let x = self.ruleThickness - labelSize.width - self.mPadding
        let drawPoint = NSPoint (x: x, y: y - (labelSize.height / 2.0))
        label.draw (at: drawPoint, withAttributes: attrs)
      }
    }

    //   -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -    -

  }

  // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

}

//--------------------------------------------------------------------------------------------------
